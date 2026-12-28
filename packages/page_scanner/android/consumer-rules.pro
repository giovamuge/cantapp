# ML Kit creates its registrars by name: without their constructors no text is recognized in
# release builds. Its own rules keep the classes only.
-keep class * implements com.google.firebase.components.ComponentRegistrar { void <init>(); }
