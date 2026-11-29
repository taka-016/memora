import java.util.Properties
import java.io.FileInputStream
import java.util.Base64

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services") apply false
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.plugin.compose")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties().apply {
    val keystorePropertiesFile = rootProject.file("key.properties")
    if (keystorePropertiesFile.exists()) {
        FileInputStream(keystorePropertiesFile).use { load(it) }
    }
}

val requestedAppMode = project.findProperty("dart-defines")
    ?.toString()
    ?.split(",")
    ?.mapNotNull { encoded ->
        runCatching {
            String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
        }.getOrNull()
    }
    ?.lastOrNull { it.startsWith("MEMORA_APP_MODE=") }
    ?.substringAfter("=")
    ?: "online"
val resolvedAppMode = when (requestedAppMode) {
    "online" -> "online"
    "offline" -> "offline"
    else -> throw GradleException(
        "MEMORA_APP_MODEにはonline、offlineのいずれかを指定してください。",
    )
}

if (resolvedAppMode == "online") {
    apply(plugin = "com.google.gms.google-services")
}

android {
    namespace = "io.github.taka016.memora"
    compileSdk = 37
    ndkVersion = "28.2.13676358"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // local.properties からAPIキーを取得してAndroid側へ渡す
    val localProperties = Properties()
    val localPropertiesFile = rootProject.file("local.properties")
    if (localPropertiesFile.exists()) {
        FileInputStream(localPropertiesFile).use { localProperties.load(it) }
    }
    val mapsApiKey = localProperties.getProperty("MAPS_API_KEY") ?: ""

    defaultConfig {
        applicationId = "io.github.taka016.memora"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        versionCode = if (resolvedAppMode == "online") {
            System.getenv("MEMORA_ONLINE_BUILD_NUMBER")?.toInt() ?: flutter.versionCode
        } else {
            flutter.versionCode
        }
        versionName = flutter.versionName

        manifestPlaceholders["MAPS_API_KEY"] = mapsApiKey
        buildConfigField("String", "MAPS_API_KEY", "\"$mapsApiKey\"")
    }

    flavorDimensions += "appMode"
    productFlavors {
        create("online") {
            dimension = "appMode"
            buildConfigField("String", "RESOLVED_APP_MODE", "\"online\"")
        }
        create("offline") {
            dimension = "appMode"
            applicationIdSuffix = ".offline"
            buildConfigField("String", "RESOLVED_APP_MODE", "\"offline\"")
        }
    }

    buildFeatures {
        buildConfig = true
        compose = true
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
    }

    
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storePassword = keystoreProperties["storePassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
        }
    }

    buildTypes {
        getByName("debug") {
            applicationIdSuffix = ".debug"
        }
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        variant.packaging.jniLibs.excludes.addAll(
            listOf("lib/armeabi-v7a/**", "lib/x86_64/**"),
        )
    }

    beforeVariants(selector().all()) { variantBuilder ->
        val variantAppMode = variantBuilder.productFlavors
            .firstOrNull { it.first == "appMode" }
            ?.second
        if (variantAppMode != null) {
            variantBuilder.enable = variantAppMode == resolvedAppMode
        }
    }
}

flutter {
    source = "../.."
}

// Androidリソースを読む単体テストでもFlutterのアセット生成を先に完了させる。
tasks.matching { it.name.startsWith("package") && it.name.endsWith("UnitTestForUnitTest") }
    .configureEach {
        val variant = name.removePrefix("package").removeSuffix("UnitTestForUnitTest")
        dependsOn("copyFlutterAssets$variant")
    }

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.18.1")
    testImplementation("androidx.work:work-testing:2.12.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("com.google.android.libraries.places:places:6.1.0")
    implementation("androidx.glance:glance-appwidget:1.2.0")
    implementation("androidx.glance:glance-material3:1.2.0")
    implementation("androidx.work:work-runtime:2.12.0")
}
