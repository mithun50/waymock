# Waymock R8 rules. Flutter, MapLibre and Play services ship their own
# consumer rules; only what those don't cover belongs here.

# Components referenced by name from the manifest and widget XML are kept by
# AAPT automatically. Keep line numbers so release stack traces stay readable.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# MapLibre native code calls back into Java by reflection/JNI.
-keep class org.maplibre.** { *; }
-dontwarn org.maplibre.**

# Flutter deferred components reference Play Core, which this app doesn't use.
-dontwarn com.google.android.play.core.**
