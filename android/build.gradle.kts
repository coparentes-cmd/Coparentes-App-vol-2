import com.android.build.api.dsl.LibraryExtension
import com.android.build.api.variant.AndroidComponentsExtension
import com.android.build.api.variant.LibraryAndroidComponentsExtension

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

// file_picker hardcodes compileSdk 34; flutter_plugin_android_lifecycle needs 36+.
subprojects {
    pluginManager.withPlugin("com.android.library") {
        extensions
            .findByType(LibraryAndroidComponentsExtension::class.java)
            ?.finalizeDsl { ext: LibraryExtension ->
                ext.compileSdk = 36
            }
            ?: extensions
                .findByType(AndroidComponentsExtension::class.java)
                ?.finalizeDsl {
                    extensions.findByType(LibraryExtension::class.java)?.compileSdk = 36
                }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
