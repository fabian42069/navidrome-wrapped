plugins {
    id("com.android.application")
}

android {
    namespace = "nl.fabian42069.navidromewrapped"
    compileSdk = 34

    defaultConfig {
        applicationId = "nl.fabian42069.navidromewrapped"
        minSdk = 26
        targetSdk = 34
        versionCode = 3
        versionName = "1.0.2"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

// Copies the web page (../navidrome-wrapped.html) into the app on every build.
val copyWeb by tasks.registering(Copy::class) {
    from(rootProject.file("../navidrome-wrapped.html"))
    into(layout.projectDirectory.dir("src/main/assets"))
    rename { "index.html" }
}
tasks.named("preBuild") { dependsOn(copyWeb) }
