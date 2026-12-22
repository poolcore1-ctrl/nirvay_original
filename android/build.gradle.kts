
subprojects {
    afterEvaluate {
        val android = extensions.findByName("android")
        if (android != null) {
            println("Patching project '$name'...")
            try {
                // Set namespace if missing
                val getNamespace = android.javaClass.getMethod("getNamespace")
                if (getNamespace.invoke(android) == null) {
                    val manifestFile = file("src/main/AndroidManifest.xml")
                    if (manifestFile.exists()) {
                        val packageName = javax.xml.parsers.DocumentBuilderFactory.newInstance()
                            .newDocumentBuilder().parse(manifestFile).documentElement.getAttribute("package")
                        if (!packageName.isNullOrEmpty()) {
                            println("  Setting namespace: $packageName")
                            android.javaClass.getMethod("setNamespace", String::class.java).invoke(android, packageName)
                        }
                    }
                }
                
                // Force Compile SDK to 36
                println("  Setting compileSdk to 36")
                try {
                    android.javaClass.getMethod("compileSdk", Integer::class.java).invoke(android, 36)
                } catch (e: Exception) {
                    android.javaClass.getMethod("setCompileSdkVersion", Int::class.javaPrimitiveType).invoke(android, 36)
                }

                // Force Target SDK to 36
                println("  Setting targetSdk to 36")
                val defaultConfig = android.javaClass.getMethod("getDefaultConfig").invoke(android)
                try {
                    defaultConfig.javaClass.getMethod("targetSdk", Integer::class.java).invoke(defaultConfig, 36)
                } catch (e: Exception) {
                    defaultConfig.javaClass.getMethod("setTargetSdkVersion", Int::class.javaPrimitiveType).invoke(defaultConfig, 36)
                }
            } catch (e: Exception) {
                println("  Failed to patch '$name': ${e.message}")
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(layout.buildDirectory)
}
