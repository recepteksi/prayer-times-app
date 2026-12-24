package com.recep.prayer_times_tv

import android.annotation.SuppressLint
import android.app.Activity
import android.app.AlarmManager
import android.app.KeyguardManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.view.WindowManager

/**
 * The TV's rest (owner 2026-12-19: less heat, and it must come back by itself).
 *
 * [rest]: the board stops holding the screen on and asks for the darkest backlight; the wake is
 * set for the end of the rest (before the dawn prayer, or an hour before the noon prayer after
 * the mid-morning rest). [LOCK_AFTER_MS] later the screen is switched off ([ScreenOffAdmin])
 * when the owner allowed it and the board is still in front. Without that the TV's own sleep
 * timer had to do it, and most TVs have none: the backlight stayed on all night (2026-12-21).
 *
 * The wake has three ways, the first one to come calls [wake] and cancels the others:
 *  1. an alarm clock ([AlarmManager.setAlarmClock]: exact, the system leaves Doze for it) where
 *     exact alarms are allowed: always before Android 12, with SCHEDULE_EXACT_ALARM on 12 and
 *     USE_EXACT_ALARM later;
 *  2. else (the Play build) an inexact alarm of [WINDOW_MS] and one that may also fire in Doze;
 *  3. a plain timer in this process, the CPU held awake for the length of the rest, for firmware
 *     that delays or drops alarms. The screen, most of the heat, is off all the same.
 * [wake] switches the screen on, asks again while it stays dark ([RETRIES_MS]) and opens the
 * board. It leaves a TV alone that somebody switched on meanwhile and may be watching.
 *
 * [awake] undoes the dark screen at once (a key, the TV switched on by hand, the morning) but
 * keeps the wake: the TV switched on at night and off again by hand still wakes in the morning
 * (2026-12-22). [left]: the board was left for another app. [cancelWake]: no rest chosen.
 * [restore]: alarms do not survive a restart of the TV; the wake time is kept for it.
 */
object NightRest {
    const val EXTRA_WAKE = "nightWake"
    private const val PREFS = "prayer_tv"
    private const val KEY_WAKE_AT = "restWakeAt"
    private const val KEY_RESTING = "resting"
    private const val REQUEST = 7
    private const val SHOW_REQUEST = 8
    private const val IDLE_REQUEST = 9
    private const val WAKE_FOR_MS = 15_000L
    /** The shortest window Android allows an inexact alarm. */
    private const val WINDOW_MS = 10 * 60_000L
    /** After a morning wake the window stops asking to switch the screen on by itself. */
    private const val TURN_ON_FOR_MS = 60_000L
    /** Time to read "back at 05:12" on the black screen before it goes off. */
    private const val LOCK_AFTER_MS = 8_000L
    /** The timer comes this long after the alarm, which has the system's help. */
    private const val TIMER_AFTER_MS = 5_000L
    private val RETRIES_MS = longArrayOf(3_000L, 6_000L)

    private val main = Handler(Looper.getMainLooper())
    private var pendingOff: Runnable? = null
    private var timer: Runnable? = null
    private var cpu: PowerManager.WakeLock? = null

    fun rest(a: Activity, wakeInMs: Long, inFront: () -> Boolean) {
        val app = a.applicationContext
        val keepOn = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        // A screen that cannot be switched off must not show a screensaver instead; [awake]'s
        // caller puts the flag back to the setting.
        if (!ScreenOffAdmin.active(app) && Screensaver.starts(app)) a.window.addFlags(keepOn)
        else a.window.clearFlags(keepOn)
        brightness(a, WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_OFF)
        val wait = wakeInMs.coerceAtLeast(0)
        val at = System.currentTimeMillis() + wait
        setResting(app, true)
        prefs(app).edit().putLong(KEY_WAKE_AT, at).apply()
        scheduleWake(app, at)
        startTimer(app, wait + TIMER_AFTER_MS)
        // Switching the screen off can bring up a lock screen that a remote cannot swipe away.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) a.setShowWhenLocked(true)
        cancelOff()
        val off = Runnable {
            pendingOff = null
            if (inFront()) ScreenOffAdmin.screenOff(app) else left(app)
        }
        pendingOff = off
        main.postDelayed(off, LOCK_AFTER_MS)
    }

