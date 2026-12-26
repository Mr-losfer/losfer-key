# Flutter engine and plugin registration
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class androidx.annotation.** { *; }

-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn io.flutter.embedding.**
