import java.net.URI
import java.util.Base64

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

fun validProductionOrigin(defines: String): Boolean = runCatching {
    val prefix = "MOBILE_PROD_API_BASE_URL="
    val origin = defines.split(',').map { Base64.getDecoder().decode(it).decodeToString() }
        .single { it.startsWith(prefix) }.removePrefix(prefix)
    val uri = URI(origin)
    val host = requireNotNull(uri.host).lowercase()
    val blocked = Regex("""(^|-)(localhost|test|testing|dev|development|stage|staging|qa|uat|sandbox|demo|preview|mock|local|internal|example|invalid|lan|home|corp)\d*(-|$)""")
    uri.scheme.equals("https", true) && uri.rawUserInfo == null &&
        uri.rawQuery == null && uri.rawFragment == null && uri.path in listOf("", "/") &&
        '%' !in origin && !uri.rawAuthority.endsWith(":") &&
        (uri.port == -1 || uri.port in 1..65535) &&
        host.length <= 253 && '.' in host && "ngrok" !in host &&
        host.substringAfterLast('.').matches(Regex("[a-z]{2,63}")) &&
        host.split('.').none { it.length !in 1..63 || blocked.containsMatchIn(it) }
}.getOrDefault(false)

val productionReady = validProductionOrigin(providers.gradleProperty("dart-defines").orNull.orEmpty())
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    doFirst {
        check(productionReady && signingReady) {
            "BLOCKED:" +
                (if (!productionReady) " Set a valid HTTPS MOBILE_PROD_API_BASE_URL via --dart-define." else "") +
                (if (!signingReady) " Configure ELEVORA_UPLOAD_* with a readable release keystore." else "")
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
