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

// A1 spike (GO A1-compileSdk): file_picker hardcodes compileSdk 34; lifecycle
// needs 36+. AGP 9 finalizes DSL early — use finalizeDsl (not afterEvaluate).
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
                    // Fallback if typed library extension is unavailable.
                    extensions.findByType(LibraryExtension::class.java)?.compileSdk = 36
                }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
