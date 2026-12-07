plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseStore = System.getenv("MONEYFLOW_SIGNING_STORE_FILE")
val releasePassword = System.getenv("MONEYFLOW_SIGNING_PASSWORD")
val requireReleaseSigning = System.getenv("MONEYFLOW_REQUIRE_RELEASE_SIGNING") == "true"
val hasReleaseSigning = !releaseStore.isNullOrBlank() && !releasePassword.isNullOrBlank()

// A requested signed distribution must fail closed; never silently use debug signing.
if (requireReleaseSigning || releaseStore != null || releasePassword != null) {
    require(hasReleaseSigning) { "MoneyFlow release signing configuration is incomplete." }
    require(file(releaseStore!!).isFile) { "MoneyFlow release keystore file was not found." }
}

android {
    namespace = "com.example.moneyflow"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        multiDexEnabled = true
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.moneyflow"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("moneyflowRelease") {
                storeFile = file(releaseStore!!)
                storeType = "PKCS12"
                storePassword = releasePassword
                keyAlias = "moneyflow"
                keyPassword = releasePassword
            }
        }
    }

    buildTypes {
        release {
            // Existing CI previews remain debug-signed; owner releases require the
            // permanent signing identity and are built by a separate manual workflow.
            signingConfig = signingConfigs.getByName(
                if (hasReleaseSigning) "moneyflowRelease" else "debug"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}
