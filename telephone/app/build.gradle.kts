plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
}
android {
    namespace = "me.thefoxy.bismo"
    compileSdk = 37
    defaultConfig {
        applicationId = "me.thefoxy.bismo"
        minSdk = 29
        targetSdk = 36
        versionCode = 20270101 // année, numéro, correctif de l'app
        versionName = "2027.1.1"
    }
    // site : à télécharger sur bismo.thefoxy.me, sans les notifications. play : pour le Play Store, avec tout
    flavorDimensions += "canal"
    productFlavors { create("site") { dimension = "canal"; isDefault = true }; create("play") { dimension = "canal" } }
    // La vraie clé vit hors du projet. Sans elle, l'app se fabrique quand même, avec la clé d'essai du SDK
    val coffre = file(System.getenv("BISMO_CLE_ANDROID") ?: "${System.getProperty("user.home")}/.local/share/bismo-signature-android/bismo.p12")
    signingConfigs { if (coffre.exists()) create("bismo") {
        storeFile = coffre; storeType = "PKCS12"; keyAlias = "bismo"
        storePassword = System.getenv("BISMO_CLE_ANDROID_MDP") ?: coffre.resolveSibling("mot-de-passe").readText().trim(); keyPassword = storePassword
    } }
    buildTypes { release { isMinifyEnabled = true; isShrinkResources = true; proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt")); signingConfig = signingConfigs.findByName("bismo") ?: signingConfigs.getByName("debug") } }
    compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
    buildFeatures { compose = true; buildConfig = true }
}
dependencies {
    implementation(platform("androidx.compose:compose-bom:2026.09.00"))
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.activity:activity-compose:1.13.1")
    implementation("androidx.core:core-ktx:1.20.0")
    implementation("androidx.camera:camera-camera2:1.7.0")
    implementation("androidx.camera:camera-lifecycle:1.7.0")
    implementation("androidx.camera:camera-view:1.7.0")
    implementation("com.google.zxing:core:3.6.0")
}