    // Before Android 12 exact alarms need no permission; after it, it is asked below.
    @SuppressLint("MissingPermission")
    private fun scheduleWake(c: Context, at: Long) {
        val am = c.getSystemService(AlarmManager::class.java) ?: return
        try {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()) {
                val show = PendingIntent.getActivity(
                    c, SHOW_REQUEST, Intent(c, MainActivity::class.java),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                )
                am.setAlarmClock(AlarmManager.AlarmClockInfo(at, show), alarm(c, REQUEST))
                return
            }
        } catch (_: Exception) {
            // Exact alarms refused after all: the inexact ones below.
        }
        try {
            am.setWindow(AlarmManager.RTC_WAKEUP, at, WINDOW_MS, alarm(c, REQUEST))
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarm(c, IDLE_REQUEST))
        } catch (_: Exception) {
            // The timer is left.
        }
    }

    private fun startTimer(c: Context, wait: Long) {
        stopTimer()
        try {
            cpu = c.getSystemService(PowerManager::class.java)
                ?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "prayer_tv:rest")
                ?.apply {
                    setReferenceCounted(false)
                    acquire(wait + WAKE_FOR_MS)
                }
        } catch (_: Exception) {}
        val r = Runnable { wake(c) }
        timer = r
        main.postDelayed(r, wait)
    }

    private fun stopTimer() {
        timer?.let { main.removeCallbacks(it) }
        timer = null
        try {
            cpu?.let { if (it.isHeld) it.release() }
        } catch (_: Exception) {}
        cpu = null
    }

    /** The rest is over: screen on, board in front. Called by the alarm or the timer. */
    fun wake(c: Context) {
        val app = c.applicationContext
        val resting = prefs(app).getBoolean(KEY_RESTING, false)
        cancelWake(app)
        val pm = app.getSystemService(PowerManager::class.java)
        if (pm?.isInteractive == true && !resting) return
        wakeScreen(app)
        for (delay in RETRIES_MS) {
            main.postDelayed({ if (pm?.isInteractive == false) wakeScreen(app) }, delay)
        }
        AutoStart.openBoard(app, wake = true)
    }

    /** The TV restarted during a rest: its alarm is gone, the time is not. */
    fun restore(c: Context) {
        val at = prefs(c).getLong(KEY_WAKE_AT, 0L)
        if (at > System.currentTimeMillis()) scheduleWake(c.applicationContext, at)
    }

    /** No wake any more: it came, or no rest is chosen. */
    fun cancelWake(c: Context) {
        stopTimer()
        setResting(c, false)
        prefs(c).edit().remove(KEY_WAKE_AT).apply()
        try {
            c.getSystemService(AlarmManager::class.java)?.run {
                cancel(alarm(c, REQUEST))
                cancel(alarm(c, IDLE_REQUEST))
            }
        } catch (_: Exception) {}
    }

    private fun cancelOff() {
        pendingOff?.let { main.removeCallbacks(it) }
        pendingOff = null
    }

    fun awake(a: Activity) {
        cancelOff()
        setResting(a, false)
        brightness(a, WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) a.setTurnScreenOn(false)
        dismissKeyguard(a)
    }

    /** Another app came to the front while the screen is on: this TV is in use. */
    fun left(c: Context) {
        if (c.getSystemService(PowerManager::class.java)?.isInteractive != true) return
        cancelOff()
        setResting(c, false)
    }

    /** Called by [MainActivity] for an intent from the morning wake. */
    fun turnScreenOnFor(a: Activity, intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_WAKE, false) != true) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            a.setTurnScreenOn(true)
            a.setShowWhenLocked(true)
            main.postDelayed({ a.setTurnScreenOn(false) }, TURN_ON_FOR_MS)
        }
        dismissKeyguard(a)
    }

    /** A lock screen without a PIN goes away by itself; one with a PIN is left alone. */
    private fun dismissKeyguard(a: Activity) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        try {
            val km = a.getSystemService(KeyguardManager::class.java) ?: return
            if (km.isKeyguardLocked && !km.isDeviceSecure) km.requestDismissKeyguard(a, null)
        } catch (_: Exception) {}
    }

    private fun brightness(a: Activity, value: Float) {
        a.window.attributes = a.window.attributes.apply { screenBrightness = value }
    }

    @Suppress("DEPRECATION")
    private fun wakeScreen(c: Context) {
        try {
            c.getSystemService(PowerManager::class.java)
                ?.newWakeLock(
                    PowerManager.SCREEN_BRIGHT_WAKE_LOCK or PowerManager.ACQUIRE_CAUSES_WAKEUP or
                        PowerManager.ON_AFTER_RELEASE,
                    "prayer_tv:night",
                )
                ?.acquire(WAKE_FOR_MS)
        } catch (_: Exception) {
            // A firmware that refuses: the board still opens when the TV is switched on.
        }
    }

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** The app itself darkens this TV now. */
    fun resting(c: Context): Boolean = prefs(c).getBoolean(KEY_RESTING, false)

    private fun setResting(c: Context, on: Boolean) =
        prefs(c).edit().putBoolean(KEY_RESTING, on).apply()

    private fun alarm(c: Context, request: Int): PendingIntent = PendingIntent.getBroadcast(
        c, request, Intent(c, NightWakeReceiver::class.java),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
}
