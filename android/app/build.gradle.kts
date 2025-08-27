plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // Flutter plugin automatically added by Flutter
    id("com.google.gms.google-services") // ✅ Firebase Google services plugin
}

android {
    namespace = "com.example.split_bill_app" // ✅ ye zaroor likhna, warna error ayega
    compileSdk = 34

    defaultConfig {
        applicationId = "com.example.split_bill_app" // ✅ Ye wahi package name hona chahiye jo tu Firebase me dala hai
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:32.7.2")) // ✅ BOM for Firebase
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
}
