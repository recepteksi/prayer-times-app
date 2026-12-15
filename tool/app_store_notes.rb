#!/usr/bin/env ruby
# frozen_string_literal: true

# Fills the App Store texts of a release from distribution/whatsnew (the notes Google Play and
# the GitHub release use): "What's New" of the next version, iOS and macOS, and TestFlight's
# "What to Test" of the uploaded build. Run by release.yml after the upload; only Ruby's
# standard library. It never submits anything for review.
#
#   ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_FILE (.p8), BUNDLE_ID, NAME (1.2.3), BUILD (45)
#
# The next version's page is made when none is open and the app is already on the store. Apple
# takes no "What's New" for an app's first version, so that one is skipped. A problem is a
# workflow warning, never a failed release.

require 'base64' if RUBY_VERSION < '3.4'
require 'json'
require 'net/http'
require 'openssl'

API = ENV.fetch('ASC_API', 'https://api.appstoreconnect.apple.com')
NOTES = File.expand_path('../distribution/whatsnew', __dir__)
EDITABLE = %w[PREPARE_FOR_SUBMISSION DEVELOPER_REJECTED REJECTED METADATA_REJECTED INVALID_BINARY].freeze
RELEASED = %w[READY_FOR_SALE READY_FOR_DISTRIBUTION REPLACED_WITH_NEW_VERSION
              REMOVED_FROM_SALE DEVELOPER_REMOVED_FROM_SALE].freeze
PLATFORMS = { 'IOS' => 'iOS', 'MAC_OS' => 'macOS' }.freeze

def warning(text) = puts("::warning::App Store notes: #{text}")
def base64url(bytes) = [bytes].pack('m0').tr('+/', '-_').delete('=')

def token
  @token ||= begin
    key = OpenSSL::PKey.read(File.read(ENV.fetch('ASC_KEY_FILE')))
    now = Time.now.to_i
    head = { alg: 'ES256', kid: ENV.fetch('ASC_KEY_ID'), typ: 'JWT' }
    body = { iss: ENV.fetch('ASC_ISSUER_ID'), iat: now, exp: now + 900, aud: 'appstoreconnect-v1' }
    text = "#{base64url(head.to_json)}.#{base64url(body.to_json)}"
    der = key.sign(OpenSSL::Digest.new('SHA256'), text)
    raw = OpenSSL::ASN1.decode(der).value.map { |n| n.value.to_s(2).rjust(32, "\0") }.join
    "#{text}.#{base64url(raw)}"
  end
end

def call(method, path, query: nil, data: nil)
  uri = URI("#{API}/v1/#{path}")
  uri.query = URI.encode_www_form(query) if query
  request = Net::HTTP.const_get(method).new(uri)
  request['Authorization'] = "Bearer #{token}"
  if data
    request['Content-Type'] = 'application/json'
    request.body = { data: data }.to_json
  end
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https') { |h| h.request(request) }
  json = response.body.to_s.empty? ? {} : JSON.parse(response.body)
  return json['data'] if response.is_a?(Net::HTTPSuccess)

  raise "#{method} #{path}: HTTP #{response.code} #{json['errors']&.map { |e| e['detail'] }&.join(' ')}"
end

# The notes for a store language: Turkish for Turkish, English for every other one.
def notes(locale)
  File.read(File.join(NOTES, locale.start_with?('tr') ? 'whatsnew-tr-TR' : 'whatsnew-en-US'), encoding: 'UTF-8').strip
end

def state(version)
  version['attributes']['appVersionState'] || version['attributes']['appStoreState']
end

def fill(type, texts)
  texts.each do |t|
    locale = t['attributes']['locale']
    call(:Patch, "#{type}/#{t['id']}",
         data: { type: type, id: t['id'], attributes: { whatsNew: notes(locale) } })
  end
  texts.map { |t| t['attributes']['locale'] }
end

def store_version(app, platform, label)
  versions = call(:Get, "apps/#{app}/appStoreVersions", query: { 'filter[platform]' => platform, 'limit' => 50 })
  unless versions.any? { |v| RELEASED.include?(state(v)) }
    return puts("#{label}: first version, Apple takes no \"What's New\" yet")
  end

  open = versions.find { |v| EDITABLE.include?(state(v)) }
  busy = versions.find { |v| !EDITABLE.include?(state(v)) && !RELEASED.include?(state(v)) }
  if open.nil? && busy
    return warning("#{label}: #{busy['attributes']['versionString']} is #{state(busy)}; text not changed")
  end

  open ||= call(:Post, 'appStoreVersions', data: {
                  type: 'appStoreVersions',
                  attributes: { platform: platform, versionString: ENV.fetch('NAME') },
                  relationships: { app: { data: { type: 'apps', id: app } } }
                })
  type = 'appStoreVersionLocalizations'
  done = fill(type, call(:Get, "appStoreVersions/#{open['id']}/#{type}"))
  puts "#{label}: What's New filled (#{done.join(', ')})"
end

def test_flight(app, platform, label)
  build = call(:Get, 'builds', query: {
                 'filter[app]' => app, 'filter[version]' => ENV.fetch('BUILD'),
                 'filter[preReleaseVersion.platform]' => platform, 'limit' => 1
               }).first
  return warning("#{label}: build #{ENV.fetch('BUILD')} is not listed yet; \"What to Test\" left empty") unless build

  type = 'betaBuildLocalizations'
  texts = call(:Get, "builds/#{build['id']}/#{type}")
  fill(type, texts)
  here = texts.map { |t| t['attributes']['locale'] }
  (%w[tr en-US] - here).each do |locale|
    call(:Post, type, data: {
           type: type, attributes: { locale: locale, whatsNew: notes(locale) },
           relationships: { build: { data: { type: 'builds', id: build['id'] } } }
         })
  end
  puts "#{label}: What to Test filled"
end

begin
  app = call(:Get, 'apps', query: { 'filter[bundleId]' => ENV.fetch('BUNDLE_ID') })
        .find { |a| a['attributes']['bundleId'] == ENV.fetch('BUNDLE_ID') }
  raise "no app #{ENV.fetch('BUNDLE_ID')}" unless app

  PLATFORMS.each do |platform, label|
    %i[store_version test_flight].each do |step|
      send(step, app['id'], platform, label)
    rescue StandardError => e
      warning("#{label}: #{e.message}")
    end
  end
rescue StandardError => e
  warning(e.message)
end
