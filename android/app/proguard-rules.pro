# Google's code scanner (QrScanner.kt) finds its ML Kit parts by reflection; without
# these R8 strips them and every scan failed with a NullPointerException (release only).
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_code_scanner.** { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
