# Flutter ve eklentiler icin ProGuard kurallari.
#
# Flutter Gradle eklentisi kendi kurallarini zaten ekliyor; burasi yalnizca
# bu projeye ozgu olanlar icin.

# Flutter motorunun yansima ile cagirdigi siniflar.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Hata ayiklama yiginlarinin okunabilir kalmasi icin satir numaralarini koru.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Flutter motoru, Play Store uzerinden "deferred component" indirmeyi
# destekleyen siniflara referans veriyor. Bu oyun tek parca ve
# tamamen cevrimdisi, dolayisiyla com.google.android.play:core
# bagimliligi projede yok. R8 bu eksik siniflari hata sayip
# derlemeyi durduruyordu; uyarilari susturuyoruz.
-dontwarn com.google.android.play.core.**
