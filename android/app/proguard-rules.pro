# ML Kit (mobile_scanner's barcode model) finds its parts by reflection; without these R8
# stripped them in 1.21.0 and every scan failed with a NullPointerException (release only).
-keep class com.google.mlkit.** { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
