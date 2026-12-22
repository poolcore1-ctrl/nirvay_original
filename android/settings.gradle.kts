pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        val propertiesFile = java.io.File(settingsDir, "local.properties")
        if (propertiesFile.exists()) {
            propertiesFile.inputStream().use { properties.load(it) }
        }
        properties.getProperty("flutter.sdk")
    }

    if (flutterSdkPath == null) {
        throw GradleException("Flutter SDK not found. Define location with flutter.sdk in the local.properties file.")
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()
        maven {
            url = uri("https://storage.googleapis.com/download.flutter.io")
        }
    }
}

plugins {
    id("dev.flutter.flutter-gradle-plugin") version "1.0.0" apply false
    id("com.android.application") version "8.3.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.22" apply false
}

include(":app")

val flutterProjectRoot = rootProject.projectDir.parentFile.toPath()
val pluginsFile = java.io.File(flutterProjectRoot.toFile(), ".flutter-plugins")
if (pluginsFile.exists()) {
    val plugins = java.util.Properties()
    pluginsFile.inputStream().use { plugins.load(it) }
    plugins.forEach { name, path ->
        val pluginDirectory = flutterProjectRoot.resolve(path.toString()).resolve("android").toFile()
        if (pluginDirectory.exists()) {
            include(":$name")
            project(":$name").projectDir = pluginDirectory
        }
    }
}
