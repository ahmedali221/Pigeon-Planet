# FFmpegKit's native libraries look up their Java classes and methods by
# name from JNI_OnLoad. If R8 renames them, the native load fails in release
# builds, plugin registration aborts, and every plugin registered after it
# (permission_handler included) throws MissingPluginException at startup.
-keep class com.antonkarpenko.ffmpegkit.** { *; }
-keep class com.arthenica.** { *; }
-keepclasseswithmembernames class * {
    native <methods>;
}
