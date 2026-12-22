package com.recep.prayer_times_tv

import android.app.UiModeManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager

/**
 * Bringing the board up whenever the TV is switched on, without taking over
 * the TV: the user can still leave for other apps with the Home button.
 *
 * - Cold boot: [BootReceiver].
 * - Wake from standby (most TVs only suspend): [WatchService] listens for
 *   the screen turning on.
 * - Optional backup: "home mode" enables [HOME_ALIAS] so the app can be
 *   picked as the home screen, for firmware that blocks the two above.
 *
 * Only on a TV ([isTv]): on a phone or tablet the app behaves like an ordinary
 * mobile app — never opens by itself, no watcher notification, and the screen
 * sleeps as usual unless the user turns "keep screen on" on.
 */
object AutoStart {
    private const val PREFS = "prayer_tv"
    private const val KEY_ENABLED = "autoStart"
    private const val KEY_SCREEN_ON = "keepScreenOn"
    private const val HOME_ALIAS = "com.recep.prayer_times_tv.HomeAlias"

    /**
     * UI texts come from the Dart language file (lib/l10n) at startup, so the
     * Android side holds no translations of its own. English is the fallback
     * until the app has run once.
     */
    fun text(c: Context, key: String, fallback: String): String =
        c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("text.$key", null) ?: fallback

    fun saveTexts(c: Context, texts: Map<*, *>) {
        val e = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
        for ((k, v) in texts) if (k is String && v is String) e.putString("text.$k", v)
        e.apply()
    }

    /**
     * A television: Android TV / Google TV mode, or a TV firmware with leanback and no
     * touchscreen. Some phone firmwares declare leanback too; a touchscreen tells them apart
     * (a phone in the TV layout has no usable buttons).
     */
    fun isTv(c: Context): Boolean {
        val pm = c.packageManager
        return c.getSystemService(UiModeManager::class.java)?.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION ||
            (pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK) &&
                !pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN))
    }

    fun enabled(c: Context): Boolean =
        isTv(c) && c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_ENABLED, true)

    fun setEnabled(c: Context, on: Boolean) {
        c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_ENABLED, on).apply()
        if (on) startWatcher(c) else c.stopService(Intent(c, WatchService::class.java))
    }

    /** The board keeps the screen on while visible (default: on for a TV, off elsewhere). */
    fun keepScreenOn(c: Context): Boolean =
        c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_SCREEN_ON, isTv(c))

    fun setKeepScreenOn(c: Context, on: Boolean) {
        c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_SCREEN_ON, on).apply()
    }

    fun startWatcher(c: Context) {
        if (!enabled(c)) return
        try {
            val i = Intent(c, WatchService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) c.startForegroundService(i) else c.startService(i)
        } catch (_: Exception) {
            // Not allowed right now; the next boot or app launch tries again.
        }
    }

    /** [wake]: the end of a rest, which the owner chose apart from the auto start. */
    fun openBoard(c: Context, wake: Boolean = false) {
        if (if (wake) !isTv(c) else !enabled(c)) return
        val app = c.applicationContext
        val launch = {
            try {
                app.startActivity(
                    Intent(app, MainActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
                        .putExtra(NightRest.EXTRA_WAKE, wake)
                )
            } catch (_: Exception) {
                // Blocked by background-start limits (permission missing).
            }
        }
        // Android 15+ only honours "display over other apps" for background starts while the
        // app has a visible window, so show an invisible 1-px overlay around the launches.
        // Some TVs (PEAQ) bring their own launcher up a few seconds after power-on and cover the
        // board, so the launch is repeated; a repeat while the board is already in front is a no-op.
        val anchor = addAnchor(app)
        val main = Handler(Looper.getMainLooper())
        for (delay in RETRY_DELAYS_MS) main.postDelayed(launch, delay)
        if (anchor != null) main.postDelayed({ removeAnchor(app, anchor) }, RETRY_DELAYS_MS.last() + 1500)
    }

    private val RETRY_DELAYS_MS = longArrayOf(300, 3000, 7000)

    private fun addAnchor(c: Context): View? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !Settings.canDrawOverlays(c)) return null
        return try {
            val view = View(c)
            val params = WindowManager.LayoutParams(
                1, 1,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
                PixelFormat.TRANSPARENT,
            ).apply { gravity = Gravity.TOP or Gravity.START }
            c.getSystemService(WindowManager::class.java).addView(view, params)
            view
        } catch (_: Exception) {
            null
        }
    }

    private fun removeAnchor(c: Context, view: View) {
        try {
            c.getSystemService(WindowManager::class.java).removeView(view)
        } catch (_: Exception) {}
    }

    /** Android 10+ only lets a background app open a screen with "display over other apps". */
    fun canOpenFromBackground(c: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || Settings.canDrawOverlays(c)

    fun homeMode(c: Context): Boolean =
        c.packageManager.getComponentEnabledSetting(ComponentName(c, HOME_ALIAS)) ==
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED

    fun setHomeMode(c: Context, on: Boolean) {
        c.packageManager.setComponentEnabledSetting(
            ComponentName(c, HOME_ALIAS),
            if (on) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )
    }
}
