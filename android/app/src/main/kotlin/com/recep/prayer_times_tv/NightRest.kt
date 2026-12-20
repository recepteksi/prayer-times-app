package com.recep.prayer_times_tv

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.view.WindowManager

/**
 * The TV's night rest (owner 2026-12-19: less heat, and it must come back by itself).
 *
 * [rest]: the board stops holding the screen on and asks for the darkest backlight, so the
 * TV's own sleep timer or screensaver can take over; an alarm is set for the end of the rest
 * (before the dawn prayer, or an hour before the noon prayer after the mid-morning rest).
 * The alarm ([NightWakeReceiver]) wakes the screen and opens the board with [EXTRA_WAKE],
 * which alone lets the board switch the screen on (an update or a boot at night never does).
 * The alarm is inexact (no exact-alarm permission needed): at most 10 minutes late.
 * [awake] undoes everything at once (a key, the TV switched on by hand, the morning).
 */
object NightRest {
    const val EXTRA_WAKE = "nightWake"
    private const val REQUEST = 7
    private const val WAKE_FOR_MS = 15_000L
    /** The shortest window Android allows an inexact alarm: the wake is at most this late. */
    private const val WINDOW_MS = 10 * 60_000L

    fun rest(a: Activity, wakeInMs: Long) {
        a.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        a.window.attributes = a.window.attributes.apply {
            screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_OFF
        }
        val at = System.currentTimeMillis() + wakeInMs.coerceAtLeast(0)
        a.getSystemService(AlarmManager::class.java)
            ?.setWindow(AlarmManager.RTC_WAKEUP, at, WINDOW_MS, alarm(a))
    }

    fun awake(a: Activity) {
        a.window.attributes = a.window.attributes.apply {
            screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
        }
        a.getSystemService(AlarmManager::class.java)?.cancel(alarm(a))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) a.setTurnScreenOn(false)
    }

    /** Called by [MainActivity] for an intent from the morning alarm. */
    fun turnScreenOnFor(a: Activity, intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_WAKE, false) != true) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            a.setTurnScreenOn(true)
            a.setShowWhenLocked(true)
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
