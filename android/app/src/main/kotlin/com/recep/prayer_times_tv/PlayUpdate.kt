package com.recep.prayer_times_tv

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import com.google.android.play.core.appupdate.AppUpdateInfo
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.UpdateAvailability

/**
 * Updates for a copy that Google Play installed (or the STORE=play build). Play's policy
 * forbids an app updating itself, so the app never downloads anything here: it asks Play's
 * In-App Updates API whether a newer version is published ([check] → "inStore"), and
 * [open] shows Play's own full-screen update (or the app's Play page when that is not
 * possible, e.g. a copy Play does not own). Play installs it; the board then restarts.
 */
object PlayUpdate {
    private const val REQUEST = 4711
    private const val PLAY_STORE = "com.android.vending"

    /** The last answer from Play, used by [open]. */
    private var last: AppUpdateInfo? = null

    /**
     * Main thread. [manifest] is Updater.check's answer (update.json, for the morning-prayer
     * rule and the version name of the same versionCode); [done] gets the merged answer.
     */
    fun check(c: Context, manifest: Map<String, String>, done: (Map<String, String>) -> Unit) {
        val keep = manifest.filterKeys { it == "fajrRule" }
        try {
            AppUpdateManagerFactory.create(c).appUpdateInfo
                .addOnSuccessListener { info ->
                    last = info
                    val available = info.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE ||
                        info.updateAvailability() == UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS
                    if (!available) {
                        done(mapOf("result" to "none") + keep)
                    } else {
                        val code = info.availableVersionCode().toString()
                        val name = if (manifest["manifestCode"] == code) manifest["manifestName"] ?: code else code
                        done(mapOf("result" to "inStore", "version" to name, "store" to "play") + keep)
                    }
                }
                .addOnFailureListener { e -> done(fromManifest(c, manifest, e) + keep) }
        } catch (e: Exception) {
            done(fromManifest(c, manifest, e) + keep)
        }
    }

    /**
     * Play could not answer (not signed in to Play, a copy Play does not own, an old Play
     * Store…): update.json, read just before, says whether a newer version is published.
     * Only when that read failed too is the check an error.
     */
    private fun fromManifest(c: Context, manifest: Map<String, String>, e: Exception): Map<String, String> {
        if (manifest["result"]?.startsWith("error") != false) {
            return mapOf("result" to (manifest["result"] ?: "error:${e.javaClass.simpleName}"))
        }
        val code = manifest["manifestCode"]?.toLongOrNull() ?: return mapOf("result" to "none")
        if (code <= Updater.currentVersionCode(c)) return mapOf("result" to "none")
        val name = manifest["manifestName"]?.ifEmpty { null } ?: code.toString()
        return mapOf("result" to "inStore", "version" to name, "store" to "play")
    }

    fun open(a: Activity): Boolean {
        val info = last
        if (info != null &&
            info.updateAvailability() != UpdateAvailability.UPDATE_NOT_AVAILABLE &&
            info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)
        ) {
            val started = try {
                AppUpdateManagerFactory.create(a).startUpdateFlowForResult(
                    info, a, AppUpdateOptions.defaultOptions(AppUpdateType.IMMEDIATE), REQUEST,
                )
            } catch (_: Exception) {
                false
            }
            if (started) return true
        }
        return openPage(a)
    }

    private fun openPage(a: Activity): Boolean {
        val id = a.packageName
        return start(a, Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$id")).setPackage(PLAY_STORE)) ||
            start(a, Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$id")))
    }

    private fun start(a: Activity, i: Intent): Boolean = try {
        a.startActivity(i)
        true
    } catch (_: Exception) {
        false
    }
}
