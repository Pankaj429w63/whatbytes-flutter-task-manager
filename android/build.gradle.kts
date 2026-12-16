allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val customBuildDir = file("D:/taskflow-build")
rootProject.layout.buildDirectory.set(customBuildDir)

subprojects {
    project.layout.buildDirectory.set(file("D:/taskflow-build/${project.name}"))
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
