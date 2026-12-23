package com.recep.prayer_times_tv

import android.app.Activity
import android.app.AlarmManager
import android.app.Application
import android.app.KeyguardManager
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowAlarmManager
import org.robolectric.shadows.ShadowLooper
import org.robolectric.shadows.ShadowPowerManager
import java.util.concurrent.TimeUnit

/**
 * The rest and the wake on a TV, on Android 9 (exact alarms need no permission yet), 11 and 14.
 * A plain activity stands in for the board: the Flutter engine does not run on the computer.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28, 30, 34], application = Application::class)
class NightRestTest {
    private val app: Application get() = RuntimeEnvironment.getApplication()
    private val alarms get() = shadowOf(app.getSystemService(AlarmManager::class.java))
    private val power get() = app.getSystemService(PowerManager::class.java)
    private val hour = 3_600_000L
    private lateinit var board: Activity
    private var inFront = true

    @Before
    fun aTelevision() {
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_LEANBACK, true)
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_TOUCHSCREEN, false)
        shadowOf(app.packageManager).setSystemFeature(PackageManager.FEATURE_DEVICE_ADMIN, true)
        shadowOf(app.getSystemService(DevicePolicyManager::class.java))
            .setActiveAdmin(ComponentName(app, ScreenOffAdmin::class.java))
        ShadowAlarmManager.setCanScheduleExactAlarms(true)
        ShadowPowerManager.clearWakeLocks()
        screen(true)
        assertTrue(AutoStart.isTv(app))
        board = Robolectric.buildActivity(Activity::class.java).setup().get()
    }

    @After
    fun nothingLeftOver() {
        NightRest.awake(board)
        NightRest.cancelWake(app)
    }

    private fun screen(on: Boolean) = shadowOf(power).turnScreenOn(on)

    private fun pass(ms: Long) = ShadowLooper.idleMainLooper(ms, TimeUnit.MILLISECONDS)

    private fun rest(ms: Long = hour) = NightRest.rest(board, ms) { inFront }

    private fun switchedOff() = app.getSystemService(KeyguardManager::class.java).isKeyguardLocked

    /** The board's launches of the next seconds; null when nothing was opened. */
    private fun opened(): Intent? {
        pass(500)
        return shadowOf(app).nextStartedActivity
    }

    @Test
    fun `a rest darkens the board, then switches the screen off`() {
        rest()
        assertEquals(
            WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_OFF,
            board.window.attributes.screenBrightness,
        )
        assertFalse(switchedOff())
        pass(9_000)
        assertTrue(switchedOff())
    }

    private fun keepsOn() =
        board.window.attributes.flags and WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON != 0

    private fun screensaver(on: Boolean) {
        val value = if (on) 1 else 0
        Settings.Secure.putInt(app.contentResolver, "screensaver_enabled", value)
        Settings.Secure.putInt(app.contentResolver, "screensaver_activate_on_sleep", value)
    }

    // Seen on an Android 16 TV, 2026-12-23: its photos came over the dark picture and ended the rest.
    @Test
    fun `where the screen cannot be switched off no screensaver lights it up`() {
        app.getSystemService(DevicePolicyManager::class.java)
            .removeActiveAdmin(ComponentName(app, ScreenOffAdmin::class.java))
        screensaver(true)
        rest()
        assertTrue("held on, so no screensaver starts", keepsOn())
        assertEquals(0f, board.window.attributes.screenBrightness)
    }

    @Test
    fun `without a screensaver the TV may go to sleep by itself`() {
        app.getSystemService(DevicePolicyManager::class.java)
            .removeActiveAdmin(ComponentName(app, ScreenOffAdmin::class.java))
        screensaver(false)
        rest()
        assertFalse(keepsOn())
    }

    @Test
    fun `a screensaver does not matter where the screen is switched off`() {
        screensaver(true)
        rest()
        assertFalse(keepsOn())
        pass(9_000)
        assertTrue(switchedOff())
    }

    // Android 9 to 11 got a late, inexact alarm although exact ones need no permission there.
    @Test
    fun `the wake is an exact alarm clock at the end of the rest`() {
        val end = System.currentTimeMillis() + hour
        rest()
        val alarm = alarms.scheduledAlarms.single()
        assertNotNull(alarm.alarmClockInfo)
        assertEquals(end.toDouble(), alarm.triggerAtMs.toDouble(), 2_000.0)
    }

    @Test
    @Config(sdk = [34])
    fun `without the exact alarm permission an alarm that Doze lets through is set too`() {
        ShadowAlarmManager.setCanScheduleExactAlarms(false)
        rest()
        assertEquals(2, alarms.scheduledAlarms.size)
        assertEquals(1, alarms.scheduledAlarms.count { it.isAllowWhileIdle })
    }

    @Test
    fun `the alarm lights the dark screen and opens the board`() {
        rest()
        pass(9_000)
        screen(false)
        ShadowPowerManager.clearWakeLocks()
        NightRest.wake(app)
        assertTrue(ShadowPowerManager.getLatestWakeLock().isHeld)
        assertTrue(opened()!!.getBooleanExtra(NightRest.EXTRA_WAKE, false))
        assertTrue("the other ways are cancelled", alarms.scheduledAlarms.isEmpty())
    }

    @Test
    fun `a TV that drops the alarm wakes by the timer`() {
        rest()
        pass(9_000)
        screen(false)
        pass(hour - 60_000)
        assertNull(shadowOf(app).nextStartedActivity)
        pass(60_000)
        assertTrue(opened()!!.getBooleanExtra(NightRest.EXTRA_WAKE, false))
    }

    // The wake covered whatever somebody was watching.
    @Test
    fun `a TV in use at the end of the rest is left alone`() {
        rest()
        NightRest.awake(board)
        NightRest.wake(app)
        assertNull(opened())
    }

    @Test
    fun `a TV switched on and off again by hand at night still wakes`() {
        rest()
        NightRest.awake(board)
        screen(false)
        assertEquals(1, alarms.scheduledAlarms.size)
        NightRest.wake(app)
        assertNotNull(opened())
    }

    @Test
    fun `a rest wakes the board with the auto start off`() {
        AutoStart.setEnabled(app, false)
        rest()
        screen(false)
        NightRest.wake(app)
        assertNotNull(opened())
    }

    // Eight seconds after Home was pressed the TV went dark under the next app.
    @Test
    fun `leaving the board before the screen goes off keeps the TV on`() {
        rest()
        inFront = false
        pass(9_000)
        assertFalse(switchedOff())
        NightRest.wake(app)
        assertNull(opened())
    }

    @Test
    fun `a key during the rest brings the picture back and the screen stays on`() {
        rest()
        NightRest.awake(board)
        assertEquals(
            WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE,
            board.window.attributes.screenBrightness,
        )
        pass(9_000)
        assertFalse(switchedOff())
    }

    // Android forgets alarms at a restart: after a power cut the TV did not wake.
    @Test
    fun `a restart during the rest keeps the wake`() {
        rest()
        val at = alarms.scheduledAlarms.single().triggerAtMs
        alarms.nextScheduledAlarm
        assertTrue(alarms.scheduledAlarms.isEmpty())
        NightRest.restore(app)
        assertEquals(at, alarms.scheduledAlarms.single().triggerAtMs)
    }

    @Test
    fun `no rest chosen any more means no wake`() {
        rest()
        NightRest.cancelWake(app)
        assertTrue(alarms.scheduledAlarms.isEmpty())
        pass(2 * hour)
        assertNull(shadowOf(app).nextStartedActivity)
    }
}
