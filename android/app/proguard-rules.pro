# WorkManager / Room (used by google_mobile_ads): keep generated database impls.
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-keep class * extends androidx.room.RoomDatabase { <init>(); }
# Alarm + local notifications plugins (reflection / Gson type tokens).
-keep class com.gdelataillade.alarm.** { *; }
-keep class com.dexterous.** { *; }
-keepattributes Signature, *Annotation*, InnerClasses, EnclosingMethod
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-dontwarn com.google.errorprone.annotations.**
