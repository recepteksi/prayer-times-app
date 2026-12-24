package com.recep.prayer_times_tv

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Resources
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    /** A "location" call waiting for the permission dialog. */
    private var locationResult: MethodChannel.Result? = null

    /** A TV's pairing link (prayertimes://pair/…) not yet taken by the Dart side. */
    private var pendingLink: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        keepLink(intent)
        NightRest.turnScreenOnFor(this, intent)
        applyKeepScreenOn()
        AutoStart.startWatcher(this)
    }

    /** The board is what the TV shows right now. */
    private var inFront = false

    override fun onResume() {
        super.onResume()
        inFront = true
        ScreenLog.board(true)
    }

    override fun onPause() {
        inFront = false
        ScreenLog.board(false)
        super.onPause()
    }

    override fun onUserInteraction() {
        super.onUserInteraction()
        ScreenLog.used()
    }

    override fun onStop() {
        super.onStop()
        NightRest.left(this)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        keepLink(intent)
        NightRest.turnScreenOnFor(this, intent)
    }

    private fun keepLink(intent: Intent?) {
        val data = intent?.data ?: return
        if (data.scheme == "prayertimes" && data.host == "pair") pendingLink = data.toString()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "prayer_tv/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "filesDir" -> result.success(filesDir.absolutePath)
                    "setTexts" -> {
                        (call.arguments as? Map<*, *>)?.let { AutoStart.saveTexts(this, it) }
                        AutoStart.startWatcher(this) // refreshes the notification text
                        result.success(null)
                    }
                    "isOnline" -> result.success(isOnline())
                    "takeLink" -> {
                        result.success(pendingLink)
                        pendingLink = null
                    }
                    "location" -> locate(result)
                    "status" -> result.success(
                        mapOf(
                            "autoStart" to AutoStart.enabled(this),
                            "canOpen" to AutoStart.canOpenFromBackground(this),
                            "homeMode" to AutoStart.homeMode(this),
                            "keepScreenOn" to AutoStart.keepScreenOn(this),
                            "tvSleepMs" to tvSleepMs(),
                            "version" to (packageManager.getPackageInfo(packageName, 0).versionName ?: ""),
                            "tv" to AutoStart.isTv(this),
                            "canLocate" to Locator.available(this),
                            "selfUpdate" to Updater.selfUpdate(this),
                            "store" to Updater.store(this),
                            "appId" to packageName,
                            "canInstall" to canInstall(),
                            "lowRam" to lowRam(),
                            "screenOffMissing" to (AutoStart.isTv(this) && ScreenOffAdmin.missing(this)),
                        )
                    )
                    "screenReport" -> result.success(ScreenLog.report(this, tvSleepMs()))
                    "setKeepScreenOn" -> {
                        AutoStart.setKeepScreenOn(this, call.arguments == true)
                        applyKeepScreenOn()
                        result.success(null)
                    }
                    "rest" -> {
                        NightRest.rest(this, (call.arguments as? Number)?.toLong() ?: 0L) { inFront }
                        result.success(null)
                    }
                    "allowScreenOff" -> result.success(ScreenOffAdmin.ask(this))
                    "releaseScreenOff" -> {
                        ScreenOffAdmin.release(this)
                        NightRest.cancelWake(this)
                        result.success(null)
                    }
                    "awake" -> {
                        NightRest.awake(this)
                        applyKeepScreenOn()
                        result.success(null)
                    }
                    "setAutoStart" -> {
                        AutoStart.setEnabled(this, call.arguments == true)
                        result.success(null)
                    }
                    "setHomeMode" -> {
                        val on = call.arguments == true
                        AutoStart.setHomeMode(this, on)
                        // Let the user pick it (or the TV's launcher again) right away.
                        start(Intent(Settings.ACTION_HOME_SETTINGS)) ||
                            start(Intent.createChooser(homeIntent(), AutoStart.text(this, "homeChooser", "Home screen")))
                        result.success(null)
                    }
                    "openOtherApps" -> result.success(
                        if (AutoStart.homeMode(this)) start(Intent.createChooser(homeIntent(), AutoStart.text(this, "homeChooser", "Home screen")))
                        else start(homeIntent())
                    )
                    "openSettings" -> result.success(start(Intent(Settings.ACTION_SETTINGS)))
                    "openDateSettings" -> result.success(
                        start(Intent(Settings.ACTION_DATE_SETTINGS)) ||
                            start(Intent(Settings.ACTION_SETTINGS))
                    )
                    "openOverlaySettings" -> result.success(
                        start(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))) ||
                            start(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)) ||
                            start(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                    )
                    "checkUpdate" -> {
                        val args = call.arguments as? Map<*, *>
                        val url = args?.get("url") as? String
                        val force = args?.get("force") == true
                        val app = applicationContext
                        val play = Updater.store(app) == "play"
                        Thread {
                            val r = if (url.isNullOrEmpty()) mapOf("result" to "none") else Updater.check(app, url, force)
                            runOnUiThread {
                                // A Play copy: update.json only gave the morning rule; Play says if a newer version is out.
                                if (play) PlayUpdate.check(app, r) { result.success(it) } else result.success(r)
                            }
                        }.start()
                    }
                    "openStore" -> result.success(Updater.store(this) == "play" && PlayUpdate.open(this))
                    "openInstallSettings" -> result.success(
                        // The plain list first: Android TV's settings show "no apps" for the
                        // per-package form (seen on the Android TV 14 emulator).
                        (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                            (start(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES)) ||
                                start(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName"))))) ||
                            start(Intent(Settings.ACTION_SECURITY_SETTINGS)) ||
                            start(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                    )
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * While the setting is on (default) the board never dims, sleeps or falls
     * into the screensaver while visible.
     */
    private fun applyKeepScreenOn() {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (AutoStart.keepScreenOn(this)) window.addFlags(flag) else window.clearFlags(flag)
    }

    /**
     * May this copy install APKs (the Drive self-update)? The Google Play build drops the
     * REQUEST_INSTALL_PACKAGES permission, and then Android throws instead of answering
     * false: the whole "status" failed and every Play phone was taken for a TV (1.10.3).
     */
    private fun canInstall(): Boolean = try {
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls()
    } catch (_: Exception) {
        false
    }

    /** A low-memory device (Android's own flag) or under 2 GB: the board keeps a small image cache. */
    private fun lowRam(): Boolean {
        val am = getSystemService(ACTIVITY_SERVICE) as android.app.ActivityManager
        val info = android.app.ActivityManager.MemoryInfo().also { am.getMemoryInfo(it) }
        return am.isLowRamDevice || info.totalMem < 2L * 1024 * 1024 * 1024
    }

    /**
     * The TV's own "turn off after no remote use" timer in ms, 0 if none.
     * Android 11+ applies it even while an app keeps the screen on, so the
     * menu points the owner to the TV's settings when it is set.
     */
    private fun tvSleepMs(): Long = try {
        val res = Resources.getSystem()
        val id = res.getIdentifier("config_attentiveTimeout", "integer", "android")
        val factory = if (id == 0) -1L else res.getInteger(id).toLong()
        Settings.Secure.getLong(contentResolver, "attentive_timeout", factory).coerceAtLeast(0L)
    } catch (_: Exception) {
        0L
    }

    /**
     * "Use my location": asks for approximate location when not yet allowed, then
     * answers with [Locator]'s result, or "denied".
     */
    private fun locate(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED) {
            Locator.locate(this) { result.success(it) }
            return
        }
        locationResult?.success(mapOf("result" to "denied"))
        locationResult = result
        requestPermissions(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION), LOCATION_REQUEST)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != LOCATION_REQUEST) return
        val result = locationResult ?: return
        locationResult = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) Locator.locate(this) { result.success(it) }
        else result.success(mapOf("result" to "denied"))
    }

    private fun homeIntent() = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)

    private fun isOnline(): Boolean = try {
        val cm = getSystemService(ConnectivityManager::class.java)
        cm.getNetworkCapabilities(cm.activeNetwork)
            ?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true
    } catch (_: Exception) {
        true // unknown: let the download attempt decide
    }

    private fun start(intent: Intent): Boolean = try {
        startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: Exception) {
        false
    }

    private companion object {
        const val LOCATION_REQUEST = 41
    }
}
