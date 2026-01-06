allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Corrección para Isar en Android Gradle Plugin 8+
subprojects {
    // Escucha cuando se aplique el plugin de librería Android
    plugins.withId("com.android.library") {
        // Accede a la configuración de la librería de forma segura
        extensions.configure<com.android.build.gradle.LibraryExtension> {
            // Si es la librería de Isar y le falta el namespace, se lo ponemos
            if (project.name == "isar_flutter_libs" && namespace == null) {
                namespace = "dev.isar.isar_flutter_libs"
            }
        }
    }
}