import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

fun envOrNull(name: String): String? = System.getenv(name)?.takeIf { it.isNotBlank() }

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

// Allow env vars to override key.properties (CI-friendly)
val ksAlias = envOrNull("MANKAS_KEY_ALIAS") ?: keystoreProperties["keyAlias"] as? String
val ksKeyPass = envOrNull("MANKAS_KEY_PASSWORD") ?: keystoreProperties["keyPassword"] as? String
val ksStorePass = envOrNull("MANKAS_STORE_PASSWORD") ?: keystoreProperties["storePassword"] as? String
val ksFile = envOrNull("MANKAS_STORE_FILE") ?: keystoreProperties["storeFile"] as? String

android {
    namespace = "com.mankas.mankas_music"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.mankas.mankas_music"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = ksAlias
            keyPassword = ksKeyPass
            storePassword = ksStorePass
            storeFile = ksFile?.let { file("$rootDir/app/$it") }
        }
    }

    buildTypes {
        release {
            signingConfig = if (ksAlias != null) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
