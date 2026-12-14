#!/usr/bin/env python3
"""Background photo panel: add, edit, reorder and remove the photos in
site/backgrounds (backgrounds.json + files), then put them live with
tool/backgrounds/publish_site.sh. Runs only on this Mac (127.0.0.1).

Usage: python3 tool/backgrounds/panel.py [port]   → opens http://127.0.0.1:8765
Needs Pillow. The apps read backgrounds.json at run time: no app release.
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse
import urllib.request
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_background  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
BG = os.path.join(ROOT, 'site', 'backgrounds')
LIST = os.path.join(BG, 'backgrounds.json')
LIVE = os.environ.get('SITE_URL', 'https://prayer-times-tv.vercel.app')
# The app's BackgroundCategoryEnum; anything else shows under "other".
CATEGORIES = ['haram', 'mosque', 'interior', 'nature', 'other']
ID = re.compile(r'^[a-z0-9]+(-[a-z0-9]+)*$')
MAX_UPLOAD = 80 * 1024 * 1024

lock = threading.Lock()
live_cache = {'at': 0.0, 'data': None}


def read_list():
    with open(LIST, encoding='utf-8') as f:
        return json.load(f)


def write_list(data):
    tmp = LIST + '.tmp'
    with open(tmp, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
        f.write('\n')
    os.replace(tmp, LIST)


def live_list(fresh=False):
    """The live backgrounds.json (cached 60 s); None when offline."""
    if fresh or time.time() - live_cache['at'] > 60:
        try:
            with urllib.request.urlopen(
                    f'{LIVE}/backgrounds/backgrounds.json?t={int(time.time())}',
                    timeout=10) as r:
                live_cache['data'] = json.loads(r.read().decode('utf-8'))
        except Exception:  # offline: the panel still works locally
            live_cache['data'] = None
        live_cache['at'] = time.time()
    return live_cache['data']


def files_of(pid):
    return [os.path.join(BG, f'{pid}-{s}.jpg') for s in 'lps']


def insert_in_category(images, entry):
    """Puts entry after the last photo of its category (or at the end)."""
    last = max((i for i, im in enumerate(images)
                if im['category'] == entry['category']), default=None)
    images.insert(len(images) if last is None else last + 1, entry)


def open_image(raw):
    """Opens any image Pillow or macOS (sips: HEIC…) can read."""
    path = tempfile.mktemp(suffix='.img')
    with open(path, 'wb') as f:
        f.write(raw)
    try:
        try:
            img = Image.open(path)
            img.load()
            return img
        except Exception:
            jpg = path + '.jpg'
            subprocess.run(['sips', '-s', 'format', 'jpeg', path, '--out', jpg],
                           check=True, capture_output=True)
            img = Image.open(jpg)
            img.load()
            os.remove(jpg)
            return img
    finally:
        os.remove(path)


def state():
    data = read_list()
    live = live_list()
    return {
        'images': data['images'],
        'categories': CATEGORIES,
        'live': None if live is None else [im['id'] for im in live['images']],
        'published': live is not None and live == data,
        'site': LIVE,
    }


class Panel(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, code, body, kind='application/json; charset=utf-8'):
        if not isinstance(body, bytes):
            body = json.dumps(body, ensure_ascii=False).encode('utf-8')
        self.send_response(code)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

    def fail(self, message, code=400):
        self.reply(code, {'error': message})

    def body(self):
        n = int(self.headers.get('Content-Length') or 0)
        if n > MAX_UPLOAD:
            raise ValueError('file too large (max 80 MB)')
        return self.rfile.read(n)

    def do_GET(self):
        path = urllib.parse.urlparse(self.path).path
        if path == '/':
            with open(os.path.join(HERE, 'panel.html'), 'rb') as f:
                return self.reply(200, f.read(), 'text/html; charset=utf-8')
        if path == '/api/state':
            return self.reply(200, state())
        if path.startswith('/bg/'):
            name = os.path.basename(path[4:])
            file = os.path.join(BG, name)
            if name.endswith('.jpg') and os.path.isfile(file):
                with open(file, 'rb') as f:
                    return self.reply(200, f.read(), 'image/jpeg')
        self.fail('not found', 404)

    def do_POST(self):
        # Same-origin only: another web page must not drive the panel.
        if self.headers.get('X-Panel') != '1':
            return self.fail('forbidden', 403)
        url = urllib.parse.urlparse(self.path)
        try:
            if url.path == '/api/add':
                return self.add(json.loads(
                    urllib.parse.parse_qs(url.query)['meta'][0]), self.body())
            if url.path == '/api/publish':
                return self.publish()
            args = json.loads(self.body() or b'{}')
            with lock:
                data = read_list()
                images = data['images']
                found = [im for im in images if im['id'] == args.get('id')]
                if not found:
                    return self.fail('no such photo')
                im = found[0]
                if url.path == '/api/update':
                    tr, en = args['tr'].strip(), args['en'].strip()
                    credit = args['credit'].strip()
                    if not (tr and en and credit):
                        return self.fail('names and credit are required')
                    if args['category'] not in CATEGORIES:
                        return self.fail('unknown category')
                    im['name'] = {'tr': tr, 'en': en}
                    im['credit'] = credit
                    if args['category'] != im['category']:
                        images.remove(im)
                        im['category'] = args['category']
                        insert_in_category(images, im)
                elif url.path == '/api/move':
                    same = [i for i, x in enumerate(images)
                            if x['category'] == im['category']]
                    k = same.index(images.index(im)) + (1 if args['dir'] > 0 else -1)
                    if 0 <= k < len(same):
                        a, b = images.index(im), same[k]
                        images[a], images[b] = images[b], images[a]
                elif url.path == '/api/remove':
                    images.remove(im)
                    live = live_list(fresh=True)
                    on_site = live is None or any(
                        x['id'] == im['id'] for x in live['images'])
                    # A published file never goes away: devices may use it.
                    if not on_site:
                        for f in files_of(im['id']):
                            if os.path.exists(f):
                                os.remove(f)
                else:
                    return self.fail('not found', 404)
                write_list(data)
            return self.reply(200, state())
        except Exception as e:  # a tool: show the reason in the panel
            return self.fail(str(e))

    def add(self, meta, raw):
        pid = meta.get('id', '').strip()
        tr, en = meta.get('tr', '').strip(), meta.get('en', '').strip()
        credit, category = meta.get('credit', '').strip(), meta.get('category')
        focus = min(max(float(meta.get('focus', .5)), 0), 1)
        if not ID.match(pid):
            return self.fail('id: lowercase letters, digits and dashes only')
        if not (tr and en and credit):
            return self.fail('names and credit are required')
        if category not in CATEGORIES:
            return self.fail('unknown category')
        img = open_image(raw)
        if min(img.size) < 1000:
            return self.fail(f'photo too small ({img.size[0]}×{img.size[1]})')
        with lock:
            data = read_list()
            # An id is used once: published files never change.
            if any(im['id'] == pid for im in data['images']) or any(
                    os.path.exists(f) for f in files_of(pid)):
                return self.fail(f'"{pid}" is taken; pick another id')
            make_background.make(img, pid, focus, BG)
            insert_in_category(data['images'], {
                'id': pid, 'category': category,
                'name': {'tr': tr, 'en': en}, 'credit': credit,
                'preview': f'{pid}-s.jpg', 'landscape': f'{pid}-l.jpg',
                'portrait': f'{pid}-p.jpg'})
            write_list(data)
        return self.reply(200, state())

    def publish(self):
        with lock:
            run = subprocess.run(
                [os.path.join(HERE, 'publish_site.sh')], cwd=ROOT,
                capture_output=True, text=True)
        live_list(fresh=True)
        return self.reply(200, {'ok': run.returncode == 0,
                                'log': (run.stdout + run.stderr).strip(),
                                'state': state()})


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
    server = ThreadingHTTPServer(('127.0.0.1', port), Panel)
    url = f'http://127.0.0.1:{port}/'
    print(f'Background panel: {url}  (Ctrl+C to stop)')
    if os.environ.get('NO_BROWSER') != '1':
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == '__main__':
    main()
