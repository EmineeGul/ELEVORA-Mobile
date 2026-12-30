plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val uploadStore = providers.environmentVariable("ELEVORA_UPLOAD_STORE_FILE")
    .orNull?.takeIf { it.isNotBlank() }?.let { file(it) }
val uploadStorePassword = providers.environmentVariable("ELEVORA_UPLOAD_STORE_PASSWORD").orNull
val uploadAlias = providers.environmentVariable("ELEVORA_UPLOAD_KEY_ALIAS").orNull
val uploadKeyPassword = providers.environmentVariable("ELEVORA_UPLOAD_KEY_PASSWORD").orNull
val signingReady = uploadStore?.let { it.isFile && it.canRead() &&
        !it.name.equals("debug.keystore", ignoreCase = true) } == true &&
    !uploadAlias.equals("androiddebugkey", ignoreCase = true) &&
    listOf(uploadStorePassword, uploadAlias, uploadKeyPassword).none { it.isNullOrBlank() }

android {
    namespace = "com.elevora.elevora_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.elevora.elevora_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = uploadStore
            storePassword = uploadStorePassword
            keyAlias = uploadAlias
            keyPassword = uploadKeyPassword
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    doFirst {
        check(signingReady) {
            "BLOCKED: Configure the ELEVORA_UPLOAD_* variables with a readable release keystore."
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
