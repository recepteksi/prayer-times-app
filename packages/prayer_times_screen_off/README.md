# prayer_times_screen_off

For Prayer Times only; not to be published.

Android ties the "switch the screen off" permission (a device administrator) to the class name of
the receiver that was given it. TVs gave it to `com.recep.prayer_times_tv.ScreenOffAdmin`, so that
name must live on or every one of them has to be asked again. Here it is an empty subclass of
`screen_rest`'s receiver, with its manifest entry. **Never rename it.**

The Google Play build removes the receiver (`android/app/src/play/AndroidManifest.xml` of the app).
