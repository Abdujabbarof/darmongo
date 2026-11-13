import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// LAN sinovi (docs/APP_DEMO.md §1): API manzili http:// bo‘lsa — telefon Mac’dagi lokal backend’ga Wi‑Fi orqali ulanadi,
// masalan `--dart-define=API_BASE_URL=http://192.168.1.5:8080` — release ham shifrlanmagan HTTP’ga ruxsat oladi
// (src/lanHttp/AndroidManifest.xml, debug’dagi kabi). https:// bilan yig‘ishda hech narsa o‘zgarmaydi.
// Flutter --dart-define qiymatlarini Gradle’ga `dart-defines` xossasida beradi: har biri base64, vergul bilan.
val apiOverHttp = (project.findProperty("dart-defines") as String?).orEmpty()
    .split(",")
    .filter { it.isNotBlank() }
    .map { String(Base64.getDecoder().decode(it)) }
    .any { it.startsWith("API_BASE_URL=http://") }

android {
    namespace = "uz.darmongo.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications talabi
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "uz.darmongo.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    sourceSets {
        getByName("release") {
            if (apiOverHttp) manifest.srcFile("src/lanHttp/AndroidManifest.xml")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
