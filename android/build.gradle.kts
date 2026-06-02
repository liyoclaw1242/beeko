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
// 部分外掛（如 whisper_ggml）在自己的 build.gradle 寫死較舊的 compileSdk 34，
// 與其相依（ffmpeg_kit_flutter_new_min 需 ≥35）衝突。統一把所有 Android
// 子模組的 compileSdk 拉到 36，避免逐一 fork 外掛。
// 注意：必須在 evaluationDependsOn(":app") 之前註冊，否則 :app 已評估會報錯。
subprojects {
    afterEvaluate {
        val androidExt =
            extensions.findByName("android") as? com.android.build.gradle.BaseExtension
        androidExt?.compileSdkVersion(36)
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
