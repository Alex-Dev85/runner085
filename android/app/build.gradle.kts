import com.google.gms.googleservices.GoogleServicesTask
import java.io.FileInputStream
import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de assinatura de release, lida de android/key.properties (fora do
// git). Modelo em android/key.properties.example.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        FileInputStream(keystorePropertiesFile).use { load(it) }
    }
}
val hasReleaseKey = keystorePropertiesFile.exists()

// `-t lib/main_prod.dart` usa o Firebase de produção; o resto, o de testes.
// Os dois arquivos ficam fora do git: baixe-os no console do Firebase ou com
// `firebase apps:sdkconfig`.
val isProd = project.findProperty("target")?.toString().orEmpty()
    .endsWith("main_prod.dart")
val googleServicesFile =
    file(if (isProd) "google-services-prod.json" else "google-services.json")

// Em afterEvaluate porque antes disso o plugin sobrescreve a escolha.
afterEvaluate {
    tasks.withType<GoogleServicesTask>().configureEach {
        googleServicesJsonFiles.set(listOf(googleServicesFile))
    }
}

android {
    namespace = "com.runner085.runner085"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Exigido pelo flutter_local_notifications (APIs java.time em
        // versões antigas do Android).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Não muda depois de publicado na loja.
        applicationId = "com.runner085.runner085"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseKey) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                // Sem key.properties o release sai com a chave de debug: serve
                // para `flutter run --release`, mas a Play Store recusa.
                logger.warn(
                    "AVISO: android/key.properties não encontrado — release " +
                        "assinado com a chave de DEBUG (não serve para a loja).",
                )
                signingConfig = signingConfigs.getByName("debug")
            }
        }
    }
}

// O pacote da Play Store (appbundle) só sai com a chave de release e o
// Firebase de produção. APKs de teste não passam por aqui.
gradle.taskGraph.whenReady {
    if (hasTask("${project.path}:bundleRelease")) {
        val problems = mutableListOf<String>()
        if (!hasReleaseKey) {
            problems += "falta android/key.properties (chave de assinatura)"
        }
        if (!isProd) {
            problems += "use --target lib/main_prod.dart (Firebase de produção)"
        }
        val prodOptions = rootProject.file("../lib/app/config/firebase_options_prod.dart")
        if (!prodOptions.exists() || prodOptions.readText().contains("YOUR-")) {
            problems += "firebase_options_prod.dart ainda tem valores de exemplo"
        }
        if (isProd && !googleServicesFile.exists()) {
            problems += "falta android/app/google-services-prod.json"
        } else if (isProd && !googleServicesFile.readText().contains("runner085-prod")) {
            problems += "google-services-prod.json não é do projeto runner085-prod"
        }
        if (problems.isNotEmpty()) {
            throw GradleException(
                "Pacote da loja bloqueado:\n - " + problems.joinToString("\n - "),
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
