import java.io.File
import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val isReleaseBuildRequested =
        gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }

val keystorePropertiesFile = file("${System.getProperty("user.home")}/.keys/downly/key.properties")

var releaseKeyAlias: String? = null
var releaseKeyPassword: String? = null
var releaseStorePassword: String? = null
var releaseStoreFile: File? = null

if (isReleaseBuildRequested) {
    check(keystorePropertiesFile.isFile) {
        "Release signing properties file not found: ${keystorePropertiesFile.absolutePath}"
    }

    val keystoreProperties = Properties()

    FileInputStream(keystorePropertiesFile).use { input -> keystoreProperties.load(input) }

    fun requiredSigningProperty(name: String): String {
        return keystoreProperties.getProperty(name)?.takeIf { it.isNotBlank() }
                ?: error("Missing '$name' in ${keystorePropertiesFile.absolutePath}")
    }

    releaseKeyAlias = requiredSigningProperty("keyAlias")
    releaseKeyPassword = requiredSigningProperty("keyPassword")
    releaseStorePassword = requiredSigningProperty("storePassword")
    releaseStoreFile = file(requiredSigningProperty("storeFile"))

    val configuredReleaseStoreFile = requireNotNull(releaseStoreFile)

    check(configuredReleaseStoreFile.isFile) {
        "Release keystore not found: ${configuredReleaseStoreFile.absolutePath}"
    }
}

android {
    namespace = "com.example.downly"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.downly"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "default"

    productFlavors {
        create("Development") {
            dimension = "default"
            applicationIdSuffix = ".dev"
        }

        create("Production") { dimension = "default" }
    }

    signingConfigs {
        if (isReleaseBuildRequested) {
            create("release") {
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
            }
        }
    }

    buildTypes {
        release {
            if (isReleaseBuildRequested) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

kotlin { compilerOptions { jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17 } }

flutter { source = "../.." }
