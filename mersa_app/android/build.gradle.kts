allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Force consistent AndroidX core version to avoid duplicate support v4 classes
subprojects {
    configurations.matching { true }.all {
        resolutionStrategy {
            force("androidx.core:core:1.10.1")
        }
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
