package com.recep.prayer_times_tv

import android.app.AppOpsManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import android.os.Process
import android.os.UserManager
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest

/**
 * Remote update ("uzaktan güncelleme"). A tiny JSON file on the web says which
 * version is newest:
 *
 *     {"versionCode": 9, "versionName": "1.5.0", "apk": "https://…", "sha256": "…"}
 *
 * When it is newer than the installed app, the APK is downloaded, checked
 * (SHA-256, package name, version) and handed to Android's package installer.
 * Android itself refuses an APK signed with another key, so only our own
 * builds can ever replace the app.
 *
 * Android 12+ lets an app update itself without a confirmation once it has
 * the "install unknown apps" permission; older versions (or a firmware that
 * insists) show the system's "Install" dialog, confirmed with the remote.
 */
object Updater {
    private const val PREFS = "prayer_tv"
    private const val KEY_UPDATING = "updating"

    /**
     * Blocking (run off the main thread). Returns "none", "installing",
     * "needsPermission", "blocked" or "error:<reason>", plus the newer versionName.
     *
     * [force] (a check started from the menu): try the install even when Android says the
     * "install unknown apps" permission is missing. Seen on the PEAQ (2026-11-27): its TV
     * settings show the permission as granted while canRequestPackageInstalls() stays false.
     * Android's own installer then asks on screen (or refuses) instead of us giving up.
     */
    fun check(c: Context, manifestUrl: String, force: Boolean = false): Map<String, String> {
        deleteDownloads(c) // a previous download is never reused
        try {
            val text = httpText(manifestUrl).trim()
            if (text.isEmpty()) return mapOf("result" to "none") // placeholder file, nothing published yet
            val m = JSONObject(text)
            // Optional: Diyanet's current morning-prayer rule ("winter"/"summer") for "Otomatik".
            val fajr = m.optString("fajrRule", "")
            val extra = if (fajr.isEmpty()) emptyMap() else mapOf("fajrRule" to fajr)
            if (!selfUpdate(c)) {
                // Play copy: Play does the update (PlayUpdate.kt); pass on the name of the
                // published versionCode so the board can show "1.9.4" instead of "29".
                val published = if (m.has("versionCode")) mapOf(
                    "manifestCode" to m.getLong("versionCode").toString(),
                    "manifestName" to m.optString("versionName", ""),
                ) else emptyMap()
                return mapOf("result" to "none") + extra + published
            }
            if (!m.has("versionCode")) return mapOf("result" to "none") + extra
            val code = m.getLong("versionCode")
            val name = m.optString("versionName", code.toString())
            if (code <= currentVersionCode(c)) return mapOf("result" to "none") + extra
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !c.packageManager.canRequestPackageInstalls()) {
                val why = permissionDiagnosis(c)
                if (why == "restricted") return mapOf("result" to "blocked", "version" to name, "why" to why) + extra
                if (!force) return mapOf("result" to "needsPermission", "version" to name, "why" to why) + extra
            }
            val apk = File(c.cacheDir, "update.apk")
            download(m.getString("apk"), apk)
            val want = m.optString("sha256", "").lowercase()
            if (want.isNotEmpty() && sha256(apk) != want) return fail(apk, "checksum")
            @Suppress("DEPRECATION")
            val info = c.packageManager.getPackageArchiveInfo(apk.path, 0) ?: return fail(apk, "not an APK")
            @Suppress("DEPRECATION")
            val apkCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode else info.versionCode.toLong()
            if (info.packageName != c.packageName || apkCode <= currentVersionCode(c)) return fail(apk, "wrong APK")
            install(c, apk)
            return mapOf("result" to "installing", "version" to name) + extra
        } catch (e: Exception) {
            deleteDownloads(c)
            return mapOf("result" to "error:${e.javaClass.simpleName}")
        }
    }

    /**
     * False for the Google Play build and for any copy Play installed: Play alone updates
     * those (its policy forbids self-updates). update.json is then read only for fajrRule.
     */
    fun selfUpdate(c: Context): Boolean = BuildConfig.SELF_UPDATE && installer(c) != PLAY_STORE

    /** "play" when Google Play updates this copy (see [selfUpdate]), else "". */
    fun store(c: Context): String = if (selfUpdate(c)) "" else "play"

    private const val PLAY_STORE = "com.android.vending"

    private fun installer(c: Context): String? = try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
            c.packageManager.getInstallSourceInfo(c.packageName).installingPackageName
        else @Suppress("DEPRECATION") c.packageManager.getInstallerPackageName(c.packageName)
    } catch (e: Exception) {
        null
    }

    /**
     * Why canRequestPackageInstalls() is false, as a short code shown in the menu so a
     * TV without adb can still tell us: "restricted" (firmware/admin forbids it for good),
     * "notDeclared", or "op=<mode>" (0 allowed, 1 ignored, 2 errored, 3 default).
     */
    fun permissionDiagnosis(c: Context): String = try {
        val um = c.getSystemService(UserManager::class.java)
        val restricted = um.hasUserRestriction(UserManager.DISALLOW_INSTALL_UNKNOWN_SOURCES) ||
            (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                um.hasUserRestriction(UserManager.DISALLOW_INSTALL_UNKNOWN_SOURCES_GLOBALLY))
        val info = c.packageManager.getPackageInfo(c.packageName, android.content.pm.PackageManager.GET_PERMISSIONS)
        val declared = info.requestedPermissions?.contains(android.Manifest.permission.REQUEST_INSTALL_PACKAGES) == true
        when {
            restricted -> "restricted"
            !declared -> "notDeclared"
            else -> {
                val ops = c.getSystemService(AppOpsManager::class.java)
                val op = "android:request_install_packages" // AppOpsManager's constant is hidden
                @Suppress("DEPRECATION")
                val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q)
                    ops.unsafeCheckOpNoThrow(op, Process.myUid(), c.packageName)
                else ops.checkOpNoThrow(op, Process.myUid(), c.packageName)
                "op=$mode"
            }
        }
    } catch (e: Exception) {
        "?" + e.javaClass.simpleName
    }

    private fun fail(apk: File, why: String): Map<String, String> {
        apk.delete()
        return mapOf("result" to "error:$why")
    }

    /** The APK is only needed until Android has copied it; never keep it around. */
    fun deleteDownloads(c: Context) {
        File(c.cacheDir, "update.apk").delete()
        File(c.cacheDir, "update.apk.part").delete()
    }

    fun currentVersionCode(c: Context): Long {
        val info = c.packageManager.getPackageInfo(c.packageName, 0)
        @Suppress("DEPRECATION")
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode else info.versionCode.toLong()
    }

    /** Set before installing; the replaced app reopens the board when it sees it. */
    fun takeUpdatingFlag(c: Context): Boolean {
        val p = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val was = p.getBoolean(KEY_UPDATING, false)
        if (was) p.edit().putBoolean(KEY_UPDATING, false).apply()
        return was
    }

    private fun install(c: Context, apk: File) {
        val installer = c.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
            setAppPackageName(c.packageName)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
            }
        }
        val id = installer.createSession(params)
        installer.openSession(id).use { s ->
            s.openWrite("app.apk", 0, apk.length()).use { out ->
                apk.inputStream().use { it.copyTo(out) }
                s.fsync(out)
            }
            c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_UPDATING, true).commit()
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0)
            val pi = PendingIntent.getBroadcast(c, id, Intent(c, InstallResultReceiver::class.java), flags)
            s.commit(pi.intentSender)
        }
    }

    private fun open(url: String, timeoutMs: Int): HttpURLConnection {
        var u = URL(url)
        // Follow redirects by hand (Drive redirects across hosts).
        repeat(6) {
            val conn = (u.openConnection() as HttpURLConnection).apply {
                connectTimeout = 15_000
                readTimeout = timeoutMs
                instanceFollowRedirects = false
                setRequestProperty("User-Agent", "PrayerTimesTV")
            }
            val code = conn.responseCode
            if (code in 300..399) {
                val loc = conn.getHeaderField("Location") ?: throw IllegalStateException("redirect")
                conn.disconnect()
                u = URL(u, loc)
                if (u.protocol != "https") throw IllegalStateException("not https")
            } else if (code == 200) {
                return conn
            } else {
                conn.disconnect()
                throw IllegalStateException("HTTP $code")
            }
        }
        throw IllegalStateException("too many redirects")
    }

    private fun httpText(url: String): String {
        val conn = open(url, 20_000)
        try {
            return conn.inputStream.bufferedReader().use { it.readText() }
        } finally {
            conn.disconnect()
        }
    }

    private fun download(url: String, to: File) {
        val conn = open(url, 60_000)
        try {
            val tmp = File(to.path + ".part")
            conn.inputStream.use { input -> tmp.outputStream().use { input.copyTo(it) } }
            if (!tmp.renameTo(to)) throw IllegalStateException("rename")
        } finally {
            conn.disconnect()
        }
    }

    private fun sha256(f: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        f.inputStream().use { input ->
            val buf = ByteArray(64 * 1024)
            while (true) {
                val n = input.read(buf)
                if (n < 0) break
                md.update(buf, 0, n)
            }
        }
        return md.digest().joinToString("") { "%02x".format(it) }
    }
}

/** Installer callback: shows the system's confirmation when Android asks for one. */
class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                @Suppress("DEPRECATION")
                val confirm = intent.getParcelableExtra<Intent>(Intent.EXTRA_INTENT) ?: return
                try {
                    context.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                } catch (_: Exception) {}
            }
            PackageInstaller.STATUS_SUCCESS -> Updater.deleteDownloads(context) // new version starts via MY_PACKAGE_REPLACED
            else -> {
                // Failed or cancelled: nothing changed; the next daily check tries again.
                context.getSharedPreferences("prayer_tv", Context.MODE_PRIVATE).edit().putBoolean("updating", false).apply()
                Updater.deleteDownloads(context)
            }
        }
    }
}
