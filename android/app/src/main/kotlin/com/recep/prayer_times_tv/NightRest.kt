package com.recep.prayer_times_tv

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.view.WindowManager

/**
 * The TV's night rest (owner 2026-12-19: less heat, and it must come back by itself).
 *
 * [rest]: the board stops holding the screen on and asks for the darkest backlight; an alarm is
 * set for the end of the rest (before the dawn prayer, or an hour before the noon prayer after
 * the mid-morning rest). [LOCK_AFTER_MS] later the screen is switched off ([ScreenOffAdmin])
 * when the owner allowed it. Without that the TV's own sleep timer had to do it, and most TVs
 * have none: the black screen kept its backlight on all night and the TV ran hot (2026-12-21).
 * The alarm ([NightWakeReceiver]) wakes the screen and opens the board with [EXTRA_WAKE],
 * which alone lets the board switch the screen on (an update or a boot at night never does).
 * The alarm is an alarm clock ([AlarmManager.setAlarmClock]: on time, also when the TV is idle)
 * where exact alarms are allowed (USE_EXACT_ALARM, not in the Play build), else inexact as
 * before, at most 10 minutes late.
 * [awake] undoes the dark screen at once (a key, the TV switched on by hand, the morning) but
 * keeps the alarm: the TV switched on at night and off again by hand still wakes in the morning
 * (2026-12-22: it did not, as a key had cancelled the alarm). [cancelWake]: no rest chosen.
 */
object NightRest {
    const val EXTRA_WAKE = "nightWake"
    private const val REQUEST = 7
    private const val WAKE_FOR_MS = 15_000L
    /** The shortest window Android allows an inexact alarm: the wake is at most this late. */
    private const val WINDOW_MS = 10 * 60_000L
    /** After a morning wake the window stops asking to switch the screen on by itself. */
    private const val TURN_ON_FOR_MS = 60_000L
    private const val SHOW_REQUEST = 8
    /** Time to read "back at 05:12" on the black screen before it goes off. */
    private const val LOCK_AFTER_MS = 8_000L

    private val main = Handler(Looper.getMainLooper())
    private var pendingOff: Runnable? = null

    fun rest(a: Activity, wakeInMs: Long) {
        a.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        a.window.attributes = a.window.attributes.apply {
            screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_OFF
        }
        scheduleWake(a, System.currentTimeMillis() + wakeInMs.coerceAtLeast(0))
        cancelOff()
        val app = a.applicationContext
        val off = Runnable {
            pendingOff = null
            ScreenOffAdmin.screenOff(app)
        }
        pendingOff = off
        main.postDelayed(off, LOCK_AFTER_MS)
    }

    private fun scheduleWake(c: Context, at: Long) {
        val am = c.getSystemService(AlarmManager::class.java) ?: return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && am.canScheduleExactAlarms()) {
                val show = PendingIntent.getActivity(
                    c, SHOW_REQUEST, Intent(c, MainActivity::class.java),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                )
                am.setAlarmClock(AlarmManager.AlarmClockInfo(at, show), alarm(c))
                return
            }
        } catch (_: Exception) {
            // Exact alarms refused after all: the inexact one below.
        }
        am.setWindow(AlarmManager.RTC_WAKEUP, at, WINDOW_MS, alarm(c))
    }

    /** No rest is chosen any more: no morning wake either. */
    fun cancelWake(c: Context) {
        try {
            c.getSystemService(AlarmManager::class.java)?.cancel(alarm(c))
        } catch (_: Exception) {}
    }

    private fun cancelOff() {
        pendingOff?.let { main.removeCallbacks(it) }
        pendingOff = null
    }

    fun awake(a: Activity) {
        cancelOff()
        a.window.attributes = a.window.attributes.apply {
            screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) a.setTurnScreenOn(false)
    }

    /** Called by [MainActivity] for an intent from the morning alarm. */
    fun turnScreenOnFor(a: Activity, intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_WAKE, false) != true) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            a.setTurnScreenOn(true)
            a.setShowWhenLocked(true)
            main.postDelayed({ a.setTurnScreenOn(false) }, TURN_ON_FOR_MS)
        }
    }

    @Suppress("DEPRECATION")
    fun wakeScreen(c: Context) {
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

    private fun alarm(c: Context): PendingIntent = PendingIntent.getBroadcast(
        c, REQUEST, Intent(c, NightWakeReceiver::class.java),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
}
