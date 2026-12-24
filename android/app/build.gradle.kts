plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.io.FileInputStream
import java.util.Properties

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val adsConfigFile = rootProject.file("../assets/ads_config.json")
val adsConfigText = if (adsConfigFile.exists()) adsConfigFile.readText() else ""
fun extractAdmobAppId(section: String): String {
    val sectionRegex = Regex(""""$section"\s*:\s*\{([^}]*)\}""", RegexOption.DOT_MATCHES_ALL)
    val sectionBody = sectionRegex.find(adsConfigText)?.groupValues?.get(1) ?: return "ca-app-pub-3940256099942544~3347511713"
    return Regex(""""androidAppId"\s*:\s*"([^"]+)"""")
        .find(sectionBody)?.groupValues?.get(1)
        ?: "ca-app-pub-3940256099942544~3347511713"
}
val debugAdmobAndroidAppId = extractAdmobAppId("debug")
val releaseAdmobAndroidAppId = extractAdmobAppId("release")

android {
    namespace = "in.mahato.bankholiday"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "in.mahato.bankholiday"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = debugAdmobAndroidAppId
    }

    buildTypes {
        release {
            manifestPlaceholders["admobAppId"] = releaseAdmobAndroidAppId
            signingConfig = signingConfigs.getByName("release")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.android.billingclient:billing:9.1.0")
    implementation("com.android.billingclient:billing-ktx:9.1.0")
}

