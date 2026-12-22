import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.nirvay"
    compileSdk = 34
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.example.nirvay"
        minSdk = flutter.minSdkVersion
        targetSdk = 34
        versionCode = 1
        versionName = "1.0.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}


val flutterProjectRoot = rootProject.projectDir.parentFile.toPath()
val pluginsFile = File(flutterProjectRoot.toFile(), ".flutter-plugins")
val flutterPlugins = Properties()
if (pluginsFile.exists()) {
    pluginsFile.inputStream().use { flutterPlugins.load(it) }
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:1.9.22")
    debugImplementation("io.flutter:flutter_embedding_debug:1.0.0-78fc3012e45889657f72359b005af7beac47ba3d")
    releaseImplementation("io.flutter:flutter_embedding_release:1.0.0-78fc3012e45889657f72359b005af7beac47ba3d")
    
    flutterPlugins.keys.forEach { 
        val name = it as String
        implementation(project(":$name"))
    }
}
