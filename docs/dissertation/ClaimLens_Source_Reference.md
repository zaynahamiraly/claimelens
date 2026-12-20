# ClaimLens — Numbered Source Reference

Generated from the local working tree. This is an implementation reference, not evidence of production deployment.

Parent Git revision: `831780f22e38e03c3e8423df43f8b7450629ee7a`. Working-tree changes may be newer; SHA-256 hashes below identify the exact files.

Read ClaimLens_Project_Portfolio.md first. Source lines are exact UTF-8 text, prefixed with line numbers. Private environment files, service-account keys, SDK client configuration, runtime data, uploads and test credentials are excluded. Use this reference to explain code; never infer unimplemented features from function names.

## firebase/firestore.rules

12 lines. SHA-256: `1f62c39b42d4ebec990909ecd1f4c70fdf48a362a39243c73fdb11b63551b190`.

Symbols: Configuration/resource file.

```text
0001 | // File purpose: Blocks direct mobile database access; checked backend operations use Firebase Admin.
0002 |
0003 | rules_version = '2';
0004 | service cloud.firestore {
0005 |   match /databases/{database}/documents {
0006 |     // During migration all access goes through the authenticated Python API.
0007 |     // Admin SDK operations bypass these rules; the API must enforce ownership.
0008 |     match /{document=**} {
0009 |       allow read, write: if false;
0010 |     }
0011 |   }
0012 | }
```

## mobile/claimlens_mobile/android/app/build.gradle.kts

63 lines. SHA-256: `902131c0729bda21069d2cbf1643c0c3165d56612304d99ebaba480ed6848240`.

Symbols: Configuration/resource file.

```kotlin
0001 | // File purpose: Sets Android identity, SDK versions, Java compatibility, app version, and release signing.
0002 |
0003 | import java.util.Properties
0004 |
0005 | plugins {
0006 |     id("com.android.application")
0007 |     id("com.google.gms.google-services")
0008 |     // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
0009 |     id("dev.flutter.flutter-gradle-plugin")
0010 | }
0011 |
0012 | val releaseKeys = Properties()
0013 | val releaseKeysFile = rootProject.file("key.properties")
0014 | if (releaseKeysFile.exists()) releaseKeysFile.inputStream().use { releaseKeys.load(it) }
0015 | if (gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) } && !releaseKeysFile.exists()) {
0016 |     throw GradleException("Configure private android/key.properties before creating a signed ClaimLens release. Debug signing is never used for release builds.")
0017 | }
0018 |
0019 | android {
0020 |     namespace = "ai.claimlens.claimlens_mobile"
0021 |     compileSdk = flutter.compileSdkVersion
0022 |     ndkVersion = flutter.ndkVersion
0023 |
0024 |     compileOptions {
0025 |         sourceCompatibility = JavaVersion.VERSION_17
0026 |         targetCompatibility = JavaVersion.VERSION_17
0027 |     }
0028 |
0029 |     defaultConfig {
0030 |         // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
0031 |         applicationId = "ai.claimlens.claimlens_mobile"
0032 |         // You can update the following values to match your application needs.
0033 |         // For more information, see: https://flutter.dev/to/review-gradle-config.
0034 |         minSdk = flutter.minSdkVersion
0035 |         targetSdk = flutter.targetSdkVersion
0036 |         versionCode = flutter.versionCode
0037 |         versionName = flutter.versionName
0038 |     }
0039 |
0040 |     signingConfigs {
0041 |         if (releaseKeysFile.exists()) create("production") {
0042 |             keyAlias = releaseKeys.getProperty("keyAlias")
0043 |             keyPassword = releaseKeys.getProperty("keyPassword")
0044 |             storeFile = file(releaseKeys.getProperty("storeFile"))
0045 |             storePassword = releaseKeys.getProperty("storePassword")
0046 |         }
0047 |     }
0048 |     buildTypes {
0049 |         release {
0050 |             signingConfig = if (releaseKeysFile.exists()) signingConfigs.getByName("production") else null
0051 |         }
0052 |     }
0053 | }
0054 |
0055 | kotlin {
0056 |     compilerOptions {
0057 |         jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
0058 |     }
0059 | }
0060 |
0061 | flutter {
0062 |     source = "../.."
0063 | }
```

## mobile/claimlens_mobile/android/app/src/main/AndroidManifest.xml

50 lines. SHA-256: `3692557b6fbc1413ea07f365dfe9b23f7084c197a734b5b17bfc7353b974d20d`.

Symbols: Configuration/resource file.

```xml
0001 | <manifest xmlns:android="http://schemas.android.com/apk/res/android">
0002 |     <uses-permission android:name="android.permission.INTERNET" />
0003 |     <uses-permission android:name="android.permission.USE_BIOMETRIC" />
0004 |     <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
0005 |     <application
0006 |         android:label="ClaimLens"
0007 |         android:name="${applicationName}"
0008 |         android:icon="@drawable/ic_claimlens">
0009 |         <meta-data android:name="com.google.firebase.messaging.default_notification_icon" android:resource="@drawable/ic_stat_claimlens" />
0010 |         <meta-data android:name="firebase_messaging_installation_id_enabled" android:value="true" />
0011 |         <activity
0012 |             android:name=".MainActivity"
0013 |             android:exported="true"
0014 |             android:launchMode="singleTop"
0015 |             android:taskAffinity=""
0016 |             android:theme="@style/LaunchTheme"
0017 |             android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
0018 |             android:hardwareAccelerated="true"
0019 |             android:windowSoftInputMode="adjustResize">
0020 |             <!-- Specifies an Android theme to apply to this Activity as soon as
0021 |                  the Android process has started. This theme is visible to the user
0022 |                  while the Flutter UI initializes. After that, this theme continues
0023 |                  to determine the Window background behind the Flutter UI. -->
0024 |             <meta-data
0025 |               android:name="io.flutter.embedding.android.NormalTheme"
0026 |               android:resource="@style/NormalTheme"
0027 |               />
0028 |             <intent-filter>
0029 |                 <action android:name="android.intent.action.MAIN"/>
0030 |                 <category android:name="android.intent.category.LAUNCHER"/>
0031 |             </intent-filter>
0032 |         </activity>
0033 |         <!-- Don't delete the meta-data below.
0034 |              This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
0035 |         <meta-data
0036 |             android:name="flutterEmbedding"
0037 |             android:value="2" />
0038 |     </application>
0039 |     <!-- Required to query activities that can process text, see:
0040 |          https://developer.android.com/training/package-visibility and
0041 |          https://developer.android.com/reference/android/content/Intent#ACTION_PROCESS_TEXT.
0042 |
0043 |          In particular, this is used by the Flutter engine in io.flutter.plugin.text.ProcessTextPlugin. -->
0044 |     <queries>
0045 |         <intent>
0046 |             <action android:name="android.intent.action.PROCESS_TEXT"/>
0047 |             <data android:mimeType="text/plain"/>
0048 |         </intent>
0049 |     </queries>
0050 | </manifest>
```

## mobile/claimlens_mobile/android/app/src/main/kotlin/ai/claimlens/claimlens_mobile/MainActivity.kt

7 lines. SHA-256: `e4bbe56c9201eb899d2e8de2791e02208e29fc4af4fccd9bbb89eea8d43a9463`.

Symbols: Configuration/resource file.

```kotlin
0001 | // File purpose: Opens Flutter through the Android activity required for device authentication.
0002 |
0003 | package ai.claimlens.claimlens_mobile
0004 |
0005 | import io.flutter.embedding.android.FlutterFragmentActivity
0006 |
0007 | class MainActivity : FlutterFragmentActivity()
```

## mobile/claimlens_mobile/android/app/src/main/res/drawable-v21/launch_background.xml

12 lines. SHA-256: `dca312ec77de83e43ef70a825c299b51451247286c29167d62f19165750b8793`.

Symbols: Configuration/resource file.

```xml
0001 | <?xml version="1.0" encoding="utf-8"?>
0002 | <!-- Modify this file to customize your launch splash screen -->
0003 | <layer-list xmlns:android="http://schemas.android.com/apk/res/android">
0004 |     <item android:drawable="?android:colorBackground" />
0005 |
0006 |     <!-- You can insert your own image assets here -->
0007 |     <!-- <item>
0008 |         <bitmap
0009 |             android:gravity="center"
0010 |             android:src="@mipmap/launch_image" />
0011 |     </item> -->
0012 | </layer-list>
```

## mobile/claimlens_mobile/android/app/src/main/res/drawable/ic_claimlens.xml

6 lines. SHA-256: `587b9c6154d1c8b5c9b539b23578b3aa2bc0d77d567daa170cdb5b407e9d1a78`.

Symbols: Configuration/resource file.

```xml
0001 | <vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="96dp" android:height="96dp" android:viewportWidth="96" android:viewportHeight="96">
0002 |     <path android:fillColor="#006D77" android:pathData="M24,0H72Q96,0 96,24V72Q96,96 72,96H24Q0,96 0,72V24Q0,0 24,0Z" />
0003 |     <path android:fillColor="#FFFFFF" android:fillType="evenOdd" android:pathData="M42,18A24,24 0,1 1,42,66A24,24 0,1 1,42,18ZM42,25A17,17 0,1 0,42,59A17,17 0,1 0,42,25Z" />
0004 |     <path android:strokeColor="#FFFFFF" android:strokeWidth="8" android:strokeLineCap="round" android:pathData="M60,60L77,77" />
0005 |     <path android:fillColor="#8DE2D7" android:pathData="M38,31H46V38H53V46H46V53H38V46H31V38H38Z" />
0006 | </vector>
```

## mobile/claimlens_mobile/android/app/src/main/res/drawable/ic_stat_claimlens.xml

4 lines. SHA-256: `f44b40f97ad5d57f18dacf45a3b2e32b749f09d6aa2b3d9fc7c81cd61f7245da`.

Symbols: Configuration/resource file.

```xml
0001 | <vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
0002 |     <path android:fillColor="#FFFFFF" android:fillType="evenOdd" android:pathData="M10,2A8,8 0,1 1,10,18A8,8 0,1 1,10,2ZM10,5A5,5 0,1 0,10,15A5,5 0,1 0,10,5Z" />
0003 |     <path android:strokeColor="#FFFFFF" android:strokeWidth="3" android:strokeLineCap="round" android:pathData="M16,16L22,22" />
0004 | </vector>
```

## mobile/claimlens_mobile/android/app/src/main/res/drawable/launch_background.xml

12 lines. SHA-256: `2df60e2cfbee873ce2858088cf003e6b93498f2f568476da437610467ea1a9d7`.

Symbols: Configuration/resource file.

```xml
0001 | <?xml version="1.0" encoding="utf-8"?>
0002 | <!-- Modify this file to customize your launch splash screen -->
0003 | <layer-list xmlns:android="http://schemas.android.com/apk/res/android">
0004 |     <item android:drawable="@android:color/white" />
0005 |
0006 |     <!-- You can insert your own image assets here -->
0007 |     <!-- <item>
0008 |         <bitmap
0009 |             android:gravity="center"
0010 |             android:src="@mipmap/launch_image" />
0011 |     </item> -->
0012 | </layer-list>
```

## mobile/claimlens_mobile/android/app/src/main/res/values-night/styles.xml

18 lines. SHA-256: `2a6cc941d93cb969508ef1991c7c801ad38fd5b8149def96ec75ae07aafe244b`.

Symbols: Configuration/resource file.

```xml
0001 | <?xml version="1.0" encoding="utf-8"?>
0002 | <resources>
0003 |     <!-- Theme applied to the Android Window while the process is starting when the OS's Dark Mode setting is on -->
0004 |     <style name="LaunchTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
0005 |         <!-- Show a splash screen on the activity. Automatically removed when
0006 |              the Flutter engine draws its first frame -->
0007 |         <item name="android:windowBackground">@drawable/launch_background</item>
0008 |     </style>
0009 |     <!-- Theme applied to the Android Window as soon as the process has started.
0010 |          This theme determines the color of the Android Window while your
0011 |          Flutter UI initializes, as well as behind your Flutter UI while its
0012 |          running.
0013 |
0014 |          This Theme is only used starting with V2 of Flutter's Android embedding. -->
0015 |     <style name="NormalTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
0016 |         <item name="android:windowBackground">?android:colorBackground</item>
0017 |     </style>
0018 | </resources>
```

## mobile/claimlens_mobile/android/app/src/main/res/values/styles.xml

18 lines. SHA-256: `4789a1530af879f0d83495bde5b3e012bb05f597d86b509555126e623d0688e6`.

Symbols: Configuration/resource file.

```xml
0001 | <?xml version="1.0" encoding="utf-8"?>
0002 | <resources>
0003 |     <!-- Theme applied to the Android Window while the process is starting when the OS's Dark Mode setting is off -->
0004 |     <style name="LaunchTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
0005 |         <!-- Show a splash screen on the activity. Automatically removed when
0006 |              the Flutter engine draws its first frame -->
0007 |         <item name="android:windowBackground">@drawable/launch_background</item>
0008 |     </style>
0009 |     <!-- Theme applied to the Android Window as soon as the process has started.
0010 |          This theme determines the color of the Android Window while your
0011 |          Flutter UI initializes, as well as behind your Flutter UI while its
0012 |          running.
0013 |
0014 |          This Theme is only used starting with V2 of Flutter's Android embedding. -->
0015 |     <style name="NormalTheme" parent="Theme.AppCompat.DayNight.NoActionBar">
0016 |         <item name="android:windowBackground">?android:colorBackground</item>
0017 |     </style>
0018 | </resources>
```

## mobile/claimlens_mobile/android/settings.gradle.kts

29 lines. SHA-256: `9a93c6f4ecb8ca71a3c52f37c3a0a948fe0b7dd80cc9011a0c1e71a5811502ae`.

Symbols: Configuration/resource file.

```kotlin
0001 | // File purpose: Loads Flutter's Gradle integration and declares Android build plugin versions.
0002 |
0003 | pluginManagement {
0004 |     val flutterSdkPath =
0005 |         run {
0006 |             val properties = java.util.Properties()
0007 |             file("local.properties").inputStream().use { properties.load(it) }
0008 |             val flutterSdkPath = properties.getProperty("flutter.sdk")
0009 |             require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
0010 |             flutterSdkPath
0011 |         }
0012 |
0013 |     includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")
0014 |
0015 |     repositories {
0016 |         google()
0017 |         mavenCentral()
0018 |         gradlePluginPortal()
0019 |     }
0020 | }
0021 |
0022 | plugins {
0023 |     id("dev.flutter.flutter-plugin-loader") version "1.0.0"
0024 |     id("com.android.application") version "9.0.1" apply false
0025 |     id("org.jetbrains.kotlin.android") version "2.3.20" apply false
0026 |     id("com.google.gms.google-services") version "4.4.4" apply false
0027 | }
0028 |
0029 | include(":app")
```

## mobile/claimlens_mobile/lib/app_theme.dart

46 lines. SHA-256: `0a8bee658483ae569fd0c0e125e12a3cc5ae15a509726b514f405b1124b60b0a`.

Symbols: Configuration/resource file.

```dart
0001 | // File purpose: Sets the shared colours, text styles, and light and dark themes.
0002 |
0003 | import 'package:flutter/material.dart';
0004 |
0005 | // Build matching light or dark styles for the whole app.
0006 | ThemeData claimLensTheme(Brightness brightness) {
0007 |   final dark = brightness == Brightness.dark;
0008 |   final scheme = ColorScheme.fromSeed(
0009 |       seedColor: const Color(0xff087f8c), brightness: brightness);
0010 |   return ThemeData(
0011 |     useMaterial3: true,
0012 |     colorScheme: scheme,
0013 |     scaffoldBackgroundColor:
0014 |         dark ? const Color(0xff101d25) : const Color(0xfff3f7f9),
0015 |     appBarTheme: AppBarTheme(
0016 |         centerTitle: false,
0017 |         backgroundColor:
0018 |             dark ? const Color(0xff101d25) : const Color(0xfff3f7f9),
0019 |         surfaceTintColor: Colors.transparent),
0020 |     cardTheme: CardThemeData(
0021 |         elevation: 0,
0022 |         margin: EdgeInsets.zero,
0023 |         color: dark ? const Color(0xff192c35) : Colors.white,
0024 |         shape: RoundedRectangleBorder(
0025 |             borderRadius: BorderRadius.circular(20),
0026 |             side: BorderSide(
0027 |                 color: scheme.outlineVariant.withValues(alpha: .45)))),
0028 |     inputDecorationTheme: InputDecorationTheme(
0029 |         filled: true,
0030 |         fillColor: dark ? const Color(0xff192c35) : Colors.white,
0031 |         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
0032 |         contentPadding:
0033 |             const EdgeInsets.symmetric(horizontal: 16, vertical: 18)),
0034 |     filledButtonTheme: FilledButtonThemeData(
0035 |         style: FilledButton.styleFrom(
0036 |             minimumSize: const Size(0, 52),
0037 |             shape: RoundedRectangleBorder(
0038 |                 borderRadius: BorderRadius.circular(14)))),
0039 |     outlinedButtonTheme: OutlinedButtonThemeData(
0040 |         style: OutlinedButton.styleFrom(
0041 |             minimumSize: const Size(0, 50),
0042 |             shape: RoundedRectangleBorder(
0043 |                 borderRadius: BorderRadius.circular(14)))),
0044 |     navigationBarTheme: const NavigationBarThemeData(height: 76),
0045 |   );
0046 | }
```

## mobile/claimlens_mobile/lib/config/api_config.dart

11 lines. SHA-256: `3eb7a32b8f584acc5edb7ba0c20f3e774d8b991720a664517977af75472558cd`.

Symbols: `ApiConfig`: L4

```dart
0001 | // File purpose: Reads the API server address supplied when the app is built.
0002 |
0003 | // Defines the api config used in this part of the app.
0004 | class ApiConfig {
0005 |   const ApiConfig._();
0006 |
0007 |   static const baseUrl = String.fromEnvironment(
0008 |     'API_BASE_URL',
0009 |     defaultValue: 'http://10.0.2.2:8000/api/v1',
0010 |   );
0011 | }
```

## mobile/claimlens_mobile/lib/main.dart

81 lines. SHA-256: `ffff6808b3de145945291d63b6c902c60b54e80f5c1f90252d52023142b0cb00`.

Symbols: `ClaimLensApp`: L33; `AuthGate`: L64

```dart
0001 | // File purpose: Starts Flutter, connects shared services, and chooses the sign-in or home screen.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:firebase_core/firebase_core.dart';
0005 | import 'package:firebase_messaging/firebase_messaging.dart';
0006 | import 'package:provider/provider.dart';
0007 |
0008 | import 'providers/auth_provider.dart';
0009 | import 'providers/claims_provider.dart';
0010 | import 'screens/app_shell.dart';
0011 | import 'screens/login_screen.dart';
0012 | import 'screens/splash_screen.dart';
0013 | import 'services/api_client.dart';
0014 | import 'app_theme.dart';
0015 | import 'screens/required_password_screen.dart';
0016 | import 'widgets/session_guard.dart';
0017 | import 'services/push_service.dart';
0018 |
0019 | // Prepare Firebase and the API client, then start the Flutter app.
0020 | Future<void> main() async {
0021 |   // Prepare Flutter before opening Firebase or using phone services.
0022 |   WidgetsFlutterBinding.ensureInitialized();
0023 |   try {
0024 |     await Firebase.initializeApp();
0025 |     FirebaseMessaging.onBackgroundMessage(claimLensBackgroundMessage);
0026 |   } catch (_) {/* Sign-in and in-app updates remain available. */}
0027 |   final client = ApiClient();
0028 |   // Share one API connection with the account and claim screens.
0029 |   runApp(ClaimLensApp(client: client));
0030 | }
0031 |
0032 | // Shares app services, themes, and the current account with the screens.
0033 | class ClaimLensApp extends StatelessWidget {
0034 |   const ClaimLensApp({super.key, required this.client});
0035 |   final ApiClient client;
0036 |
0037 |   // Build the visible layout from the current values and connect its user actions.
0038 |   @override
0039 |   Widget build(BuildContext context) => MultiProvider(
0040 |         providers: [
0041 |           ChangeNotifierProvider(
0042 |               create: (_) => AuthProvider(client)..initialise()),
0043 |           ChangeNotifierProvider(create: (_) => ClaimsProvider(client)),
0044 |         ],
0045 |         child: Consumer<AuthProvider>(
0046 |             builder: (context, auth, _) => MaterialApp(
0047 |                   key: ValueKey(auth.user?.id ?? 'guest'),
0048 |                   builder: (context, child) => SessionGuard(child: child!),
0049 |                   title: 'ClaimLens',
0050 |                   debugShowCheckedModeBanner: false,
0051 |                   theme: claimLensTheme(Brightness.light),
0052 |                   darkTheme: claimLensTheme(Brightness.dark),
0053 |                   themeMode: switch (auth.user?.theme) {
0054 |                     'light' => ThemeMode.light,
0055 |                     'dark' => ThemeMode.dark,
0056 |                     _ => ThemeMode.system
0057 |                   },
0058 |                   home: const AuthGate(),
0059 |                 )),
0060 |       );
0061 | }
0062 |
0063 | // Chooses loading, password replacement, sign-in, or the main app for the current session.
0064 | class AuthGate extends StatelessWidget {
0065 |   const AuthGate({super.key});
0066 |
0067 |   // Choose the next screen from the saved session and account state.
0068 |   @override
0069 |   Widget build(BuildContext context) {
0070 |     final auth = context.watch<AuthProvider>();
0071 |     // Wait for the saved session check before deciding where to send the user.
0072 |     if (auth.initialising) {
0073 |       return const SplashScreen();
0074 |     }
0075 |     if (auth.user?.mustChangePassword == true) {
0076 |       // A temporary password must be replaced before the workspace opens.
0077 |       return const RequiredPasswordScreen();
0078 |     }
0079 |     return auth.authenticated ? const AppShell() : const LoginScreen();
0080 |   }
0081 | }
```

## mobile/claimlens_mobile/lib/models/claim.dart

276 lines. SHA-256: `6938b8967980cd79bf2aa07d49cf3a1a12e3fe68830b17a7110da29ba263fc32`.

Symbols: `ClaimSummary`: L8; `ExtractedField`: L48; `ClaimDocument`: L76; `ClaimDetails`: L144; `DashboardData`: L201; `DocumentConfirmation`: L242; `FieldCorrection`: L265

```dart
0001 | // File purpose: Defines claims, documents, OCR readings, totals, and the values sent for review.
0002 |
0003 | // Read a numeric API value safely whether it arrives as text or a number.
0004 | double? _number(dynamic value) =>
0005 |     value == null ? null : double.tryParse(value.toString());
0006 |
0007 | // Defines the claim summary used in this part of the app.
0008 | class ClaimSummary {
0009 |   const ClaimSummary({
0010 |     required this.id,
0011 |     required this.reference,
0012 |     required this.patientName,
0013 |     required this.providerName,
0014 |     required this.currency,
0015 |     required this.status,
0016 |     required this.warningCount,
0017 |     required this.createdAt,
0018 |     this.claimedAmount,
0019 |     this.assignedTo,
0020 |   });
0021 |
0022 |   final String id;
0023 |   final String reference;
0024 |   final String patientName;
0025 |   final String providerName;
0026 |   final double? claimedAmount;
0027 |   final String currency;
0028 |   final String status;
0029 |   final int warningCount;
0030 |   final DateTime createdAt;
0031 |   final String? assignedTo;
0032 |
0033 |   factory ClaimSummary.fromJson(Map<String, dynamic> json) => ClaimSummary(
0034 |         id: json['id'] as String,
0035 |         reference: json['reference'] as String,
0036 |         patientName: json['patient_name'] as String? ?? '',
0037 |         providerName: json['provider_name'] as String? ?? '',
0038 |         claimedAmount: _number(json['claimed_amount']),
0039 |         currency: json['currency'] as String? ?? 'MUR',
0040 |         status: json['status'] as String,
0041 |         warningCount: json['warning_count'] as int? ?? 0,
0042 |         createdAt: DateTime.parse(json['created_at'] as String),
0043 |         assignedTo: json['assigned_to'] as String?,
0044 |       );
0045 | }
0046 |
0047 | // Defines the extracted field used in this part of the app.
0048 | class ExtractedField {
0049 |   const ExtractedField({
0050 |     required this.id,
0051 |     required this.fieldName,
0052 |     required this.normalizedValue,
0053 |     required this.confidence,
0054 |     required this.extractionMethod,
0055 |     this.documentId,
0056 |   });
0057 |
0058 |   final String id;
0059 |   final String fieldName;
0060 |   final String normalizedValue;
0061 |   final double confidence;
0062 |   final String extractionMethod;
0063 |   final String? documentId;
0064 |
0065 |   factory ExtractedField.fromJson(Map<String, dynamic> json) => ExtractedField(
0066 |         id: json['id'] as String,
0067 |         fieldName: json['field_name'] as String,
0068 |         normalizedValue: json['normalized_value'] as String,
0069 |         confidence: _number(json['confidence']) ?? 0,
0070 |         extractionMethod: json['extraction_method'] as String,
0071 |         documentId: json['document_id'] as String?,
0072 |       );
0073 | }
0074 |
0075 | // Defines the claim document used in this part of the app.
0076 | class ClaimDocument {
0077 |   const ClaimDocument({
0078 |     required this.id,
0079 |     required this.originalName,
0080 |     required this.documentType,
0081 |     required this.mimeType,
0082 |     required this.extractionStatus,
0083 |     required this.includeInTotal,
0084 |     required this.fields,
0085 |     this.extractedAmount,
0086 |     this.extractedCurrency,
0087 |     this.confirmedAmount,
0088 |     this.confirmedCurrency,
0089 |     this.clientProposedAmount,
0090 |     this.clientProposedCurrency,
0091 |     this.clientReportedIncorrectAmount = false,
0092 |     this.amountConfidence,
0093 |     this.duplicateOf,
0094 |     this.extractionNotes,
0095 |     this.signedUrl,
0096 |   });
0097 |
0098 |   final String id;
0099 |   final String originalName;
0100 |   final String documentType;
0101 |   final String mimeType;
0102 |   final String extractionStatus;
0103 |   final double? extractedAmount;
0104 |   final String? extractedCurrency;
0105 |   final double? confirmedAmount;
0106 |   final String? confirmedCurrency;
0107 |   final double? clientProposedAmount;
0108 |   final String? clientProposedCurrency;
0109 |   final bool clientReportedIncorrectAmount;
0110 |   final double? amountConfidence;
0111 |   final bool includeInTotal;
0112 |   final String? duplicateOf;
0113 |   final String? extractionNotes;
0114 |   final String? signedUrl;
0115 |   final List<ExtractedField> fields;
0116 |
0117 |   factory ClaimDocument.fromJson(Map<String, dynamic> json) => ClaimDocument(
0118 |         id: json['id'] as String,
0119 |         originalName: json['original_name'] as String,
0120 |         documentType: json['document_type'] as String,
0121 |         mimeType: json['mime_type'] as String,
0122 |         extractionStatus: json['extraction_status'] as String? ?? 'PENDING',
0123 |         extractedAmount: _number(json['extracted_amount']),
0124 |         extractedCurrency: json['extracted_currency'] as String?,
0125 |         confirmedAmount: _number(json['confirmed_amount']),
0126 |         confirmedCurrency: json['confirmed_currency'] as String?,
0127 |         clientProposedAmount: _number(json['client_proposed_amount']),
0128 |         clientProposedCurrency: json['client_proposed_currency'] as String?,
0129 |         clientReportedIncorrectAmount:
0130 |             json['client_reported_incorrect_amount'] == true,
0131 |         amountConfidence: _number(json['amount_confidence']),
0132 |         includeInTotal: json['include_in_total'] as bool? ?? false,
0133 |         duplicateOf: json['duplicate_of'] as String?,
0134 |         extractionNotes: json['extraction_notes'] as String?,
0135 |         signedUrl: json['signed_url'] as String?,
0136 |         fields: (json['fields'] as List<dynamic>? ?? const [])
0137 |             .map(
0138 |                 (item) => ExtractedField.fromJson(item as Map<String, dynamic>))
0139 |             .toList(),
0140 |       );
0141 | }
0142 |
0143 | // Defines the claim details used in this part of the app.
0144 | class ClaimDetails extends ClaimSummary {
0145 |   const ClaimDetails({
0146 |     required super.id,
0147 |     required super.reference,
0148 |     required super.patientName,
0149 |     required super.providerName,
0150 |     required super.currency,
0151 |     required super.status,
0152 |     required super.warningCount,
0153 |     required super.createdAt,
0154 |     required this.documents,
0155 |     required this.auditEvents,
0156 |     this.availableActions = const [],
0157 |     this.informationRequests = const [],
0158 |     this.workflow = const {},
0159 |     this.information = const {},
0160 |     super.claimedAmount,
0161 |     super.assignedTo,
0162 |   });
0163 |
0164 |   final List<ClaimDocument> documents;
0165 |   final List<Map<String, dynamic>> auditEvents;
0166 |   final List<String> availableActions;
0167 |   final List<Map<String, dynamic>> informationRequests;
0168 |   final Map<String, dynamic> workflow;
0169 |   final Map<String, dynamic> information;
0170 |
0171 |   factory ClaimDetails.fromJson(Map<String, dynamic> json) {
0172 |     final base = ClaimSummary.fromJson(json);
0173 |     return ClaimDetails(
0174 |       id: base.id,
0175 |       reference: base.reference,
0176 |       patientName: base.patientName,
0177 |       providerName: base.providerName,
0178 |       claimedAmount: base.claimedAmount,
0179 |       currency: base.currency,
0180 |       status: base.status,
0181 |       warningCount: base.warningCount,
0182 |       createdAt: base.createdAt,
0183 |       assignedTo: base.assignedTo,
0184 |       availableActions: List<String>.from(json['available_actions'] ?? []),
0185 |       informationRequests: (json['information_requests'] as List? ?? [])
0186 |           .map((r) => Map<String, dynamic>.from(r as Map))
0187 |           .toList(),
0188 |       workflow: Map<String, dynamic>.from(json['workflow'] as Map? ?? {}),
0189 |       information: Map<String, dynamic>.from(json['information'] as Map? ?? {}),
0190 |       documents: (json['documents'] as List<dynamic>? ?? const [])
0191 |           .map((item) => ClaimDocument.fromJson(item as Map<String, dynamic>))
0192 |           .toList(),
0193 |       auditEvents: (json['audit_events'] as List<dynamic>? ?? const [])
0194 |           .map((item) => Map<String, dynamic>.from(item as Map))
0195 |           .toList(),
0196 |     );
0197 |   }
0198 | }
0199 |
0200 | // Defines the dashboard data used in this part of the app.
0201 | class DashboardData {
0202 |   const DashboardData({
0203 |     required this.total,
0204 |     required this.processing,
0205 |     required this.reviewRequired,
0206 |     required this.verified,
0207 |     required this.failed,
0208 |     required this.recent,
0209 |     this.byStatus = const {},
0210 |     this.actionRequired = const [],
0211 |     this.unassigned = 0,
0212 |   });
0213 |   final int total;
0214 |   final int processing;
0215 |   final int reviewRequired;
0216 |   final int verified;
0217 |   final int failed;
0218 |   final List<ClaimSummary> recent;
0219 |   final Map<String, int> byStatus;
0220 |   final List<ClaimSummary> actionRequired;
0221 |   final int unassigned;
0222 |
0223 |   factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
0224 |         actionRequired: (json['action_required_claims'] as List? ?? [])
0225 |             .map((row) =>
0226 |                 ClaimSummary.fromJson(Map<String, dynamic>.from(row as Map)))
0227 |             .toList(),
0228 |         unassigned: json['unassigned'] as int? ?? 0,
0229 |         byStatus: Map<String, int>.from(json['by_status'] as Map? ?? {}),
0230 |         total: json['total_claims'] as int,
0231 |         processing: json['processing'] as int,
0232 |         reviewRequired: json['review_required'] as int,
0233 |         verified: json['verified'] as int,
0234 |         failed: json['processing_failed'] as int,
0235 |         recent: (json['recent_claims'] as List<dynamic>)
0236 |             .map((item) => ClaimSummary.fromJson(item as Map<String, dynamic>))
0237 |             .toList(),
0238 |       );
0239 | }
0240 |
0241 | // Defines the document confirmation used in this part of the app.
0242 | class DocumentConfirmation {
0243 |   DocumentConfirmation({
0244 |     required this.document,
0245 |     required this.include,
0246 |     required this.amount,
0247 |     required this.currency,
0248 |   });
0249 |   final ClaimDocument document;
0250 |   bool include;
0251 |   double? amount;
0252 |   String currency;
0253 |   bool amountReported = false;
0254 |
0255 |   // Turn the reviewed values into the field names expected by the API.
0256 |   Map<String, dynamic> toJson() => {
0257 |         'id': document.id,
0258 |         'include': include,
0259 |         'amount': amount,
0260 |         'currency': currency,
0261 |       };
0262 | }
0263 |
0264 | // Defines the field correction used in this part of the app.
0265 | class FieldCorrection {
0266 |   const FieldCorrection({
0267 |     required this.id,
0268 |     required this.label,
0269 |     required this.value,
0270 |   });
0271 |   final String id;
0272 |   final String label;
0273 |   final String value;
0274 |   // Turn the reviewed values into the field names expected by the API.
0275 |   Map<String, dynamic> toJson() => {'id': id, 'value': value};
0276 | }
```

## mobile/claimlens_mobile/lib/models/selected_document.dart

15 lines. SHA-256: `c50b1630c14a3fa32c5b43de09a3d2374076a36447662ce612a67ea71ab538c9`.

Symbols: `SelectedDocument`: L6

```dart
0001 | // File purpose: Holds a selected file's name, type, bytes, and size before upload.
0002 |
0003 | import 'dart:typed_data';
0004 |
0005 | // Defines the selected document used in this part of the app.
0006 | class SelectedDocument {
0007 |   const SelectedDocument({
0008 |     required this.name,
0009 |     required this.mimeType,
0010 |     required this.bytes,
0011 |   });
0012 |   final String name;
0013 |   final String mimeType;
0014 |   final Uint8List bytes;
0015 | }
```

## mobile/claimlens_mobile/lib/models/user_profile.dart

50 lines. SHA-256: `07f63b353ee5d78238082872049a4cdb097d211b921700b12dfc28d8e07ebc64`.

Symbols: `UserProfile`: L3

```dart
0001 | // File purpose: Reads the user's identity, role, account status, permissions, and preferences.
0002 |
0003 |    class UserProfile {
0004 |   const UserProfile({
0005 |     required this.id,
0006 |     required this.displayName,
0007 |     required this.role,
0008 |     required this.status,
0009 |     this.email,
0010 |     this.phone = '',
0011 |     this.theme = 'system',
0012 |     this.notificationsEnabled = true,
0013 |     this.emailVerified = false,
0014 |     this.mustChangePassword = false,
0015 |     this.permissions = const [],
0016 |     this.verificationRequired = false,
0017 |   });
0018 |
0019 |   final String id;
0020 |   final String displayName;
0021 |   final String role;
0022 |   final String status;
0023 |   final String? email;
0024 |   final String phone, theme;
0025 |   final bool notificationsEnabled;
0026 |   final bool emailVerified, mustChangePassword;
0027 |   final List<String> permissions;
0028 |   final bool verificationRequired;
0029 |
0030 |   bool get isClient => role == 'client';
0031 |   bool get isAdmin => role == 'administrator';
0032 |   bool get isManager => isAdmin || role == 'supervisor';
0033 |   bool get isFinance =>
0034 |       role == 'finance' || permissions.contains('payments.record');
0035 |
0036 |   factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
0037 |         id: json['id'] as String,
0038 |         displayName: json['display_name'] as String,
0039 |         role: json['role'] as String,
0040 |         status: json['status'] as String,
0041 |         email: json['email'] as String?,
0042 |         phone: json['phone'] as String? ?? '',
0043 |         theme: json['theme'] as String? ?? 'system',
0044 |         notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
0045 |         emailVerified: json['email_verified'] as bool? ?? false,
0046 |         mustChangePassword: json['must_change_password'] as bool? ?? false,
0047 |         permissions: List<String>.from(json['permissions'] as List? ?? []),
0048 |         verificationRequired: json['verification_required'] as bool? ?? false,
0049 |       );
0050 | }
```

## mobile/claimlens_mobile/lib/providers/auth_provider.dart

174 lines. SHA-256: `a53451c7f323e146c81cf29a3393f05d39da4b0dad94238317e112b5ad3a3766`.

Symbols: `AuthProvider`: L13

```dart
0001 | // File purpose: Keeps track of sign-in, the current user, the app lock, and account changes.
0002 |
0003 | import 'package:flutter/foundation.dart';
0004 | import 'package:dio/dio.dart';
0005 |
0006 | import '../models/user_profile.dart';
0007 | import '../services/api_client.dart';
0008 | import '../services/auth_service.dart';
0009 | import '../services/push_service.dart';
0010 | import 'package:local_auth/local_auth.dart';
0011 |
0012 | // Defines the auth provider used in this part of the app.
0013 | class AuthProvider extends ChangeNotifier {
0014 |   AuthProvider(this.client) : service = AuthService(client) {
0015 |     client.onSessionExpired = () {
0016 |       user = null;
0017 |       notifyListeners();
0018 |     };
0019 |   }
0020 |   final ApiClient client;
0021 |   final AuthService service;
0022 |
0023 |   UserProfile? user;
0024 |   bool initialising = true;
0025 |   bool busy = false;
0026 |   String? error;
0027 |
0028 |   bool get authenticated => user != null;
0029 |   bool locked = false;
0030 |   DateTime lastActivity = DateTime.now();
0031 |   // Remember the latest user activity so the idle lock timer can reset.
0032 |   void touch() {
0033 |     if (!locked) lastActivity = DateTime.now();
0034 |   }
0035 |
0036 |   // Hide the signed-in workspace until the user unlocks it.
0037 |   void lock() {
0038 |     if (user != null && !locked) {
0039 |       locked = true;
0040 |       notifyListeners();
0041 |     }
0042 |   }
0043 |
0044 |   // Check the entered password before showing the locked workspace again.
0045 |   Future<void> unlock(String password) async {
0046 |     await client.dio
0047 |         .post<dynamic>('/profile/unlock', data: {'password': password});
0048 |     locked = false;
0049 |     lastActivity = DateTime.now();
0050 |     notifyListeners();
0051 |   }
0052 |
0053 |   // Ask Android to verify the device owner, then recheck the app profile.
0054 |   Future<bool> unlockWithDevice() async {
0055 |     final local = LocalAuthentication();
0056 |     if (!await local.isDeviceSupported()) {
0057 |       throw Exception(
0058 |           'Device authentication is unavailable. Use your password instead.');
0059 |     }
0060 |     if (!await local.authenticate(
0061 |         localizedReason: 'Unlock your ClaimLens workspace',
0062 |         persistAcrossBackgrounding: true)) {
0063 |       return false;
0064 |     }
0065 |     // Device authentication unlocks the local view. Server authorization and
0066 |     // active-account checks still run on every API request.
0067 |     await reloadProfile();
0068 |     locked = false;
0069 |     lastActivity = DateTime.now();
0070 |     notifyListeners();
0071 |     return true;
0072 |   }
0073 |
0074 |   // Reload the saved account, refreshing its session token when requested.
0075 |   Future<void> reloadProfile({bool refreshToken = false}) async {
0076 |     if (refreshToken && !await client.refreshSession()) {
0077 |       throw Exception('Sign in again to refresh your session.');
0078 |     }
0079 |     user = await service.profile();
0080 |     notifyListeners();
0081 |   }
0082 |
0083 |   // Send the changed account details and update the profile shown by the app.
0084 |   Future<void> updateProfile(Map<String, dynamic> values) async {
0085 |     final response =
0086 |         await client.dio.put<Map<String, dynamic>>('/profile', data: values);
0087 |     user = UserProfile.fromJson(response.data!);
0088 |     notifyListeners();
0089 |   }
0090 |
0091 |   // Send the old and new passwords, then save the replacement session.
0092 |   Future<void> changePassword(String current, String password) async {
0093 |     final response = await client.dio.post<Map<String, dynamic>>(
0094 |         '/profile/password',
0095 |         data: {'current_password': current, 'new_password': password});
0096 |     final data = response.data!;
0097 |     await client.saveSession(
0098 |         data['access_token'] as String, data['refresh_token'] as String);
0099 |     user = await service.profile();
0100 |     notifyListeners();
0101 |   }
0102 |
0103 |   // Clear the last account error and refresh the listening screens.
0104 |   void clearError() {
0105 |     error = null;
0106 |     notifyListeners();
0107 |   }
0108 |
0109 |   // Restore a saved session and profile, keeping temporary network errors available for retry.
0110 |   Future<void> initialise() async {
0111 |     initialising = true;
0112 |     error = null;
0113 |     notifyListeners();
0114 |     await client.initialise();
0115 |     if (client.hasSession) {
0116 |       try {
0117 |         user = await service.profile();
0118 |         locked = user?.isClient == false;
0119 |       } catch (exception) {
0120 |         final status =
0121 |             exception is DioException ? exception.response?.statusCode : null;
0122 |         if ([400, 401, 403, 404].contains(status)) {
0123 |           await client.clearSession();
0124 |         }
0125 |         error = readableApiError(exception);
0126 |       }
0127 |     }
0128 |     initialising = false;
0129 |     notifyListeners();
0130 |   }
0131 |
0132 |   // Send the sign-in details and update the account or display the returned error.
0133 |   Future<bool> login(String email, String password) async {
0134 |     busy = true;
0135 |     error = null;
0136 |     notifyListeners();
0137 |     try {
0138 |       user = await service.login(email, password);
0139 |       locked = false;
0140 |       lastActivity = DateTime.now();
0141 |       return true;
0142 |     } catch (exception) {
0143 |       error = readableApiError(exception);
0144 |       return false;
0145 |     } finally {
0146 |       busy = false;
0147 |       notifyListeners();
0148 |     }
0149 |   }
0150 |
0151 |   // Sign out and remove the local session even when the connection fails.
0152 |   Future<void> logout() async {
0153 |     busy = true;
0154 |     notifyListeners();
0155 |     try {
0156 |       await PushService.unregister(client);
0157 |       await service.logout();
0158 |     } catch (_) {/* Local sign-out must work without a connection. */} finally {
0159 |       user = null;
0160 |       locked = false;
0161 |       busy = false;
0162 |       notifyListeners();
0163 |     }
0164 |   }
0165 |
0166 |   // Check the replacement server and reset the account state for that connection.
0167 |   Future<void> changeServer(String value) async {
0168 |     await client.configureServer(value);
0169 |     user = null;
0170 |     locked = false;
0171 |     error = null;
0172 |     notifyListeners();
0173 |   }
0174 | }
```

## mobile/claimlens_mobile/lib/providers/claims_provider.dart

48 lines. SHA-256: `316133b95d8cf9b0dd50876b0282bdd9886448a0f30d24b878443ca7e83a03de`.

Symbols: `ClaimsProvider`: L10

```dart
0001 | // File purpose: Loads dashboard totals and claim lists, including loading and error states.
0002 |
0003 | import 'package:flutter/foundation.dart';
0004 |
0005 | import '../models/claim.dart';
0006 | import '../services/api_client.dart';
0007 | import '../services/claim_service.dart';
0008 |
0009 | // Defines the claims provider used in this part of the app.
0010 | class ClaimsProvider extends ChangeNotifier {
0011 |   ClaimsProvider(ApiClient client) : service = ClaimService(client);
0012 |   final ClaimService service;
0013 |
0014 |   DashboardData? dashboard;
0015 |   List<ClaimSummary> claims = const [];
0016 |   bool busy = false;
0017 |   String? error;
0018 |
0019 |   // Fetch dashboard counts and recent claims, including loading and error states.
0020 |   Future<void> loadDashboard() async {
0021 |     busy = true;
0022 |     error = null;
0023 |     notifyListeners();
0024 |     try {
0025 |       dashboard = await service.dashboard();
0026 |     } catch (exception) {
0027 |       error = readableApiError(exception);
0028 |     } finally {
0029 |       busy = false;
0030 |       notifyListeners();
0031 |     }
0032 |   }
0033 |
0034 |   // Fetch the visible claims using the selected search and status filters.
0035 |   Future<void> loadClaims({String? search, String? status}) async {
0036 |     busy = true;
0037 |     error = null;
0038 |     notifyListeners();
0039 |     try {
0040 |       claims = await service.list(search: search, status: status);
0041 |     } catch (exception) {
0042 |       error = readableApiError(exception);
0043 |     } finally {
0044 |       busy = false;
0045 |       notifyListeners();
0046 |     }
0047 |   }
0048 | }
```

## mobile/claimlens_mobile/lib/screens/app_shell.dart

180 lines. SHA-256: `4286af1f2472a5fe1f4343f286b91c9385474f23cd796e98c8e6a1de89d05039`.

Symbols: `AppShell`: L19; `_AppShellState`: L26

```dart
0001 | // File purpose: Holds the main navigation tabs and refreshes the unread chat count.
0002 |
0003 | import 'dart:async';
0004 | import 'package:flutter/material.dart';
0005 | import '../widgets/claimlens_logo.dart';
0006 | import 'package:provider/provider.dart';
0007 | import '../providers/auth_provider.dart';
0008 | import '../services/workspace_service.dart';
0009 | import 'dashboard_screen.dart';
0010 | import 'history_screen.dart';
0011 | import 'new_claim_screen.dart';
0012 | import 'profile_screen.dart';
0013 | import 'workspace_screens.dart';
0014 | import '../services/push_service.dart';
0015 | import 'claim_details_screen.dart';
0016 | import 'chat_screen.dart';
0017 |
0018 | // Defines the app shell used in this part of the app.
0019 | class AppShell extends StatefulWidget {
0020 |   const AppShell({super.key});
0021 |   @override
0022 |   State<AppShell> createState() => _AppShellState();
0023 | }
0024 |
0025 | // Keeps the changing values and actions for this screen or widget.
0026 | class _AppShellState extends State<AppShell> {
0027 |   int index = 0, unread = 0;
0028 |   Timer? timer;
0029 |   PushService? push;
0030 |   final Map<int, Widget> pages = {};
0031 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0032 |   @override
0033 |   void initState() {
0034 |     super.initState();
0035 |     refreshBadge();
0036 |     push = PushService(context.read<AuthProvider>().client);
0037 |     push!.initialise(onOpen: (reference) {
0038 |       if (mounted) {
0039 |         Navigator.push(
0040 |             context,
0041 |             MaterialPageRoute(
0042 |                 builder: (_) => ClaimDetailsScreen(reference: reference)));
0043 |       }
0044 |     });
0045 |     timer = Timer.periodic(const Duration(seconds: 30), (_) => refreshBadge());
0046 |   }
0047 |
0048 |   // Reload the unread conversation count shown on the chat tab.
0049 |   Future<void> refreshBadge() async {
0050 |     try {
0051 |       final result =
0052 |           await workspaceApi(context).get<List<dynamic>>('/notifications');
0053 |       if (mounted) {
0054 |         setState(
0055 |             () => unread = result.data!.where((r) => r['read'] != true).length);
0056 |       }
0057 |     } catch (_) {/* The notifications page provides errors and retry. */}
0058 |   }
0059 |
0060 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0061 |   @override
0062 |   void dispose() {
0063 |     timer?.cancel();
0064 |     push?.dispose();
0065 |     super.dispose();
0066 |   }
0067 |
0068 |   // Build the visible layout from the current values and connect its user actions.
0069 |   @override
0070 |   Widget build(BuildContext context) {
0071 |     final user = context.watch<AuthProvider>().user!;
0072 |     final client = user.isClient;
0073 |     final chat = canUseChat(user.role);
0074 |     pages.putIfAbsent(
0075 |         index,
0076 |         () => switch (index) {
0077 |               0 => const DashboardScreen(),
0078 |               1 => const HistoryScreen(),
0079 |               2 => client
0080 |                   ? const NotificationsScreen()
0081 |                   : HistoryScreen(reviewOnly: !user.isFinance),
0082 |               3 => client ? const ProfileScreen() : const WorkspaceMenuScreen(),
0083 |               _ => const SizedBox.shrink(),
0084 |             });
0085 |     return Scaffold(
0086 |       appBar: index == 0
0087 |           ? AppBar(
0088 |               title: Row(children: [
0089 |                 const ClaimLensLogo(size: 28),
0090 |                 const SizedBox(width: 10),
0091 |                 const Flexible(
0092 |                     child: Text('ClaimLens',
0093 |                         overflow: TextOverflow.ellipsis,
0094 |                         style: TextStyle(fontWeight: FontWeight.w900)))
0095 |               ]),
0096 |               actions: [
0097 |                   if (MediaQuery.sizeOf(context).width >= 390 &&
0098 |                       MediaQuery.textScalerOf(context).scale(14) < 20)
0099 |                     Tooltip(
0100 |                         message: friendlyLabel(user.role),
0101 |                         child: Chip(
0102 |                             label: Text(
0103 |                                 client ? 'Client' : friendlyLabel(user.role),
0104 |                                 style:
0105 |                                     Theme.of(context).textTheme.labelSmall))),
0106 |                   IconButton(
0107 |                       tooltip: 'Notifications',
0108 |                       icon: Badge(
0109 |                           isLabelVisible:
0110 |                               unread > 0 && user.notificationsEnabled,
0111 |                           label: Text('$unread'),
0112 |                           child: const Icon(Icons.notifications_outlined)),
0113 |                       onPressed: () async {
0114 |                         await Navigator.push(
0115 |                             context,
0116 |                             MaterialPageRoute(
0117 |                                 builder: (_) => const NotificationsScreen()));
0118 |                         await refreshBadge();
0119 |                       })
0120 |                 ])
0121 |           : null,
0122 |       body: IndexedStack(
0123 |           index: index,
0124 |           children: List.generate(
0125 |               chat ? 5 : 4,
0126 |               (i) => i == 4
0127 |                   ? ChatInboxScreen(active: index == 4)
0128 |                   : pages[i] ?? const SizedBox.shrink())),
0129 |       floatingActionButton: client && index < 2
0130 |           ? FloatingActionButton.extended(
0131 |               onPressed: () async {
0132 |                 await Navigator.push(context,
0133 |                     MaterialPageRoute(builder: (_) => const NewClaimScreen()));
0134 |                 if (mounted) {
0135 |                   setState(() {
0136 |                     pages.remove(0);
0137 |                     pages.remove(1);
0138 |                   });
0139 |                 }
0140 |               },
0141 |               icon: const Icon(Icons.add),
0142 |               label: const Text('New claim'))
0143 |           : null,
0144 |       bottomNavigationBar: NavigationBar(
0145 |           selectedIndex: index,
0146 |           onDestinationSelected: (v) => setState(() {
0147 |                 index = v;
0148 |                 pages.remove(v);
0149 |               }),
0150 |           destinations: [
0151 |             const NavigationDestination(
0152 |                 icon: Icon(Icons.space_dashboard_outlined),
0153 |                 selectedIcon: Icon(Icons.space_dashboard),
0154 |                 label: 'Overview'),
0155 |             const NavigationDestination(
0156 |                 icon: Icon(Icons.folder_outlined),
0157 |                 selectedIcon: Icon(Icons.folder),
0158 |                 label: 'Claims'),
0159 |             NavigationDestination(
0160 |                 icon: Icon(client
0161 |                     ? Icons.notifications_outlined
0162 |                     : Icons.fact_check_outlined),
0163 |                 label: client
0164 |                     ? 'Updates'
0165 |                     : user.isFinance
0166 |                         ? 'Payments'
0167 |                         : 'Review'),
0168 |             NavigationDestination(
0169 |                 icon: Icon(
0170 |                     client ? Icons.person_outline : Icons.grid_view_outlined),
0171 |                 label: client ? 'Account' : 'Workspace'),
0172 |             if (chat)
0173 |               const NavigationDestination(
0174 |                   icon: Icon(Icons.chat_bubble_outline),
0175 |                   selectedIcon: Icon(Icons.chat_bubble),
0176 |                   label: 'Chats'),
0177 |           ]),
0178 |     );
0179 |   }
0180 | }
```

## mobile/claimlens_mobile/lib/screens/chat_screen.dart

562 lines. SHA-256: `66ed2360c46f7abf56acf825a364d801daea8c3bfb44b3d8301b917d6c898a07`.

Symbols: `ChatInboxScreen`: L31; `_ChatInboxScreenState`: L39; `ChatThreadScreen`: L233; `_ChatThreadScreenState`: L241

```dart
0001 | // File purpose: Shows the conversation inbox and messages, and lets users send and read replies.
0002 |
0003 | import 'dart:async';
0004 | import 'dart:math';
0005 | import 'package:dio/dio.dart';
0006 | import 'package:flutter/material.dart';
0007 | import 'package:provider/provider.dart';
0008 | import '../providers/auth_provider.dart';
0009 | import '../services/api_client.dart';
0010 | import '../services/workspace_service.dart';
0011 |
0012 | // Check whether this user role can open support chat.
0013 | bool canUseChat(String role) =>
0014 |     ['client', 'administrator', 'supervisor', 'claims_officer'].contains(role);
0015 |
0016 | // Turn a saved message time into a short display label.
0017 | String chatTime(dynamic value) {
0018 |   final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
0019 |   if (date == null) return '';
0020 |   final today = DateTime.now();
0021 |   final time =
0022 |       '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
0023 |   return date.year == today.year &&
0024 |           date.month == today.month &&
0025 |           date.day == today.day
0026 |       ? time
0027 |       : '${date.day}/${date.month}/${date.year} $time';
0028 | }
0029 |
0030 | // Defines the chat inbox screen used in this part of the app.
0031 | class ChatInboxScreen extends StatefulWidget {
0032 |   const ChatInboxScreen({super.key, this.active = true});
0033 |   final bool active;
0034 |   @override
0035 |   State<ChatInboxScreen> createState() => _ChatInboxScreenState();
0036 | }
0037 |
0038 | // Keeps the changing values and actions for this screen or widget.
0039 | class _ChatInboxScreenState extends State<ChatInboxScreen>
0040 |     with WidgetsBindingObserver {
0041 |   final List<Map<String, dynamic>> rows = [];
0042 |   String? cursor, error;
0043 |   bool loading = false, ready = false, creating = false, resumed = true;
0044 |   Timer? timer;
0045 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0046 |   @override
0047 |   void initState() {
0048 |     super.initState();
0049 |     WidgetsBinding.instance.addObserver(this);
0050 |     if (widget.active) load();
0051 |     timer = Timer.periodic(const Duration(seconds: 15), (_) {
0052 |       if (widget.active &&
0053 |           resumed &&
0054 |           ModalRoute.of(context)?.isCurrent == true) {
0055 |         load();
0056 |       }
0057 |     });
0058 |   }
0059 |
0060 |   // Reload or update this view when its parent supplies different input.
0061 |   @override
0062 |   void didUpdateWidget(ChatInboxScreen oldWidget) {
0063 |     super.didUpdateWidget(oldWidget);
0064 |     if (widget.active && !oldWidget.active) load();
0065 |   }
0066 |
0067 |   // React when the app enters or leaves the foreground.
0068 |   @override
0069 |   void didChangeAppLifecycleState(AppLifecycleState state) {
0070 |     resumed = state == AppLifecycleState.resumed;
0071 |     if (resumed && widget.active) load();
0072 |   }
0073 |
0074 |   // Load the requested message or conversation page and update its read state.
0075 |   Future<void> load({bool more = false}) async {
0076 |     if (loading || !mounted || context.read<AuthProvider>().locked) return;
0077 |     setState(() => loading = true);
0078 |     try {
0079 |       final response = await workspaceApi(context).get<Map<String, dynamic>>(
0080 |           '/chat/conversations',
0081 |           queryParameters: {if (more && cursor != null) 'before': cursor});
0082 |       if (!mounted) return;
0083 |       final incoming = (response.data!['conversations'] as List)
0084 |           .map((x) => Map<String, dynamic>.from(x as Map))
0085 |           .toList();
0086 |       setState(() {
0087 |         if (!more) rows.clear();
0088 |         for (final row in incoming) {
0089 |           rows.removeWhere((old) => old['id'] == row['id']);
0090 |           rows.add(row);
0091 |         }
0092 |         cursor = response.data!['next_before'] as String?;
0093 |         error = null;
0094 |         ready = true;
0095 |       });
0096 |     } catch (e) {
0097 |       if (mounted) setState(() => error = readableApiError(e));
0098 |     } finally {
0099 |       if (mounted) setState(() => loading = false);
0100 |     }
0101 |   }
0102 |
0103 |   // Open the selected support conversation.
0104 |   Future<void> open(Map<String, dynamic> row) async {
0105 |     await Navigator.push(context,
0106 |         MaterialPageRoute(builder: (_) => ChatThreadScreen(conversation: row)));
0107 |     if (mounted) await load();
0108 |   }
0109 |
0110 |   // Create or reopen the client support conversation.
0111 |   Future<void> start() async {
0112 |     if (creating) return;
0113 |     setState(() => creating = true);
0114 |     try {
0115 |       final response = await workspaceApi(context).post<Map<String, dynamic>>(
0116 |           '/chat/conversations',
0117 |           data: {'subject': 'Claim questions'});
0118 |       if (mounted) await open(response.data!);
0119 |     } catch (e) {
0120 |       if (mounted) setState(() => error = readableApiError(e));
0121 |     } finally {
0122 |       if (mounted) setState(() => creating = false);
0123 |     }
0124 |   }
0125 |
0126 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0127 |   @override
0128 |   void dispose() {
0129 |     timer?.cancel();
0130 |     WidgetsBinding.instance.removeObserver(this);
0131 |     super.dispose();
0132 |   }
0133 |
0134 |   // Build the visible layout from the current values and connect its user actions.
0135 |   @override
0136 |   Widget build(BuildContext context) {
0137 |     final client = context.watch<AuthProvider>().user!.isClient;
0138 |     return Scaffold(
0139 |       appBar: AppBar(title: const Text('Chats'), actions: [
0140 |         IconButton(
0141 |             tooltip: 'Refresh conversations',
0142 |             onPressed: loading ? null : load,
0143 |             icon: const Icon(Icons.refresh)),
0144 |       ]),
0145 |       body: RefreshIndicator(
0146 |           onRefresh: load,
0147 |           child: ListView(
0148 |             physics: const AlwaysScrollableScrollPhysics(),
0149 |             padding: EdgeInsets.fromLTRB(
0150 |                 16, 12, 16, 100 + MediaQuery.paddingOf(context).bottom),
0151 |             children: [
0152 |               Text(client ? 'Ask your support team' : 'Shared support inbox',
0153 |                   style: Theme.of(context).textTheme.headlineSmall),
0154 |               const SizedBox(height: 8),
0155 |               Text(client
0156 |                   ? 'Only you and the support team can view your conversation. Include your claim reference when asking about a claim.'
0157 |                   : 'Administrators, supervisors and claims officers can follow and reply to client conversations. Every message identifies its author.'),
0158 |               if (loading && !ready)
0159 |                 const Padding(
0160 |                     padding: EdgeInsets.all(24),
0161 |                     child: Center(child: CircularProgressIndicator())),
0162 |               if (error != null) ...[
0163 |                 const SizedBox(height: 12),
0164 |                 Text(error!,
0165 |                     style:
0166 |                         TextStyle(color: Theme.of(context).colorScheme.error)),
0167 |                 TextButton.icon(
0168 |                     onPressed: () => load(),
0169 |                     icon: const Icon(Icons.refresh),
0170 |                     label: const Text('Retry conversations')),
0171 |               ],
0172 |               if (ready && rows.isEmpty)
0173 |                 Padding(
0174 |                     padding: const EdgeInsets.symmetric(vertical: 32),
0175 |                     child: Text(client
0176 |                         ? 'No messages yet. Start a conversation with your support team.'
0177 |                         : 'No client conversations yet. New requests will appear here.')),
0178 |               const SizedBox(height: 12),
0179 |               for (final row in rows)
0180 |                 Card(
0181 |                     child: ListTile(
0182 |                   contentPadding: const EdgeInsets.all(16),
0183 |                   leading: CircleAvatar(
0184 |                       child: Icon(
0185 |                           client ? Icons.support_agent : Icons.person_outline)),
0186 |                   title: Text(client
0187 |                       ? 'ClaimLens support'
0188 |                       : row['client_name']?.toString() ?? 'Client'),
0189 |                   subtitle: Column(
0190 |                       crossAxisAlignment: CrossAxisAlignment.start,
0191 |                       children: [
0192 |                         Text(row['subject']?.toString() ?? 'Claim questions'),
0193 |                         const SizedBox(height: 4),
0194 |                         Text(
0195 |                             row['last_message']?.toString().isNotEmpty == true
0196 |                                 ? '${row['last_sender_name'] ?? ''}: ${row['last_message']}'
0197 |                                 : 'Start the conversation',
0198 |                             maxLines: 2,
0199 |                             overflow: TextOverflow.ellipsis),
0200 |                         Text(chatTime(row['updated_at']),
0201 |                             style: Theme.of(context).textTheme.labelSmall),
0202 |                       ]),
0203 |                   trailing: (row['unread_count'] as num? ?? 0) > 0
0204 |                       ? Badge(
0205 |                           label: Text('${row['unread_count']}'),
0206 |                           child: const Icon(Icons.chat_bubble_outline))
0207 |                       : const Icon(Icons.chevron_right),
0208 |                   onTap: () => open(row),
0209 |                 )),
0210 |               if (cursor != null)
0211 |                 TextButton(
0212 |                     onPressed: loading ? null : () => load(more: true),
0213 |                     child: const Text('Load older conversations')),
0214 |             ],
0215 |           )),
0216 |       floatingActionButton: client
0217 |           ? FloatingActionButton.extended(
0218 |               onPressed: creating ? null : start,
0219 |               icon: creating
0220 |                   ? const SizedBox.square(
0221 |                       dimension: 20,
0222 |                       child: CircularProgressIndicator(strokeWidth: 2))
0223 |                   : const Icon(Icons.chat_outlined),
0224 |               label:
0225 |                   Text(rows.isEmpty ? 'Ask a question' : 'Open support chat'),
0226 |             )
0227 |           : null,
0228 |     );
0229 |   }
0230 | }
0231 |
0232 | // Defines the chat thread screen used in this part of the app.
0233 | class ChatThreadScreen extends StatefulWidget {
0234 |   const ChatThreadScreen({super.key, required this.conversation});
0235 |   final Map<String, dynamic> conversation;
0236 |   @override
0237 |   State<ChatThreadScreen> createState() => _ChatThreadScreenState();
0238 | }
0239 |
0240 | // Keeps the changing values and actions for this screen or widget.
0241 | class _ChatThreadScreenState extends State<ChatThreadScreen>
0242 |     with WidgetsBindingObserver {
0243 |   final input = TextEditingController();
0244 |   final scroll = ScrollController();
0245 |   final List<Map<String, dynamic>> messages = [];
0246 |   Timer? timer;
0247 |   bool loading = false,
0248 |       initial = true,
0249 |       sending = false,
0250 |       older = false,
0251 |       resumed = true;
0252 |   int fetched = 0, read = 0;
0253 |   String? error, pendingText, pendingKey;
0254 |   String? confirmedKey;
0255 |   CancelToken? sendCancel;
0256 |   String get path => '/chat/conversations/${widget.conversation['id']}';
0257 |
0258 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0259 |   @override
0260 |   void initState() {
0261 |     super.initState();
0262 |     WidgetsBinding.instance.addObserver(this);
0263 |     load();
0264 |     timer = Timer.periodic(const Duration(seconds: 5), (_) {
0265 |       if (resumed && ModalRoute.of(context)?.isCurrent == true) load();
0266 |     });
0267 |   }
0268 |
0269 |   // React when the app enters or leaves the foreground.
0270 |   @override
0271 |   void didChangeAppLifecycleState(AppLifecycleState state) {
0272 |     resumed = state == AppLifecycleState.resumed;
0273 |     if (resumed) load();
0274 |   }
0275 |
0276 |   // Combine new and existing messages without keeping duplicate message IDs.
0277 |   void merge(Iterable<Map<String, dynamic>> incoming) {
0278 |     final map = {for (final row in messages) row['id']: row};
0279 |     for (final row in incoming) {
0280 |       map[row['id']] = row;
0281 |     }
0282 |     messages
0283 |       ..clear()
0284 |       ..addAll(map.values);
0285 |     messages
0286 |         .sort((a, b) => (a['sequence'] as num).compareTo(b['sequence'] as num));
0287 |   }
0288 |
0289 |   // Scroll to the latest messages after the screen has finished drawing.
0290 |   void bottom() {
0291 |     WidgetsBinding.instance.addPostFrameCallback((_) {
0292 |       if (mounted && scroll.hasClients && scroll.position.extentAfter > 1) {
0293 |         scroll.jumpTo(scroll.position.maxScrollExtent);
0294 |       }
0295 |     });
0296 |   }
0297 |
0298 |   // Load the requested message or conversation page and update its read state.
0299 |   Future<void> load({bool previous = false}) async {
0300 |     if (loading || !mounted || context.read<AuthProvider>().locked) return;
0301 |     final first = initial;
0302 |     final follow =
0303 |         first || !scroll.hasClients || scroll.position.extentAfter < 120;
0304 |     final oldExtent = scroll.hasClients ? scroll.position.maxScrollExtent : 0.0;
0305 |     final oldOffset = scroll.hasClients ? scroll.offset : 0.0;
0306 |     setState(() => loading = true);
0307 |     bool moreNew = false;
0308 |     try {
0309 |       final api = workspaceApi(context);
0310 |       final result = await api
0311 |           .get<Map<String, dynamic>>('$path/messages', queryParameters: {
0312 |         if (previous && messages.isNotEmpty)
0313 |           'before': messages.first['sequence']
0314 |         else if (!first)
0315 |           'after': fetched,
0316 |       });
0317 |       if (!mounted) return;
0318 |       final incoming = (result.data!['messages'] as List)
0319 |           .map((r) => Map<String, dynamic>.from(r as Map))
0320 |           .toList();
0321 |       setState(() {
0322 |         merge(incoming);
0323 |         for (final message in incoming) {
0324 |           if (pendingKey != null &&
0325 |               message['sender_id'] == context.read<AuthProvider>().user?.id &&
0326 |               message['client_message_id'] == pendingKey) {
0327 |             confirmedKey = pendingKey;
0328 |             if (input.text.trim() == pendingText) input.clear();
0329 |             pendingText = pendingKey = null;
0330 |             sendCancel?.cancel('Message confirmed in conversation');
0331 |           }
0332 |         }
0333 |         if (first || previous) older = result.data!['has_more'] == true;
0334 |         if (!previous && incoming.isNotEmpty) {
0335 |           fetched = (incoming.last['sequence'] as num).toInt();
0336 |         }
0337 |         moreNew = !first && !previous && result.data!['has_more'] == true;
0338 |         initial = false;
0339 |         error = null;
0340 |       });
0341 |       if (previous) {
0342 |         WidgetsBinding.instance.addPostFrameCallback((_) {
0343 |           if (mounted && scroll.hasClients) {
0344 |             scroll.jumpTo(
0345 |                 (oldOffset + scroll.position.maxScrollExtent - oldExtent)
0346 |                     .clamp(0.0, scroll.position.maxScrollExtent));
0347 |           }
0348 |         });
0349 |       } else if (follow && (first || incoming.isNotEmpty)) {
0350 |         bottom();
0351 |       }
0352 |       if (fetched > read &&
0353 |           resumed &&
0354 |           !context.read<AuthProvider>().locked &&
0355 |           ModalRoute.of(context)?.isCurrent == true) {
0356 |         try {
0357 |           await api
0358 |               .post<dynamic>('$path/read', data: {'through_sequence': fetched});
0359 |           read = fetched;
0360 |         } catch (_) {/* Retry read receipt on the next successful poll. */}
0361 |       }
0362 |     } catch (e) {
0363 |       if (mounted) setState(() => error = readableApiError(e));
0364 |     } finally {
0365 |       if (mounted) {
0366 |         setState(() => loading = false);
0367 |         if (moreNew) scheduleMicrotask(() => load());
0368 |       }
0369 |     }
0370 |   }
0371 |
0372 |   // Submit the typed message and keep a readable error if it cannot be sent.
0373 |   Future<void> send() async {
0374 |     final text = input.text.trim();
0375 |     if (sending || text.isEmpty) return;
0376 |     if (text.length > 4000) {
0377 |       setState(() => error = 'Messages can contain up to 4,000 characters.');
0378 |       return;
0379 |     }
0380 |     if (pendingText != text || pendingKey == null) {
0381 |       pendingText = text;
0382 |       final random = Random.secure();
0383 |       pendingKey =
0384 |           List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
0385 |     }
0386 |     setState(() => sending = true);
0387 |     final requestKey = pendingKey!;
0388 |     final cancellation = CancelToken();
0389 |     sendCancel = cancellation;
0390 |     try {
0391 |       final result = await workspaceApi(context).post<Map<String, dynamic>>(
0392 |           '$path/messages',
0393 |           data: {'text': text, 'client_message_id': requestKey},
0394 |           cancelToken: cancellation);
0395 |       if (!mounted) return;
0396 |       setState(() {
0397 |         merge([result.data!]);
0398 |         confirmedKey = requestKey;
0399 |         if (input.text.trim() == text) input.clear();
0400 |         pendingKey = pendingText = null;
0401 |         error = null;
0402 |       });
0403 |       bottom();
0404 |       await load();
0405 |     } catch (e) {
0406 |       if (mounted && confirmedKey != requestKey) {
0407 |         setState(() => error =
0408 |             '${readableApiError(e)} Your message is kept below; tap Send to retry.');
0409 |       }
0410 |     } finally {
0411 |       if (identical(sendCancel, cancellation)) sendCancel = null;
0412 |       if (mounted) setState(() => sending = false);
0413 |     }
0414 |   }
0415 |
0416 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0417 |   @override
0418 |   void dispose() {
0419 |     timer?.cancel();
0420 |     sendCancel?.cancel('Conversation closed');
0421 |     WidgetsBinding.instance.removeObserver(this);
0422 |     input.dispose();
0423 |     scroll.dispose();
0424 |     super.dispose();
0425 |   }
0426 |
0427 |   // Build the visible layout from the current values and connect its user actions.
0428 |   @override
0429 |   Widget build(BuildContext context) {
0430 |     final user = context.watch<AuthProvider>().user!;
0431 |     final colors = Theme.of(context).colorScheme;
0432 |     return Scaffold(
0433 |       appBar: AppBar(
0434 |           title: Text(user.isClient
0435 |               ? 'ClaimLens support'
0436 |               : widget.conversation['client_name']?.toString() ??
0437 |                   'Client chat'),
0438 |           actions: [
0439 |             IconButton(
0440 |                 tooltip: 'Refresh messages',
0441 |                 onPressed: loading ? null : load,
0442 |                 icon: const Icon(Icons.refresh)),
0443 |           ]),
0444 |       body: Column(children: [
0445 |         Padding(
0446 |             padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
0447 |             child: Text(
0448 |                 user.isClient
0449 |                     ? 'Your conversation is shared with administrators, supervisors and claims officers.'
0450 |                     : 'Shared client conversation. Replies show the staff member’s name and role.',
0451 |                 style: Theme.of(context).textTheme.bodySmall)),
0452 |         if (error != null)
0453 |           Material(
0454 |               color: colors.errorContainer,
0455 |               child: Padding(
0456 |                   padding: const EdgeInsets.all(12),
0457 |                   child: Column(children: [
0458 |                     Text(error!,
0459 |                         style: TextStyle(color: colors.onErrorContainer)),
0460 |                     TextButton(
0461 |                         onPressed: () => load(),
0462 |                         child: const Text('Retry messages')),
0463 |                   ]))),
0464 |         Expanded(
0465 |             child: initial && loading
0466 |                 ? const Center(child: CircularProgressIndicator())
0467 |                 : ListView(
0468 |                     controller: scroll,
0469 |                     padding: const EdgeInsets.all(12),
0470 |                     children: [
0471 |                       if (older)
0472 |                         Center(
0473 |                             child: TextButton(
0474 |                                 onPressed:
0475 |                                     loading ? null : () => load(previous: true),
0476 |                                 child: const Text('Load earlier messages'))),
0477 |                       if (!initial && messages.isEmpty)
0478 |                         const Padding(
0479 |                             padding: EdgeInsets.all(24),
0480 |                             child: Text(
0481 |                                 'Ask a question about your claim. Your support team can reply here.')),
0482 |                       for (final message in messages)
0483 |                         Align(
0484 |                           alignment: message['sender_id'] == user.id
0485 |                               ? Alignment.centerRight
0486 |                               : Alignment.centerLeft,
0487 |                           child: Container(
0488 |                             constraints: BoxConstraints(
0489 |                                 maxWidth:
0490 |                                     MediaQuery.sizeOf(context).width * .85),
0491 |                             margin: const EdgeInsets.symmetric(vertical: 5),
0492 |                             padding: const EdgeInsets.all(12),
0493 |                             decoration: BoxDecoration(
0494 |                                 color: message['sender_id'] == user.id
0495 |                                     ? colors.primaryContainer
0496 |                                     : colors.surfaceContainerHighest,
0497 |                                 borderRadius: BorderRadius.circular(16)),
0498 |                             child: Column(
0499 |                                 crossAxisAlignment: CrossAxisAlignment.start,
0500 |                                 children: [
0501 |                                   Text(
0502 |                                       '${message['sender_name']} · ${friendlyLabel(message['sender_role'] as String)}',
0503 |                                       style: Theme.of(context)
0504 |                                           .textTheme
0505 |                                           .labelMedium
0506 |                                           ?.copyWith(
0507 |                                               fontWeight: FontWeight.bold)),
0508 |                                   const SizedBox(height: 5),
0509 |                                   SelectableText(message['text'] as String),
0510 |                                   const SizedBox(height: 5),
0511 |                                   Wrap(
0512 |                                       spacing: 8,
0513 |                                       crossAxisAlignment:
0514 |                                           WrapCrossAlignment.center,
0515 |                                       children: [
0516 |                                         Text(chatTime(message['sent_at']),
0517 |                                             style: Theme.of(context)
0518 |                                                 .textTheme
0519 |                                                 .labelSmall),
0520 |                                         if (message['sender_id'] == user.id)
0521 |                                           const Tooltip(
0522 |                                               message:
0523 |                                                   'Saved to the conversation',
0524 |                                               child:
0525 |                                                   Icon(Icons.check, size: 15)),
0526 |                                       ]),
0527 |                                 ]),
0528 |                           ),
0529 |                         ),
0530 |                     ],
0531 |                   )),
0532 |         SafeArea(
0533 |             top: false,
0534 |             minimum: const EdgeInsets.fromLTRB(12, 8, 12, 12),
0535 |             child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
0536 |               Expanded(
0537 |                   child: TextField(
0538 |                       controller: input,
0539 |                       minLines: 1,
0540 |                       maxLines: 5,
0541 |                       maxLength: 4000,
0542 |                       decoration: InputDecoration(
0543 |                           hintText: user.isClient
0544 |                               ? 'Message your support team'
0545 |                               : 'Reply to the client',
0546 |                           labelText: 'Message',
0547 |                           counterText: ''),
0548 |                       keyboardType: TextInputType.multiline)),
0549 |               const SizedBox(width: 8),
0550 |               IconButton.filled(
0551 |                   tooltip: 'Send message',
0552 |                   onPressed: sending ? null : send,
0553 |                   icon: sending
0554 |                       ? const SizedBox.square(
0555 |                           dimension: 22,
0556 |                           child: CircularProgressIndicator(strokeWidth: 2))
0557 |                       : const Icon(Icons.send)),
0558 |             ])),
0559 |       ]),
0560 |     );
0561 |   }
0562 | }
```

## mobile/claimlens_mobile/lib/screens/claim_details_screen.dart

779 lines. SHA-256: `bdabb036c942d19913e568cfc5ca6c14175c2aa25c9ae08c05bb9ed43b2d988f`.

Symbols: `ClaimDetailsScreen`: L22; `_ClaimDetailsScreenState`: L35; `_ProgressTimeline`: L628; `_Value`: L687; `_DocumentCard`: L720

```dart
0001 | // File purpose: Shows a claim's documents, progress, history, and actions allowed for this user.
0002 |
0003 | import 'dart:async';
0004 | import 'package:flutter/material.dart';
0005 | import 'package:intl/intl.dart';
0006 | import 'package:provider/provider.dart';
0007 |
0008 | import '../models/claim.dart';
0009 | import '../providers/auth_provider.dart';
0010 | import '../providers/claims_provider.dart';
0011 | import '../services/api_client.dart';
0012 | import '../widgets/status_chip.dart';
0013 | import 'extracted_info_screen.dart';
0014 | import 'processing_screen.dart';
0015 | import '../services/workspace_service.dart';
0016 | import '../widgets/workspace_form.dart';
0017 | import 'staff_review_screen.dart';
0018 | import 'information_response_screen.dart';
0019 | import 'document_preview_screen.dart';
0020 |
0021 | // Defines the claim details screen used in this part of the app.
0022 | class ClaimDetailsScreen extends StatefulWidget {
0023 |   const ClaimDetailsScreen({
0024 |     super.key,
0025 |     required this.reference,
0026 |     this.submitted = false,
0027 |   });
0028 |   final String reference;
0029 |   final bool submitted;
0030 |   @override
0031 |   State<ClaimDetailsScreen> createState() => _ClaimDetailsScreenState();
0032 | }
0033 |
0034 | // Keeps the changing values and actions for this screen or widget.
0035 | class _ClaimDetailsScreenState extends State<ClaimDetailsScreen> {
0036 |   ClaimDetails? claim;
0037 |   String? error;
0038 |   bool loading = true;
0039 |   Timer? refreshTimer;
0040 |
0041 |   // Open a form for the claim's editable member, policy, and treatment details.
0042 |   Future<void> editInformation() async {
0043 |     final current = claim!;
0044 |     final saved =
0045 |         await workspaceForm(context, title: 'Claim information', fields: [
0046 |       FormEntry('member_number', 'Member number',
0047 |           value: current.information['member_number']?.toString() ?? '',
0048 |           required: false),
0049 |       FormEntry('policy_number', 'Policy number',
0050 |           value: current.information['policy_number']?.toString() ?? '',
0051 |           required: false),
0052 |       FormEntry('treatment_date', 'Treatment date (YYYY-MM-DD)',
0053 |           value: current.information['treatment_date']?.toString() ?? '',
0054 |           required: false),
0055 |       FormEntry('description', 'Claim description',
0056 |           value: current.information['description']?.toString() ?? '',
0057 |           required: false,
0058 |           lines: 4)
0059 |     ], submit: (v) async {
0060 |       await workspaceApi(context)
0061 |           .put<dynamic>('/claims/${current.reference}/information', data: {
0062 |         ...v,
0063 |         'treatment_date': v['treatment_date'] == '' ? null : v['treatment_date']
0064 |       });
0065 |     });
0066 |     if (saved == true && mounted) await _load();
0067 |   }
0068 |
0069 |   // Ask for an appeal reason and send it for this eligible rejected claim.
0070 |   Future<void> appeal() async {
0071 |     final saved = await workspaceForm(context,
0072 |         title: 'Request a reconsideration',
0073 |         explanation:
0074 |             'Explain why this decision should be reviewed. The review team may ask for additional evidence.',
0075 |         fields: const [
0076 |           FormEntry('reason', 'Reason for appeal (at least 10 characters)',
0077 |               lines: 6)
0078 |         ],
0079 |         button: 'Submit appeal', submit: (v) async {
0080 |       await workspaceApi(context)
0081 |           .post<dynamic>('/claims/${claim!.reference}/appeal', data: v);
0082 |     });
0083 |     if (saved == true && mounted) await _load();
0084 |   }
0085 |
0086 |   // Ask for confirmation before requesting deletion of this draft.
0087 |   Future<void> deleteDraft() async {
0088 |     final yes = await showDialog<bool>(
0089 |         context: context,
0090 |         builder: (c) => AlertDialog(
0091 |                 title: const Text('Delete this draft?'),
0092 |                 content: const Text(
0093 |                     'The draft and its uploaded documents will be removed.'),
0094 |                 actions: [
0095 |                   TextButton(
0096 |                       onPressed: () => Navigator.pop(c, false),
0097 |                       child: const Text('Cancel')),
0098 |                   FilledButton(
0099 |                       onPressed: () => Navigator.pop(c, true),
0100 |                       child: const Text('Delete draft'))
0101 |                 ]));
0102 |     if (yes == true && mounted) {
0103 |       try {
0104 |         await workspaceApi(context)
0105 |             .delete<dynamic>('/claims/${claim!.reference}');
0106 |         if (mounted) Navigator.pop(context);
0107 |       } catch (e) {
0108 |         if (mounted) {
0109 |           ScaffoldMessenger.of(context)
0110 |               .showSnackBar(SnackBar(content: Text(readableApiError(e))));
0111 |         }
0112 |       }
0113 |     }
0114 |   }
0115 |
0116 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0117 |   @override
0118 |   void dispose() {
0119 |     refreshTimer?.cancel();
0120 |     super.dispose();
0121 |   }
0122 |
0123 |   // Collect any required values and send the selected claim workflow action.
0124 |   Future<void> _action(String action) async {
0125 |     final current = claim!;
0126 |     if (action == 'correct') {
0127 |       final saved = await Navigator.push<bool>(context,
0128 |           MaterialPageRoute(builder: (_) => StaffReviewScreen(claim: current)));
0129 |       if (saved == true && mounted) await _load();
0130 |       return;
0131 |     }
0132 |     try {
0133 |       final api = workspaceApi(context);
0134 |       final entries = <FormEntry>[];
0135 |       if (action == 'assign') {
0136 |         final response = await api.get<List<dynamic>>('/workspace/officers');
0137 |         final options = {
0138 |           for (final row in response.data!)
0139 |             row['id'] as String: row['display_name'] as String
0140 |         };
0141 |         if (options.isEmpty) {
0142 |           throw Exception(
0143 |               'Create an active claims officer account in User access first.');
0144 |         }
0145 |         entries.add(FormEntry('assignee', 'Claims officer',
0146 |             value: current.assignedTo ?? '', options: options));
0147 |       }
0148 |       if (action == 'approve') {
0149 |         entries.add(FormEntry(
0150 |             'approved_amount', 'Approved amount (${current.currency})',
0151 |             value: current.claimedAmount?.toStringAsFixed(2) ?? '',
0152 |             numeric: true));
0153 |       }
0154 |       if (action == 'approve' || action == 'reject') {
0155 |         entries.add(const FormEntry(
0156 |             'notes', 'Decision notes (at least 5 characters)',
0157 |             lines: 4));
0158 |       }
0159 |       if (action == 'request-information') {
0160 |         entries.addAll(const [
0161 |           FormEntry('reason', 'Reason for the request'),
0162 |           FormEntry('questions', 'Questions for the client', lines: 4),
0163 |           FormEntry('required_documents', 'Required documents',
0164 |               required: false, lines: 3),
0165 |           FormEntry('response_deadline', 'Response deadline (YYYY-MM-DD)',
0166 |               required: false),
0167 |           FormEntry('internal_note', 'Internal note (staff only)',
0168 |               required: false, lines: 3)
0169 |         ]);
0170 |       }
0171 |       if (action == 'paid') {
0172 |         entries.addAll([
0173 |           const FormEntry('payment_reference', 'Payment reference'),
0174 |           FormEntry('payment_method', 'Payment method',
0175 |               value: 'bank_transfer',
0176 |               options:
0177 |                   labelOptions(['bank_transfer', 'cheque', 'cash', 'other']))
0178 |         ]);
0179 |       }
0180 |       if (!mounted) return;
0181 |       final saved = await workspaceForm(context,
0182 |           title: friendlyLabel(action),
0183 |           fields: entries,
0184 |           explanation: switch (action) {
0185 |             'verify' =>
0186 |               'Confirm that you checked the source documents, patient, provider and payable amounts. This sends the claim for a supervisor decision.',
0187 |             'claim' =>
0188 |               'Assign this claim to yourself and begin reviewing its evidence.',
0189 |             'payment-pending' =>
0190 |               'Mark this approved claim as awaiting payment.',
0191 |             'paid' =>
0192 |               'Confirm that payment has been completed. This records settlement; it does not transfer money.',
0193 |             _ => null
0194 |           },
0195 |           button: action == 'assign'
0196 |               ? 'Save assignment'
0197 |               : friendlyLabel(action), submit: (values) async {
0198 |         final payload = <String, dynamic>{...values};
0199 |         if (payload['response_deadline'] == '') {
0200 |           payload['response_deadline'] = null;
0201 |         }
0202 |         await api.post<dynamic>('/claims/${current.reference}/actions/$action',
0203 |             data: payload);
0204 |       });
0205 |       if (saved == true && mounted) await _load();
0206 |     } catch (exception) {
0207 |       if (mounted) {
0208 |         ScaffoldMessenger.of(context)
0209 |             .showSnackBar(SnackBar(content: Text(readableApiError(exception))));
0210 |       }
0211 |     }
0212 |   }
0213 |
0214 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0215 |   @override
0216 |   void initState() {
0217 |     super.initState();
0218 |     _load();
0219 |   }
0220 |
0221 |   // Reload this claim and its latest document and workflow information.
0222 |   Future<void> _load() async {
0223 |     setState(() {
0224 |       loading = true;
0225 |       error = null;
0226 |     });
0227 |     try {
0228 |       claim = await context.read<ClaimsProvider>().service.details(
0229 |             widget.reference,
0230 |           );
0231 |       refreshTimer?.cancel();
0232 |       if (mounted && claim!.status == 'PROCESSING') {
0233 |         refreshTimer = Timer(const Duration(seconds: 4), _load);
0234 |       }
0235 |     } catch (exception) {
0236 |       error = readableApiError(exception);
0237 |     } finally {
0238 |       if (mounted) setState(() => loading = false);
0239 |     }
0240 |   }
0241 |
0242 |   // Build the visible layout from the current values and connect its user actions.
0243 |   @override
0244 |   Widget build(BuildContext context) {
0245 |     final isClient = context.watch<AuthProvider>().user?.isClient ?? false;
0246 |     return Scaffold(
0247 |       appBar: AppBar(
0248 |         title: Text(widget.reference),
0249 |         actions: [
0250 |           IconButton(
0251 |             onPressed: loading ? null : _load,
0252 |             icon: const Icon(Icons.refresh),
0253 |           ),
0254 |         ],
0255 |       ),
0256 |       body: loading
0257 |           ? const Center(child: CircularProgressIndicator())
0258 |           : claim == null
0259 |               ? Center(
0260 |                   child: Padding(
0261 |                     padding: const EdgeInsets.all(24),
0262 |                     child: Text(error ?? 'Claim not found.'),
0263 |                   ),
0264 |                 )
0265 |               : RefreshIndicator(
0266 |                   onRefresh: _load,
0267 |                   child: ListView(
0268 |                     padding: const EdgeInsets.all(16),
0269 |                     children: [
0270 |                       if (widget.submitted)
0271 |                         Card(
0272 |                           color: Colors.green.shade50,
0273 |                           child: const ListTile(
0274 |                             leading:
0275 |                                 Icon(Icons.check_circle, color: Colors.green),
0276 |                             title: Text('Claim submitted'),
0277 |                             subtitle: Text(
0278 |                               'You can follow its status from this page.',
0279 |                             ),
0280 |                           ),
0281 |                         ),
0282 |                       Wrap(
0283 |                         spacing: 12,
0284 |                         runSpacing: 8,
0285 |                         children: [
0286 |                           Text(
0287 |                             claim!.reference,
0288 |                             style: Theme.of(context)
0289 |                                 .textTheme
0290 |                                 .headlineSmall
0291 |                                 ?.copyWith(fontWeight: FontWeight.w900),
0292 |                           ),
0293 |                           StatusChip(status: claim!.status),
0294 |                         ],
0295 |                       ),
0296 |                       const SizedBox(height: 16),
0297 |                       Card(
0298 |                         child: Padding(
0299 |                           padding: const EdgeInsets.all(16),
0300 |                           child: Column(
0301 |                             children: [
0302 |                               _Value(
0303 |                                 label: 'Patient',
0304 |                                 value: claim!.patientName.isEmpty
0305 |                                     ? 'Awaiting confirmation'
0306 |                                     : claim!.patientName,
0307 |                               ),
0308 |                               _Value(
0309 |                                 label: 'Provider',
0310 |                                 value: claim!.providerName.isEmpty
0311 |                                     ? 'Awaiting confirmation'
0312 |                                     : claim!.providerName,
0313 |                               ),
0314 |                               _Value(
0315 |                                 label: 'Amount',
0316 |                                 value: claim!.claimedAmount == null
0317 |                                     ? 'Awaiting confirmation'
0318 |                                     : '${claim!.currency} ${claim!.claimedAmount!.toStringAsFixed(2)}',
0319 |                               ),
0320 |                               _Value(
0321 |                                 label: 'Client',
0322 |                                 value: claim!.workflow['client_name']
0323 |                                         ?.toString() ??
0324 |                                     'Not available',
0325 |                               ),
0326 |                               _Value(
0327 |                                 label: 'Officer',
0328 |                                 value: claim!.workflow['assigned_officer_name']
0329 |                                         ?.toString() ??
0330 |                                     'Awaiting assignment',
0331 |                               ),
0332 |                               if (claim!.workflow['approved_amount'] != null)
0333 |                                 _Value(
0334 |                                     label: 'Approved',
0335 |                                     value:
0336 |                                         '${claim!.currency} ${claim!.workflow['approved_amount']}'),
0337 |                               if (claim!.workflow['decision_notes'] != null)
0338 |                                 _Value(
0339 |                                     label: 'Decision',
0340 |                                     value: claim!.workflow['decision_notes']
0341 |                                         .toString()),
0342 |                               if (claim!.workflow['paid_at'] != null)
0343 |                                 _Value(
0344 |                                     label: 'Payment reference',
0345 |                                     value: claim!.workflow['payment_reference']
0346 |                                             ?.toString() ??
0347 |                                         'Not recorded'),
0348 |                               if (claim!.workflow['payment_method'] != null)
0349 |                                 _Value(
0350 |                                     label: 'Payment method',
0351 |                                     value: friendlyLabel(claim!
0352 |                                         .workflow['payment_method']
0353 |                                         .toString())),
0354 |                               if (claim!.workflow['paid_at'] != null)
0355 |                                 _Value(
0356 |                                     label: 'Paid',
0357 |                                     value: claim!.workflow['paid_at']
0358 |                                         .toString()
0359 |                                         .substring(0, 10)),
0360 |                               _Value(
0361 |                                 label: 'Created',
0362 |                                 value: DateFormat(
0363 |                                   'dd MMM yyyy, HH:mm',
0364 |                                 ).format(claim!.createdAt.toLocal()),
0365 |                                 last: true,
0366 |                               ),
0367 |                             ],
0368 |                           ),
0369 |                         ),
0370 |                       ),
0371 |                       const SizedBox(height: 16),
0372 |                       _ProgressTimeline(status: claim!.status),
0373 |                       const SizedBox(height: 16),
0374 |                       if (claim!.information.isNotEmpty)
0375 |                         Card(
0376 |                             child: Padding(
0377 |                                 padding: const EdgeInsets.all(16),
0378 |                                 child: Column(
0379 |                                     crossAxisAlignment:
0380 |                                         CrossAxisAlignment.stretch,
0381 |                                     children: [
0382 |                                       Text('Claim information',
0383 |                                           style: Theme.of(context)
0384 |                                               .textTheme
0385 |                                               .titleMedium),
0386 |                                       const SizedBox(height: 10),
0387 |                                       for (final entry
0388 |                                           in claim!.information.entries)
0389 |                                         if (entry.value != null &&
0390 |                                             entry.value.toString().isNotEmpty)
0391 |                                           Padding(
0392 |                                               padding:
0393 |                                                   const EdgeInsets.symmetric(
0394 |                                                       vertical: 6),
0395 |                                               child: Text(
0396 |                                                   '${friendlyLabel(entry.key)}: ${entry.value}'))
0397 |                                     ]))),
0398 |                       const SizedBox(height: 12),
0399 |                       Wrap(spacing: 8, runSpacing: 8, children: [
0400 |                         if (isClient &&
0401 |                             ['UPLOADED', 'PROCESSING_FAILED']
0402 |                                 .contains(claim!.status) &&
0403 |                             claim!.workflow['needs_reconfirmation'] !=
0404 |                                 true) ...[
0405 |                           OutlinedButton.icon(
0406 |                               onPressed: editInformation,
0407 |                               icon: const Icon(Icons.edit_note),
0408 |                               label: const Text('Edit claim information')),
0409 |                           TextButton.icon(
0410 |                               onPressed: deleteDraft,
0411 |                               icon: const Icon(Icons.delete_outline),
0412 |                               label: const Text('Delete draft'))
0413 |                         ],
0414 |                         if (!['UPLOADED', 'PROCESSING', 'PROCESSING_FAILED']
0415 |                             .contains(claim!.status))
0416 |                           OutlinedButton.icon(
0417 |                               onPressed: () => Navigator.push(
0418 |                                   context,
0419 |                                   MaterialPageRoute(
0420 |                                       builder: (_) => DocumentPreviewScreen(
0421 |                                           reference: claim!.reference,
0422 |                                           documentId: 'receipt',
0423 |                                           name: 'Submission receipt'))),
0424 |                               icon: const Icon(Icons.receipt_long_outlined),
0425 |                               label: const Text('Submission receipt')),
0426 |                         if (isClient && claim!.status == 'REJECTED')
0427 |                           OutlinedButton.icon(
0428 |                               onPressed: appeal,
0429 |                               icon: const Icon(Icons.rate_review_outlined),
0430 |                               label: const Text('Request reconsideration')),
0431 |                       ]),
0432 |                       if (!isClient && claim!.availableActions.isNotEmpty) ...[
0433 |                         const SizedBox(height: 24),
0434 |                         Text('Review actions',
0435 |                             style: Theme.of(context).textTheme.titleLarge),
0436 |                         const SizedBox(height: 12),
0437 |                         Wrap(
0438 |                             spacing: 10,
0439 |                             runSpacing: 10,
0440 |                             children: claim!.availableActions
0441 |                                 .where((a) => a != 'respond')
0442 |                                 .map((action) => FilledButton.tonalIcon(
0443 |                                     onPressed: () => _action(action),
0444 |                                     icon: Icon(switch (action) {
0445 |                                       'correct' => Icons.edit_outlined,
0446 |                                       'verify' => Icons.fact_check_outlined,
0447 |                                       'assign' ||
0448 |                                       'claim' =>
0449 |                                         Icons.person_add_alt,
0450 |                                       'approve' => Icons.check_circle_outline,
0451 |                                       'reject' => Icons.cancel_outlined,
0452 |                                       'request-information' =>
0453 |                                         Icons.help_outline,
0454 |                                       _ => Icons.payments_outlined
0455 |                                     }),
0456 |                                     label: Text(action == 'correct'
0457 |                                         ? 'Review & correct'
0458 |                                         : action == 'claim'
0459 |                                             ? 'Assign to me'
0460 |                                             : friendlyLabel(action))))
0461 |                                 .toList()),
0462 |                       ],
0463 |                       for (final info in claim!.informationRequests)
0464 |                         Padding(
0465 |                             padding: const EdgeInsets.only(top: 16),
0466 |                             child: Card(
0467 |                                 child: Padding(
0468 |                                     padding: const EdgeInsets.all(16),
0469 |                                     child: Column(
0470 |                                         crossAxisAlignment:
0471 |                                             CrossAxisAlignment.stretch,
0472 |                                         children: [
0473 |                                           Row(children: [
0474 |                                             const Icon(
0475 |                                                 Icons.question_answer_outlined),
0476 |                                             const SizedBox(width: 10),
0477 |                                             Expanded(
0478 |                                                 child: Text(
0479 |                                                     info['status'] == 'OPEN'
0480 |                                                         ? 'Information needed'
0481 |                                                         : 'Information received',
0482 |                                                     style: Theme.of(context)
0483 |                                                         .textTheme
0484 |                                                         .titleMedium))
0485 |                                           ]),
0486 |                                           const SizedBox(height: 12),
0487 |                                           Text(
0488 |                                               info['reason']?.toString() ?? ''),
0489 |                                           const SizedBox(height: 8),
0490 |                                           Text(info['questions']?.toString() ??
0491 |                                               ''),
0492 |                                           if ((info['required_documents'] ??
0493 |                                                   '') !=
0494 |                                               '')
0495 |                                             Padding(
0496 |                                                 padding: const EdgeInsets.only(
0497 |                                                     top: 8),
0498 |                                                 child: Text(
0499 |                                                     'Requested documents: ${info['required_documents']}')),
0500 |                                           if (info['response_deadline'] != null)
0501 |                                             Text(
0502 |                                                 'Respond by ${info['response_deadline']}'),
0503 |                                           if (!isClient &&
0504 |                                               (info['internal_note'] ?? '') !=
0505 |                                                   '')
0506 |                                             Padding(
0507 |                                                 padding: const EdgeInsets.only(
0508 |                                                     top: 12),
0509 |                                                 child: Text(
0510 |                                                     'Staff note: ${info['internal_note']}')),
0511 |                                           if (info['response_text'] != null)
0512 |                                             Padding(
0513 |                                                 padding: const EdgeInsets.only(
0514 |                                                     top: 12),
0515 |                                                 child: Text(
0516 |                                                     'Client response: ${info['response_text']}')),
0517 |                                           if (isClient &&
0518 |                                               info['status'] == 'OPEN' &&
0519 |                                               claim!.availableActions
0520 |                                                   .contains('respond'))
0521 |                                             Padding(
0522 |                                                 padding: const EdgeInsets.only(
0523 |                                                     top: 12),
0524 |                                                 child: FilledButton.icon(
0525 |                                                     onPressed: () async {
0526 |                                                       final saved = await Navigator.push<
0527 |                                                               bool>(
0528 |                                                           context,
0529 |                                                           MaterialPageRoute(
0530 |                                                               builder: (_) =>
0531 |                                                                   InformationResponseScreen(
0532 |                                                                       reference:
0533 |                                                                           claim!
0534 |                                                                               .reference,
0535 |                                                                       request:
0536 |                                                                           info)));
0537 |                                                       if (saved == true &&
0538 |                                                           mounted) {
0539 |                                                         await _load();
0540 |                                                       }
0541 |                                                     },
0542 |                                                     icon:
0543 |                                                         const Icon(Icons.reply),
0544 |                                                     label: const Text(
0545 |                                                         'Provide information'))),
0546 |                                         ])))),
0547 |                       if (isClient && claim!.status == 'UPLOADED') ...[
0548 |                         const SizedBox(height: 12),
0549 |                         FilledButton.icon(
0550 |                           onPressed: () => Navigator.push(
0551 |                             context,
0552 |                             MaterialPageRoute(
0553 |                               builder: (_) => ExtractedInfoScreen(
0554 |                                   reference: claim!.reference),
0555 |                             ),
0556 |                           ),
0557 |                           icon: const Icon(Icons.fact_check_outlined),
0558 |                           label: const Text('Confirm extracted information'),
0559 |                         ),
0560 |                       ],
0561 |                       if (isClient &&
0562 |                           (claim!.status == 'PROCESSING_FAILED' ||
0563 |                               (claim!.status == 'UPLOADED' &&
0564 |                                   claim!.documents.any(
0565 |                                     (document) =>
0566 |                                         document.extractionStatus == 'FAILED',
0567 |                                   )))) ...[
0568 |                         const SizedBox(height: 12),
0569 |                         FilledButton.icon(
0570 |                           onPressed: () => Navigator.pushReplacement(
0571 |                             context,
0572 |                             MaterialPageRoute(
0573 |                               builder: (_) =>
0574 |                                   ProcessingScreen(reference: claim!.reference),
0575 |                             ),
0576 |                           ),
0577 |                           icon: const Icon(Icons.refresh),
0578 |                           label: const Text('Retry processing'),
0579 |                         ),
0580 |                       ],
0581 |                       const SizedBox(height: 24),
0582 |                       Text(
0583 |                         'Documents (${claim!.documents.length})',
0584 |                         style: Theme.of(context).textTheme.titleLarge?.copyWith(
0585 |                               fontWeight: FontWeight.w800,
0586 |                             ),
0587 |                       ),
0588 |                       const SizedBox(height: 10),
0589 |                       ...claim!.documents.map(
0590 |                         (document) => _DocumentCard(
0591 |                             document: document, reference: claim!.reference),
0592 |                       ),
0593 |                       const SizedBox(height: 24),
0594 |                       Text(
0595 |                         'Audit history',
0596 |                         style: Theme.of(context).textTheme.titleLarge?.copyWith(
0597 |                               fontWeight: FontWeight.w800,
0598 |                             ),
0599 |                       ),
0600 |                       const SizedBox(height: 10),
0601 |                       if (claim!.auditEvents.isEmpty)
0602 |                         const Text('No audit events are available.'),
0603 |                       ...claim!.auditEvents.map(
0604 |                         (event) => ListTile(
0605 |                           contentPadding: EdgeInsets.zero,
0606 |                           leading: const Icon(Icons.circle, size: 10),
0607 |                           title: Text(
0608 |                             (event['event_type'] as String)
0609 |                                 .replaceAll('_', ' '),
0610 |                           ),
0611 |                           subtitle: Text(
0612 |                             DateFormat('dd MMM yyyy, HH:mm').format(
0613 |                               DateTime.parse(
0614 |                                 event['created_at'] as String,
0615 |                               ).toLocal(),
0616 |                             ),
0617 |                           ),
0618 |                         ),
0619 |                       ),
0620 |                     ],
0621 |                   ),
0622 |                 ),
0623 |     );
0624 |   }
0625 | }
0626 |
0627 | // Defines the progress timeline used in this part of the app.
0628 | class _ProgressTimeline extends StatelessWidget {
0629 |   const _ProgressTimeline({required this.status});
0630 |   final String status;
0631 |   // Build the visible layout from the current values and connect its user actions.
0632 |   @override
0633 |   Widget build(BuildContext context) {
0634 |     final stage = switch (status) {
0635 |       'UPLOADED' || 'PROCESSING' || 'PROCESSING_FAILED' => 0,
0636 |       'REVIEW_REQUIRED' ||
0637 |       'INFORMATION_REQUIRED' ||
0638 |       'INFORMATION_RECEIVED' =>
0639 |         1,
0640 |       'VERIFIED' => 2,
0641 |       'APPROVED' || 'PAYMENT_PENDING' || 'REJECTED' => 3,
0642 |       'PAID' => 4,
0643 |       _ => 0
0644 |     };
0645 |     return Card(
0646 |         child: Padding(
0647 |             padding: const EdgeInsets.all(16),
0648 |             child: Column(
0649 |                 crossAxisAlignment: CrossAxisAlignment.stretch,
0650 |                 children: [
0651 |                   Text('Claim progress',
0652 |                       style: Theme.of(context).textTheme.titleMedium),
0653 |                   const SizedBox(height: 14),
0654 |                   for (final (index, label) in [
0655 |                     'Documents uploaded',
0656 |                     'Evidence review',
0657 |                     'Verified',
0658 |                     status == 'REJECTED' ? 'Rejected' : 'Decision',
0659 |                     'Payment completed'
0660 |                   ].indexed)
0661 |                     Padding(
0662 |                         padding: const EdgeInsets.symmetric(vertical: 5),
0663 |                         child: Row(children: [
0664 |                           Icon(
0665 |                               index < stage || status == 'PAID'
0666 |                                   ? Icons.check_circle
0667 |                                   : index == stage
0668 |                                       ? Icons.radio_button_checked
0669 |                                       : Icons.radio_button_unchecked,
0670 |                               size: 20,
0671 |                               color: index <= stage
0672 |                                   ? Theme.of(context).colorScheme.primary
0673 |                                   : Theme.of(context).colorScheme.outline),
0674 |                           const SizedBox(width: 12),
0675 |                           Expanded(
0676 |                               child: Text(label,
0677 |                                   style: TextStyle(
0678 |                                       fontWeight: index == stage
0679 |                                           ? FontWeight.bold
0680 |                                           : FontWeight.normal)))
0681 |                         ]))
0682 |                 ])));
0683 |   }
0684 | }
0685 |
0686 | // Defines the value used in this part of the app.
0687 | class _Value extends StatelessWidget {
0688 |   const _Value({required this.label, required this.value, this.last = false});
0689 |   final String label;
0690 |   final String value;
0691 |   final bool last;
0692 |   // Build the visible layout from the current values and connect its user actions.
0693 |   @override
0694 |   Widget build(BuildContext context) => Container(
0695 |         padding: const EdgeInsets.symmetric(vertical: 10),
0696 |         decoration: BoxDecoration(
0697 |           border: last
0698 |               ? null
0699 |               : Border(bottom: BorderSide(color: Colors.grey.shade200)),
0700 |         ),
0701 |         child: Row(
0702 |           crossAxisAlignment: CrossAxisAlignment.start,
0703 |           children: [
0704 |             SizedBox(
0705 |               width: 90,
0706 |               child: Text(label, style: TextStyle(color: Colors.grey.shade700)),
0707 |             ),
0708 |             Expanded(
0709 |               child: Text(
0710 |                 value,
0711 |                 style: const TextStyle(fontWeight: FontWeight.w700),
0712 |               ),
0713 |             ),
0714 |           ],
0715 |         ),
0716 |       );
0717 | }
0718 |
0719 | // Defines the document card used in this part of the app.
0720 | class _DocumentCard extends StatelessWidget {
0721 |   const _DocumentCard({required this.document, required this.reference});
0722 |   final ClaimDocument document;
0723 |   final String reference;
0724 |   // Build the visible layout from the current values and connect its user actions.
0725 |   @override
0726 |   Widget build(BuildContext context) => Card(
0727 |         margin: const EdgeInsets.only(bottom: 10),
0728 |         child: ExpansionTile(
0729 |           leading: const Icon(Icons.description_outlined),
0730 |           title: Text(
0731 |             document.originalName,
0732 |             maxLines: 2,
0733 |             overflow: TextOverflow.ellipsis,
0734 |           ),
0735 |           subtitle: Text(
0736 |             '${document.documentType.replaceAll('_', ' ')} · ${document.extractionStatus.replaceAll('_', ' ')}',
0737 |           ),
0738 |           childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
0739 |           children: [
0740 |             if (document.signedUrl != null)
0741 |               Align(
0742 |                 alignment: Alignment.centerLeft,
0743 |                 child: TextButton.icon(
0744 |                   onPressed: () => Navigator.push(
0745 |                       context,
0746 |                       MaterialPageRoute(
0747 |                           builder: (_) => DocumentPreviewScreen(
0748 |                               reference: reference,
0749 |                               documentId: document.id,
0750 |                               name: document.originalName))),
0751 |                   icon: const Icon(Icons.open_in_new),
0752 |                   label: const Text('View source document'),
0753 |                 ),
0754 |               ),
0755 |             if (document.extractionNotes != null)
0756 |               Align(
0757 |                 alignment: Alignment.centerLeft,
0758 |                 child: Text(
0759 |                   document.extractionNotes!,
0760 |                   style: TextStyle(color: Theme.of(context).colorScheme.error),
0761 |                 ),
0762 |               ),
0763 |             if (document.fields.isEmpty)
0764 |               const Align(
0765 |                 alignment: Alignment.centerLeft,
0766 |                 child: Text('No fields were extracted from this document.'),
0767 |               ),
0768 |             ...document.fields.map(
0769 |               (field) => ListTile(
0770 |                 contentPadding: EdgeInsets.zero,
0771 |                 title: Text(field.fieldName.replaceAll('_', ' ')),
0772 |                 subtitle: Text(field.normalizedValue),
0773 |                 trailing: Text('${(field.confidence * 100).round()}%'),
0774 |               ),
0775 |             ),
0776 |           ],
0777 |         ),
0778 |       );
0779 | }
```

## mobile/claimlens_mobile/lib/screens/claim_review_screen.dart

200 lines. SHA-256: `487d193eeebc3e9c2d3626d1d06c99e9cc66fb24400d88dd7b976c5d2ce10e33`.

Symbols: `ClaimReviewScreen`: L12; `_ClaimReviewScreenState`: L31

```dart
0001 | // File purpose: Shows the final names, included documents, and total before submitting a claim.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 |
0006 | import '../models/claim.dart';
0007 | import '../providers/claims_provider.dart';
0008 | import '../services/api_client.dart';
0009 | import 'claim_details_screen.dart';
0010 |
0011 | // Defines the claim review screen used in this part of the app.
0012 | class ClaimReviewScreen extends StatefulWidget {
0013 |   const ClaimReviewScreen({
0014 |     super.key,
0015 |     required this.reference,
0016 |     required this.patientName,
0017 |     required this.providerName,
0018 |     required this.documents,
0019 |     required this.fields,
0020 |   });
0021 |   final String reference;
0022 |   final String patientName;
0023 |   final String providerName;
0024 |   final List<DocumentConfirmation> documents;
0025 |   final List<FieldCorrection> fields;
0026 |   @override
0027 |   State<ClaimReviewScreen> createState() => _ClaimReviewScreenState();
0028 | }
0029 |
0030 | // Keeps the changing values and actions for this screen or widget.
0031 | class _ClaimReviewScreenState extends State<ClaimReviewScreen> {
0032 |   bool busy = false;
0033 |   String? error;
0034 |
0035 |   double get total => widget.documents
0036 |       .where((item) => item.include)
0037 |       .fold(0, (sum, item) => sum + (item.amount ?? 0));
0038 |   String get currency =>
0039 |       widget.documents.firstWhere((item) => item.include).currency;
0040 |
0041 |   // Send the checked claim for staff review and show its submitted reference.
0042 |   Future<void> _submit() async {
0043 |     setState(() {
0044 |       busy = true;
0045 |       error = null;
0046 |     });
0047 |     try {
0048 |       await context.read<ClaimsProvider>().service.confirm(
0049 |             widget.reference,
0050 |             widget.patientName,
0051 |             widget.providerName,
0052 |             widget.documents,
0053 |             widget.fields,
0054 |           );
0055 |       if (!mounted) return;
0056 |       context.read<ClaimsProvider>().loadDashboard();
0057 |       Navigator.pushAndRemoveUntil(
0058 |         context,
0059 |         MaterialPageRoute(
0060 |           builder: (_) =>
0061 |               ClaimDetailsScreen(reference: widget.reference, submitted: true),
0062 |         ),
0063 |         (route) => route.isFirst,
0064 |       );
0065 |     } catch (exception) {
0066 |       if (mounted) setState(() => error = readableApiError(exception));
0067 |     } finally {
0068 |       if (mounted) setState(() => busy = false);
0069 |     }
0070 |   }
0071 |
0072 |   // Build the visible layout from the current values and connect its user actions.
0073 |   @override
0074 |   Widget build(BuildContext context) => Scaffold(
0075 |         appBar: AppBar(title: const Text('Review and submit')),
0076 |         body: ListView(
0077 |           padding: EdgeInsets.fromLTRB(
0078 |               16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
0079 |           children: [
0080 |             Text(
0081 |               widget.reference,
0082 |               style: Theme.of(
0083 |                 context,
0084 |               ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
0085 |             ),
0086 |             const SizedBox(height: 16),
0087 |             Card(
0088 |               child: Padding(
0089 |                 padding: const EdgeInsets.all(16),
0090 |                 child: Column(
0091 |                   children: [
0092 |                     ListTile(
0093 |                       contentPadding: EdgeInsets.zero,
0094 |                       title: const Text('Patient'),
0095 |                       subtitle: Text(widget.patientName),
0096 |                     ),
0097 |                     ListTile(
0098 |                       contentPadding: EdgeInsets.zero,
0099 |                       title: const Text('Provider'),
0100 |                       subtitle: Text(widget.providerName),
0101 |                     ),
0102 |                   ],
0103 |                 ),
0104 |               ),
0105 |             ),
0106 |             const SizedBox(height: 16),
0107 |             ...widget.documents.map(
0108 |               (item) => ListTile(
0109 |                 leading: Icon(
0110 |                   item.include
0111 |                       ? Icons.check_circle
0112 |                       : Icons.remove_circle_outline,
0113 |                   color: item.include ? Colors.green : Colors.grey,
0114 |                 ),
0115 |                 title: Text(item.document.originalName),
0116 |                 subtitle: Text(
0117 |                   item.include
0118 |                       ? '${item.currency} ${item.amount!.toStringAsFixed(2)}'
0119 |                       : 'Not included in total',
0120 |                 ),
0121 |               ),
0122 |             ),
0123 |             if (widget.fields.isNotEmpty) ...[
0124 |               const Divider(height: 24),
0125 |               Text(
0126 |                 'Other extracted information',
0127 |                 style: Theme.of(
0128 |                   context,
0129 |                 ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
0130 |               ),
0131 |               ...widget.fields.map(
0132 |                 (field) => ListTile(
0133 |                   contentPadding: EdgeInsets.zero,
0134 |                   title: Text(field.label),
0135 |                   subtitle: Text(field.value),
0136 |                 ),
0137 |               ),
0138 |             ],
0139 |             const Divider(height: 32),
0140 |             Wrap(
0141 |               alignment: WrapAlignment.spaceBetween,
0142 |               spacing: 16,
0143 |               runSpacing: 8,
0144 |               children: [
0145 |                 Text('Claim total',
0146 |                     style: Theme.of(context).textTheme.titleLarge),
0147 |                 Text(
0148 |                   '$currency ${total.toStringAsFixed(2)}',
0149 |                   style: Theme.of(
0150 |                     context,
0151 |                   )
0152 |                       .textTheme
0153 |                       .headlineSmall
0154 |                       ?.copyWith(fontWeight: FontWeight.w900),
0155 |                 ),
0156 |               ],
0157 |             ),
0158 |             const SizedBox(height: 12),
0159 |             const Text(
0160 |               'By submitting, you send the OCR results and any corrections as a proposal. A claims officer will compare them with your source documents and verify the correct amount before a decision.',
0161 |             ),
0162 |             if (error != null)
0163 |               Padding(
0164 |                 padding: const EdgeInsets.only(top: 12),
0165 |                 child: Text(
0166 |                   error!,
0167 |                   style: TextStyle(color: Theme.of(context).colorScheme.error),
0168 |                 ),
0169 |               ),
0170 |             const SizedBox(height: 20),
0171 |             OutlinedButton.icon(
0172 |               onPressed: busy ? null : () => Navigator.pop(context),
0173 |               icon: const Icon(Icons.edit_outlined),
0174 |               label: const Text('Go back and edit'),
0175 |             ),
0176 |             const SizedBox(height: 8),
0177 |             TextButton(
0178 |               onPressed: busy
0179 |                   ? null
0180 |                   : () => Navigator.popUntil(context, (route) => route.isFirst),
0181 |               child: const Text('Cancel for now and keep as draft'),
0182 |             ),
0183 |             const SizedBox(height: 8),
0184 |             FilledButton.icon(
0185 |               onPressed: busy ? null : _submit,
0186 |               icon: busy
0187 |                   ? const SizedBox.square(
0188 |                       dimension: 18,
0189 |                       child: CircularProgressIndicator(strokeWidth: 2),
0190 |                     )
0191 |                   : const Icon(Icons.send),
0192 |               label: const Padding(
0193 |                 padding: EdgeInsets.symmetric(vertical: 14),
0194 |                 child: Text('Confirm and submit claim'),
0195 |               ),
0196 |             ),
0197 |           ],
0198 |         ),
0199 |       );
0200 | }
```

## mobile/claimlens_mobile/lib/screens/dashboard_screen.dart

292 lines. SHA-256: `46275af521393a0f30afb5c3ff1ae14f33e3ddc57890e1274371ae69e15398ac`.

Symbols: `DashboardScreen`: L15; `_DashboardScreenState`: L22

```dart
0001 | // File purpose: Shows claim totals and shortcuts suited to the signed-in user's role.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 | import '../providers/auth_provider.dart';
0006 | import '../providers/claims_provider.dart';
0007 | import '../services/workspace_service.dart';
0008 | import '../widgets/claim_card.dart';
0009 | import 'history_screen.dart';
0010 | import 'help_screen.dart';
0011 | import 'new_claim_screen.dart';
0012 | import 'workspace_screens.dart';
0013 |
0014 | // Defines the dashboard screen used in this part of the app.
0015 | class DashboardScreen extends StatefulWidget {
0016 |   const DashboardScreen({super.key});
0017 |   @override
0018 |   State<DashboardScreen> createState() => _DashboardScreenState();
0019 | }
0020 |
0021 | // Keeps the changing values and actions for this screen or widget.
0022 | class _DashboardScreenState extends State<DashboardScreen> {
0023 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0024 |   @override
0025 |   void initState() {
0026 |     super.initState();
0027 |     WidgetsBinding.instance.addPostFrameCallback(
0028 |         (_) => context.read<ClaimsProvider>().loadDashboard());
0029 |   }
0030 |
0031 |   void open(Widget screen) =>
0032 |       Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
0033 |   // Build the visible layout from the current values and connect its user actions.
0034 |   @override
0035 |   Widget build(BuildContext context) {
0036 |     final provider = context.watch<ClaimsProvider>();
0037 |     final user = context.watch<AuthProvider>().user!;
0038 |     final data = provider.dashboard;
0039 |     final needed = user.isClient
0040 |         ? (data?.byStatus['INFORMATION_REQUIRED'] ?? 0) +
0041 |             (data?.byStatus['UPLOADED'] ?? 0) +
0042 |             (data?.failed ?? 0)
0043 |         : user.isFinance
0044 |             ? (data?.byStatus['PAYMENT_PENDING'] ?? 0)
0045 |             : user.isAdmin
0046 |                 ? data?.unassigned ?? 0
0047 |                 : (data?.reviewRequired ?? 0) +
0048 |                     (data?.byStatus['INFORMATION_RECEIVED'] ?? 0);
0049 |     final metrics = <(String, int, IconData, String?)>[
0050 |       ('All claims', data?.total ?? 0, Icons.folder_copy_outlined, null),
0051 |       (
0052 |         user.isClient
0053 |             ? 'Action needed'
0054 |             : user.isAdmin
0055 |                 ? 'Unassigned'
0056 |                 : user.isFinance
0057 |                     ? 'Awaiting payment'
0058 |                     : 'Needs review',
0059 |         needed,
0060 |         Icons.pending_actions_outlined,
0061 |         user.isClient
0062 |             ? 'INFORMATION_REQUIRED'
0063 |             : user.isFinance
0064 |                 ? 'PAYMENT_PENDING'
0065 |                 : 'REVIEW_REQUIRED'
0066 |       ),
0067 |       ('Processing', data?.processing ?? 0, Icons.sync_outlined, 'PROCESSING'),
0068 |       (
0069 |         user.isClient || user.isFinance ? 'Paid claims' : 'Awaiting decision',
0070 |         user.isClient || user.isFinance
0071 |             ? data?.byStatus['PAID'] ?? 0
0072 |             : data?.verified ?? 0,
0073 |         Icons.task_alt,
0074 |         user.isClient || user.isFinance ? 'PAID' : 'VERIFIED'
0075 |       ),
0076 |     ];
0077 |     return Scaffold(
0078 |         body: RefreshIndicator(
0079 |             onRefresh: provider.loadDashboard,
0080 |             child: ListView(
0081 |                 physics: const AlwaysScrollableScrollPhysics(),
0082 |                 padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
0083 |                 children: [
0084 |                   Row(children: [
0085 |                     Expanded(
0086 |                         child: Column(
0087 |                             crossAxisAlignment: CrossAxisAlignment.start,
0088 |                             children: [
0089 |                           Text('Hello, ${user.displayName.split(' ').first}',
0090 |                               style: Theme.of(context)
0091 |                                   .textTheme
0092 |                                   .headlineSmall
0093 |                                   ?.copyWith(fontWeight: FontWeight.w800)),
0094 |                           const SizedBox(height: 4),
0095 |                           Text(user.isClient
0096 |                               ? 'Let’s take care of your claims.'
0097 |                               : '${friendlyLabel(user.role)} workspace')
0098 |                         ])),
0099 |                     IconButton(
0100 |                         tooltip: 'Refresh overview',
0101 |                         onPressed:
0102 |                             provider.busy ? null : provider.loadDashboard,
0103 |                         icon: const Icon(Icons.refresh))
0104 |                   ]),
0105 |                   const SizedBox(height: 22),
0106 |                   Container(
0107 |                       decoration: BoxDecoration(
0108 |                           gradient: const LinearGradient(
0109 |                               colors: [Color(0xff006773), Color(0xff129293)],
0110 |                               begin: Alignment.topLeft,
0111 |                               end: Alignment.bottomRight),
0112 |                           borderRadius: BorderRadius.circular(24)),
0113 |                       padding: const EdgeInsets.all(24),
0114 |                       child: Column(
0115 |                           crossAxisAlignment: CrossAxisAlignment.start,
0116 |                           children: [
0117 |                             const Icon(Icons.health_and_safety_outlined,
0118 |                                 size: 38, color: Colors.white),
0119 |                             const SizedBox(height: 14),
0120 |                             Text(
0121 |                                 user.isClient
0122 |                                     ? 'A clearer path to your claim'
0123 |                                     : user.isAdmin
0124 |                                         ? 'A well-managed workspace'
0125 |                                         : user.isFinance
0126 |                                             ? 'Track every settlement'
0127 |                                             : 'Give every claim a clear next step',
0128 |                                 style: Theme.of(context)
0129 |                                     .textTheme
0130 |                                     .headlineSmall
0131 |                                     ?.copyWith(
0132 |                                         color: Colors.white,
0133 |                                         fontWeight: FontWeight.w800)),
0134 |                             const SizedBox(height: 10),
0135 |                             Text(
0136 |                                 user.isClient
0137 |                                     ? 'Upload your evidence, check the details and follow every stage.'
0138 |                                     : user.isAdmin
0139 |                                         ? 'Manage people, permissions and claim operations in one place.'
0140 |                                         : user.isFinance
0141 |                                             ? 'Confirm approved amounts and record payment references.'
0142 |                                             : 'Review evidence, ask for information and record a considered decision.',
0143 |                                 style: const TextStyle(
0144 |                                     color: Colors.white, height: 1.5)),
0145 |                             const SizedBox(height: 20),
0146 |                             FilledButton.icon(
0147 |                                 style: FilledButton.styleFrom(
0148 |                                     backgroundColor: Colors.white,
0149 |                                     foregroundColor: const Color(0xff006773)),
0150 |                                 onPressed: () => open(user.isClient
0151 |                                     ? const NewClaimScreen()
0152 |                                     : user.isAdmin
0153 |                                         ? const UsersScreen()
0154 |                                         : HistoryScreen(
0155 |                                             reviewOnly: !user.isFinance,
0156 |                                             initialStatus: user.isFinance
0157 |                                                 ? 'PAYMENT_PENDING'
0158 |                                                 : null)),
0159 |                                 icon: Icon(user.isClient
0160 |                                     ? Icons.add
0161 |                                     : user.isAdmin
0162 |                                         ? Icons.manage_accounts_outlined
0163 |                                         : Icons.arrow_forward),
0164 |                                 label: Text(user.isClient
0165 |                                     ? 'Start a new claim'
0166 |                                     : user.isAdmin
0167 |                                         ? 'Manage user access'
0168 |                                         : user.isFinance
0169 |                                             ? 'Open payments'
0170 |                                             : 'Open review queue'))
0171 |                           ])),
0172 |                   const SizedBox(height: 22),
0173 |                   if (provider.error != null)
0174 |                     Card(
0175 |                         color: Theme.of(context).colorScheme.errorContainer,
0176 |                         child: Padding(
0177 |                             padding: const EdgeInsets.all(16),
0178 |                             child: Column(children: [
0179 |                               Text(provider.error!),
0180 |                               TextButton(
0181 |                                   onPressed: provider.loadDashboard,
0182 |                                   child: const Text('Try again'))
0183 |                             ]))),
0184 |                   if (provider.busy && data == null)
0185 |                     const LinearProgressIndicator(),
0186 |                   if (data != null) ...[
0187 |                     LayoutBuilder(builder: (context, box) {
0188 |                       final single = box.maxWidth < 300 ||
0189 |                           MediaQuery.textScalerOf(context).scale(16) > 24;
0190 |                       final width =
0191 |                           single ? box.maxWidth : (box.maxWidth - 12) / 2;
0192 |                       return Wrap(
0193 |                           spacing: 12,
0194 |                           runSpacing: 12,
0195 |                           children: metrics
0196 |                               .map((m) => SizedBox(
0197 |                                   width: width,
0198 |                                   child: Card(
0199 |                                       clipBehavior: Clip.antiAlias,
0200 |                                       child: InkWell(
0201 |                                           onTap: () => open(HistoryScreen(
0202 |                                               initialStatus: m.$4)),
0203 |                                           child: Padding(
0204 |                                               padding: const EdgeInsets.all(18),
0205 |                                               child: Column(
0206 |                                                   crossAxisAlignment:
0207 |                                                       CrossAxisAlignment.start,
0208 |                                                   children: [
0209 |                                                     Icon(m.$3,
0210 |                                                         color: Theme.of(context)
0211 |                                                             .colorScheme
0212 |                                                             .primary),
0213 |                                                     const SizedBox(height: 14),
0214 |                                                     Text('${m.$2}',
0215 |                                                         style: Theme.of(context)
0216 |                                                             .textTheme
0217 |                                                             .headlineMedium
0218 |                                                             ?.copyWith(
0219 |                                                                 fontWeight:
0220 |                                                                     FontWeight
0221 |                                                                         .w800)),
0222 |                                                     const SizedBox(height: 4),
0223 |                                                     Text(m.$1)
0224 |                                                   ]))))))
0225 |                               .toList());
0226 |                     }),
0227 |                     const SizedBox(height: 20),
0228 |                     Wrap(spacing: 8, runSpacing: 8, children: [
0229 |                       if (user.isClient)
0230 |                         ActionChip(
0231 |                             avatar: const Icon(Icons.drafts_outlined),
0232 |                             label: const Text('Saved drafts'),
0233 |                             onPressed: () => open(const HistoryScreen(
0234 |                                 initialStatus: 'UPLOADED'))),
0235 |                       ActionChip(
0236 |                           avatar: const Icon(Icons.help_outline),
0237 |                           label: const Text('Help & document checklist'),
0238 |                           onPressed: () => open(const HelpScreen())),
0239 |                       if (!user.isClient)
0240 |                         ActionChip(
0241 |                             avatar: const Icon(Icons.bar_chart),
0242 |                             label: const Text('Analytics'),
0243 |                             onPressed: () => open(const AnalyticsScreen()))
0244 |                     ]),
0245 |                     const SizedBox(height: 24),
0246 |                     Text('Action needed',
0247 |                         style: Theme.of(context)
0248 |                             .textTheme
0249 |                             .titleLarge
0250 |                             ?.copyWith(fontWeight: FontWeight.w800)),
0251 |                     const SizedBox(height: 12),
0252 |                     if (data.actionRequired.isEmpty)
0253 |                       const Card(
0254 |                           child: Padding(
0255 |                               padding: EdgeInsets.all(20),
0256 |                               child: Row(children: [
0257 |                                 Icon(Icons.check_circle_outline,
0258 |                                     color: Color(0xff087f8c)),
0259 |                                 SizedBox(width: 12),
0260 |                                 Expanded(
0261 |                                     child: Text(
0262 |                                         'You’re up to date. We’ll show anything that needs your attention here.'))
0263 |                               ]))),
0264 |                     ...data.actionRequired.map((claim) => Padding(
0265 |                         padding: const EdgeInsets.only(bottom: 12),
0266 |                         child: ClaimCard(claim: claim))),
0267 |                     const SizedBox(height: 24),
0268 |                     Row(children: [
0269 |                       Expanded(
0270 |                           child: Text('Recent claims',
0271 |                               style: Theme.of(context)
0272 |                                   .textTheme
0273 |                                   .titleLarge
0274 |                                   ?.copyWith(fontWeight: FontWeight.w800))),
0275 |                       TextButton(
0276 |                           onPressed: () => open(const HistoryScreen()),
0277 |                           child: const Text('View all'))
0278 |                     ]),
0279 |                     const SizedBox(height: 12),
0280 |                     if (data.recent.isEmpty)
0281 |                       const Card(
0282 |                           child: Padding(
0283 |                               padding: EdgeInsets.all(24),
0284 |                               child: Text(
0285 |                                   'No claims yet. Your submissions and their progress will appear here.'))),
0286 |                     ...data.recent.map((claim) => Padding(
0287 |                         padding: const EdgeInsets.only(bottom: 12),
0288 |                         child: ClaimCard(claim: claim))),
0289 |                   ],
0290 |                 ])));
0291 |   }
0292 | }
```

## mobile/claimlens_mobile/lib/screens/document_preview_screen.dart

125 lines. SHA-256: `5eaa794a91adb2cd3af357364f11e9dca7b1e4b0451c704c46f49aaa58a9b587`.

Symbols: `DocumentPreviewScreen`: L11; `_DocumentPreviewScreenState`: L23

```dart
0001 | // File purpose: Downloads an allowed document and shows its image, PDF, or supported preview.
0002 |
0003 | import 'dart:convert';
0004 | import 'dart:typed_data';
0005 | import 'package:dio/dio.dart';
0006 | import 'package:flutter/material.dart';
0007 | import '../services/api_client.dart';
0008 | import '../services/workspace_service.dart';
0009 |
0010 | // Defines the document preview screen used in this part of the app.
0011 | class DocumentPreviewScreen extends StatefulWidget {
0012 |   const DocumentPreviewScreen(
0013 |       {super.key,
0014 |       required this.reference,
0015 |       required this.documentId,
0016 |       required this.name});
0017 |   final String reference, documentId, name;
0018 |   @override
0019 |   State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
0020 | }
0021 |
0022 | // Keeps the changing values and actions for this screen or widget.
0023 | class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
0024 |   Uint8List? bytes;
0025 |   String? text, error;
0026 |   bool busy = true;
0027 |   int page = 1, pages = 1;
0028 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0029 |   @override
0030 |   void initState() {
0031 |     super.initState();
0032 |     load();
0033 |   }
0034 |
0035 |   // Download the protected document bytes and choose how to preview this file type.
0036 |   Future<void> load() async {
0037 |     setState(() {
0038 |       busy = true;
0039 |       error = null;
0040 |     });
0041 |     try {
0042 |       final result = await workspaceApi(context).get<List<int>>(
0043 |           widget.documentId == 'receipt'
0044 |               ? '/claims/${widget.reference}/receipt/preview'
0045 |               : '/claims/${widget.reference}/documents/${widget.documentId}/preview',
0046 |           queryParameters: {'page': page},
0047 |           options: Options(responseType: ResponseType.bytes));
0048 |       if (!mounted) return;
0049 |       setState(() {
0050 |         pages =
0051 |             int.tryParse(result.headers.value('X-Document-Pages') ?? '1') ?? 1;
0052 |         final data = Uint8List.fromList(result.data!);
0053 |         if ((result.headers.value('Content-Type') ?? '').startsWith('text/')) {
0054 |           text = utf8.decode(data);
0055 |           bytes = null;
0056 |         } else {
0057 |           bytes = data;
0058 |           text = null;
0059 |         }
0060 |       });
0061 |     } catch (e) {
0062 |       if (mounted) setState(() => error = readableApiError(e));
0063 |     } finally {
0064 |       if (mounted) setState(() => busy = false);
0065 |     }
0066 |   }
0067 |
0068 |   // Build the visible layout from the current values and connect its user actions.
0069 |   @override
0070 |   Widget build(BuildContext context) => Scaffold(
0071 |       appBar: AppBar(title: Text(widget.name)),
0072 |       body: Column(children: [
0073 |         if (busy) const LinearProgressIndicator(),
0074 |         Expanded(
0075 |             child: error != null
0076 |                 ? Center(
0077 |                     child: Padding(
0078 |                         padding: const EdgeInsets.all(24),
0079 |                         child: Column(
0080 |                             mainAxisSize: MainAxisSize.min,
0081 |                             children: [
0082 |                               Text(error!),
0083 |                               TextButton(
0084 |                                   onPressed: load,
0085 |                                   child: const Text('Try again'))
0086 |                             ])))
0087 |                 : text != null
0088 |                     ? SingleChildScrollView(
0089 |                         padding: const EdgeInsets.all(24),
0090 |                         child: SelectableText(text!))
0091 |                     : bytes != null
0092 |                         ? InteractiveViewer(
0093 |                             minScale: .5,
0094 |                             maxScale: 6,
0095 |                             child: Center(
0096 |                                 child:
0097 |                                     Image.memory(bytes!, fit: BoxFit.contain)))
0098 |                         : const SizedBox.shrink()),
0099 |         if (pages > 1)
0100 |           SafeArea(
0101 |               top: false,
0102 |               child:
0103 |                   Row(mainAxisAlignment: MainAxisAlignment.center, children: [
0104 |                 IconButton(
0105 |                     tooltip: 'Previous page',
0106 |                     onPressed: busy || page <= 1
0107 |                         ? null
0108 |                         : () {
0109 |                             page--;
0110 |                             load();
0111 |                           },
0112 |                     icon: const Icon(Icons.chevron_left)),
0113 |                 Text('Page $page of $pages'),
0114 |                 IconButton(
0115 |                     tooltip: 'Next page',
0116 |                     onPressed: busy || page >= pages
0117 |                         ? null
0118 |                         : () {
0119 |                             page++;
0120 |                             load();
0121 |                           },
0122 |                     icon: const Icon(Icons.chevron_right))
0123 |               ]))
0124 |       ]));
0125 | }
```

## mobile/claimlens_mobile/lib/screens/extracted_info_screen.dart

603 lines. SHA-256: `5e03040b0c6cbcfcce8df5ca07af47d4c726d8f72bb381e456e19a43e5b6c812`.

Symbols: `ExtractedInfoScreen`: L15; `_ExtractedInfoScreenState`: L23; `_ConfidenceField`: L349; `_SourceReadings`: L375; `_DocumentEditor`: L423

```dart
0001 | // File purpose: Lets the client compare OCR readings with each source and report or correct mistakes.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 |
0006 | import '../models/claim.dart';
0007 | import '../providers/claims_provider.dart';
0008 | import '../services/api_client.dart';
0009 | import 'claim_review_screen.dart';
0010 | import '../services/workspace_service.dart';
0011 | import 'document_preview_screen.dart';
0012 | import '../widgets/ocr_review_hint.dart';
0013 |
0014 | // Defines the extracted info screen used in this part of the app.
0015 | class ExtractedInfoScreen extends StatefulWidget {
0016 |   const ExtractedInfoScreen({super.key, required this.reference});
0017 |   final String reference;
0018 |   @override
0019 |   State<ExtractedInfoScreen> createState() => _ExtractedInfoScreenState();
0020 | }
0021 |
0022 | // Keeps the changing values and actions for this screen or widget.
0023 | class _ExtractedInfoScreenState extends State<ExtractedInfoScreen> {
0024 |   final patient = TextEditingController();
0025 |   final provider = TextEditingController();
0026 |   final formKey = GlobalKey<FormState>();
0027 |   final confirmations = <DocumentConfirmation>[];
0028 |   final amountControllers = <String, TextEditingController>{};
0029 |   final fieldControllers = <String, TextEditingController>{};
0030 |   ClaimDetails? claim;
0031 |   bool loading = true;
0032 |   String? error;
0033 |   double? patientConfidence;
0034 |   double? providerConfidence;
0035 |   bool patientNamesConflict = false;
0036 |   List<String> allowedCurrencies = [
0037 |     'MUR',
0038 |     'USD',
0039 |     'EUR',
0040 |     'GBP',
0041 |     'UGX',
0042 |     'KES',
0043 |     'TZS'
0044 |   ];
0045 |
0046 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0047 |   @override
0048 |   void initState() {
0049 |     super.initState();
0050 |     _load();
0051 |   }
0052 |
0053 |   // Choose a source reading while leaving conflicting patient names for the user to resolve.
0054 |   ExtractedField? _bestField(ClaimDetails value, String name) {
0055 |     final matches = value.documents
0056 |         .expand((document) => document.fields)
0057 |         .where((field) => field.fieldName == name)
0058 |         .toList()
0059 |       ..sort((left, right) => right.confidence.compareTo(left.confidence));
0060 |     return matches.isEmpty ? null : matches.first;
0061 |   }
0062 |
0063 |   // Load source readings and prepare review fields without silently choosing conflicting patient names.
0064 |   Future<void> _load() async {
0065 |     if (!mounted) return;
0066 |     setState(() {
0067 |       loading = true;
0068 |       error = null;
0069 |     });
0070 |     try {
0071 |       final api = workspaceApi(context);
0072 |       final service = context.read<ClaimsProvider>().service;
0073 |       final settings = await api.get<Map<String, dynamic>>('/settings');
0074 |       allowedCurrencies =
0075 |           List<String>.from(settings.data!['allowed_currencies'] as List);
0076 |       final value = await service.details(
0077 |         widget.reference,
0078 |       );
0079 |       if (!mounted) return;
0080 |       final patientField = _bestField(value, 'patient_name');
0081 |       final providerField = _bestField(value, 'provider_name');
0082 |       final patientReadings = value.documents
0083 |           .expand((d) => d.fields)
0084 |           .where((f) =>
0085 |               f.fieldName == 'patient_name' &&
0086 |               f.normalizedValue.trim().isNotEmpty)
0087 |           .map((f) => f.normalizedValue
0088 |               .trim()
0089 |               .toLowerCase()
0090 |               .replaceAll(RegExp(r'\s+'), ' '))
0091 |           .toSet();
0092 |       patientNamesConflict = patientReadings.length > 1;
0093 |       patient.text = patientNamesConflict
0094 |           ? ''
0095 |           : patientField?.normalizedValue ?? value.patientName;
0096 |       provider.text = providerField?.normalizedValue ?? value.providerName;
0097 |       patientConfidence =
0098 |           patientNamesConflict ? null : patientField?.confidence;
0099 |       providerConfidence = providerField?.confidence;
0100 |       confirmations.clear();
0101 |       for (final document in value.documents) {
0102 |         final amount = document.confirmedAmount ?? document.extractedAmount;
0103 |         final currency = document.confirmedCurrency ??
0104 |             document.extractedCurrency ??
0105 |             value.currency;
0106 |         confirmations.add(
0107 |           DocumentConfirmation(
0108 |             document: document,
0109 |             include: allowedCurrencies.contains(currency) &&
0110 |                 document.duplicateOf == null &&
0111 |                 (document.includeInTotal || amount != null),
0112 |             amount: amount,
0113 |             currency: allowedCurrencies.contains(currency)
0114 |                 ? currency
0115 |                 : allowedCurrencies.first,
0116 |           ),
0117 |         );
0118 |         amountControllers[document.id]?.dispose();
0119 |         amountControllers[document.id] = TextEditingController(
0120 |           text: amount?.toStringAsFixed(2) ?? '',
0121 |         );
0122 |         for (final field in document.fields.where(
0123 |           (item) => !{
0124 |             'patient_name',
0125 |             'provider_name',
0126 |             'claimed_amount',
0127 |             'invoice_total',
0128 |           }.contains(item.fieldName),
0129 |         )) {
0130 |           fieldControllers[field.id]?.dispose();
0131 |           fieldControllers[field.id] = TextEditingController(
0132 |             text: field.normalizedValue,
0133 |           );
0134 |         }
0135 |       }
0136 |       setState(() => claim = value);
0137 |     } catch (exception) {
0138 |       if (mounted) setState(() => error = readableApiError(exception));
0139 |     } finally {
0140 |       if (mounted) setState(() => loading = false);
0141 |     }
0142 |   }
0143 |
0144 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0145 |   @override
0146 |   void dispose() {
0147 |     patient.dispose();
0148 |     provider.dispose();
0149 |     for (final controller in amountControllers.values) {
0150 |       controller.dispose();
0151 |     }
0152 |     for (final controller in fieldControllers.values) {
0153 |       controller.dispose();
0154 |     }
0155 |     super.dispose();
0156 |   }
0157 |
0158 |   // Return a form error when a required name is empty or too short.
0159 |   String? _required(String? value) =>
0160 |       value == null || value.trim().length < 2 ? 'Confirm this value.' : null;
0161 |
0162 |   // Check every included amount and required name before opening the final claim review.
0163 |   void _review() {
0164 |     // ListView can dispose off-screen FormFields; validate controller values too.
0165 |     if (_required(patient.text) != null || _required(provider.text) != null) {
0166 |       formKey.currentState?.validate();
0167 |       setState(() => error =
0168 |           'Enter the patient and provider names after comparing the source documents.');
0169 |       return;
0170 |     }
0171 |     if (!formKey.currentState!.validate()) return;
0172 |     for (final confirmation in confirmations) {
0173 |       confirmation.amount = double.tryParse(
0174 |         amountControllers[confirmation.document.id]!.text.trim(),
0175 |       );
0176 |       if (confirmation.include &&
0177 |           (confirmation.amount == null ||
0178 |               !confirmation.amount!.isFinite ||
0179 |               confirmation.amount! <= 0)) {
0180 |         setState(() => error = 'Every included document needs a valid amount.');
0181 |         return;
0182 |       }
0183 |     }
0184 |     if (!confirmations.any((item) => item.include)) {
0185 |       setState(() => error = 'Include at least one payable document.');
0186 |       return;
0187 |     }
0188 |     final currencies = confirmations
0189 |         .where((item) => item.include)
0190 |         .map((item) => item.currency)
0191 |         .toSet();
0192 |     if (currencies.length != 1) {
0193 |       setState(() => error = 'Included documents must use the same currency.');
0194 |       return;
0195 |     }
0196 |     final fieldLabels = {
0197 |       for (final field in claim!.documents.expand(
0198 |         (document) => document.fields,
0199 |       ))
0200 |         field.id: field.fieldName.replaceAll('_', ' '),
0201 |     };
0202 |     final corrections = fieldControllers.entries
0203 |         .map(
0204 |           (entry) => FieldCorrection(
0205 |             id: entry.key,
0206 |             label: fieldLabels[entry.key] ?? 'extracted field',
0207 |             value: entry.value.text.trim(),
0208 |           ),
0209 |         )
0210 |         .where((field) => field.value.isNotEmpty)
0211 |         .toList();
0212 |     Navigator.push(
0213 |       context,
0214 |       MaterialPageRoute(
0215 |         builder: (_) => ClaimReviewScreen(
0216 |           reference: widget.reference,
0217 |           patientName: patient.text.trim(),
0218 |           providerName: provider.text.trim(),
0219 |           documents: confirmations,
0220 |           fields: corrections,
0221 |         ),
0222 |       ),
0223 |     );
0224 |   }
0225 |
0226 |   // Build the visible layout from the current values and connect its user actions.
0227 |   @override
0228 |   Widget build(BuildContext context) => Scaffold(
0229 |         appBar: AppBar(title: const Text('Confirm extracted information')),
0230 |         body: loading
0231 |             ? const Center(child: CircularProgressIndicator())
0232 |             : claim == null
0233 |                 ? Center(
0234 |                     child: Padding(
0235 |                       padding: const EdgeInsets.all(24),
0236 |                       child: Column(mainAxisSize: MainAxisSize.min, children: [
0237 |                         Text(error ?? 'The claim could not be loaded.'),
0238 |                         const SizedBox(height: 16),
0239 |                         FilledButton.icon(
0240 |                             onPressed: _load,
0241 |                             icon: const Icon(Icons.refresh),
0242 |                             label: const Text('Retry loading claim')),
0243 |                       ]),
0244 |                     ),
0245 |                   )
0246 |                 : Form(
0247 |                     key: formKey,
0248 |                     child: ListView(
0249 |                       padding: EdgeInsets.fromLTRB(16, 16, 16,
0250 |                           16 + MediaQuery.paddingOf(context).bottom),
0251 |                       children: [
0252 |                         Card(
0253 |                           color:
0254 |                               Theme.of(context).colorScheme.tertiaryContainer,
0255 |                           child: const Padding(
0256 |                             padding: EdgeInsets.all(16),
0257 |                             child: Row(
0258 |                               crossAxisAlignment: CrossAxisAlignment.start,
0259 |                               children: [
0260 |                                 Icon(Icons.fact_check_outlined),
0261 |                                 SizedBox(width: 12),
0262 |                                 Expanded(
0263 |                                   child: Text(
0264 |                                     'OCR values are proposals, not final decisions. Compare them with the source documents and correct anything that is wrong.',
0265 |                                   ),
0266 |                                 ),
0267 |                               ],
0268 |                             ),
0269 |                           ),
0270 |                         ),
0271 |                         const SizedBox(height: 16),
0272 |                         if (patientNamesConflict) ...[
0273 |                           const Text(
0274 |                             'Patient names differ between documents. Compare each source and enter the correct patient name.',
0275 |                             style: TextStyle(fontWeight: FontWeight.w700),
0276 |                           ),
0277 |                           const SizedBox(height: 12),
0278 |                         ],
0279 |                         _SourceReadings(
0280 |                           reference: widget.reference,
0281 |                           documents: claim!.documents,
0282 |                           initiallyExpanded: patientNamesConflict,
0283 |                         ),
0284 |                         const SizedBox(height: 16),
0285 |                         _ConfidenceField(
0286 |                           controller: patient,
0287 |                           label: 'Patient name',
0288 |                           confidence: patientConfidence,
0289 |                           validator: _required,
0290 |                         ),
0291 |                         const SizedBox(height: 12),
0292 |                         _ConfidenceField(
0293 |                           controller: provider,
0294 |                           label: 'Provider name',
0295 |                           confidence: providerConfidence,
0296 |                           validator: _required,
0297 |                         ),
0298 |                         const SizedBox(height: 24),
0299 |                         Text(
0300 |                           'Document amounts',
0301 |                           style: Theme.of(
0302 |                             context,
0303 |                           )
0304 |                               .textTheme
0305 |                               .titleLarge
0306 |                               ?.copyWith(fontWeight: FontWeight.w800),
0307 |                         ),
0308 |                         const SizedBox(height: 4),
0309 |                         const Text(
0310 |                           'Include payable evidence only. Medical certificates and duplicate copies should normally be excluded.',
0311 |                         ),
0312 |                         const SizedBox(height: 12),
0313 |                         ...confirmations.map(
0314 |                           (item) => _DocumentEditor(
0315 |                             reference: widget.reference,
0316 |                             allowedCurrencies: allowedCurrencies,
0317 |                             item: item,
0318 |                             controller: amountControllers[item.document.id]!,
0319 |                             fieldControllers: fieldControllers,
0320 |                             onChanged: () => setState(() {}),
0321 |                           ),
0322 |                         ),
0323 |                         if (error != null)
0324 |                           Padding(
0325 |                             padding: const EdgeInsets.only(top: 8),
0326 |                             child: Text(
0327 |                               error!,
0328 |                               style: TextStyle(
0329 |                                 color: Theme.of(context).colorScheme.error,
0330 |                               ),
0331 |                             ),
0332 |                           ),
0333 |                         const SizedBox(height: 16),
0334 |                         FilledButton.icon(
0335 |                           onPressed: _review,
0336 |                           icon: const Icon(Icons.arrow_forward),
0337 |                           label: const Padding(
0338 |                             padding: EdgeInsets.symmetric(vertical: 14),
0339 |                             child: Text('Review claim total'),
0340 |                           ),
0341 |                         ),
0342 |                       ],
0343 |                     ),
0344 |                   ),
0345 |       );
0346 | }
0347 |
0348 | // Defines the confidence field used in this part of the app.
0349 | class _ConfidenceField extends StatelessWidget {
0350 |   const _ConfidenceField({
0351 |     required this.controller,
0352 |     required this.label,
0353 |     required this.confidence,
0354 |     required this.validator,
0355 |   });
0356 |   final TextEditingController controller;
0357 |   final String label;
0358 |   final double? confidence;
0359 |   final FormFieldValidator<String> validator;
0360 |   // Build the visible layout from the current values and connect its user actions.
0361 |   @override
0362 |   Widget build(BuildContext context) => TextFormField(
0363 |         controller: controller,
0364 |         validator: validator,
0365 |         decoration: InputDecoration(
0366 |           labelText: label,
0367 |           helperText: ocrReviewHint(confidence,
0368 |               hasReading: controller.text.trim().isNotEmpty),
0369 |           helperMaxLines: 3,
0370 |         ),
0371 |       );
0372 | }
0373 |
0374 | // Defines the source readings used in this part of the app.
0375 | class _SourceReadings extends StatelessWidget {
0376 |   const _SourceReadings(
0377 |       {required this.reference,
0378 |       required this.documents,
0379 |       required this.initiallyExpanded});
0380 |   final String reference;
0381 |   final List<ClaimDocument> documents;
0382 |   final bool initiallyExpanded;
0383 |
0384 |   // Find this document's displayed value for the requested OCR field.
0385 |   String reading(ClaimDocument document, String field) {
0386 |     final values = document.fields
0387 |         .where((f) => f.fieldName == field)
0388 |         .map((f) => f.normalizedValue.trim())
0389 |         .where((v) => v.isNotEmpty)
0390 |         .toSet();
0391 |     return values.isEmpty ? 'Not read' : values.join(' / ');
0392 |   }
0393 |
0394 |   // Build the visible layout from the current values and connect its user actions.
0395 |   @override
0396 |   Widget build(BuildContext context) => Card(
0397 |         child: ExpansionTile(
0398 |           initiallyExpanded: initiallyExpanded,
0399 |           title: const Text('Compare source documents'),
0400 |           subtitle:
0401 |               const Text('Check names, dates and totals against the originals'),
0402 |           children: documents
0403 |               .map((document) => ListTile(
0404 |                     isThreeLine: true,
0405 |                     title: Text(document.originalName),
0406 |                     subtitle: Text(
0407 |                         'Patient reading: ${reading(document, 'patient_name')}\nProvider reading: ${reading(document, 'provider_name')}\nDate reading: ${reading(document, 'service_date')}'),
0408 |                     trailing: const Icon(Icons.open_in_new),
0409 |                     onTap: () => Navigator.push(
0410 |                         context,
0411 |                         MaterialPageRoute(
0412 |                             builder: (_) => DocumentPreviewScreen(
0413 |                                 reference: reference,
0414 |                                 documentId: document.id,
0415 |                                 name: document.originalName))),
0416 |                   ))
0417 |               .toList(),
0418 |         ),
0419 |       );
0420 | }
0421 |
0422 | // Defines the document editor used in this part of the app.
0423 | class _DocumentEditor extends StatelessWidget {
0424 |   const _DocumentEditor({
0425 |     required this.item,
0426 |     required this.controller,
0427 |     required this.fieldControllers,
0428 |     required this.onChanged,
0429 |     required this.reference,
0430 |     required this.allowedCurrencies,
0431 |   });
0432 |   final DocumentConfirmation item;
0433 |   final String reference;
0434 |   final List<String> allowedCurrencies;
0435 |   final TextEditingController controller;
0436 |   final Map<String, TextEditingController> fieldControllers;
0437 |   final VoidCallback onChanged;
0438 |   // Build the visible layout from the current values and connect its user actions.
0439 |   @override
0440 |   Widget build(BuildContext context) {
0441 |     final document = item.document;
0442 |     return Card(
0443 |       margin: const EdgeInsets.only(bottom: 12),
0444 |       child: Padding(
0445 |         padding: const EdgeInsets.all(14),
0446 |         child: Column(
0447 |           crossAxisAlignment: CrossAxisAlignment.start,
0448 |           children: [
0449 |             Row(
0450 |               children: [
0451 |                 Expanded(
0452 |                   child: Text(
0453 |                     document.originalName,
0454 |                     maxLines: 2,
0455 |                     overflow: TextOverflow.ellipsis,
0456 |                     style: const TextStyle(fontWeight: FontWeight.w700),
0457 |                   ),
0458 |                 ),
0459 |                 Switch(
0460 |                   value: item.include,
0461 |                   onChanged: document.duplicateOf == null
0462 |                       ? (value) {
0463 |                           item.include = value;
0464 |                           onChanged();
0465 |                         }
0466 |                       : null,
0467 |                 ),
0468 |               ],
0469 |             ),
0470 |             Text(document.documentType.replaceAll('_', ' ')),
0471 |             TextButton.icon(
0472 |                 onPressed: () => Navigator.push(
0473 |                     context,
0474 |                     MaterialPageRoute(
0475 |                         builder: (_) => DocumentPreviewScreen(
0476 |                             reference: reference,
0477 |                             documentId: document.id,
0478 |                             name: document.originalName))),
0479 |                 icon: const Icon(Icons.document_scanner_outlined),
0480 |                 label: const Text('Compare source document')),
0481 |             if (document.duplicateOf != null)
0482 |               const Text(
0483 |                 'Duplicate detected - excluded from total.',
0484 |                 style: TextStyle(color: Colors.orange),
0485 |               ),
0486 |             if (document.extractionNotes != null)
0487 |               Text(
0488 |                 document.extractionNotes!,
0489 |                 style: TextStyle(color: Theme.of(context).colorScheme.error),
0490 |               ),
0491 |             const SizedBox(height: 10),
0492 |             if (document.extractedAmount != null) ...[
0493 |               Text(
0494 |                   'OCR amount: ${document.extractedAmount!.toStringAsFixed(2)} (${document.extractedCurrency ?? 'currency not read'})'),
0495 |               TextButton.icon(
0496 |                   onPressed: item.include
0497 |                       ? () {
0498 |                           item.amountReported = true;
0499 |                           onChanged();
0500 |                         }
0501 |                       : null,
0502 |                   icon: const Icon(Icons.flag_outlined),
0503 |                   label: Text(item.amountReported
0504 |                       ? 'Correction will be checked by a claims officer'
0505 |                       : 'Report incorrect amount')),
0506 |             ],
0507 |             if (document.extractedAmount == null)
0508 |               const Text(
0509 |                   'No amount was read. Enter a proposal only if a payable total is visible in the source. Leave supporting documents excluded.'),
0510 |             Column(
0511 |               children: [
0512 |                 SizedBox(
0513 |                   width: double.infinity,
0514 |                   child: TextFormField(
0515 |                     controller: controller,
0516 |                     enabled: item.include,
0517 |                     readOnly: document.extractedAmount != null &&
0518 |                         !item.amountReported,
0519 |                     keyboardType: const TextInputType.numberWithOptions(
0520 |                       decimal: true,
0521 |                     ),
0522 |                     decoration: InputDecoration(
0523 |                       labelText: 'Proposed amount',
0524 |                       helperText:
0525 |                           '${ocrReviewHint(document.amountConfidence, hasReading: document.extractedAmount != null)}. A claims officer checks your proposal.',
0526 |                       helperMaxLines: 4,
0527 |                     ),
0528 |                   ),
0529 |                 ),
0530 |                 const SizedBox(height: 14),
0531 |                 SizedBox(
0532 |                   width: double.infinity,
0533 |                   child: DropdownButtonFormField<String>(
0534 |                     initialValue: item.currency,
0535 |                     decoration: const InputDecoration(labelText: 'Currency'),
0536 |                     items: allowedCurrencies
0537 |                         .map(
0538 |                           (currency) => DropdownMenuItem(
0539 |                             value: currency,
0540 |                             child: Text(currency),
0541 |                           ),
0542 |                         )
0543 |                         .toList(),
0544 |                     onChanged: item.include
0545 |                         ? (value) {
0546 |                             if (value != null) {
0547 |                               item.currency = value;
0548 |                               onChanged();
0549 |                             }
0550 |                           }
0551 |                         : null,
0552 |                   ),
0553 |                 ),
0554 |                 if (document.extractedCurrency == null &&
0555 |                     document.confirmedCurrency == null)
0556 |                   const Padding(
0557 |                       padding: EdgeInsets.only(top: 8),
0558 |                       child: Text(
0559 |                           'Currency was not read. Check the selected currency against your document.')),
0560 |               ],
0561 |             ),
0562 |             if (document.fields
0563 |                 .where(
0564 |                   (field) => !{
0565 |                     'patient_name',
0566 |                     'provider_name',
0567 |                     'claimed_amount',
0568 |                     'invoice_total',
0569 |                   }.contains(field.fieldName),
0570 |                 )
0571 |                 .isNotEmpty) ...[
0572 |               const Divider(height: 24),
0573 |               ...document.fields
0574 |                   .where(
0575 |                     (field) => !{
0576 |                       'patient_name',
0577 |                       'provider_name',
0578 |                       'claimed_amount',
0579 |                       'invoice_total',
0580 |                     }.contains(field.fieldName),
0581 |                   )
0582 |                   .map(
0583 |                     (field) => Padding(
0584 |                       padding: const EdgeInsets.only(bottom: 10),
0585 |                       child: TextFormField(
0586 |                         controller: fieldControllers[field.id],
0587 |                         decoration: InputDecoration(
0588 |                           labelText: field.fieldName.replaceAll('_', ' '),
0589 |                           helperText: ocrReviewHint(field.confidence,
0590 |                               humanCorrected:
0591 |                                   field.extractionMethod == 'human_corrected'),
0592 |                           helperMaxLines: 3,
0593 |                         ),
0594 |                       ),
0595 |                     ),
0596 |                   ),
0597 |             ],
0598 |           ],
0599 |         ),
0600 |       ),
0601 |     );
0602 |   }
0603 | }
```

## mobile/claimlens_mobile/lib/screens/help_screen.dart

124 lines. SHA-256: `48767a97dbc2616b5da759e054eb50bc39f4415bf84e0482f3112b5d89755c7a`.

Symbols: `HelpScreen`: L11

```dart
0001 | // File purpose: Shows the configured claim requirements, privacy notice, and support information.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 | import '../providers/auth_provider.dart';
0006 | import '../services/workspace_service.dart';
0007 | import '../widgets/workspace_form.dart';
0008 | import 'workspace_screens.dart';
0009 |
0010 | // Defines the help screen used in this part of the app.
0011 | class HelpScreen extends StatelessWidget {
0012 |   const HelpScreen({super.key});
0013 |   // Build the visible layout from the current values and connect its user actions.
0014 |   @override
0015 |   Widget build(BuildContext context) => WorkspaceData(
0016 |       title: 'Help & requirements',
0017 |       path: '/settings',
0018 |       render: (context, raw, reload) {
0019 |         final data = Map<String, dynamic>.from(raw as Map);
0020 |         return [
0021 |           Text('Before you submit',
0022 |               style: Theme.of(context).textTheme.headlineSmall),
0023 |           const SizedBox(height: 12),
0024 |           const Text(
0025 |               'Add clear, complete documents. Check the patient, provider and payable amounts against the source before submitting. OCR can make mistakes.'),
0026 |           const SizedBox(height: 20),
0027 |           ...List<String>.from(data['required_documents'] as List).map(
0028 |               (label) => Card(
0029 |                   child: ListTile(
0030 |                       leading: const Icon(Icons.checklist),
0031 |                       title: Text(label)))),
0032 |           const SizedBox(height: 16),
0033 |           const Text(
0034 |               'Supported files: PDF, Word (.docx), JPEG and PNG. Up to 10 documents, each under 10 MB. Avoid duplicate receipts and password-protected PDFs.'),
0035 |           const SizedBox(height: 20),
0036 |           if (data['require_member_number'] == true)
0037 |             const Text('Your member number is required.'),
0038 |           if (data['require_policy_number'] == true)
0039 |             const Text('Your policy number is required.'),
0040 |           Text(
0041 |               'Accepted currencies: ${(data['allowed_currencies'] as List).join(', ')}'),
0042 |           const SizedBox(height: 24),
0043 |           Text('Your information',
0044 |               style: Theme.of(context).textTheme.titleLarge),
0045 |           const SizedBox(height: 10),
0046 |           Text(data['privacy_notice'] as String),
0047 |           if ((data['support_email'] ?? '') != '')
0048 |             Padding(
0049 |                 padding: const EdgeInsets.symmetric(vertical: 20),
0050 |                 child: SelectableText('Support: ${data['support_email']}')),
0051 |           if (context.read<AuthProvider>().user!.isAdmin)
0052 |             Padding(
0053 |                 padding: const EdgeInsets.only(top: 20),
0054 |                 child: FilledButton.icon(
0055 |                     icon: const Icon(Icons.settings_outlined),
0056 |                     label: const Text('Configure requirements'),
0057 |                     onPressed: () async {
0058 |                       final saved = await workspaceForm(context,
0059 |                           title: 'Claim requirements',
0060 |                           explanation:
0061 |                               'These are submission requirements. Coverage and approval decisions still require an authorized reviewer.',
0062 |                           fields: [
0063 |                             FormEntry('required_documents',
0064 |                                 'Document checklist (one per line)',
0065 |                                 value: (data['required_documents'] as List)
0066 |                                     .join('\n'),
0067 |                                 lines: 5),
0068 |                             FormEntry('allowed_currencies',
0069 |                                 'Accepted currencies (comma separated)',
0070 |                                 value: (data['allowed_currencies'] as List)
0071 |                                     .join(', ')),
0072 |                             FormEntry('require_member_number', 'Member number',
0073 |                                 value: '${data['require_member_number']}',
0074 |                                 options: const {
0075 |                                   'true': 'Required',
0076 |                                   'false': 'Optional'
0077 |                                 }),
0078 |                             FormEntry('require_policy_number', 'Policy number',
0079 |                                 value: '${data['require_policy_number']}',
0080 |                                 options: const {
0081 |                                   'true': 'Required',
0082 |                                   'false': 'Optional'
0083 |                                 }),
0084 |                             FormEntry(
0085 |                                 'maximum_appeals', 'Maximum appeals per claim',
0086 |                                 value: '${data['maximum_appeals']}',
0087 |                                 options: const {
0088 |                                   '0': 'No appeals',
0089 |                                   '1': 'One appeal',
0090 |                                   '2': 'Two appeals',
0091 |                                   '3': 'Three appeals'
0092 |                                 }),
0093 |                             FormEntry('support_email', 'Support email',
0094 |                                 value: data['support_email'] as String,
0095 |                                 required: false),
0096 |                             FormEntry('privacy_notice', 'Privacy notice',
0097 |                                 value: data['privacy_notice'] as String,
0098 |                                 lines: 6)
0099 |                           ], submit: (values) async {
0100 |                         await workspaceApi(context)
0101 |                             .put<dynamic>('/settings', data: {
0102 |                           ...values,
0103 |                           'required_documents': values['required_documents']!
0104 |                               .split('\n')
0105 |                               .map((v) => v.trim())
0106 |                               .where((v) => v.isNotEmpty)
0107 |                               .toList(),
0108 |                           'allowed_currencies': values['allowed_currencies']!
0109 |                               .split(',')
0110 |                               .map((v) => v.trim())
0111 |                               .toList(),
0112 |                           'require_member_number':
0113 |                               values['require_member_number'] == 'true',
0114 |                           'require_policy_number':
0115 |                               values['require_policy_number'] == 'true',
0116 |                           'maximum_appeals':
0117 |                               int.parse(values['maximum_appeals']!)
0118 |                         });
0119 |                       });
0120 |                       if (saved == true) await reload();
0121 |                     })),
0122 |         ];
0123 |       });
0124 | }
```

## mobile/claimlens_mobile/lib/screens/history_screen.dart

183 lines. SHA-256: `d7b52638e65f07ef2f1c3db895c05185121965293485f2fac713b9c36e738c7a`.

Symbols: `HistoryScreen`: L13; `_HistoryScreenState`: L22

```dart
0001 | // File purpose: Shows claims with search and status filters.
0002 |
0003 | import 'dart:async';
0004 | import 'package:flutter/material.dart';
0005 | import 'package:provider/provider.dart';
0006 | import '../models/claim.dart';
0007 | import '../providers/auth_provider.dart';
0008 | import '../services/api_client.dart';
0009 | import '../services/workspace_service.dart';
0010 | import '../widgets/claim_card.dart';
0011 |
0012 | // Defines the history screen used in this part of the app.
0013 | class HistoryScreen extends StatefulWidget {
0014 |   const HistoryScreen({super.key, this.reviewOnly = false, this.initialStatus});
0015 |   final bool reviewOnly;
0016 |   final String? initialStatus;
0017 |   @override
0018 |   State<HistoryScreen> createState() => _HistoryScreenState();
0019 | }
0020 |
0021 | // Keeps the changing values and actions for this screen or widget.
0022 | class _HistoryScreenState extends State<HistoryScreen> {
0023 |   final search = TextEditingController();
0024 |   late String? status = widget.initialStatus;
0025 |   String scope = 'all';
0026 |   Timer? debounce;
0027 |   List<ClaimSummary> claims = [];
0028 |   bool busy = true;
0029 |   String? error;
0030 |   int generation = 0;
0031 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0032 |   @override
0033 |   void initState() {
0034 |     super.initState();
0035 |     _load();
0036 |   }
0037 |
0038 |   // Reload claims using the entered search text and selected status.
0039 |   Future<void> _load() async {
0040 |     final current = ++generation;
0041 |     setState(() {
0042 |       busy = true;
0043 |       error = null;
0044 |     });
0045 |     try {
0046 |       final result = await workspaceApi(context)
0047 |           .get<List<dynamic>>('/claims', queryParameters: {
0048 |         'search': search.text,
0049 |         if (status != null) 'status': status,
0050 |         'scope': scope,
0051 |         'view': widget.reviewOnly ? 'review' : 'all',
0052 |         'limit': 200
0053 |       });
0054 |       if (mounted && current == generation) {
0055 |         setState(() => claims = result.data!
0056 |             .map((r) =>
0057 |                 ClaimSummary.fromJson(Map<String, dynamic>.from(r as Map)))
0058 |             .toList());
0059 |       }
0060 |     } catch (exception) {
0061 |       if (mounted && current == generation) {
0062 |         setState(() => error = readableApiError(exception));
0063 |       }
0064 |     } finally {
0065 |       if (mounted && current == generation) setState(() => busy = false);
0066 |     }
0067 |   }
0068 |
0069 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0070 |   @override
0071 |   void dispose() {
0072 |     debounce?.cancel();
0073 |     search.dispose();
0074 |     super.dispose();
0075 |   }
0076 |
0077 |   // Build the visible layout from the current values and connect its user actions.
0078 |   @override
0079 |   Widget build(BuildContext context) {
0080 |     final client = context.watch<AuthProvider>().user!.isClient;
0081 |     return Scaffold(
0082 |         appBar: AppBar(
0083 |             title: Text(widget.reviewOnly
0084 |                 ? 'Review queue'
0085 |                 : client
0086 |                     ? 'My claims'
0087 |                     : 'Claims queue'),
0088 |             actions: [
0089 |               IconButton(
0090 |                   tooltip: 'Refresh claims',
0091 |                   onPressed: busy ? null : _load,
0092 |                   icon: const Icon(Icons.refresh))
0093 |             ]),
0094 |         body: Column(children: [
0095 |           Padding(
0096 |               padding: const EdgeInsets.all(16),
0097 |               child: Column(children: [
0098 |                 TextField(
0099 |                     controller: search,
0100 |                     decoration: const InputDecoration(
0101 |                         labelText: 'Search claims',
0102 |                         hintText: 'Reference, patient or provider',
0103 |                         prefixIcon: Icon(Icons.search)),
0104 |                     onChanged: (_) {
0105 |                       debounce?.cancel();
0106 |                       debounce =
0107 |                           Timer(const Duration(milliseconds: 350), _load);
0108 |                     }),
0109 |                 const SizedBox(height: 12),
0110 |                 DropdownButtonFormField<String>(
0111 |                     initialValue: status ?? '',
0112 |                     isExpanded: true,
0113 |                     decoration:
0114 |                         const InputDecoration(labelText: 'Claim status'),
0115 |                     items: [
0116 |                       const DropdownMenuItem(
0117 |                           value: '', child: Text('All statuses')),
0118 |                       ...claimStatuses.map((v) => DropdownMenuItem(
0119 |                           value: v, child: Text(friendlyLabel(v))))
0120 |                     ],
0121 |                     onChanged: (v) {
0122 |                       setState(() => status = v == '' ? null : v);
0123 |                       _load();
0124 |                     }),
0125 |                 if (!client) ...[
0126 |                   const SizedBox(height: 12),
0127 |                   DropdownButtonFormField<String>(
0128 |                       initialValue: scope,
0129 |                       isExpanded: true,
0130 |                       decoration:
0131 |                           const InputDecoration(labelText: 'Assignment'),
0132 |                       items: const [
0133 |                         DropdownMenuItem(
0134 |                             value: 'all', child: Text('All accessible claims')),
0135 |                         DropdownMenuItem(
0136 |                             value: 'mine', child: Text('Assigned to me')),
0137 |                         DropdownMenuItem(
0138 |                             value: 'unassigned',
0139 |                             child: Text('Awaiting assignment'))
0140 |                       ],
0141 |                       onChanged: (v) {
0142 |                         setState(() => scope = v!);
0143 |                         _load();
0144 |                       })
0145 |                 ],
0146 |               ])),
0147 |           if (busy) const LinearProgressIndicator(),
0148 |           Expanded(
0149 |               child: RefreshIndicator(
0150 |                   onRefresh: _load,
0151 |                   child: ListView(
0152 |                       padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
0153 |                       physics: const AlwaysScrollableScrollPhysics(),
0154 |                       children: [
0155 |                         if (error != null)
0156 |                           Card(
0157 |                               child: Padding(
0158 |                                   padding: const EdgeInsets.all(20),
0159 |                                   child: Column(children: [
0160 |                                     Text(error!),
0161 |                                     TextButton(
0162 |                                         onPressed: _load,
0163 |                                         child: const Text('Try again'))
0164 |                                   ]))),
0165 |                         if (!busy && error == null && claims.isEmpty)
0166 |                           const Card(
0167 |                               child: Padding(
0168 |                                   padding: EdgeInsets.all(24),
0169 |                                   child: Column(children: [
0170 |                                     Icon(Icons.folder_open, size: 48),
0171 |                                     SizedBox(height: 12),
0172 |                                     Text('No claims match your filters.')
0173 |                                   ]))),
0174 |                         ...claims.map((claim) => Padding(
0175 |                             padding: const EdgeInsets.only(bottom: 12),
0176 |                             child: ClaimCard(claim: claim))),
0177 |                         if (claims.length == 200)
0178 |                           const Text(
0179 |                               'Showing the latest 200 matches. Use search and filters to narrow the list.'),
0180 |                       ]))),
0181 |         ]));
0182 |   }
0183 | }
```

## mobile/claimlens_mobile/lib/screens/information_response_screen.dart

146 lines. SHA-256: `515408c4f0a1b11f68670fbeab4b3f7c9bd4ad3d9b73e42d8178f0fe9df0e4d0`.

Symbols: `InformationResponseScreen`: L10; `_InformationResponseScreenState`: L21

```dart
0001 | // File purpose: Lets a client answer a staff request and attach more documents.
0002 |
0003 | import 'package:dio/dio.dart';
0004 | import 'package:file_picker/file_picker.dart';
0005 | import 'package:flutter/material.dart';
0006 | import '../services/api_client.dart';
0007 | import '../services/workspace_service.dart';
0008 |
0009 | // Defines the information response screen used in this part of the app.
0010 | class InformationResponseScreen extends StatefulWidget {
0011 |   const InformationResponseScreen(
0012 |       {super.key, required this.reference, required this.request});
0013 |   final String reference;
0014 |   final Map<String, dynamic> request;
0015 |   @override
0016 |   State<InformationResponseScreen> createState() =>
0017 |       _InformationResponseScreenState();
0018 | }
0019 |
0020 | // Keeps the changing values and actions for this screen or widget.
0021 | class _InformationResponseScreenState extends State<InformationResponseScreen> {
0022 |   final response = TextEditingController();
0023 |   final List<PlatformFile> files = [];
0024 |   bool busy = false;
0025 |   String? error;
0026 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0027 |   @override
0028 |   void dispose() {
0029 |     response.dispose();
0030 |     super.dispose();
0031 |   }
0032 |
0033 |   // Let the client select additional documents for the information reply.
0034 |   Future<void> attach() async {
0035 |     try {
0036 |       final result = await FilePicker.platform.pickFiles(
0037 |           allowMultiple: true,
0038 |           type: FileType.custom,
0039 |           allowedExtensions: ['pdf', 'docx', 'png', 'jpg', 'jpeg'],
0040 |           withData: true);
0041 |       if (result != null && mounted) {
0042 |         setState(() {
0043 |           files.addAll(result.files);
0044 |         });
0045 |       }
0046 |     } catch (exception) {
0047 |       if (mounted) setState(() => error = readableApiError(exception));
0048 |     }
0049 |   }
0050 |
0051 |   // Send the typed answer and selected documents for the staff information request.
0052 |   Future<void> submit() async {
0053 |     final api = workspaceApi(context);
0054 |     if (response.text.trim().isEmpty && files.isEmpty) {
0055 |       setState(
0056 |           () => error = 'Enter your response or attach supporting documents.');
0057 |       return;
0058 |     }
0059 |     if (files.length > 10 || files.any((f) => f.size > 10 * 1024 * 1024)) {
0060 |       setState(() => error = 'Attach up to 10 documents, each under 10 MB.');
0061 |       return;
0062 |     }
0063 |     setState(() {
0064 |       busy = true;
0065 |       error = null;
0066 |     });
0067 |     try {
0068 |       final multipart = FormData.fromMap(
0069 |           {'response_text': response.text, 'background': true});
0070 |       for (final file in files) {
0071 |         final mime = switch (file.extension?.toLowerCase()) {
0072 |           'pdf' => 'application/pdf',
0073 |           'docx' =>
0074 |             'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
0075 |           'png' => 'image/png',
0076 |           _ => 'image/jpeg'
0077 |         };
0078 |         final part = file.bytes != null
0079 |             ? MultipartFile.fromBytes(file.bytes!,
0080 |                 filename: file.name, contentType: DioMediaType.parse(mime))
0081 |             : await MultipartFile.fromFile(file.path!,
0082 |                 filename: file.name, contentType: DioMediaType.parse(mime));
0083 |         multipart.files.add(MapEntry('files', part));
0084 |       }
0085 |       await api.post<dynamic>(
0086 |           '/claims/${widget.reference}/information/${widget.request['id']}/respond',
0087 |           data: multipart,
0088 |           options: Options(receiveTimeout: const Duration(minutes: 5)));
0089 |       if (mounted) Navigator.pop(context, true);
0090 |     } catch (exception) {
0091 |       if (mounted) {
0092 |         setState(() {
0093 |           busy = false;
0094 |           error = readableApiError(exception);
0095 |         });
0096 |       }
0097 |     }
0098 |   }
0099 |
0100 |   // Build the visible layout from the current values and connect its user actions.
0101 |   @override
0102 |   Widget build(BuildContext context) => Scaffold(
0103 |       appBar: AppBar(title: const Text('Provide information')),
0104 |       body: ListView(padding: const EdgeInsets.all(20), children: [
0105 |         Text(widget.request['reason'] as String,
0106 |             style: Theme.of(context).textTheme.titleLarge),
0107 |         const SizedBox(height: 12),
0108 |         Text(widget.request['questions'] as String),
0109 |         if ((widget.request['required_documents'] ?? '') != '')
0110 |           Padding(
0111 |               padding: const EdgeInsets.symmetric(vertical: 12),
0112 |               child: Text(
0113 |                   'Requested documents: ${widget.request['required_documents']}')),
0114 |         const SizedBox(height: 20),
0115 |         TextField(
0116 |             controller: response,
0117 |             enabled: !busy,
0118 |             maxLines: 6,
0119 |             maxLength: 4000,
0120 |             decoration: const InputDecoration(
0121 |                 labelText: 'Your response', alignLabelWithHint: true)),
0122 |         const SizedBox(height: 16),
0123 |         OutlinedButton.icon(
0124 |             onPressed: busy ? null : attach,
0125 |             icon: const Icon(Icons.attach_file),
0126 |             label: const Text('Attach supporting documents')),
0127 |         for (final file in files)
0128 |           ListTile(
0129 |               leading: const Icon(Icons.description_outlined),
0130 |               title: Text(file.name),
0131 |               subtitle: Text('${(file.size / 1024).round()} KB'),
0132 |               trailing: IconButton(
0133 |                   tooltip: 'Remove attachment',
0134 |                   onPressed:
0135 |                       busy ? null : () => setState(() => files.remove(file)),
0136 |                   icon: const Icon(Icons.close))),
0137 |         if (error != null)
0138 |           Text(error!,
0139 |               style: TextStyle(color: Theme.of(context).colorScheme.error)),
0140 |         const SizedBox(height: 20),
0141 |         FilledButton.icon(
0142 |             onPressed: busy ? null : submit,
0143 |             icon: const Icon(Icons.send_outlined),
0144 |             label: Text(busy ? 'Submitting & processing…' : 'Submit response')),
0145 |       ]));
0146 | }
```

## mobile/claimlens_mobile/lib/screens/login_screen.dart

187 lines. SHA-256: `b90b88f7eaa2d320a8913a43457da33908693913d3affca17a06140095c206fa`.

Symbols: `LoginScreen`: L14; `_LoginScreenState`: L21

```dart
0001 | // File purpose: Shows sign-in, password recovery, sign-up, and the development connection setting.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import '../widgets/claimlens_logo.dart';
0005 | import 'package:flutter/foundation.dart';
0006 | import 'package:provider/provider.dart';
0007 |
0008 | import '../providers/auth_provider.dart';
0009 | import 'password_recovery_screen.dart';
0010 | import 'signup_screen.dart';
0011 | import '../widgets/workspace_form.dart';
0012 |
0013 | // Defines the login screen used in this part of the app.
0014 | class LoginScreen extends StatefulWidget {
0015 |   const LoginScreen({super.key});
0016 |   @override
0017 |   State<LoginScreen> createState() => _LoginScreenState();
0018 | }
0019 |
0020 | // Keeps the changing values and actions for this screen or widget.
0021 | class _LoginScreenState extends State<LoginScreen> {
0022 |   final email = TextEditingController();
0023 |   final password = TextEditingController();
0024 |   final formKey = GlobalKey<FormState>();
0025 |   bool hidden = true;
0026 |
0027 |   // Open client registration and show any returned confirmation message.
0028 |   Future<void> openSignup() async {
0029 |     context.read<AuthProvider>().clearError();
0030 |     final registeredEmail = await Navigator.push<String>(
0031 |         context,
0032 |         MaterialPageRoute(
0033 |             builder: (_) => SignupScreen(initialEmail: email.text.trim())));
0034 |     if (!mounted || registeredEmail == null) return;
0035 |     email.text = registeredEmail;
0036 |     password.clear();
0037 |   }
0038 |
0039 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0040 |   @override
0041 |   void dispose() {
0042 |     email.dispose();
0043 |     password.dispose();
0044 |     super.dispose();
0045 |   }
0046 |
0047 |   // Build the visible layout from the current values and connect its user actions.
0048 |   @override
0049 |   Widget build(BuildContext context) {
0050 |     final auth = context.watch<AuthProvider>();
0051 |     return Scaffold(
0052 |       body: SafeArea(
0053 |         child: Center(
0054 |           child: SingleChildScrollView(
0055 |             padding: const EdgeInsets.all(24),
0056 |             child: ConstrainedBox(
0057 |               constraints: const BoxConstraints(maxWidth: 440),
0058 |               child: Form(
0059 |                 key: formKey,
0060 |                 child: Column(
0061 |                   crossAxisAlignment: CrossAxisAlignment.stretch,
0062 |                   children: [
0063 |                     const ClaimLensLogo(size: 72),
0064 |                     const SizedBox(height: 16),
0065 |                     Text(
0066 |                       'ClaimLens',
0067 |                       textAlign: TextAlign.center,
0068 |                       style: Theme.of(context)
0069 |                           .textTheme
0070 |                           .headlineMedium
0071 |                           ?.copyWith(fontWeight: FontWeight.w800),
0072 |                     ),
0073 |                     const SizedBox(height: 8),
0074 |                     Text(
0075 |                       'Clients and staff sign in here.',
0076 |                       textAlign: TextAlign.center,
0077 |                       style: Theme.of(context).textTheme.bodyLarge,
0078 |                     ),
0079 |                     const SizedBox(height: 32),
0080 |                     TextFormField(
0081 |                       controller: email,
0082 |                       keyboardType: TextInputType.emailAddress,
0083 |                       decoration: const InputDecoration(
0084 |                         labelText: 'Email',
0085 |                         prefixIcon: Icon(Icons.email_outlined),
0086 |                       ),
0087 |                       validator: (value) => value != null && value.contains('@')
0088 |                           ? null
0089 |                           : 'Enter your email.',
0090 |                     ),
0091 |                     const SizedBox(height: 16),
0092 |                     TextFormField(
0093 |                       controller: password,
0094 |                       obscureText: hidden,
0095 |                       decoration: InputDecoration(
0096 |                         labelText: 'Password',
0097 |                         prefixIcon: const Icon(Icons.lock_outline),
0098 |                         suffixIcon: IconButton(
0099 |                           onPressed: () => setState(() => hidden = !hidden),
0100 |                           icon: Icon(
0101 |                             hidden ? Icons.visibility : Icons.visibility_off,
0102 |                           ),
0103 |                         ),
0104 |                       ),
0105 |                       validator: (value) => value == null || value.isEmpty
0106 |                           ? 'Enter your password.'
0107 |                           : null,
0108 |                     ),
0109 |                     if (auth.error != null)
0110 |                       Padding(
0111 |                         padding: const EdgeInsets.only(top: 12),
0112 |                         child: Text(
0113 |                           auth.error!,
0114 |                           style: TextStyle(
0115 |                             color: Theme.of(context).colorScheme.error,
0116 |                           ),
0117 |                         ),
0118 |                       ),
0119 |                     const SizedBox(height: 20),
0120 |                     if (auth.client.hasSession)
0121 |                       TextButton.icon(
0122 |                           onPressed: auth.busy ? null : auth.initialise,
0123 |                           icon: const Icon(Icons.refresh),
0124 |                           label: const Text('Retry saved session')),
0125 |                     FilledButton.icon(
0126 |                       onPressed: auth.busy
0127 |                           ? null
0128 |                           : () {
0129 |                               if (formKey.currentState!.validate()) {
0130 |                                 auth.login(email.text, password.text);
0131 |                               }
0132 |                             },
0133 |                       icon: auth.busy
0134 |                           ? const SizedBox.square(
0135 |                               dimension: 18,
0136 |                               child: CircularProgressIndicator(strokeWidth: 2),
0137 |                             )
0138 |                           : const Icon(Icons.login),
0139 |                       label: const Padding(
0140 |                         padding: EdgeInsets.symmetric(vertical: 14),
0141 |                         child: Text('Sign in'),
0142 |                       ),
0143 |                     ),
0144 |                     const SizedBox(height: 16),
0145 |                     TextButton(
0146 |                       onPressed: auth.busy
0147 |                           ? null
0148 |                           : () => Navigator.push(
0149 |                                 context,
0150 |                                 MaterialPageRoute<void>(
0151 |                                   builder: (_) => PasswordRecoveryScreen(
0152 |                                     initialEmail: email.text.trim(),
0153 |                                   ),
0154 |                                 ),
0155 |                               ),
0156 |                       child: const Text('Forgot password?'),
0157 |                     ),
0158 |                     OutlinedButton(
0159 |                       onPressed: auth.busy ? null : openSignup,
0160 |                       child: const Text('New client? Sign up'),
0161 |                     ),
0162 |                     if (kDebugMode)
0163 |                       TextButton.icon(
0164 |                           onPressed: auth.busy
0165 |                               ? null
0166 |                               : () => workspaceForm(context,
0167 |                                   title: 'Development connection',
0168 |                                   explanation:
0169 |                                       'For USB debugging use http://127.0.0.1:8000. For a hotspot or Wi-Fi connection, enter the API computer’s local address. A hosted server must use HTTPS.',
0170 |                                   fields: [
0171 |                                     FormEntry('url', 'API server URL',
0172 |                                         value: auth.client.dio.options.baseUrl)
0173 |                                   ],
0174 |                                   button: 'Check & save connection',
0175 |                                   submit: (v) => auth.changeServer(v['url']!)),
0176 |                           icon: const Icon(Icons.settings_ethernet),
0177 |                           label: const Text('Development connection')),
0178 |                   ],
0179 |                 ),
0180 |               ),
0181 |             ),
0182 |           ),
0183 |         ),
0184 |       ),
0185 |     );
0186 |   }
0187 | }
```

## mobile/claimlens_mobile/lib/screens/new_claim_screen.dart

407 lines. SHA-256: `b5253c0028d830517cf6952f7002c4dca969044e64864528fb7a4e2c80bbbdc1`.

Symbols: `NewClaimScreen`: L23; `_NewClaimScreenState`: L30

```dart
0001 | // File purpose: Collects claim details and files from the camera, photo library, or file picker.
0002 |
0003 | import 'dart:math';
0004 | import 'package:dio/dio.dart';
0005 | import 'package:file_picker/file_picker.dart';
0006 | import 'package:flutter/material.dart';
0007 | import 'package:image_picker/image_picker.dart';
0008 | import 'package:provider/provider.dart';
0009 |
0010 | import '../models/selected_document.dart';
0011 | import '../providers/claims_provider.dart';
0012 | import '../services/api_client.dart';
0013 | import 'processing_screen.dart';
0014 | import 'claim_details_screen.dart';
0015 | import 'help_screen.dart';
0016 |
0017 | // File transfer and server saving are different tasks; only transfer has a percentage.
0018 | enum _UploadStage { preparing, sending, savingDocuments }
0019 |
0020 | enum _DocumentSource { camera, gallery, files }
0021 |
0022 | // Defines the new claim screen used in this part of the app.
0023 | class NewClaimScreen extends StatefulWidget {
0024 |   const NewClaimScreen({super.key});
0025 |   @override
0026 |   State<NewClaimScreen> createState() => _NewClaimScreenState();
0027 | }
0028 |
0029 | // Keeps the changing values and actions for this screen or widget.
0030 | class _NewClaimScreenState extends State<NewClaimScreen> {
0031 |   final documents = <SelectedDocument>[];
0032 |   final picker = ImagePicker();
0033 |   bool busy = false;
0034 |   String? error;
0035 |   final member = TextEditingController(),
0036 |       policy = TextEditingController(),
0037 |       description = TextEditingController();
0038 |   DateTime? treatmentDate;
0039 |   double? progress;
0040 |   _UploadStage uploadStage = _UploadStage.preparing;
0041 |   String? draftReference;
0042 |   CancelToken? _uploadCancel;
0043 |   final requestKey =
0044 |       List.generate(32, (_) => Random.secure().nextInt(16).toRadixString(16))
0045 |           .join();
0046 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0047 |   @override
0048 |   void dispose() {
0049 |     _uploadCancel?.cancel('Upload screen closed.');
0050 |     member.dispose();
0051 |     policy.dispose();
0052 |     description.dispose();
0053 |     super.dispose();
0054 |   }
0055 |
0056 |   // Match the filename extension to an allowed document content type.
0057 |   String _mime(String name) {
0058 |     final lower = name.toLowerCase();
0059 |     if (lower.endsWith('.pdf')) return 'application/pdf';
0060 |     if (lower.endsWith('.docx')) {
0061 |       return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
0062 |     }
0063 |     if (lower.endsWith('.png')) return 'image/png';
0064 |     return 'image/jpeg';
0065 |   }
0066 |
0067 |   // Let the user select supported documents from the phone's files.
0068 |   Future<void> _pickFiles() async {
0069 |     final result = await FilePicker.platform.pickFiles(
0070 |       allowMultiple: true,
0071 |       withData: true,
0072 |       type: FileType.custom,
0073 |       allowedExtensions: ['pdf', 'docx', 'png', 'jpg', 'jpeg'],
0074 |     );
0075 |     if (result == null) return;
0076 |     if (!mounted) return;
0077 |     setState(() {
0078 |       for (final file in result.files) {
0079 |         if (file.bytes != null) {
0080 |           documents.add(
0081 |             SelectedDocument(
0082 |               name: file.name,
0083 |               mimeType: _mime(file.name),
0084 |               bytes: file.bytes!,
0085 |             ),
0086 |           );
0087 |         }
0088 |       }
0089 |     });
0090 |   }
0091 |
0092 |   // Read camera or library images and prepare them as uploadable documents.
0093 |   Future<void> _pickImages(ImageSource source) async {
0094 |     final List<XFile> images;
0095 |     if (source == ImageSource.gallery) {
0096 |       images = await picker.pickMultiImage(
0097 |           imageQuality: 90, maxWidth: 2500, maxHeight: 2500);
0098 |     } else {
0099 |       final image = await picker.pickImage(
0100 |           source: source, imageQuality: 90, maxWidth: 2500, maxHeight: 2500);
0101 |       images = image == null ? [] : [image];
0102 |     }
0103 |     final selected = <SelectedDocument>[];
0104 |     for (final image in images) {
0105 |       selected.add(
0106 |         SelectedDocument(
0107 |           name: image.name,
0108 |           mimeType: _mime(image.name),
0109 |           bytes: await image.readAsBytes(),
0110 |         ),
0111 |       );
0112 |     }
0113 |     if (mounted) setState(() => documents.addAll(selected));
0114 |   }
0115 |
0116 |   // Offer all document sources in one short menu instead of filling the page with buttons.
0117 |   Future<void> _addDocuments() async {
0118 |     final source = await showModalBottomSheet<_DocumentSource>(
0119 |       context: context,
0120 |       builder: (context) => SafeArea(
0121 |         child: Padding(
0122 |           padding: const EdgeInsets.symmetric(vertical: 12),
0123 |           child: Column(mainAxisSize: MainAxisSize.min, children: [
0124 |             ListTile(
0125 |                 leading: const Icon(Icons.camera_alt_outlined),
0126 |                 title: const Text('Take a photo'),
0127 |                 onTap: () => Navigator.pop(context, _DocumentSource.camera)),
0128 |             ListTile(
0129 |                 leading: const Icon(Icons.photo_library_outlined),
0130 |                 title: const Text('Choose photos'),
0131 |                 onTap: () => Navigator.pop(context, _DocumentSource.gallery)),
0132 |             ListTile(
0133 |                 leading: const Icon(Icons.attach_file),
0134 |                 title: const Text('Choose files'),
0135 |                 subtitle: const Text('PDF, Word or images'),
0136 |                 onTap: () => Navigator.pop(context, _DocumentSource.files)),
0137 |           ]),
0138 |         ),
0139 |       ),
0140 |     );
0141 |     if (!mounted || source == null) return;
0142 |     switch (source) {
0143 |       case _DocumentSource.camera:
0144 |         await _pickImages(ImageSource.camera);
0145 |       case _DocumentSource.gallery:
0146 |         await _pickImages(ImageSource.gallery);
0147 |       case _DocumentSource.files:
0148 |         await _pickFiles();
0149 |     }
0150 |   }
0151 |
0152 |   // Validate the form, upload a draft, and optionally open OCR processing.
0153 |   Future<void> _submit({bool extract = true}) async {
0154 |     // Check the file count and size before sending anything to the server.
0155 |     if (documents.isEmpty) {
0156 |       setState(() => error = 'Add at least one claim document.');
0157 |       return;
0158 |     }
0159 |     if (documents.length > 10) {
0160 |       setState(() => error = 'A claim can contain up to 10 documents.');
0161 |       return;
0162 |     }
0163 |     final oversized = documents
0164 |         .where((document) => document.bytes.length > 10 * 1024 * 1024)
0165 |         .toList();
0166 |     if (oversized.isNotEmpty) {
0167 |       setState(() => error = '${oversized.first.name} is larger than 10 MB.');
0168 |       return;
0169 |     }
0170 |     setState(() {
0171 |       busy = true;
0172 |       error = null;
0173 |       progress = null;
0174 |       uploadStage = _UploadStage.preparing;
0175 |     });
0176 |     _uploadCancel = CancelToken();
0177 |     try {
0178 |       final service = context.read<ClaimsProvider>().service;
0179 |       if (draftReference == null) {
0180 |         // Keep the draft reference so a later retry can reuse this upload.
0181 |         final claim = await service.create(documents,
0182 |             requestKey: requestKey,
0183 |             cancelToken: _uploadCancel,
0184 |             information: {
0185 |               'member_number': member.text.trim(),
0186 |               'policy_number': policy.text.trim(),
0187 |               'description': description.text.trim(),
0188 |               'treatment_date':
0189 |                   treatmentDate?.toIso8601String().substring(0, 10),
0190 |             }, onSendProgress: (sent, total) {
0191 |           if (mounted) {
0192 |             setState(() {
0193 |               // Sending all bytes does not mean the server has finished saving.
0194 |               progress = total > 0 ? (sent / total).clamp(0.0, 1.0) : null;
0195 |               uploadStage = total > 0 && sent >= total
0196 |                   ? _UploadStage.savingDocuments
0197 |                   : _UploadStage.sending;
0198 |             });
0199 |           }
0200 |         });
0201 |         draftReference = claim.reference;
0202 |       }
0203 |       if (!mounted) return;
0204 |       // Continue to OCR, or show the saved draft when extraction was not requested.
0205 |       Navigator.pushReplacement(
0206 |         context,
0207 |         MaterialPageRoute(
0208 |           builder: (_) => extract
0209 |               ? ProcessingScreen(reference: draftReference!)
0210 |               : ClaimDetailsScreen(reference: draftReference!),
0211 |         ),
0212 |       );
0213 |     } catch (exception) {
0214 |       if (mounted) setState(() => error = readableApiError(exception));
0215 |     } finally {
0216 |       if (mounted) setState(() => busy = false);
0217 |     }
0218 |   }
0219 |
0220 |   // Keep the main action visible while the client scrolls through documents or extra details.
0221 |   Widget _submissionFooter(BuildContext context) => SafeArea(
0222 |         top: false,
0223 |         child: Padding(
0224 |           padding: EdgeInsets.fromLTRB(
0225 |               20, 12, 20, MediaQuery.viewInsetsOf(context).bottom > 0 ? 8 : 16),
0226 |           child: Column(mainAxisSize: MainAxisSize.min, children: [
0227 |             if (error != null) ...[
0228 |               Text(error!,
0229 |                   style: TextStyle(color: Theme.of(context).colorScheme.error)),
0230 |               const SizedBox(height: 8),
0231 |             ],
0232 |             if (busy) ...[
0233 |               LinearProgressIndicator(
0234 |                   value: uploadStage == _UploadStage.sending ? progress : null),
0235 |               const SizedBox(height: 8),
0236 |               Text(
0237 |                   switch (uploadStage) {
0238 |                     _UploadStage.preparing => 'Preparing documents...',
0239 |                     _UploadStage.sending => progress == null
0240 |                         ? 'Uploading documents...'
0241 |                         : 'Uploading documents ${(progress! * 100).floor()}%',
0242 |                     _UploadStage.savingDocuments =>
0243 |                       'Finishing upload...',
0244 |                   },
0245 |                   textAlign: TextAlign.center),
0246 |               const SizedBox(height: 12),
0247 |             ],
0248 |             SizedBox(
0249 |                 width: double.infinity,
0250 |                 child: FilledButton.icon(
0251 |                   onPressed: busy || documents.isEmpty ? null : () => _submit(),
0252 |                   icon: busy
0253 |                       ? const SizedBox.square(
0254 |                           dimension: 18,
0255 |                           child: CircularProgressIndicator(strokeWidth: 2))
0256 |                       : const Icon(Icons.arrow_forward),
0257 |                   label: const Text('Continue'),
0258 |                 )),
0259 |             if (!busy) ...[
0260 |               const SizedBox(height: 8),
0261 |               Text('Review the details before submitting.',
0262 |                   textAlign: TextAlign.center,
0263 |                   style: Theme.of(context).textTheme.bodySmall),
0264 |             ],
0265 |           ]),
0266 |         ),
0267 |       );
0268 |
0269 |   // Additional information stays available without interrupting document selection.
0270 |   Widget _additionalDetails() => ExpansionTile(
0271 |         title: const Text('Additional details'),
0272 |         subtitle: const Text('Member, policy or treatment information'),
0273 |         tilePadding: EdgeInsets.zero,
0274 |         childrenPadding: const EdgeInsets.only(top: 8, bottom: 16),
0275 |         maintainState: true,
0276 |         children: [
0277 |           TextField(
0278 |               controller: member,
0279 |               enabled: !busy,
0280 |               decoration: const InputDecoration(labelText: 'Member number')),
0281 |           const SizedBox(height: 14),
0282 |           TextField(
0283 |               controller: policy,
0284 |               enabled: !busy,
0285 |               decoration: const InputDecoration(labelText: 'Policy number')),
0286 |           const SizedBox(height: 10),
0287 |           ListTile(
0288 |               contentPadding: EdgeInsets.zero,
0289 |               leading: const Icon(Icons.calendar_today_outlined),
0290 |               title: const Text('Treatment date'),
0291 |               subtitle: Text(treatmentDate == null
0292 |                   ? 'Choose a date'
0293 |                   : treatmentDate!.toIso8601String().substring(0, 10)),
0294 |               trailing: const Icon(Icons.chevron_right),
0295 |               onTap: busy
0296 |                   ? null
0297 |                   : () async {
0298 |                       final chosen = await showDatePicker(
0299 |                           context: context,
0300 |                           firstDate: DateTime(2000),
0301 |                           lastDate: DateTime.now(),
0302 |                           initialDate: treatmentDate ?? DateTime.now());
0303 |                       if (chosen != null && mounted) {
0304 |                         setState(() => treatmentDate = chosen);
0305 |                       }
0306 |                     }),
0307 |           const SizedBox(height: 10),
0308 |           TextField(
0309 |               controller: description,
0310 |               enabled: !busy,
0311 |               minLines: 2,
0312 |               maxLines: 4,
0313 |               maxLength: 2000,
0314 |               decoration: const InputDecoration(
0315 |                   labelText: 'Notes', alignLabelWithHint: true)),
0316 |         ],
0317 |       );
0318 |
0319 |   // Show documents first, with help and draft saving available from the top bar.
0320 |   @override
0321 |   Widget build(BuildContext context) => Scaffold(
0322 |         appBar: AppBar(title: const Text('New claim'), actions: [
0323 |           IconButton(
0324 |               tooltip: 'Help with documents',
0325 |               onPressed: busy
0326 |                   ? null
0327 |                   : () => Navigator.push(context,
0328 |                       MaterialPageRoute(builder: (_) => const HelpScreen())),
0329 |               icon: const Icon(Icons.help_outline)),
0330 |           PopupMenuButton<String>(
0331 |               tooltip: 'More options',
0332 |               enabled: !busy && documents.isNotEmpty,
0333 |               onSelected: (_) => _submit(extract: false),
0334 |               itemBuilder: (_) => const [
0335 |                     PopupMenuItem(
0336 |                         value: 'draft', child: Text('Save draft for later'))
0337 |                   ]),
0338 |         ]),
0339 |         bottomNavigationBar: _submissionFooter(context),
0340 |         body: ListView(
0341 |             padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
0342 |             children: [
0343 |               Text('Add your documents',
0344 |                   style: Theme.of(context)
0345 |                       .textTheme
0346 |                       .headlineSmall
0347 |                       ?.copyWith(fontWeight: FontWeight.w700)),
0348 |               const SizedBox(height: 8),
0349 |               const Text(
0350 |                   'Take a photo or choose your receipts and supporting documents.'),
0351 |               const SizedBox(height: 24),
0352 |               if (documents.isEmpty)
0353 |                 Card(
0354 |                     child: Padding(
0355 |                         padding: const EdgeInsets.all(24),
0356 |                         child: Column(children: [
0357 |                           Icon(Icons.receipt_long_outlined,
0358 |                               size: 40,
0359 |                               color: Theme.of(context).colorScheme.primary),
0360 |                           const SizedBox(height: 16),
0361 |                           OutlinedButton.icon(
0362 |                               onPressed: busy ? null : _addDocuments,
0363 |                               icon: const Icon(Icons.add),
0364 |                               label: const Text('Add documents')),
0365 |                           const SizedBox(height: 12),
0366 |                           Text('Up to 10 files, 10 MB each',
0367 |                               style: Theme.of(context).textTheme.bodySmall),
0368 |                         ])))
0369 |               else ...[
0370 |                 Wrap(
0371 |                     alignment: WrapAlignment.spaceBetween,
0372 |                     crossAxisAlignment: WrapCrossAlignment.center,
0373 |                     spacing: 12,
0374 |                     children: [
0375 |                       Text(
0376 |                           '${documents.length} document${documents.length == 1 ? '' : 's'}',
0377 |                           style: Theme.of(context).textTheme.titleMedium),
0378 |                       TextButton.icon(
0379 |                           onPressed: busy ? null : _addDocuments,
0380 |                           icon: const Icon(Icons.add),
0381 |                           label: const Text('Add documents')),
0382 |                     ]),
0383 |                 ...documents.asMap().entries.map((entry) => Padding(
0384 |                     padding: const EdgeInsets.only(bottom: 8),
0385 |                     child: Card(
0386 |                         child: ListTile(
0387 |                       leading: Icon(entry.value.mimeType.startsWith('image/')
0388 |                           ? Icons.image_outlined
0389 |                           : Icons.description_outlined),
0390 |                       title: Text(entry.value.name,
0391 |                           maxLines: 2, overflow: TextOverflow.ellipsis),
0392 |                       subtitle: Text(
0393 |                           '${(entry.value.bytes.length / 1024).toStringAsFixed(0)} KB'),
0394 |                       trailing: IconButton(
0395 |                           tooltip: 'Remove document',
0396 |                           onPressed: busy
0397 |                               ? null
0398 |                               : () =>
0399 |                                   setState(() => documents.removeAt(entry.key)),
0400 |                           icon: const Icon(Icons.close)),
0401 |                     )))),
0402 |               ],
0403 |               const SizedBox(height: 24),
0404 |               _additionalDetails(),
0405 |             ]),
0406 |       );
0407 | }
```

## mobile/claimlens_mobile/lib/screens/password_recovery_screen.dart

125 lines. SHA-256: `faf586da7c73ce128b8f84bc26c836c08173a19339d42dc6caf848ada28627bd`.

Symbols: `PasswordRecoveryScreen`: L10; `_PasswordRecoveryScreenState`: L18

```dart
0001 | // File purpose: Requests a password reset email for an existing account.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 |
0006 | import '../providers/auth_provider.dart';
0007 | import '../services/api_client.dart';
0008 |
0009 | // Defines the password recovery screen used in this part of the app.
0010 | class PasswordRecoveryScreen extends StatefulWidget {
0011 |   const PasswordRecoveryScreen({super.key, this.initialEmail = ''});
0012 |   final String initialEmail;
0013 |   @override
0014 |   State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
0015 | }
0016 |
0017 | // Keeps the changing values and actions for this screen or widget.
0018 | class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
0019 |   final form = GlobalKey<FormState>();
0020 |   late final email = TextEditingController(text: widget.initialEmail);
0021 |   bool busy = false;
0022 |   String? error, message;
0023 |
0024 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0025 |   @override
0026 |   void dispose() {
0027 |     email.dispose();
0028 |     super.dispose();
0029 |   }
0030 |
0031 |   // Validate the email and request a password reset message.
0032 |   Future<void> submit() async {
0033 |     if (busy || !form.currentState!.validate()) return;
0034 |     setState(() {
0035 |       busy = true;
0036 |       error = null;
0037 |     });
0038 |     try {
0039 |       final response = await context
0040 |           .read<AuthProvider>()
0041 |           .client
0042 |           .dio
0043 |           .post<Map<String, dynamic>>(
0044 |         '/auth/forgot-password',
0045 |         data: {'email': email.text.trim()},
0046 |       );
0047 |       if (mounted) {
0048 |         setState(() => message = response.data?['message'] as String? ??
0049 |             'Check your email for a password reset link.');
0050 |       }
0051 |     } catch (exception) {
0052 |       if (mounted) setState(() => error = readableApiError(exception));
0053 |     } finally {
0054 |       if (mounted) setState(() => busy = false);
0055 |     }
0056 |   }
0057 |
0058 |   // Build the visible layout from the current values and connect its user actions.
0059 |   @override
0060 |   Widget build(BuildContext context) => Scaffold(
0061 |         appBar: AppBar(title: const Text('Reset password')),
0062 |         body: SafeArea(
0063 |             child: Center(
0064 |                 child: SingleChildScrollView(
0065 |           padding: const EdgeInsets.all(24),
0066 |           child: ConstrainedBox(
0067 |               constraints: const BoxConstraints(maxWidth: 440),
0068 |               child: Form(
0069 |                 key: form,
0070 |                 child: Column(
0071 |                     crossAxisAlignment: CrossAxisAlignment.stretch,
0072 |                     children: [
0073 |                       Icon(Icons.lock_reset,
0074 |                           size: 48,
0075 |                           color: Theme.of(context).colorScheme.primary),
0076 |                       const SizedBox(height: 16),
0077 |                       Text('Recover your account',
0078 |                           textAlign: TextAlign.center,
0079 |                           style: Theme.of(context).textTheme.headlineSmall),
0080 |                       const SizedBox(height: 12),
0081 |                       const Text(
0082 |                           'We will email you a secure link to choose a new password.',
0083 |                           textAlign: TextAlign.center),
0084 |                       const SizedBox(height: 24),
0085 |                       if (message == null) ...[
0086 |                         TextFormField(
0087 |                             controller: email,
0088 |                             enabled: !busy,
0089 |                             keyboardType: TextInputType.emailAddress,
0090 |                             autocorrect: false,
0091 |                             decoration:
0092 |                                 const InputDecoration(labelText: 'Email'),
0093 |                             validator: (v) =>
0094 |                                 RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
0095 |                                         .hasMatch(v?.trim() ?? '')
0096 |                                     ? null
0097 |                                     : 'Enter a valid email.'),
0098 |                         const SizedBox(height: 24),
0099 |                         FilledButton(
0100 |                             onPressed: busy ? null : submit,
0101 |                             child: Padding(
0102 |                                 padding: const EdgeInsets.all(12),
0103 |                                 child: busy
0104 |                                     ? const SizedBox.square(
0105 |                                         dimension: 20,
0106 |                                         child: CircularProgressIndicator(
0107 |                                             strokeWidth: 2))
0108 |                                     : const Text('Send reset link'))),
0109 |                       ] else
0110 |                         Text(message!),
0111 |                       if (error != null)
0112 |                         Padding(
0113 |                             padding: const EdgeInsets.only(top: 16),
0114 |                             child: Text(error!,
0115 |                                 style: TextStyle(
0116 |                                     color:
0117 |                                         Theme.of(context).colorScheme.error))),
0118 |                       TextButton(
0119 |                           onPressed: busy ? null : () => Navigator.pop(context),
0120 |                           child: const Text('Back to sign in')),
0121 |                     ]),
0122 |               )),
0123 |         ))),
0124 |       );
0125 | }
```

## mobile/claimlens_mobile/lib/screens/processing_screen.dart

140 lines. SHA-256: `661746eb4b288230cce4186dbe08373fabc04788f2308c2404cc0ddd2aa6ef93`.

Symbols: `ProcessingScreen`: L12; `_ProcessingScreenState`: L20

```dart
0001 | // File purpose: Requests OCR processing and waits for the claim's processing result.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 |
0006 | import '../providers/claims_provider.dart';
0007 | import '../services/api_client.dart';
0008 | import 'extracted_info_screen.dart';
0009 | import 'claim_details_screen.dart';
0010 |
0011 | // Defines the processing screen used in this part of the app.
0012 | class ProcessingScreen extends StatefulWidget {
0013 |   const ProcessingScreen({super.key, required this.reference});
0014 |   final String reference;
0015 |   @override
0016 |   State<ProcessingScreen> createState() => _ProcessingScreenState();
0017 | }
0018 |
0019 | // Keeps the changing values and actions for this screen or widget.
0020 | class _ProcessingScreenState extends State<ProcessingScreen> {
0021 |   String? error;
0022 |   bool running = true;
0023 |
0024 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0025 |   @override
0026 |   void initState() {
0027 |     super.initState();
0028 |     WidgetsBinding.instance.addPostFrameCallback((_) => _process());
0029 |   }
0030 |
0031 |   // Start document reading and poll the claim until processing completes or fails.
0032 |   Future<void> _process() async {
0033 |     setState(() {
0034 |       running = true;
0035 |       error = null;
0036 |     });
0037 |     try {
0038 |       final service = context.read<ClaimsProvider>().service;
0039 |       final current = await service.details(widget.reference);
0040 |       if (current.status != 'PROCESSING') {
0041 |         await service.process(widget.reference);
0042 |       }
0043 |       var details = await service.details(widget.reference);
0044 |       final deadline = DateTime.now().add(const Duration(minutes: 10));
0045 |       while (mounted &&
0046 |           details.status == 'PROCESSING' &&
0047 |           DateTime.now().isBefore(deadline)) {
0048 |         await Future<void>.delayed(const Duration(seconds: 3));
0049 |         if (!mounted) return;
0050 |         details = await service.details(widget.reference);
0051 |       }
0052 |       if (details.status == 'PROCESSING') {
0053 |         throw Exception(
0054 |             'Processing is continuing. You can return to Claims and check its progress.');
0055 |       }
0056 |       if (details.status == 'PROCESSING_FAILED') {
0057 |         throw Exception(
0058 |             'Processing did not finish. Retry, or enter the document information manually.');
0059 |       }
0060 |       if (!mounted) return;
0061 |       Navigator.pushReplacement(
0062 |         context,
0063 |         MaterialPageRoute(
0064 |           builder: (_) => details.status == 'UPLOADED'
0065 |               ? ExtractedInfoScreen(reference: widget.reference)
0066 |               : ClaimDetailsScreen(reference: widget.reference),
0067 |         ),
0068 |       );
0069 |     } catch (exception) {
0070 |       if (mounted) setState(() => error = readableApiError(exception));
0071 |     } finally {
0072 |       if (mounted) setState(() => running = false);
0073 |     }
0074 |   }
0075 |
0076 |   // Build the visible layout from the current values and connect its user actions.
0077 |   @override
0078 |   Widget build(BuildContext context) => Scaffold(
0079 |         appBar: AppBar(title: Text(widget.reference)),
0080 |         body: Center(
0081 |           child: Padding(
0082 |             padding: const EdgeInsets.all(28),
0083 |             child: Column(
0084 |               mainAxisSize: MainAxisSize.min,
0085 |               children: [
0086 |                 if (running) ...[
0087 |                   const CircularProgressIndicator(),
0088 |                   const SizedBox(height: 24),
0089 |                   Text(
0090 |                     'Reading your documents',
0091 |                     style: Theme.of(context).textTheme.headlineSmall?.copyWith(
0092 |                           fontWeight: FontWeight.w800,
0093 |                         ),
0094 |                   ),
0095 |                   const SizedBox(height: 8),
0096 |                   const Text(
0097 |                     'Text extraction and OCR are identifying patient, provider, dates, and payable totals. Large scanned PDFs can take longer.',
0098 |                     textAlign: TextAlign.center,
0099 |                   ),
0100 |                 ] else ...[
0101 |                   Icon(
0102 |                     Icons.error_outline,
0103 |                     size: 52,
0104 |                     color: Theme.of(context).colorScheme.error,
0105 |                   ),
0106 |                   const SizedBox(height: 16),
0107 |                   Text(
0108 |                     'Processing needs attention',
0109 |                     style: Theme.of(context).textTheme.headlineSmall?.copyWith(
0110 |                           fontWeight: FontWeight.w800,
0111 |                         ),
0112 |                   ),
0113 |                   const SizedBox(height: 8),
0114 |                   Text(
0115 |                     error ?? 'Processing did not finish.',
0116 |                     textAlign: TextAlign.center,
0117 |                   ),
0118 |                   const SizedBox(height: 20),
0119 |                   FilledButton.icon(
0120 |                     onPressed: _process,
0121 |                     icon: const Icon(Icons.refresh),
0122 |                     label: const Text('Retry'),
0123 |                   ),
0124 |                   TextButton(
0125 |                     onPressed: () => Navigator.pushReplacement(
0126 |                       context,
0127 |                       MaterialPageRoute(
0128 |                         builder: (_) =>
0129 |                             ExtractedInfoScreen(reference: widget.reference),
0130 |                       ),
0131 |                     ),
0132 |                     child: const Text('Enter information manually'),
0133 |                   ),
0134 |                 ],
0135 |               ],
0136 |             ),
0137 |           ),
0138 |         ),
0139 |       );
0140 | }
```

## mobile/claimlens_mobile/lib/screens/profile_screen.dart

199 lines. SHA-256: `bbce0731255fe59acf1815e684994b30bc42ded3d6746781010dbacd111bd777`.

Symbols: `ProfileScreen`: L11

```dart
0001 | // File purpose: Shows account details and forms for profile, password, and preference changes.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 | import '../providers/auth_provider.dart';
0006 | import '../services/workspace_service.dart';
0007 | import '../widgets/workspace_form.dart';
0008 | import '../services/api_client.dart';
0009 |
0010 | // Defines the profile screen used in this part of the app.
0011 | class ProfileScreen extends StatelessWidget {
0012 |   const ProfileScreen({super.key});
0013 |   // Build the visible layout from the current values and connect its user actions.
0014 |   @override
0015 |   Widget build(BuildContext context) {
0016 |     final auth = context.watch<AuthProvider>();
0017 |     final user = auth.user!;
0018 |     Future<void> edit() async {
0019 |       await workspaceForm(context,
0020 |           title: 'Account settings',
0021 |           fields: [
0022 |             FormEntry('display_name', 'Full name', value: user.displayName),
0023 |             FormEntry('phone', 'Phone number',
0024 |                 value: user.phone, required: false),
0025 |             FormEntry('theme', 'Appearance',
0026 |                 value: user.theme,
0027 |                 options: labelOptions(['system', 'light', 'dark'])),
0028 |             FormEntry('notifications_enabled', 'Claim notifications',
0029 |                 value: user.notificationsEnabled.toString(),
0030 |                 options: const {
0031 |                   'true': 'Allow updates and unread badge',
0032 |                   'false': 'Mute push alerts and unread badge'
0033 |                 })
0034 |           ],
0035 |           submit: (v) => auth.updateProfile({
0036 |                 ...v,
0037 |                 'notifications_enabled': v['notifications_enabled'] == 'true'
0038 |               }));
0039 |     }
0040 |
0041 |     return Scaffold(
0042 |         appBar: AppBar(title: const Text('Account & settings')),
0043 |         body: ListView(padding: const EdgeInsets.all(20), children: [
0044 |           if (user.isClient && user.verificationRequired && !user.emailVerified)
0045 |             Card(
0046 |                 color: Theme.of(context).colorScheme.secondaryContainer,
0047 |                 child: Padding(
0048 |                     padding: const EdgeInsets.all(18),
0049 |                     child: Column(
0050 |                         crossAxisAlignment: CrossAxisAlignment.start,
0051 |                         children: [
0052 |                           Text('Verify your email',
0053 |                               style: Theme.of(context).textTheme.titleMedium),
0054 |                           const SizedBox(height: 8),
0055 |                           const Text(
0056 |                               'Open the link in your verification email, then refresh your account. Public signup accounts must verify before submitting claims.'),
0057 |                           Wrap(spacing: 8, children: [
0058 |                             TextButton(
0059 |                                 onPressed: () async {
0060 |                                   try {
0061 |                                     final response = await workspaceApi(context)
0062 |                                         .post<Map<String, dynamic>>(
0063 |                                             '/auth/verification-email');
0064 |                                     if (context.mounted) {
0065 |                                       ScaffoldMessenger.of(context)
0066 |                                           .showSnackBar(SnackBar(
0067 |                                               content: Text(
0068 |                                                   response.data!['message']
0069 |                                                       as String)));
0070 |                                     }
0071 |                                   } catch (e) {
0072 |                                     if (context.mounted) {
0073 |                                       ScaffoldMessenger.of(context)
0074 |                                           .showSnackBar(SnackBar(
0075 |                                               content:
0076 |                                                   Text(readableApiError(e))));
0077 |                                     }
0078 |                                   }
0079 |                                 },
0080 |                                 child: const Text('Send verification email')),
0081 |                             TextButton(
0082 |                                 onPressed: () async {
0083 |                                   try {
0084 |                                     await auth.reloadProfile(
0085 |                                         refreshToken: true);
0086 |                                   } catch (e) {
0087 |                                     if (context.mounted) {
0088 |                                       ScaffoldMessenger.of(context)
0089 |                                           .showSnackBar(SnackBar(
0090 |                                               content:
0091 |                                                   Text(readableApiError(e))));
0092 |                                     }
0093 |                                   }
0094 |                                 },
0095 |                                 child: const Text('I’ve verified my email'))
0096 |                           ])
0097 |                         ]))),
0098 |           Card(
0099 |               child: Padding(
0100 |                   padding: const EdgeInsets.all(24),
0101 |                   child: Column(children: [
0102 |                     CircleAvatar(
0103 |                         radius: 36,
0104 |                         child: Text(
0105 |                             user.displayName.isEmpty
0106 |                                 ? '?'
0107 |                                 : user.displayName[0].toUpperCase(),
0108 |                             style: const TextStyle(fontSize: 28))),
0109 |                     const SizedBox(height: 16),
0110 |                     Text(user.displayName,
0111 |                         style: Theme.of(context).textTheme.headlineSmall,
0112 |                         textAlign: TextAlign.center),
0113 |                     const SizedBox(height: 4),
0114 |                     Text(user.email ?? '', textAlign: TextAlign.center),
0115 |                     Chip(label: Text(friendlyLabel(user.role))),
0116 |                     if (user.phone.isNotEmpty) Text(user.phone)
0117 |                   ]))),
0118 |           const SizedBox(height: 20),
0119 |           Card(
0120 |               child: Column(children: [
0121 |             ListTile(
0122 |                 leading: const Icon(Icons.manage_accounts_outlined),
0123 |                 title: const Text('Personal information'),
0124 |                 subtitle: const Text('Update your name and phone number'),
0125 |                 trailing: const Icon(Icons.chevron_right),
0126 |                 onTap: edit),
0127 |             const Divider(height: 1),
0128 |             ListTile(
0129 |                 leading: const Icon(Icons.palette_outlined),
0130 |                 title: const Text('Appearance & notifications'),
0131 |                 subtitle: Text('${friendlyLabel(user.theme)} theme'),
0132 |                 trailing: const Icon(Icons.chevron_right),
0133 |                 onTap: edit),
0134 |             const Divider(height: 1),
0135 |             ListTile(
0136 |                 leading: const Icon(Icons.lock_outline),
0137 |                 title: const Text('Change password'),
0138 |                 subtitle: const Text('Keep your account secure'),
0139 |                 trailing: const Icon(Icons.chevron_right),
0140 |                 onTap: () => workspaceForm(context,
0141 |                         title: 'Change password',
0142 |                         fields: const [
0143 |                           FormEntry('current', 'Current password',
0144 |                               secret: true),
0145 |                           FormEntry('password',
0146 |                               'New password (at least 12 characters)',
0147 |                               secret: true),
0148 |                           FormEntry('confirm', 'Confirm new password',
0149 |                               secret: true)
0150 |                         ], submit: (v) async {
0151 |                       if (v['password'] != v['confirm']) {
0152 |                         throw Exception('The new passwords do not match.');
0153 |                       }
0154 |                       if (v['password']!.length < 12) {
0155 |                         throw Exception('Use at least 12 characters.');
0156 |                       }
0157 |                       await auth.changePassword(v['current']!, v['password']!);
0158 |                     }))
0159 |           ])),
0160 |           const SizedBox(height: 24),
0161 |           OutlinedButton.icon(
0162 |               onPressed: auth.lock,
0163 |               icon: const Icon(Icons.lock_outline),
0164 |               label: const Text('Lock this session')),
0165 |           const SizedBox(height: 12),
0166 |           OutlinedButton.icon(
0167 |               icon: const Icon(Icons.logout),
0168 |               label: const Text('Sign out'),
0169 |               onPressed: auth.busy
0170 |                   ? null
0171 |                   : () async {
0172 |                       final confirmed = await showDialog<bool>(
0173 |                           context: context,
0174 |                           builder: (c) => AlertDialog(
0175 |                                   title: const Text('Sign out?'),
0176 |                                   content: const Text(
0177 |                                       'You can sign in again to access your claims.'),
0178 |                                   actions: [
0179 |                                     TextButton(
0180 |                                         onPressed: () =>
0181 |                                             Navigator.pop(c, false),
0182 |                                         child: const Text('Cancel')),
0183 |                                     FilledButton(
0184 |                                         onPressed: () => Navigator.pop(c, true),
0185 |                                         child: const Text('Sign out'))
0186 |                                   ]));
0187 |                       if (confirmed == true && context.mounted) {
0188 |                         Navigator.of(context)
0189 |                             .popUntil((route) => route.isFirst);
0190 |                         await auth.logout();
0191 |                       }
0192 |                     }),
0193 |           const SizedBox(height: 20),
0194 |           Text('ClaimLens\nMedical claims, clearly managed.',
0195 |               textAlign: TextAlign.center,
0196 |               style: Theme.of(context).textTheme.bodySmall),
0197 |         ]));
0198 |   }
0199 | }
```

## mobile/claimlens_mobile/lib/screens/required_password_screen.dart

121 lines. SHA-256: `36afb1b5d069432ba2563d139047c708358092bb9d4608da29827fd01bebd2af`.

Symbols: `RequiredPasswordScreen`: L9; `_RequiredPasswordScreenState`: L16

```dart
0001 | // File purpose: Requires a replacement password when an account has a temporary password.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 | import '../providers/auth_provider.dart';
0006 | import '../services/api_client.dart';
0007 |
0008 | // Defines the required password screen used in this part of the app.
0009 | class RequiredPasswordScreen extends StatefulWidget {
0010 |   const RequiredPasswordScreen({super.key});
0011 |   @override
0012 |   State<RequiredPasswordScreen> createState() => _RequiredPasswordScreenState();
0013 | }
0014 |
0015 | // Keeps the changing values and actions for this screen or widget.
0016 | class _RequiredPasswordScreenState extends State<RequiredPasswordScreen> {
0017 |   final key = GlobalKey<FormState>();
0018 |   final current = TextEditingController(),
0019 |       password = TextEditingController(),
0020 |       confirm = TextEditingController();
0021 |   bool busy = false;
0022 |   String? error;
0023 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0024 |   @override
0025 |   void dispose() {
0026 |     current.dispose();
0027 |     password.dispose();
0028 |     confirm.dispose();
0029 |     super.dispose();
0030 |   }
0031 |
0032 |   // Validate and save a replacement for the temporary account password.
0033 |   Future<void> save() async {
0034 |     if (!key.currentState!.validate()) return;
0035 |     setState(() {
0036 |       busy = true;
0037 |       error = null;
0038 |     });
0039 |     try {
0040 |       await context
0041 |           .read<AuthProvider>()
0042 |           .changePassword(current.text, password.text);
0043 |     } catch (e) {
0044 |       if (mounted) setState(() => error = readableApiError(e));
0045 |     } finally {
0046 |       if (mounted) setState(() => busy = false);
0047 |     }
0048 |   }
0049 |
0050 |   // Build the visible layout from the current values and connect its user actions.
0051 |   @override
0052 |   Widget build(BuildContext context) => Scaffold(
0053 |       appBar: AppBar(title: const Text('Secure your account')),
0054 |       body: SafeArea(
0055 |           child: Center(
0056 |               child: SingleChildScrollView(
0057 |                   padding: const EdgeInsets.all(24),
0058 |                   child: ConstrainedBox(
0059 |                       constraints: const BoxConstraints(maxWidth: 440),
0060 |                       child: Form(
0061 |                           key: key,
0062 |                           child: Column(
0063 |                               crossAxisAlignment: CrossAxisAlignment.stretch,
0064 |                               children: [
0065 |                                 const Icon(Icons.lock_reset, size: 56),
0066 |                                 const SizedBox(height: 20),
0067 |                                 Text('Choose your own password',
0068 |                                     style: Theme.of(context)
0069 |                                         .textTheme
0070 |                                         .headlineSmall),
0071 |                                 const SizedBox(height: 12),
0072 |                                 const Text(
0073 |                                     'Your administrator set a temporary password. Change it before continuing to your workspace.'),
0074 |                                 const SizedBox(height: 24),
0075 |                                 TextFormField(
0076 |                                     controller: current,
0077 |                                     obscureText: true,
0078 |                                     decoration: const InputDecoration(
0079 |                                         labelText: 'Temporary password'),
0080 |                                     validator: (v) => (v ?? '').isEmpty
0081 |                                         ? 'Enter your temporary password'
0082 |                                         : null),
0083 |                                 const SizedBox(height: 16),
0084 |                                 TextFormField(
0085 |                                     controller: password,
0086 |                                     obscureText: true,
0087 |                                     decoration: const InputDecoration(
0088 |                                         labelText: 'New password'),
0089 |                                     validator: (v) => (v ?? '').length < 12
0090 |                                         ? 'Use at least 12 characters'
0091 |                                         : v == current.text
0092 |                                             ? 'Choose a different password'
0093 |                                             : null),
0094 |                                 const SizedBox(height: 16),
0095 |                                 TextFormField(
0096 |                                     controller: confirm,
0097 |                                     obscureText: true,
0098 |                                     decoration: const InputDecoration(
0099 |                                         labelText: 'Confirm new password'),
0100 |                                     validator: (v) => v != password.text
0101 |                                         ? 'Passwords do not match'
0102 |                                         : null),
0103 |                                 const SizedBox(height: 20),
0104 |                                 if (error != null)
0105 |                                   Text(error!,
0106 |                                       style: TextStyle(
0107 |                                           color: Theme.of(context)
0108 |                                               .colorScheme
0109 |                                               .error)),
0110 |                                 FilledButton(
0111 |                                     onPressed: busy ? null : save,
0112 |                                     child: Text(busy
0113 |                                         ? 'Saving…'
0114 |                                         : 'Save password & continue')),
0115 |                                 TextButton(
0116 |                                     onPressed: busy
0117 |                                         ? null
0118 |                                         : context.read<AuthProvider>().logout,
0119 |                                     child: const Text('Sign out'))
0120 |                               ])))))));
0121 | }
```

## mobile/claimlens_mobile/lib/screens/signup_screen.dart

222 lines. SHA-256: `add3f6bebaba7ee5c2c2ec2013d5fb3061411114243148df3529bb8bc9789c1b`.

Symbols: `SignupScreen`: L10; `_SignupScreenState`: L19

```dart
0001 | // File purpose: Registers a new client account and explains the email confirmation step.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:provider/provider.dart';
0005 |
0006 | import '../providers/auth_provider.dart';
0007 | import '../services/api_client.dart';
0008 |
0009 | // Defines the signup screen used in this part of the app.
0010 | class SignupScreen extends StatefulWidget {
0011 |   const SignupScreen({super.key, this.initialEmail = ''});
0012 |   final String initialEmail;
0013 |
0014 |   @override
0015 |   State<SignupScreen> createState() => _SignupScreenState();
0016 | }
0017 |
0018 | // Keeps the changing values and actions for this screen or widget.
0019 | class _SignupScreenState extends State<SignupScreen> {
0020 |   final form = GlobalKey<FormState>();
0021 |   final name = TextEditingController();
0022 |   late final email = TextEditingController(text: widget.initialEmail);
0023 |   final password = TextEditingController();
0024 |   final confirm = TextEditingController();
0025 |   bool busy = false, hidden = true;
0026 |   String? error, success;
0027 |
0028 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0029 |   @override
0030 |   void dispose() {
0031 |     for (final controller in [name, email, password, confirm]) {
0032 |       controller.dispose();
0033 |     }
0034 |     super.dispose();
0035 |   }
0036 |
0037 |   // Return to sign-in after the client has created an account.
0038 |   void backToLogin() =>
0039 |       Navigator.pop(context, success == null ? null : email.text.trim());
0040 |
0041 |   // Validate registration details, request a client account, and show the email confirmation instructions.
0042 |   Future<void> submit() async {
0043 |     if (busy || !form.currentState!.validate()) return;
0044 |     FocusScope.of(context).unfocus();
0045 |     setState(() {
0046 |       busy = true;
0047 |       error = null;
0048 |     });
0049 |     try {
0050 |       final response = await context
0051 |           .read<AuthProvider>()
0052 |           .client
0053 |           .dio
0054 |           .post<Map<String, dynamic>>(
0055 |         '/auth/signup',
0056 |         data: {
0057 |           'display_name': name.text.trim(),
0058 |           'email': email.text.trim(),
0059 |           'password': password.text,
0060 |         },
0061 |       );
0062 |       if (!mounted) return;
0063 |       setState(() {
0064 |         success = response.data?['message'] as String? ??
0065 |             'Account created. You can now sign in.';
0066 |         password.clear();
0067 |         confirm.clear();
0068 |       });
0069 |     } catch (exception) {
0070 |       if (mounted) setState(() => error = readableApiError(exception));
0071 |     } finally {
0072 |       if (mounted) setState(() => busy = false);
0073 |     }
0074 |   }
0075 |
0076 |   // Build the visible layout from the current values and connect its user actions.
0077 |   @override
0078 |   Widget build(BuildContext context) => Scaffold(
0079 |         appBar: AppBar(
0080 |             title: const Text('Sign up'),
0081 |             leading: IconButton(
0082 |               tooltip: 'Back to sign in',
0083 |               onPressed: busy ? null : backToLogin,
0084 |               icon: const Icon(Icons.arrow_back),
0085 |             )),
0086 |         body: SafeArea(
0087 |             child: Center(
0088 |                 child: SingleChildScrollView(
0089 |           padding: const EdgeInsets.all(24),
0090 |           child: ConstrainedBox(
0091 |               constraints: const BoxConstraints(maxWidth: 440),
0092 |               child: Form(
0093 |                 key: form,
0094 |                 child: Column(
0095 |                     crossAxisAlignment: CrossAxisAlignment.stretch,
0096 |                     children: [
0097 |                       Icon(
0098 |                           success == null
0099 |                               ? Icons.person_add_alt_1
0100 |                               : Icons.check_circle_outline,
0101 |                           size: 54,
0102 |                           color: Theme.of(context).colorScheme.primary),
0103 |                       const SizedBox(height: 16),
0104 |                       Text(
0105 |                           success == null
0106 |                               ? 'Join claimelens'
0107 |                               : 'Your account is ready',
0108 |                           textAlign: TextAlign.center,
0109 |                           style: Theme.of(context)
0110 |                               .textTheme
0111 |                               .headlineSmall
0112 |                               ?.copyWith(fontWeight: FontWeight.w800)),
0113 |                       const SizedBox(height: 8),
0114 |                       if (success == null) ...[
0115 |                         const Text(
0116 |                             'Create a client account to submit and track your medical claims.',
0117 |                             textAlign: TextAlign.center),
0118 |                         const SizedBox(height: 24),
0119 |                         TextFormField(
0120 |                             controller: name,
0121 |                             enabled: !busy,
0122 |                             textCapitalization: TextCapitalization.words,
0123 |                             autofillHints: const [AutofillHints.name],
0124 |                             decoration: const InputDecoration(
0125 |                                 labelText: 'Full name',
0126 |                                 prefixIcon: Icon(Icons.person_outline)),
0127 |                             validator: (v) => (v?.trim().length ?? 0) < 2 ||
0128 |                                     (v?.trim().length ?? 0) > 120
0129 |                                 ? 'Enter a name between 2 and 120 characters.'
0130 |                                 : null),
0131 |                         const SizedBox(height: 16),
0132 |                         TextFormField(
0133 |                             controller: email,
0134 |                             enabled: !busy,
0135 |                             keyboardType: TextInputType.emailAddress,
0136 |                             autofillHints: const [AutofillHints.email],
0137 |                             autocorrect: false,
0138 |                             decoration: const InputDecoration(
0139 |                                 labelText: 'Email',
0140 |                                 prefixIcon: Icon(Icons.email_outlined)),
0141 |                             validator: (v) =>
0142 |                                 RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
0143 |                                         .hasMatch(v?.trim() ?? '')
0144 |                                     ? null
0145 |                                     : 'Enter a valid email.'),
0146 |                         const SizedBox(height: 16),
0147 |                         TextFormField(
0148 |                             controller: password,
0149 |                             enabled: !busy,
0150 |                             obscureText: hidden,
0151 |                             autofillHints: const [AutofillHints.newPassword],
0152 |                             autocorrect: false,
0153 |                             enableSuggestions: false,
0154 |                             decoration: InputDecoration(
0155 |                                 labelText: 'Password',
0156 |                                 helperText: 'Use 12 to 128 characters.',
0157 |                                 prefixIcon: const Icon(Icons.lock_outline),
0158 |                                 suffixIcon: IconButton(
0159 |                                     tooltip: hidden
0160 |                                         ? 'Show password'
0161 |                                         : 'Hide password',
0162 |                                     onPressed: () =>
0163 |                                         setState(() => hidden = !hidden),
0164 |                                     icon: Icon(hidden
0165 |                                         ? Icons.visibility
0166 |                                         : Icons.visibility_off))),
0167 |                             validator: (v) =>
0168 |                                 (v?.length ?? 0) < 8 || (v?.length ?? 0) > 128
0169 |                                     ? 'Use 12 to 128 characters.'
0170 |                                     : null),
0171 |                         const SizedBox(height: 16),
0172 |                         TextFormField(
0173 |                             controller: confirm,
0174 |                             enabled: !busy,
0175 |                             obscureText: true,
0176 |                             autocorrect: false,
0177 |                             enableSuggestions: false,
0178 |                             decoration: const InputDecoration(
0179 |                                 labelText: 'Confirm password',
0180 |                                 prefixIcon: Icon(Icons.lock_outline)),
0181 |                             validator: (v) => v != password.text
0182 |                                 ? 'Passwords do not match.'
0183 |                                 : null),
0184 |                         const SizedBox(height: 20),
0185 |                         if (error != null)
0186 |                           Padding(
0187 |                               padding: const EdgeInsets.only(bottom: 12),
0188 |                               child: Text(error!,
0189 |                                   style: TextStyle(
0190 |                                       color: Theme.of(context)
0191 |                                           .colorScheme
0192 |                                           .error))),
0193 |                         FilledButton(
0194 |                             onPressed: busy ? null : submit,
0195 |                             child: Padding(
0196 |                                 padding:
0197 |                                     const EdgeInsets.symmetric(vertical: 14),
0198 |                                 child: busy
0199 |                                     ? const SizedBox.square(
0200 |                                         dimension: 20,
0201 |                                         child: CircularProgressIndicator(
0202 |                                             strokeWidth: 2))
0203 |                                     : const Text('Create account'))),
0204 |                         const SizedBox(height: 16),
0205 |                         const Text(
0206 |                             'Administrator, claims officer, and supervisor accounts are provided by your organisation. Staff use the same sign-in page.',
0207 |                             textAlign: TextAlign.center),
0208 |                       ] else ...[
0209 |                         const SizedBox(height: 16),
0210 |                         Text(success!, textAlign: TextAlign.center),
0211 |                         const SizedBox(height: 16),
0212 |                       ],
0213 |                       TextButton(
0214 |                           onPressed: busy ? null : backToLogin,
0215 |                           child: Text(success == null
0216 |                               ? 'Already have an account? Sign in'
0217 |                               : 'Back to sign in')),
0218 |                     ]),
0219 |               )),
0220 |         ))),
0221 |       );
0222 | }
```

## mobile/claimlens_mobile/lib/screens/splash_screen.dart

36 lines. SHA-256: `e274dda982b1b9cc99d807c80d79b7e96c4059cc98f3709d6cdf384e92c6ea8c`.

Symbols: `SplashScreen`: L7

```dart
0001 | // File purpose: Shows a loading screen while the saved session is checked.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import '../widgets/claimlens_logo.dart';
0005 |
0006 | // Defines the splash screen used in this part of the app.
0007 | class SplashScreen extends StatelessWidget {
0008 |   const SplashScreen({super.key});
0009 |
0010 |   // Build the visible layout from the current values and connect its user actions.
0011 |   @override
0012 |   Widget build(BuildContext context) => Scaffold(
0013 |         body: Center(
0014 |           child: Column(
0015 |             mainAxisSize: MainAxisSize.min,
0016 |             children: [
0017 |               const ClaimLensLogo(size: 72),
0018 |               const SizedBox(height: 18),
0019 |               Text(
0020 |                 'ClaimLens',
0021 |                 style: Theme.of(
0022 |                   context,
0023 |                 )
0024 |                     .textTheme
0025 |                     .headlineMedium
0026 |                     ?.copyWith(fontWeight: FontWeight.w900),
0027 |               ),
0028 |               const SizedBox(height: 18),
0029 |               const CircularProgressIndicator(),
0030 |               const SizedBox(height: 12),
0031 |               const Text('Restoring your secure session...'),
0032 |             ],
0033 |           ),
0034 |         ),
0035 |       );
0036 | }
```

## mobile/claimlens_mobile/lib/screens/staff_review_screen.dart

272 lines. SHA-256: `ecde4bab84fbc0a25b3c71a6f47c9c03be34778b0b4e210818119ccec927121f`.

Symbols: `StaffReviewScreen`: L11; `_StaffReviewScreenState`: L19

```dart
0001 | // File purpose: Lets staff check source files and save corrections to names, fields, and document amounts.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'document_preview_screen.dart';
0005 | import '../models/claim.dart';
0006 | import '../services/api_client.dart';
0007 | import '../services/workspace_service.dart';
0008 | import '../widgets/ocr_review_hint.dart';
0009 |
0010 | // Defines the staff review screen used in this part of the app.
0011 | class StaffReviewScreen extends StatefulWidget {
0012 |   const StaffReviewScreen({super.key, required this.claim});
0013 |   final ClaimDetails claim;
0014 |   @override
0015 |   State<StaffReviewScreen> createState() => _StaffReviewScreenState();
0016 | }
0017 |
0018 | // Keeps the changing values and actions for this screen or widget.
0019 | class _StaffReviewScreenState extends State<StaffReviewScreen> {
0020 |   final key = GlobalKey<FormState>();
0021 |   late final patient = TextEditingController(text: widget.claim.patientName);
0022 |   late final provider = TextEditingController(text: widget.claim.providerName);
0023 |   late final amounts = {
0024 |     for (final d in widget.claim.documents)
0025 |       d.id: TextEditingController(
0026 |           text: (d.confirmedAmount ?? d.extractedAmount)?.toStringAsFixed(2) ??
0027 |               '')
0028 |   };
0029 |   late final currencies = {
0030 |     for (final d in widget.claim.documents)
0031 |       d.id: TextEditingController(
0032 |           text: d.confirmedCurrency ??
0033 |               d.extractedCurrency ??
0034 |               widget.claim.currency)
0035 |   };
0036 |   late final included = {
0037 |     for (final d in widget.claim.documents)
0038 |       d.id: d.includeInTotal && d.duplicateOf == null
0039 |   };
0040 |   late final fields = {
0041 |     for (final d in widget.claim.documents)
0042 |       for (final f in d.fields)
0043 |         f.id: TextEditingController(text: f.normalizedValue)
0044 |   };
0045 |   bool busy = false;
0046 |   String? error;
0047 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0048 |   @override
0049 |   void dispose() {
0050 |     patient.dispose();
0051 |     provider.dispose();
0052 |     for (final c in [
0053 |       ...amounts.values,
0054 |       ...currencies.values,
0055 |       ...fields.values
0056 |     ]) {
0057 |       c.dispose();
0058 |     }
0059 |     super.dispose();
0060 |   }
0061 |
0062 |   // Check all names and included document amounts before saving the staff corrections.
0063 |   Future<void> save() async {
0064 |     // Check stored field values too, because scrolled-away inputs may no longer be on screen.
0065 |     String? inputError;
0066 |     if (name(patient.text) != null || name(provider.text) != null) {
0067 |       inputError = 'Enter the patient and provider names before saving.';
0068 |     } else if (widget.claim.documents.any((document) {
0069 |       if (included[document.id] != true) return false;
0070 |       final value = double.tryParse(amounts[document.id]!.text.trim());
0071 |       return value == null ||
0072 |           !value.isFinite ||
0073 |           value <= 0 ||
0074 |           !RegExp(r'^[A-Za-z]{3}$')
0075 |               .hasMatch(currencies[document.id]!.text.trim());
0076 |     })) {
0077 |       inputError = 'Check the amount and currency for every included document.';
0078 |     } else if (fields.values
0079 |         .any((controller) => controller.text.trim().isEmpty)) {
0080 |       inputError = 'Complete the extracted fields before saving.';
0081 |     }
0082 |     if (inputError != null) {
0083 |       key.currentState?.validate();
0084 |       setState(() => error = inputError);
0085 |       return;
0086 |     }
0087 |     if (!key.currentState!.validate()) return;
0088 |     setState(() {
0089 |       busy = true;
0090 |       error = null;
0091 |     });
0092 |     try {
0093 |       // The server checks staff rights and records these corrections in the audit history.
0094 |       await workspaceApi(context).post<dynamic>(
0095 |           '/claims/${widget.claim.reference}/actions/correct',
0096 |           data: {
0097 |             'patient_name': patient.text.trim(),
0098 |             'provider_name': provider.text.trim(),
0099 |             'documents': [
0100 |               for (final d in widget.claim.documents)
0101 |                 {
0102 |                   'id': d.id,
0103 |                   'include': included[d.id],
0104 |                   'amount': included[d.id] == true
0105 |                       ? amounts[d.id]!.text.trim()
0106 |                       : null,
0107 |                   'currency': currencies[d.id]!.text.trim().toUpperCase()
0108 |                 }
0109 |             ],
0110 |             'fields': [
0111 |               for (final d in widget.claim.documents)
0112 |                 for (final f in d.fields)
0113 |                   if (fields[f.id]!.text != f.normalizedValue)
0114 |                     {'id': f.id, 'value': fields[f.id]!.text}
0115 |             ]
0116 |           });
0117 |       if (mounted) Navigator.pop(context, true);
0118 |     } catch (exception) {
0119 |       if (mounted) {
0120 |         setState(() {
0121 |           busy = false;
0122 |           error = readableApiError(exception);
0123 |         });
0124 |       }
0125 |     }
0126 |   }
0127 |
0128 |   // Build the visible layout from the current values and connect its user actions.
0129 |   @override
0130 |   Widget build(BuildContext context) => Scaffold(
0131 |       appBar: AppBar(title: const Text('Review & correct')),
0132 |       body: Form(
0133 |           key: key,
0134 |           child: ListView(
0135 |               padding: EdgeInsets.fromLTRB(
0136 |                   20, 20, 20, 20 + MediaQuery.paddingOf(context).bottom),
0137 |               children: [
0138 |                 const Text(
0139 |                     'Compare every value with the source document. Corrections are recorded in the audit trail.'),
0140 |                 const SizedBox(height: 20),
0141 |                 TextFormField(
0142 |                     controller: patient,
0143 |                     decoration:
0144 |                         const InputDecoration(labelText: 'Patient name'),
0145 |                     validator: name),
0146 |                 const SizedBox(height: 16),
0147 |                 TextFormField(
0148 |                     controller: provider,
0149 |                     decoration:
0150 |                         const InputDecoration(labelText: 'Provider name'),
0151 |                     validator: name),
0152 |                 const SizedBox(height: 24),
0153 |                 for (final d in widget.claim.documents)
0154 |                   Padding(
0155 |                       padding: const EdgeInsets.only(bottom: 16),
0156 |                       child: Card(
0157 |                           child: Padding(
0158 |                               padding: const EdgeInsets.all(16),
0159 |                               child: Column(
0160 |                                   crossAxisAlignment:
0161 |                                       CrossAxisAlignment.stretch,
0162 |                                   children: [
0163 |                                     Text(d.originalName,
0164 |                                         style: Theme.of(context)
0165 |                                             .textTheme
0166 |                                             .titleMedium),
0167 |                                     Text(
0168 |                                         'OCR amount: ${d.extractedAmount?.toStringAsFixed(2) ?? "Not found"} (${d.extractedCurrency ?? "currency not read"})'),
0169 |                                     Text(
0170 |                                         'Client proposal: ${d.clientProposedCurrency ?? d.confirmedCurrency ?? widget.claim.currency} ${(d.clientProposedAmount ?? d.confirmedAmount)?.toStringAsFixed(2) ?? "Not supplied"}'),
0171 |                                     if (d.clientReportedIncorrectAmount)
0172 |                                       const Text(
0173 |                                           'Client reported an incorrect OCR amount. Compare the proposal with the source document.'),
0174 |                                     Text(
0175 |                                         '${friendlyLabel(d.documentType)} • ${friendlyLabel(d.extractionStatus)}'),
0176 |                                     TextButton.icon(
0177 |                                         onPressed: () => Navigator.push(
0178 |                                             context,
0179 |                                             MaterialPageRoute(
0180 |                                                 builder: (_) =>
0181 |                                                     DocumentPreviewScreen(
0182 |                                                         reference: widget
0183 |                                                             .claim.reference,
0184 |                                                         documentId: d.id,
0185 |                                                         name: d.originalName))),
0186 |                                         icon: const Icon(Icons.open_in_new),
0187 |                                         label: const Text(
0188 |                                             'Compare source document')),
0189 |                                     if (d.duplicateOf != null)
0190 |                                       const Text(
0191 |                                           'Duplicate evidence is excluded from the total.'),
0192 |                                     SwitchListTile(
0193 |                                         contentPadding: EdgeInsets.zero,
0194 |                                         title: const Text(
0195 |                                             'Include in claim total'),
0196 |                                         value: included[d.id]!,
0197 |                                         onChanged: busy || d.duplicateOf != null
0198 |                                             ? null
0199 |                                             : (v) => setState(
0200 |                                                 () => included[d.id] = v)),
0201 |                                     TextFormField(
0202 |                                         controller: amounts[d.id],
0203 |                                         keyboardType: const TextInputType
0204 |                                             .numberWithOptions(decimal: true),
0205 |                                         decoration: const InputDecoration(
0206 |                                             labelText: 'Confirmed amount'),
0207 |                                         validator: (v) =>
0208 |                                             included[d.id] == true &&
0209 |                                                     (double.tryParse(v ?? '') ==
0210 |                                                             null ||
0211 |                                                         !double.parse(v!)
0212 |                                                             .isFinite ||
0213 |                                                         double.parse(v) <= 0)
0214 |                                                 ? 'Enter a positive amount'
0215 |                                                 : null),
0216 |                                     const SizedBox(height: 12),
0217 |                                     TextFormField(
0218 |                                         controller: currencies[d.id],
0219 |                                         decoration: const InputDecoration(
0220 |                                             labelText:
0221 |                                                 'Currency (three letters)'),
0222 |                                         validator: (v) => included[d.id] ==
0223 |                                                     true &&
0224 |                                                 !RegExp(r'^[A-Za-z]{3}$')
0225 |                                                     .hasMatch(v ?? '')
0226 |                                             ? 'Enter a three-letter currency'
0227 |                                             : null),
0228 |                                     if (d.fields.isNotEmpty)
0229 |                                       ExpansionTile(
0230 |                                           title: const Text('Extracted fields'),
0231 |                                           tilePadding: EdgeInsets.zero,
0232 |                                           children: [
0233 |                                             for (final f in d.fields)
0234 |                                               Padding(
0235 |                                                   padding:
0236 |                                                       const EdgeInsets.only(
0237 |                                                           bottom: 12),
0238 |                                                   child: TextFormField(
0239 |                                                       controller: fields[f.id],
0240 |                                                       decoration: InputDecoration(
0241 |                                                           labelText:
0242 |                                                               friendlyLabel(
0243 |                                                                   f.fieldName),
0244 |                                                           helperText: ocrReviewHint(
0245 |                                                               f.confidence,
0246 |                                                               humanCorrected: f
0247 |                                                                       .extractionMethod ==
0248 |                                                                   'human_corrected'),
0249 |                                                           helperMaxLines: 3),
0250 |                                                       validator: (v) => v ==
0251 |                                                                   null ||
0252 |                                                               v.trim().isEmpty
0253 |                                                           ? 'Enter a value'
0254 |                                                           : null))
0255 |                                           ]),
0256 |                                   ])))),
0257 |                 if (error != null)
0258 |                   Text(error!,
0259 |                       style: TextStyle(
0260 |                           color: Theme.of(context).colorScheme.error)),
0261 |                 const SizedBox(height: 16),
0262 |                 FilledButton.icon(
0263 |                     onPressed: busy ? null : save,
0264 |                     icon: const Icon(Icons.save_outlined),
0265 |                     label:
0266 |                         Text(busy ? 'Saving…' : 'Save reviewed information')),
0267 |               ])));
0268 |   // Reject a missing or too-short patient or provider name.
0269 |   String? name(String? value) => value == null || value.trim().length < 2
0270 |       ? 'Enter at least 2 characters'
0271 |       : null;
0272 | }
```

## mobile/claimlens_mobile/lib/screens/workspace_screens.dart

645 lines. SHA-256: `d60e1df0f0be18b2dfc7f1c3218ac1093384748643ccbc9d24d934fc65e26195`.

Symbols: `WorkspaceMenuScreen`: L16; `WorkspaceData`: L84; `_WorkspaceDataState`: L100; `NotificationsScreen`: L166; `AnalyticsScreen`: L218; `_AnalyticsScreenState`: L225; `AuditScreen`: L308; `_AuditScreenState`: L315; `UsersScreen`: L356; `_UsersScreenState`: L363; `_Empty`: L591; `_Heading`: L612; `_Total`: L623

```dart
0001 | // File purpose: Contains staff menus, notifications, analytics, audit history, and administrator user forms.
0002 |
0003 | import 'dart:convert';
0004 | import 'package:flutter/material.dart';
0005 | import 'package:flutter/services.dart';
0006 | import 'package:provider/provider.dart';
0007 | import '../providers/auth_provider.dart';
0008 | import '../services/api_client.dart';
0009 | import '../services/workspace_service.dart';
0010 | import '../widgets/workspace_form.dart';
0011 | import 'claim_details_screen.dart';
0012 | import 'profile_screen.dart';
0013 | import 'help_screen.dart';
0014 |
0015 | // Defines the workspace menu screen used in this part of the app.
0016 | class WorkspaceMenuScreen extends StatelessWidget {
0017 |   const WorkspaceMenuScreen({super.key});
0018 |   // Build the visible layout from the current values and connect its user actions.
0019 |   @override
0020 |   Widget build(BuildContext context) {
0021 |     final user = context.watch<AuthProvider>().user!;
0022 |     final entries = <(IconData, String, String, Widget)>[
0023 |       if (!user.isClient)
0024 |         (
0025 |           Icons.bar_chart_outlined,
0026 |           'Analytics',
0027 |           'Claim volumes, outcomes and amounts',
0028 |           const AnalyticsScreen()
0029 |         ),
0030 |       if (!user.isClient)
0031 |         (
0032 |           Icons.history_edu_outlined,
0033 |           'Audit trail',
0034 |           'Review claim and access activity',
0035 |           const AuditScreen()
0036 |         ),
0037 |       (
0038 |         Icons.notifications_outlined,
0039 |         'Notifications',
0040 |         'Updates on your claims and assignments',
0041 |         const NotificationsScreen()
0042 |       ),
0043 |       if (user.isAdmin)
0044 |         (
0045 |           Icons.admin_panel_settings_outlined,
0046 |           'User access',
0047 |           'Manage clients, officers and supervisors',
0048 |           const UsersScreen()
0049 |         ),
0050 |       (
0051 |         Icons.help_outline,
0052 |         'Help & requirements',
0053 |         'Document checklist, privacy and claim settings',
0054 |         const HelpScreen()
0055 |       ),
0056 |       (
0057 |         Icons.settings_outlined,
0058 |         'Account & settings',
0059 |         'Profile, password and appearance',
0060 |         const ProfileScreen()
0061 |       ),
0062 |     ];
0063 |     return Scaffold(
0064 |         appBar: AppBar(title: const Text('Workspace')),
0065 |         body: ListView(padding: const EdgeInsets.all(16), children: [
0066 |           Text('Your tools', style: Theme.of(context).textTheme.headlineSmall),
0067 |           const SizedBox(height: 6),
0068 |           Text('Signed in as ${friendlyLabel(user.role)}'),
0069 |           const SizedBox(height: 20),
0070 |           ...entries.map((entry) => Card(
0071 |               child: ListTile(
0072 |                   contentPadding: const EdgeInsets.all(16),
0073 |                   leading: Icon(entry.$1),
0074 |                   title: Text(entry.$2),
0075 |                   subtitle: Text(entry.$3),
0076 |                   trailing: const Icon(Icons.chevron_right),
0077 |                   onTap: () => Navigator.push(
0078 |                       context, MaterialPageRoute(builder: (_) => entry.$4))))),
0079 |         ]));
0080 |   }
0081 | }
0082 |
0083 | // Defines the workspace data used in this part of the app.
0084 | class WorkspaceData extends StatefulWidget {
0085 |   const WorkspaceData(
0086 |       {super.key,
0087 |       required this.title,
0088 |       required this.path,
0089 |       required this.render,
0090 |       this.actions = const []});
0091 |   final String title, path;
0092 |   final List<Widget> actions;
0093 |   final List<Widget> Function(BuildContext, dynamic, Future<void> Function())
0094 |       render;
0095 |   @override
0096 |   State<WorkspaceData> createState() => _WorkspaceDataState();
0097 | }
0098 |
0099 | // Keeps the changing values and actions for this screen or widget.
0100 | class _WorkspaceDataState extends State<WorkspaceData> {
0101 |   dynamic data;
0102 |   String? error;
0103 |   bool busy = true;
0104 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0105 |   @override
0106 |   void initState() {
0107 |     super.initState();
0108 |     load();
0109 |   }
0110 |
0111 |   // Reload or update this view when its parent supplies different input.
0112 |   @override
0113 |   void didUpdateWidget(WorkspaceData oldWidget) {
0114 |     super.didUpdateWidget(oldWidget);
0115 |     if (oldWidget.path != widget.path) load();
0116 |   }
0117 |
0118 |   // Fetch this workspace page and show its loading, result, or error state.
0119 |   Future<void> load() async {
0120 |     setState(() {
0121 |       busy = true;
0122 |       error = null;
0123 |     });
0124 |     try {
0125 |       final response = await workspaceApi(context).get<dynamic>(widget.path);
0126 |       if (mounted) setState(() => data = response.data);
0127 |     } catch (exception) {
0128 |       if (mounted) setState(() => error = readableApiError(exception));
0129 |     } finally {
0130 |       if (mounted) setState(() => busy = false);
0131 |     }
0132 |   }
0133 |
0134 |   // Build the visible layout from the current values and connect its user actions.
0135 |   @override
0136 |   Widget build(BuildContext context) => Scaffold(
0137 |       appBar: AppBar(title: Text(widget.title), actions: [
0138 |         ...widget.actions,
0139 |         IconButton(
0140 |             tooltip: 'Refresh',
0141 |             onPressed: busy ? null : load,
0142 |             icon: const Icon(Icons.refresh))
0143 |       ]),
0144 |       body: RefreshIndicator(
0145 |           onRefresh: load,
0146 |           child: ListView(
0147 |               physics: const AlwaysScrollableScrollPhysics(),
0148 |               padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
0149 |               children: [
0150 |                 if (busy) const LinearProgressIndicator(),
0151 |                 if (error != null)
0152 |                   Card(
0153 |                       child: Padding(
0154 |                           padding: const EdgeInsets.all(20),
0155 |                           child: Column(children: [
0156 |                             Text(error!),
0157 |                             TextButton(
0158 |                                 onPressed: load, child: const Text('Try again'))
0159 |                           ]))),
0160 |                 if (data != null && error == null)
0161 |                   ...widget.render(context, data, load),
0162 |               ])));
0163 | }
0164 |
0165 | // Defines the notifications screen used in this part of the app.
0166 | class NotificationsScreen extends StatelessWidget {
0167 |   const NotificationsScreen({super.key});
0168 |   // Build the visible layout from the current values and connect its user actions.
0169 |   @override
0170 |   Widget build(BuildContext context) => WorkspaceData(
0171 |       title: 'Notifications',
0172 |       path: '/notifications',
0173 |       render: (context, data, reload) => [
0174 |             if ((data as List).isEmpty)
0175 |               const _Empty(
0176 |                   icon: Icons.notifications_none,
0177 |                   title: 'You’re all caught up',
0178 |                   message: 'Claim updates and assignments will appear here.'),
0179 |             ...data.map<Widget>((row) => Card(
0180 |                 child: ListTile(
0181 |                     isThreeLine: true,
0182 |                     leading: Icon(
0183 |                         row['read'] == true
0184 |                             ? Icons.mark_email_read_outlined
0185 |                             : Icons.mark_email_unread_outlined,
0186 |                         color: Theme.of(context).colorScheme.primary),
0187 |                     title: Text(row['title'] as String,
0188 |                         style: TextStyle(
0189 |                             fontWeight: row['read'] == true
0190 |                                 ? FontWeight.normal
0191 |                                 : FontWeight.bold)),
0192 |                     subtitle:
0193 |                         Text('${row['body']}\n${_date(row['created_at'])}'),
0194 |                     onTap: () async {
0195 |                       try {
0196 |                         await workspaceApi(context)
0197 |                             .post<dynamic>('/notifications/${row['id']}/read');
0198 |                         if (!context.mounted) return;
0199 |                         if (row['reference'] != null) {
0200 |                           await Navigator.push(
0201 |                               context,
0202 |                               MaterialPageRoute(
0203 |                                   builder: (_) => ClaimDetailsScreen(
0204 |                                       reference: row['reference'] as String)));
0205 |                         }
0206 |                         await reload();
0207 |                       } catch (error) {
0208 |                         if (context.mounted) {
0209 |                           ScaffoldMessenger.of(context).showSnackBar(
0210 |                               SnackBar(content: Text(readableApiError(error))));
0211 |                         }
0212 |                       }
0213 |                     }))),
0214 |           ]);
0215 | }
0216 |
0217 | // Defines the analytics screen used in this part of the app.
0218 | class AnalyticsScreen extends StatefulWidget {
0219 |   const AnalyticsScreen({super.key});
0220 |   @override
0221 |   State<AnalyticsScreen> createState() => _AnalyticsScreenState();
0222 | }
0223 |
0224 | // Keeps the changing values and actions for this screen or widget.
0225 | class _AnalyticsScreenState extends State<AnalyticsScreen> {
0226 |   DateTimeRange? range;
0227 |   // Build the visible layout from the current values and connect its user actions.
0228 |   @override
0229 |   Widget build(BuildContext context) => WorkspaceData(
0230 |       title: 'Analytics',
0231 |       path:
0232 |           '/workspace/analytics${range == null ? '' : '?from_date=${range!.start.toIso8601String().substring(0, 10)}&to_date=${range!.end.toIso8601String().substring(0, 10)}'}',
0233 |       actions: [
0234 |         IconButton(
0235 |             tooltip: 'Choose date range',
0236 |             icon: const Icon(Icons.date_range),
0237 |             onPressed: () async {
0238 |               final result = await showDateRangePicker(
0239 |                   context: context,
0240 |                   firstDate: DateTime(2020),
0241 |                   lastDate: DateTime.now(),
0242 |                   initialDateRange: range);
0243 |               if (result != null) setState(() => range = result);
0244 |             })
0245 |       ],
0246 |       render: (context, raw, reload) {
0247 |         final data = Map<String, dynamic>.from(raw as Map);
0248 |         final total = data['total'] as int;
0249 |         List<Widget> bars(Map values) => values.entries
0250 |             .map<Widget>((entry) => Padding(
0251 |                 padding: const EdgeInsets.symmetric(vertical: 8),
0252 |                 child: Column(
0253 |                     crossAxisAlignment: CrossAxisAlignment.start,
0254 |                     children: [
0255 |                       Text(
0256 |                           '${friendlyLabel(entry.key.toString())}  •  ${entry.value}'),
0257 |                       const SizedBox(height: 6),
0258 |                       LinearProgressIndicator(
0259 |                           value: total == 0 ? 0 : (entry.value as num) / total,
0260 |                           minHeight: 8,
0261 |                           borderRadius: BorderRadius.circular(6))
0262 |                     ])))
0263 |             .toList();
0264 |         return [
0265 |           Text(data['scope'] as String,
0266 |               style: Theme.of(context).textTheme.bodySmall),
0267 |           if (range != null)
0268 |             TextButton.icon(
0269 |                 onPressed: () => setState(() => range = null),
0270 |                 icon: const Icon(Icons.clear),
0271 |                 label: Text(
0272 |                     '${_date(range!.start.toIso8601String())} – ${_date(range!.end.toIso8601String())}')),
0273 |           const SizedBox(height: 16),
0274 |           Wrap(spacing: 12, runSpacing: 12, children: [
0275 |             _Total(label: 'Claims', value: '$total'),
0276 |             _Total(label: 'Awaiting assignment', value: '${data['unassigned']}')
0277 |           ]),
0278 |           if (total == 0)
0279 |             const _Empty(
0280 |                 icon: Icons.query_stats,
0281 |                 title: 'No claims in this period',
0282 |                 message:
0283 |                     'Choose another date range or return after claims are submitted.'),
0284 |           const _Heading('Claim status'),
0285 |           ...bars(data['by_status'] as Map),
0286 |           const _Heading('Monthly submissions'),
0287 |           ...bars(data['monthly'] as Map),
0288 |           const _Heading('Amounts by currency'),
0289 |           ...(data['amounts'] as Map).entries.map<Widget>((entry) => Card(
0290 |               child: Padding(
0291 |                   padding: const EdgeInsets.all(20),
0292 |                   child: Column(
0293 |                       crossAxisAlignment: CrossAxisAlignment.start,
0294 |                       children: [
0295 |                         Text(entry.key.toString(),
0296 |                             style: Theme.of(context).textTheme.titleLarge),
0297 |                         for (final name in ['claimed', 'approved', 'paid'])
0298 |                           ListTile(
0299 |                               contentPadding: EdgeInsets.zero,
0300 |                               title: Text(friendlyLabel(name)),
0301 |                               trailing: Text('${entry.value[name]}'))
0302 |                       ])))),
0303 |         ];
0304 |       });
0305 | }
0306 |
0307 | // Defines the audit screen used in this part of the app.
0308 | class AuditScreen extends StatefulWidget {
0309 |   const AuditScreen({super.key});
0310 |   @override
0311 |   State<AuditScreen> createState() => _AuditScreenState();
0312 | }
0313 |
0314 | // Keeps the changing values and actions for this screen or widget.
0315 | class _AuditScreenState extends State<AuditScreen> {
0316 |   String search = '';
0317 |   // Build the visible layout from the current values and connect its user actions.
0318 |   @override
0319 |   Widget build(BuildContext context) => WorkspaceData(
0320 |       title: 'Audit trail',
0321 |       path: '/workspace/audit?search=${Uri.encodeQueryComponent(search)}',
0322 |       render: (context, data, reload) => [
0323 |             TextFormField(
0324 |                 initialValue: search,
0325 |                 decoration: const InputDecoration(
0326 |                     labelText: 'Search reference or event',
0327 |                     prefixIcon: Icon(Icons.search)),
0328 |                 textInputAction: TextInputAction.search,
0329 |                 onFieldSubmitted: (v) => setState(() => search = v)),
0330 |             const SizedBox(height: 16),
0331 |             if ((data as List).isEmpty)
0332 |               const _Empty(
0333 |                   icon: Icons.history_edu,
0334 |                   title: 'No matching activity',
0335 |                   message: 'Recorded actions will appear here.'),
0336 |             ...data.map<Widget>((row) => Card(
0337 |                     child: ExpansionTile(
0338 |                         leading: const Icon(Icons.history),
0339 |                         title: Text(friendlyLabel(row['event_type'] as String)),
0340 |                         subtitle: Text(
0341 |                             '${row['reference']} • ${_date(row['created_at'])}'),
0342 |                         childrenPadding: const EdgeInsets.all(16),
0343 |                         children: [
0344 |                       Align(
0345 |                           alignment: Alignment.centerLeft,
0346 |                           child: SelectableText(
0347 |                               'Actor: ${row['actor_id'] ?? 'System'}\n${const JsonEncoder.withIndent('  ').convert(row['metadata'] ?? {})}'))
0348 |                     ]))),
0349 |             if (data.length == 200)
0350 |               const Text(
0351 |                   'Showing the latest 200 events. Search to narrow the results.'),
0352 |           ]);
0353 | }
0354 |
0355 | // Defines the users screen used in this part of the app.
0356 | class UsersScreen extends StatefulWidget {
0357 |   const UsersScreen({super.key});
0358 |   @override
0359 |   State<UsersScreen> createState() => _UsersScreenState();
0360 | }
0361 |
0362 | // Keeps the changing values and actions for this screen or widget.
0363 | class _UsersScreenState extends State<UsersScreen> {
0364 |   static const grants = {
0365 |     'claims.review': 'Review and verify claims',
0366 |     'claims.decide': 'Approve or reject claims',
0367 |     'payments.record': 'Record payments'
0368 |   };
0369 |   // Build the account permission controls from the supported permission names.
0370 |   List<FormEntry> permissionFields([Map? row]) => grants.entries
0371 |       .map((p) => FormEntry(p.key, 'Additional right: ${p.value}',
0372 |               value: ((row?['permissions'] as List? ?? []).contains(p.key))
0373 |                   .toString(),
0374 |               options: const {
0375 |                 'false': 'Use role defaults',
0376 |                 'true': 'Grant this additional right'
0377 |               }))
0378 |       .toList();
0379 |   // Convert the account form text into the values expected by the API.
0380 |   Map<String, dynamic> accountPayload(Map<String, String> values) => {
0381 |         for (final item in values.entries)
0382 |           if (!grants.containsKey(item.key)) item.key: item.value,
0383 |         'permissions': [
0384 |           for (final p in grants.keys)
0385 |             if (values[p] == 'true') p
0386 |         ]
0387 |       };
0388 |   String search = '', role = 'all';
0389 |   int revision = 0;
0390 |   // Open and submit the administrator's new-user form.
0391 |   Future<void> create() async {
0392 |     final saved = await workspaceForm(context,
0393 |         title: 'Create account',
0394 |         explanation:
0395 |             'Public signup creates client accounts. Only administrators can create staff accounts.',
0396 |         fields: [
0397 |           const FormEntry('display_name', 'Full name'),
0398 |           const FormEntry('email', 'Email address'),
0399 |           FormEntry('role', 'Role',
0400 |               value: 'client', options: labelOptions(accountRoles)),
0401 |           const FormEntry(
0402 |               'password', 'Initial password (at least 12 characters)',
0403 |               secret: true),
0404 |           ...permissionFields()
0405 |         ], submit: (v) async {
0406 |       await workspaceApi(context)
0407 |           .post<dynamic>('/users', data: accountPayload(v));
0408 |     });
0409 |     if (saved == true && mounted) setState(() => revision++);
0410 |   }
0411 |
0412 |   // Open and submit changes to the selected managed account.
0413 |   Future<void> edit(Map row, Future<void> Function() reload) async {
0414 |     final saved =
0415 |         await workspaceForm(context, title: 'Edit user access', fields: [
0416 |       FormEntry('display_name', 'Full name',
0417 |           value: row['display_name'] as String),
0418 |       FormEntry('role', 'Role',
0419 |           value: row['role'] as String, options: labelOptions(accountRoles)),
0420 |       FormEntry('status', 'Account status',
0421 |           value: row['status'] as String,
0422 |           options: labelOptions(['active', 'inactive'])),
0423 |       ...permissionFields(row)
0424 |     ], submit: (v) async {
0425 |       await workspaceApi(context)
0426 |           .put<dynamic>('/users/${row['id']}', data: accountPayload(v));
0427 |     });
0428 |     if (saved == true) await reload();
0429 |   }
0430 |
0431 |   // Run the selected account action and reload the user list afterward.
0432 |   Future<void> action(
0433 |       String value, Map row, Future<void> Function() reload) async {
0434 |     try {
0435 |       if (value == 'edit') {
0436 |         await edit(row, reload);
0437 |         return;
0438 |       }
0439 |       if (value == 'password') {
0440 |         await workspaceForm(context,
0441 |             title: 'Set temporary password',
0442 |             explanation:
0443 |                 'The user’s existing sessions will be revoked. They must change this temporary password when they next sign in.',
0444 |             fields: const [
0445 |               FormEntry('new_password',
0446 |                   'New temporary password (at least 12 characters)',
0447 |                   secret: true),
0448 |               FormEntry('confirm', 'Confirm temporary password', secret: true),
0449 |               FormEntry('admin_password', 'Your administrator password',
0450 |                   secret: true)
0451 |             ], submit: (v) async {
0452 |           if (v['new_password'] != v['confirm']) {
0453 |             throw Exception('Passwords do not match.');
0454 |           }
0455 |           await workspaceApi(context)
0456 |               .post<dynamic>('/users/${row['id']}/password', data: {
0457 |             'new_password': v['new_password'],
0458 |             'admin_password': v['admin_password']
0459 |           });
0460 |         });
0461 |         return;
0462 |       }
0463 |       if (value == 'reset') {
0464 |         final result = await workspaceApi(context)
0465 |             .post<Map<String, dynamic>>('/users/${row['id']}/password-reset');
0466 |         if (!mounted) return;
0467 |         final link = result.data!['link'] as String;
0468 |         await showDialog<void>(
0469 |             context: context,
0470 |             builder: (c) => AlertDialog(
0471 |                     title: const Text('Private recovery link'),
0472 |                     content: SingleChildScrollView(
0473 |                         child:
0474 |                             Column(mainAxisSize: MainAxisSize.min, children: [
0475 |                       const Text(
0476 |                           'Share this link privately with the account owner. It has not been emailed.'),
0477 |                       const SizedBox(height: 12),
0478 |                       SelectableText(link)
0479 |                     ])),
0480 |                     actions: [
0481 |                       TextButton(
0482 |                           onPressed: () =>
0483 |                               Clipboard.setData(ClipboardData(text: link)),
0484 |                           child: const Text('Copy link')),
0485 |                       FilledButton(
0486 |                           onPressed: () => Navigator.pop(c),
0487 |                           child: const Text('Done'))
0488 |                     ]));
0489 |       } else {
0490 |         final confirmed = await showDialog<bool>(
0491 |             context: context,
0492 |             builder: (c) => AlertDialog(
0493 |                     title: const Text('Delete login account?'),
0494 |                     content: Text(
0495 |                         '${row['email']} will no longer be able to sign in. Claim and audit records are retained.'),
0496 |                     actions: [
0497 |                       TextButton(
0498 |                           onPressed: () => Navigator.pop(c, false),
0499 |                           child: const Text('Cancel')),
0500 |                       FilledButton(
0501 |                           onPressed: () => Navigator.pop(c, true),
0502 |                           child: const Text('Delete account'))
0503 |                     ]));
0504 |         if (confirmed == true && mounted) {
0505 |           await workspaceApi(context).delete<dynamic>('/users/${row['id']}');
0506 |           await reload();
0507 |         }
0508 |       }
0509 |     } catch (error) {
0510 |       if (mounted) {
0511 |         ScaffoldMessenger.of(context)
0512 |             .showSnackBar(SnackBar(content: Text(readableApiError(error))));
0513 |       }
0514 |     }
0515 |   }
0516 |
0517 |   // Build the visible layout from the current values and connect its user actions.
0518 |   @override
0519 |   Widget build(BuildContext context) => WorkspaceData(
0520 |       key: ValueKey(revision),
0521 |       title: 'User access',
0522 |       path: '/users',
0523 |       actions: [
0524 |         IconButton(
0525 |             tooltip: 'Create account',
0526 |             onPressed: create,
0527 |             icon: const Icon(Icons.person_add_outlined))
0528 |       ],
0529 |       render: (context, raw, reload) {
0530 |         final data = (raw as List)
0531 |             .where((row) =>
0532 |                 (role == 'all' || row['role'] == role) &&
0533 |                 '${row['display_name']} ${row['email']} ${row['status']}'
0534 |                     .toLowerCase()
0535 |                     .contains(search.toLowerCase()))
0536 |             .toList();
0537 |         return [
0538 |           TextField(
0539 |               decoration: const InputDecoration(
0540 |                   labelText: 'Search name, email or status',
0541 |                   prefixIcon: Icon(Icons.search)),
0542 |               onChanged: (v) => setState(() => search = v)),
0543 |           const SizedBox(height: 12),
0544 |           DropdownButtonFormField<String>(
0545 |               initialValue: role,
0546 |               isExpanded: true,
0547 |               decoration: const InputDecoration(labelText: 'Role'),
0548 |               items: [
0549 |                 const DropdownMenuItem(value: 'all', child: Text('All roles')),
0550 |                 ...accountRoles.map((r) =>
0551 |                     DropdownMenuItem(value: r, child: Text(friendlyLabel(r))))
0552 |               ],
0553 |               onChanged: (v) => setState(() => role = v!)),
0554 |           const SizedBox(height: 12),
0555 |           if (data.isEmpty)
0556 |             const _Empty(
0557 |                 icon: Icons.people_outline,
0558 |                 title: 'No users match',
0559 |                 message: 'Change your filters or create an account.'),
0560 |           ...data.map<Widget>((row) => Card(
0561 |               child: ListTile(
0562 |                   isThreeLine: true,
0563 |                   leading: CircleAvatar(
0564 |                       child: Icon(row['role'] == 'client'
0565 |                           ? Icons.person_outline
0566 |                           : Icons.badge_outlined)),
0567 |                   title: Text(row['display_name'] as String),
0568 |                   subtitle: Text(
0569 |                       '${row['email']}\n${friendlyLabel(row['role'] as String)} • ${friendlyLabel(row['status'] as String)}'),
0570 |                   trailing: PopupMenuButton<String>(
0571 |                       tooltip: 'Manage account',
0572 |                       onSelected: (value) => action(value, row as Map, reload),
0573 |                       itemBuilder: (_) => const [
0574 |                             PopupMenuItem(
0575 |                                 value: 'edit', child: Text('Edit access')),
0576 |                             PopupMenuItem(
0577 |                                 value: 'reset',
0578 |                                 child: Text('Password recovery')),
0579 |                             PopupMenuItem(
0580 |                                 value: 'password',
0581 |                                 child: Text('Set temporary password')),
0582 |                             PopupMenuItem(
0583 |                                 value: 'delete', child: Text('Delete login'))
0584 |                           ]),
0585 |                   onTap: () => edit(row as Map, reload)))),
0586 |         ];
0587 |       });
0588 | }
0589 |
0590 | // Defines the empty used in this part of the app.
0591 | class _Empty extends StatelessWidget {
0592 |   const _Empty(
0593 |       {required this.icon, required this.title, required this.message});
0594 |   final IconData icon;
0595 |   final String title, message;
0596 |   // Build the visible layout from the current values and connect its user actions.
0597 |   @override
0598 |   Widget build(BuildContext context) => Padding(
0599 |       padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
0600 |       child: Column(children: [
0601 |         Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
0602 |         const SizedBox(height: 16),
0603 |         Text(title,
0604 |             style: Theme.of(context).textTheme.titleLarge,
0605 |             textAlign: TextAlign.center),
0606 |         const SizedBox(height: 8),
0607 |         Text(message, textAlign: TextAlign.center)
0608 |       ]));
0609 | }
0610 |
0611 | // Defines the heading used in this part of the app.
0612 | class _Heading extends StatelessWidget {
0613 |   const _Heading(this.text);
0614 |   final String text;
0615 |   // Build the visible layout from the current values and connect its user actions.
0616 |   @override
0617 |   Widget build(BuildContext context) => Padding(
0618 |       padding: const EdgeInsets.only(top: 24, bottom: 12),
0619 |       child: Text(text, style: Theme.of(context).textTheme.titleLarge));
0620 | }
0621 |
0622 | // Defines the total used in this part of the app.
0623 | class _Total extends StatelessWidget {
0624 |   const _Total({required this.label, required this.value});
0625 |   final String label, value;
0626 |   // Build the visible layout from the current values and connect its user actions.
0627 |   @override
0628 |   Widget build(BuildContext context) => Card(
0629 |       child: Padding(
0630 |           padding: const EdgeInsets.all(24),
0631 |           child: Column(
0632 |               crossAxisAlignment: CrossAxisAlignment.start,
0633 |               children: [
0634 |                 Text(value, style: Theme.of(context).textTheme.headlineLarge),
0635 |                 Text(label)
0636 |               ])));
0637 | }
0638 |
0639 | // Format the saved timestamp for workspace lists.
0640 | String _date(dynamic value) =>
0641 |     DateTime.tryParse(value?.toString() ?? '')
0642 |         ?.toLocal()
0643 |         .toString()
0644 |         .substring(0, 16) ??
0645 |     '';
```

## mobile/claimlens_mobile/lib/services/api_client.dart

201 lines. SHA-256: `b5f793586cd2b208e7baa26c42acf7306b64aa7a0e3603dd254755e842da0be2`.

Symbols: `ApiClient`: L12

```dart
0001 | // File purpose: Sends API requests, stores session tokens, refreshes expired tokens, and checks server addresses.
0002 |
0003 | import 'dart:async';
0004 |
0005 | import 'package:dio/dio.dart';
0006 | import 'package:flutter_secure_storage/flutter_secure_storage.dart';
0007 | import 'package:flutter/foundation.dart';
0008 |
0009 | import '../config/api_config.dart';
0010 |
0011 | // Defines the api client used in this part of the app.
0012 | class ApiClient {
0013 |   ApiClient()
0014 |       : dio = Dio(
0015 |           BaseOptions(
0016 |             baseUrl: ApiConfig.baseUrl,
0017 |             connectTimeout: const Duration(seconds: 15),
0018 |             receiveTimeout: const Duration(seconds: 120),
0019 |             headers: {'Accept': 'application/json'},
0020 |           ),
0021 |         ) {
0022 |     dio.interceptors.add(
0023 |       InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
0024 |     );
0025 |   }
0026 |
0027 |   final Dio dio;
0028 |   final FlutterSecureStorage _storage = const FlutterSecureStorage();
0029 |   String? _accessToken;
0030 |   String? _refreshToken;
0031 |   Future<bool>? _refreshOperation;
0032 |   void Function()? onSessionExpired;
0033 |
0034 |   bool get hasSession => _accessToken != null && _refreshToken != null;
0035 |   // Request fresh tokens using the saved refresh token.
0036 |   Future<bool> refreshSession() => _refresh();
0037 |
0038 |   // Load the saved connection and session before using this service.
0039 |   Future<void> initialise() async {
0040 |     final savedServer = await _storage.read(key: 'server_url');
0041 |     final previousBuildServer = await _storage.read(key: 'build_server_url');
0042 |     // A newly installed build may move from USB to an internet API. Do not let
0043 |     // an older saved development address override that build's configuration.
0044 |     final buildChanged = previousBuildServer != ApiConfig.baseUrl;
0045 |     final server =
0046 |         buildChanged ? ApiConfig.baseUrl : savedServer ?? ApiConfig.baseUrl;
0047 |     if (savedServer != null && savedServer != server) {
0048 |       await clearSession();
0049 |     }
0050 |     await _storage.write(key: 'build_server_url', value: ApiConfig.baseUrl);
0051 |     await _storage.write(key: 'server_url', value: server);
0052 |     dio.options.baseUrl = server;
0053 |     _accessToken = await _storage.read(key: 'access_token');
0054 |     _refreshToken = await _storage.read(key: 'refresh_token');
0055 |   }
0056 |
0057 |   // Keep the current session tokens in memory and encrypted device storage.
0058 |   Future<void> saveSession(String accessToken, String refreshToken) async {
0059 |     _accessToken = accessToken;
0060 |     _refreshToken = refreshToken;
0061 |     await Future.wait([
0062 |       _storage.write(key: 'access_token', value: accessToken),
0063 |       _storage.write(key: 'refresh_token', value: refreshToken),
0064 |     ]);
0065 |   }
0066 |
0067 |   // Remove session tokens from memory and encrypted device storage.
0068 |   Future<void> clearSession() async {
0069 |     _accessToken = null;
0070 |     _refreshToken = null;
0071 |     await Future.wait([
0072 |       _storage.delete(key: 'access_token'),
0073 |       _storage.delete(key: 'refresh_token')
0074 |     ]);
0075 |   }
0076 |
0077 |   // Add the saved access token to protected API requests.
0078 |   void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
0079 |     if (_accessToken != null) {
0080 |       options.headers['Authorization'] = 'Bearer $_accessToken';
0081 |     }
0082 |     handler.next(options);
0083 |   }
0084 |
0085 |   // Refresh an expired session and retry the failed request only once.
0086 |   Future<void> _onError(
0087 |     DioException error,
0088 |     ErrorInterceptorHandler handler,
0089 |   ) async {
0090 |     final request = error.requestOptions;
0091 |     if (error.response?.statusCode != 401 ||
0092 |         request.extra['retried'] == true ||
0093 |         _refreshToken == null ||
0094 |         request.path.contains('/auth/')) {
0095 |       handler.next(error);
0096 |       return;
0097 |     }
0098 |     _refreshOperation ??= _refresh();
0099 |     final refreshed = await _refreshOperation!;
0100 |     _refreshOperation = null;
0101 |     if (!refreshed) {
0102 |       handler.next(error);
0103 |       return;
0104 |     }
0105 |     request.headers['Authorization'] = 'Bearer $_accessToken';
0106 |     request.extra['retried'] = true;
0107 |     // A multipart body has already been read on the first attempt; recreate it for retry.
0108 |     if (request.data is FormData) {
0109 |       request.data = (request.data as FormData).clone();
0110 |     }
0111 |     try {
0112 |       handler.resolve(await dio.fetch<dynamic>(request));
0113 |     } on DioException catch (retryError) {
0114 |       handler.next(retryError);
0115 |     }
0116 |   }
0117 |
0118 |   // Exchange the refresh token and clear the session only when the server rejects it.
0119 |   Future<bool> _refresh() async {
0120 |     try {
0121 |       final response = await Dio(BaseOptions(baseUrl: dio.options.baseUrl))
0122 |           .post<Map<String, dynamic>>(
0123 |         '/auth/refresh',
0124 |         data: {'refresh_token': _refreshToken},
0125 |       );
0126 |       final data = response.data!;
0127 |       await saveSession(
0128 |         data['access_token'] as String,
0129 |         data['refresh_token'] as String,
0130 |       );
0131 |       return true;
0132 |     } catch (exception) {
0133 |       final status =
0134 |           exception is DioException ? exception.response?.statusCode : null;
0135 |       if ([400, 401, 403].contains(status)) {
0136 |         await clearSession();
0137 |         onSessionExpired?.call();
0138 |       }
0139 |       return false;
0140 |     }
0141 |   }
0142 |
0143 |   // Check the URL and server health before saving a different API connection.
0144 |   Future<void> configureServer(String value) async {
0145 |     final uri = Uri.tryParse(value.trim());
0146 |     if (uri == null ||
0147 |         uri.host.isEmpty ||
0148 |         uri.userInfo.isNotEmpty ||
0149 |         uri.hasQuery ||
0150 |         uri.hasFragment ||
0151 |         !['https', 'http'].contains(uri.scheme)) {
0152 |       throw Exception('Enter a valid server URL.');
0153 |     }
0154 |     final host = uri.host;
0155 |     final local = host == 'localhost' ||
0156 |         host == '127.0.0.1' ||
0157 |         host.startsWith('10.') ||
0158 |         host.startsWith('192.168.') ||
0159 |         RegExp(r'^172\.(1[6-9]|2[0-9]|3[01])\.').hasMatch(host);
0160 |     if (uri.scheme != 'https' && !(kDebugMode && local)) {
0161 |       throw Exception('Internet connections must use HTTPS.');
0162 |     }
0163 |     final base = uri.replace(path: '/api/v1').toString();
0164 |     final health = await Dio().get<Map<String, dynamic>>('$base/health',
0165 |         options: Options(receiveTimeout: const Duration(seconds: 15)));
0166 |     if (!['ClaimLens API', 'claimelens API']
0167 |         .contains(health.data?['service'])) {
0168 |       throw Exception('This address is not a ClaimLens server.');
0169 |     }
0170 |     await clearSession();
0171 |     await _storage.write(key: 'server_url', value: base);
0172 |     dio.options.baseUrl = base;
0173 |   }
0174 | }
0175 |
0176 | // Convert connection and server failures into text the user can understand.
0177 | String readableApiError(Object error) {
0178 |   if (error is TimeoutException) {
0179 |     return error.message ?? 'The request took too long. Please try again.';
0180 |   }
0181 |   if (error is DioException) {
0182 |     final data = error.response?.data;
0183 |     if (data is Map && data['detail'] != null) {
0184 |       final detail = data['detail'];
0185 |       if (detail is List) {
0186 |         return detail
0187 |             .whereType<Map>()
0188 |             .map(
0189 |                 (entry) => entry['msg']?.toString() ?? 'Check the form fields.')
0190 |             .join('\n');
0191 |       }
0192 |       return detail.toString();
0193 |     }
0194 |     if (error.type == DioExceptionType.connectionError ||
0195 |         error.type == DioExceptionType.connectionTimeout) {
0196 |       return 'Cannot reach the ClaimLens server. Check the API address and your connection.';
0197 |     }
0198 |     return error.message ?? 'The request could not be completed.';
0199 |   }
0200 |   return error.toString().replaceFirst('Exception: ', '');
0201 | }
```

## mobile/claimlens_mobile/lib/services/auth_service.dart

39 lines. SHA-256: `351e79db5a7bb362dde511812a3aa4411afbb259442accd27e1b58957860e5de`.

Symbols: `AuthService`: L7

```dart
0001 | // File purpose: Calls the sign-in, profile, and sign-out endpoints and saves the returned session.
0002 |
0003 | import '../models/user_profile.dart';
0004 | import 'api_client.dart';
0005 |
0006 | // Defines the auth service used in this part of the app.
0007 | class AuthService {
0008 |   const AuthService(this.client);
0009 |   final ApiClient client;
0010 |
0011 |   // Ask the API to sign in, save its tokens, and read the returned user profile.
0012 |   Future<UserProfile> login(String email, String password) async {
0013 |     final response = await client.dio.post<Map<String, dynamic>>(
0014 |       '/auth/login',
0015 |       data: {'email': email.trim(), 'password': password},
0016 |     );
0017 |     final data = response.data!;
0018 |     await client.saveSession(
0019 |       data['access_token'] as String,
0020 |       data['refresh_token'] as String,
0021 |     );
0022 |     return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
0023 |   }
0024 |
0025 |   // Fetch the signed-in user's current saved profile.
0026 |   Future<UserProfile> profile() async {
0027 |     final response = await client.dio.get<Map<String, dynamic>>('/profile');
0028 |     return UserProfile.fromJson(response.data!);
0029 |   }
0030 |
0031 |   // Sign out and remove the local session even when the connection fails.
0032 |   Future<void> logout() async {
0033 |     try {
0034 |       await client.dio.post<void>('/auth/logout');
0035 |     } finally {
0036 |       await client.clearSession();
0037 |     }
0038 |   }
0039 | }
```

## mobile/claimlens_mobile/lib/services/claim_service.dart

117 lines. SHA-256: `1a9279e636ce127784813248e872633e2f58b4cdc32ee1d96ea896a724ae9286`.

Symbols: `ClaimService`: L13

```dart
0001 | // File purpose: Calls the claim endpoints for lists, uploads, details, OCR processing, and confirmation.
0002 |
0003 | import 'dart:async';
0004 | import 'dart:convert';
0005 | import 'package:dio/dio.dart';
0006 | import 'package:http_parser/http_parser.dart';
0007 |
0008 | import '../models/claim.dart';
0009 | import '../models/selected_document.dart';
0010 | import 'api_client.dart';
0011 |
0012 | // Defines the claim service used in this part of the app.
0013 | class ClaimService {
0014 |   const ClaimService(this.client);
0015 |   final ApiClient client;
0016 |   static const uploadDeadline = Duration(seconds: 45);
0017 |
0018 |   // Read the dashboard response and turn it into app data.
0019 |   Future<DashboardData> dashboard() async {
0020 |     final response = await client.dio.get<Map<String, dynamic>>(
0021 |       '/claims/dashboard',
0022 |     );
0023 |     return DashboardData.fromJson(response.data!);
0024 |   }
0025 |
0026 |   // Load the claim list using optional search and status filters.
0027 |   Future<List<ClaimSummary>> list({String? search, String? status}) async {
0028 |     final response = await client.dio.get<List<dynamic>>(
0029 |       '/claims',
0030 |       queryParameters: {
0031 |         if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
0032 |         if (status != null && status.isNotEmpty) 'status': status,
0033 |       },
0034 |     );
0035 |     return response.data!
0036 |         .map((item) => ClaimSummary.fromJson(item as Map<String, dynamic>))
0037 |         .toList();
0038 |   }
0039 |
0040 |   // Upload the selected files and claim information as a new draft.
0041 |   Future<ClaimDetails> create(List<SelectedDocument> documents,
0042 |       {String? requestKey,
0043 |       Map<String, dynamic>? information,
0044 |       CancelToken? cancelToken,
0045 |       void Function(int, int)? onSendProgress}) async {
0046 |     final data = FormData();
0047 |     // Save the claim details with its files instead of making a second API request.
0048 |     if (information != null) {
0049 |       data.fields.add(MapEntry('information', jsonEncode(information)));
0050 |     }
0051 |     for (final document in documents) {
0052 |       data.files.add(
0053 |         MapEntry(
0054 |           'files',
0055 |           MultipartFile.fromBytes(
0056 |             document.bytes,
0057 |             filename: document.name,
0058 |             contentType: MediaType.parse(document.mimeType),
0059 |           ),
0060 |         ),
0061 |       );
0062 |     }
0063 |     final cancel = cancelToken ?? CancelToken();
0064 |     final response = await client.dio
0065 |         .post<Map<String, dynamic>>(
0066 |       '/claims',
0067 |       data: data,
0068 |       options: Options(
0069 |           sendTimeout: uploadDeadline,
0070 |           receiveTimeout: uploadDeadline,
0071 |           headers: {if (requestKey != null) 'Idempotency-Key': requestKey}),
0072 |       cancelToken: cancel,
0073 |       onSendProgress: onSendProgress,
0074 |     )
0075 |         .timeout(uploadDeadline, onTimeout: () {
0076 |       // Stop the network request too; a timeout must not silently retry in the background.
0077 |       cancel.cancel('Upload confirmation deadline reached.');
0078 |       throw TimeoutException(
0079 |           'The upload was not confirmed within 45 seconds. Your draft may already be saved. Check Claims, or retry here safely.');
0080 |     });
0081 |     return ClaimDetails.fromJson(response.data!);
0082 |   }
0083 |
0084 |   // Load the selected claim and its document and workflow information.
0085 |   Future<ClaimDetails> details(String reference) async {
0086 |     final response = await client.dio.get<Map<String, dynamic>>(
0087 |       '/claims/$reference',
0088 |     );
0089 |     return ClaimDetails.fromJson(response.data!);
0090 |   }
0091 |
0092 |   // Ask the API to queue OCR for this claim.
0093 |   Future<void> process(String reference) async {
0094 |     await client.dio.post<Map<String, dynamic>>('/claims/$reference/process',
0095 |         queryParameters: {'background': true});
0096 |   }
0097 |
0098 |   // Send the reviewed names, document amounts, and field corrections to the API.
0099 |   Future<String> confirm(
0100 |     String reference,
0101 |     String patient,
0102 |     String provider,
0103 |     List<DocumentConfirmation> documents,
0104 |     List<FieldCorrection> fields,
0105 |   ) async {
0106 |     final response = await client.dio.post<Map<String, dynamic>>(
0107 |       '/claims/$reference/confirm',
0108 |       data: {
0109 |         'patient_name': patient,
0110 |         'provider_name': provider,
0111 |         'documents': documents.map((document) => document.toJson()).toList(),
0112 |         'fields': fields.map((field) => field.toJson()).toList(),
0113 |       },
0114 |     );
0115 |     return response.data!['status'] as String;
0116 |   }
0117 | }
```

## mobile/claimlens_mobile/lib/services/push_service.dart

68 lines. SHA-256: `0a8510c5d410d0c8e79befa35a999b41f693c9b928f7f87f6cc00dc0f0883dfd`.

Symbols: `PushService`: L17

```dart
0001 | // File purpose: Registers this installation for push messages and opens claims from notifications.
0002 |
0003 | import 'dart:async';
0004 | import 'package:firebase_core/firebase_core.dart';
0005 | import 'package:firebase_messaging/firebase_messaging.dart';
0006 | import 'api_client.dart';
0007 |
0008 | @pragma('vm:entry-point')
0009 | // Prepare Firebase when Android delivers a message in the background.
0010 | Future<void> claimLensBackgroundMessage(RemoteMessage message) async {
0011 |   await Firebase.initializeApp();
0012 |   // OS notifications contain generic text. Medical details are fetched only
0013 |   // after the user opens the app and an authenticated API request succeeds.
0014 | }
0015 |
0016 | // Defines the push service used in this part of the app.
0017 | class PushService {
0018 |   PushService(this.client);
0019 |   final ApiClient client;
0020 |   static String? _installationId;
0021 |   StreamSubscription<String>? refresh;
0022 |   StreamSubscription<RemoteMessage>? opened;
0023 |   // Request notification permission, register the device token, and listen for notification taps.
0024 |   Future<void> initialise({required void Function(String) onOpen}) async {
0025 |     if (Firebase.apps.isEmpty) return;
0026 |     try {
0027 |       final messaging = FirebaseMessaging.instance;
0028 |       final permission = await messaging.requestPermission();
0029 |       if (permission.authorizationStatus != AuthorizationStatus.authorized &&
0030 |           permission.authorizationStatus != AuthorizationStatus.provisional) {
0031 |         return;
0032 |       }
0033 |       refresh = messaging.onRegistered.listen((fid) async {
0034 |         _installationId = fid;
0035 |         try {
0036 |           await client.dio.post<dynamic>('/devices', data: {'token': fid});
0037 |         } catch (_) {}
0038 |       });
0039 |       await messaging.register();
0040 |       opened = FirebaseMessaging.onMessageOpenedApp.listen((message) {
0041 |         final reference = message.data['reference'];
0042 |         if (reference is String && reference.isNotEmpty) onOpen(reference);
0043 |       });
0044 |       final initial = await messaging.getInitialMessage();
0045 |       final reference = initial?.data['reference'];
0046 |       if (reference is String && reference.isNotEmpty) onOpen(reference);
0047 |     } catch (_) {/* In-app notifications work when OS push is unavailable. */}
0048 |   }
0049 |
0050 |   // Stop the push listeners when this service is no longer needed.
0051 |   Future<void> dispose() async {
0052 |     await refresh?.cancel();
0053 |     await opened?.cancel();
0054 |   }
0055 |
0056 |   // Remove this device's push registration when the account signs out.
0057 |   static Future<void> unregister(ApiClient client) async {
0058 |     if (Firebase.apps.isEmpty) return;
0059 |     try {
0060 |       final token = _installationId;
0061 |       if (token != null) {
0062 |         await client.dio.delete<dynamic>('/devices', data: {'token': token});
0063 |       }
0064 |       await FirebaseMessaging.instance.unregister();
0065 |       _installationId = null;
0066 |     } catch (_) {}
0067 |   }
0068 | }
```

## mobile/claimlens_mobile/lib/services/workspace_service.dart

41 lines. SHA-256: `b224d8b54d5f32a825cf25fb9a5f6ccd5bc53a574781f31ac9d3c9f3ac0f0dac`.

Symbols: Configuration/resource file.

```dart
0001 | // File purpose: Shares the signed-in API client with workspace screens and formats readable labels.
0002 |
0003 | import 'package:dio/dio.dart';
0004 | import 'package:provider/provider.dart';
0005 | import 'package:flutter/widgets.dart';
0006 | import '../providers/auth_provider.dart';
0007 |
0008 | // Get the signed-in API client used by workspace screens.
0009 | Dio workspaceApi(BuildContext context) =>
0010 |     context.read<AuthProvider>().client.dio;
0011 |
0012 | // Turn a saved code into a readable label with spaces and capital letters.
0013 | String friendlyLabel(String value) => value
0014 |     .replaceAll('_', ' ')
0015 |     .replaceAll('-', ' ')
0016 |     .split(' ')
0017 |     .map((word) => word.isEmpty
0018 |         ? ''
0019 |         : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
0020 |     .join(' ');
0021 |
0022 | const claimStatuses = [
0023 |   'UPLOADED',
0024 |   'PROCESSING',
0025 |   'REVIEW_REQUIRED',
0026 |   'INFORMATION_REQUIRED',
0027 |   'INFORMATION_RECEIVED',
0028 |   'VERIFIED',
0029 |   'APPROVED',
0030 |   'REJECTED',
0031 |   'PAYMENT_PENDING',
0032 |   'PAID',
0033 |   'PROCESSING_FAILED'
0034 | ];
0035 | const accountRoles = [
0036 |   'client',
0037 |   'claims_officer',
0038 |   'supervisor',
0039 |   'finance',
0040 |   'administrator'
0041 | ];
```

## mobile/claimlens_mobile/lib/widgets/claim_card.dart

82 lines. SHA-256: `73888585c856f6ff94772ce32403f4313ccf00c580d35401119b7c57f17c8db9`.

Symbols: `ClaimCard`: L11

```dart
0001 | // File purpose: Shows a reusable claim summary card that opens the claim details.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import 'package:intl/intl.dart';
0005 |
0006 | import '../models/claim.dart';
0007 | import '../screens/claim_details_screen.dart';
0008 | import 'status_chip.dart';
0009 |
0010 | // Defines the claim card used in this part of the app.
0011 | class ClaimCard extends StatelessWidget {
0012 |   const ClaimCard({super.key, required this.claim});
0013 |   final ClaimSummary claim;
0014 |
0015 |   // Build the visible layout from the current values and connect its user actions.
0016 |   @override
0017 |   Widget build(BuildContext context) => Card(
0018 |         clipBehavior: Clip.antiAlias,
0019 |         child: InkWell(
0020 |           onTap: () => Navigator.push(
0021 |             context,
0022 |             MaterialPageRoute(
0023 |               builder: (_) => ClaimDetailsScreen(reference: claim.reference),
0024 |             ),
0025 |           ),
0026 |           child: Padding(
0027 |             padding: const EdgeInsets.all(16),
0028 |             child: Column(
0029 |               crossAxisAlignment: CrossAxisAlignment.start,
0030 |               children: [
0031 |                 Wrap(
0032 |                   spacing: 12,
0033 |                   runSpacing: 8,
0034 |                   children: [
0035 |                     Text(
0036 |                       claim.reference,
0037 |                       style: const TextStyle(fontWeight: FontWeight.w800),
0038 |                     ),
0039 |                     StatusChip(status: claim.status),
0040 |                   ],
0041 |                 ),
0042 |                 const SizedBox(height: 10),
0043 |                 Text(
0044 |                   claim.patientName.isEmpty
0045 |                       ? 'Patient awaiting confirmation'
0046 |                       : claim.patientName,
0047 |                 ),
0048 |                 Text(
0049 |                   claim.providerName.isEmpty
0050 |                       ? 'Provider awaiting confirmation'
0051 |                       : claim.providerName,
0052 |                   style: TextStyle(color: Colors.grey.shade700),
0053 |                 ),
0054 |                 const SizedBox(height: 10),
0055 |                 Column(
0056 |                   crossAxisAlignment: CrossAxisAlignment.start,
0057 |                   children: [
0058 |                     Text(
0059 |                       claim.claimedAmount == null
0060 |                           ? 'Amount pending'
0061 |                           : '${claim.currency} ${claim.claimedAmount!.toStringAsFixed(2)}',
0062 |                       style: const TextStyle(fontWeight: FontWeight.w700),
0063 |                     ),
0064 |                     const SizedBox(height: 8),
0065 |                     Row(children: [
0066 |                       Expanded(
0067 |                           child: Text(
0068 |                         DateFormat('dd MMM yyyy')
0069 |                             .format(claim.createdAt.toLocal()),
0070 |                         style: Theme.of(context).textTheme.bodySmall,
0071 |                       )),
0072 |                       const SizedBox(width: 4),
0073 |                       const Icon(Icons.chevron_right, size: 18)
0074 |                     ]),
0075 |                   ],
0076 |                 ),
0077 |               ],
0078 |             ),
0079 |           ),
0080 |         ),
0081 |       );
0082 | }
```

## mobile/claimlens_mobile/lib/widgets/claimlens_logo.dart

57 lines. SHA-256: `014ed564a4b5c79f1334655a1c33238350925b30896a4e864fa361bae520b15b`.

Symbols: `ClaimLensLogo`: L6; `_LogoPainter`: L21

```dart
0001 | // File purpose: Draws the ClaimLens logo directly in Flutter.
0002 |
0003 | import 'package:flutter/material.dart';
0004 |
0005 | // Defines the claim lens logo used in this part of the app.
0006 | class ClaimLensLogo extends StatelessWidget {
0007 |   const ClaimLensLogo({super.key, this.size = 64});
0008 |   final double size;
0009 |   // Build the visible layout from the current values and connect its user actions.
0010 |   @override
0011 |   Widget build(BuildContext context) => ExcludeSemantics(
0012 |       child: Center(
0013 |           widthFactor: 1,
0014 |           heightFactor: 1,
0015 |           child: SizedBox.square(
0016 |               dimension: size,
0017 |               child: CustomPaint(painter: const _LogoPainter()))));
0018 | }
0019 |
0020 | // Defines the logo painter used in this part of the app.
0021 | class _LogoPainter extends CustomPainter {
0022 |   const _LogoPainter();
0023 |   // Draw the logo shapes on the available canvas.
0024 |   @override
0025 |   void paint(Canvas canvas, Size size) {
0026 |     final side = size.width;
0027 |     canvas.drawRRect(
0028 |         RRect.fromRectAndRadius(
0029 |             Offset.zero & size, Radius.circular(side * .24)),
0030 |         Paint()..color = const Color(0xff006d77));
0031 |     final white = Paint()
0032 |       ..color = Colors.white
0033 |       ..style = PaintingStyle.stroke
0034 |       ..strokeWidth = side * .073
0035 |       ..strokeCap = StrokeCap.round;
0036 |     canvas.drawCircle(Offset(side * .438, side * .438), side * .214, white);
0037 |     canvas.drawLine(Offset(side * .625, side * .625),
0038 |         Offset(side * .802, side * .802), white);
0039 |     final mint = Paint()..color = const Color(0xff8de2d7);
0040 |     canvas.drawRect(
0041 |         Rect.fromCenter(
0042 |             center: Offset(side * .438, side * .438),
0043 |             width: side * .083,
0044 |             height: side * .23),
0045 |         mint);
0046 |     canvas.drawRect(
0047 |         Rect.fromCenter(
0048 |             center: Offset(side * .438, side * .438),
0049 |             width: side * .23,
0050 |             height: side * .083),
0051 |         mint);
0052 |   }
0053 |
0054 |   // Keep the existing logo painting because its design does not change.
0055 |   @override
0056 |   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
0057 | }
```

## mobile/claimlens_mobile/lib/widgets/ocr_review_hint.dart

17 lines. SHA-256: `218df6bef0b3032fb66a20aad1875675aa6266a28261b62c10a1f3dab8b48a32`.

Symbols: Configuration/resource file.

```dart
0001 | // File purpose: Turns an OCR score into a review hint without claiming measured accuracy.
0002 |
0003 | // Extraction scores are not calibrated probabilities of a correct field.
0004 | // Show a cautious reading hint instead of treating the score as measured accuracy.
0005 | String ocrReviewHint(double? score,
0006 |     {bool humanCorrected = false, bool hasReading = false}) {
0007 |   if (humanCorrected) return 'Previously corrected - compare with the source';
0008 |   if (score == null) {
0009 |     return hasReading
0010 |         ? 'Check this value against the source document'
0011 |         : 'Not found by OCR - check the source and enter manually';
0012 |   }
0013 |   if (!score.isFinite || score < 0.8) {
0014 |     return 'Uncertain reading - compare with the source and correct it';
0015 |   }
0016 |   return 'OCR suggestion - check the spelling and value in the source';
0017 | }
```

## mobile/claimlens_mobile/lib/widgets/session_guard.dart

172 lines. SHA-256: `61209d0469ce22f9ba6c8294f4f3c19aa8cf8a936f25da9c035370eb78040e2b`.

Symbols: `SessionGuard`: L10; `_SessionGuardState`: L18; `_UnlockScreen`: L70; `_UnlockScreenState`: L77

```dart
0001 | // File purpose: Locks inactive staff sessions and shows password or device unlock controls.
0002 |
0003 | import 'dart:async';
0004 | import 'package:flutter/material.dart';
0005 | import 'package:provider/provider.dart';
0006 | import '../providers/auth_provider.dart';
0007 | import '../services/api_client.dart';
0008 |
0009 | // Defines the session guard used in this part of the app.
0010 | class SessionGuard extends StatefulWidget {
0011 |   const SessionGuard({super.key, required this.child});
0012 |   final Widget child;
0013 |   @override
0014 |   State<SessionGuard> createState() => _SessionGuardState();
0015 | }
0016 |
0017 | // Keeps the changing values and actions for this screen or widget.
0018 | class _SessionGuardState extends State<SessionGuard>
0019 |     with WidgetsBindingObserver {
0020 |   Timer? timer;
0021 |   // Prepare this screen once when it opens and start any initial loading or listeners.
0022 |   @override
0023 |   void initState() {
0024 |     super.initState();
0025 |     WidgetsBinding.instance.addObserver(this);
0026 |     timer = Timer.periodic(const Duration(seconds: 15), (_) => check());
0027 |   }
0028 |
0029 |   // Lock the staff view when the configured idle time has passed.
0030 |   void check() {
0031 |     if (!mounted) return;
0032 |     final auth = context.read<AuthProvider>();
0033 |     if (auth.authenticated &&
0034 |         DateTime.now().difference(auth.lastActivity) >
0035 |             Duration(minutes: auth.user!.isClient ? 15 : 5)) {
0036 |       auth.lock();
0037 |     }
0038 |   }
0039 |
0040 |   // React when the app enters or leaves the foreground.
0041 |   @override
0042 |   void didChangeAppLifecycleState(AppLifecycleState state) {
0043 |     if (state == AppLifecycleState.resumed) check();
0044 |   }
0045 |
0046 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0047 |   @override
0048 |   void dispose() {
0049 |     timer?.cancel();
0050 |     WidgetsBinding.instance.removeObserver(this);
0051 |     super.dispose();
0052 |   }
0053 |
0054 |   // Build the visible layout from the current values and connect its user actions.
0055 |   @override
0056 |   Widget build(BuildContext context) {
0057 |     final auth = context.watch<AuthProvider>();
0058 |     return Listener(
0059 |         onPointerDown: (_) => auth.touch(),
0060 |         onPointerMove: (_) => auth.touch(),
0061 |         child: Stack(children: [
0062 |           widget.child,
0063 |           if (auth.authenticated && auth.locked)
0064 |             const Positioned.fill(child: _UnlockScreen())
0065 |         ]));
0066 |   }
0067 | }
0068 |
0069 | // Defines the unlock screen used in this part of the app.
0070 | class _UnlockScreen extends StatefulWidget {
0071 |   const _UnlockScreen();
0072 |   @override
0073 |   State<_UnlockScreen> createState() => _UnlockScreenState();
0074 | }
0075 |
0076 | // Keeps the changing values and actions for this screen or widget.
0077 | class _UnlockScreenState extends State<_UnlockScreen> {
0078 |   final password = TextEditingController();
0079 |   String? error;
0080 |   bool busy = false;
0081 |   // Try Android device authentication and show any unlock error.
0082 |   Future<void> deviceUnlock() async {
0083 |     setState(() {
0084 |       busy = true;
0085 |       error = null;
0086 |     });
0087 |     try {
0088 |       await context.read<AuthProvider>().unlockWithDevice();
0089 |     } catch (e) {
0090 |       if (mounted) setState(() => error = readableApiError(e));
0091 |     } finally {
0092 |       if (mounted) setState(() => busy = false);
0093 |     }
0094 |   }
0095 |
0096 |   // Release controllers, timers, or listeners owned by this screen when it closes.
0097 |   @override
0098 |   void dispose() {
0099 |     password.dispose();
0100 |     super.dispose();
0101 |   }
0102 |
0103 |   // Check the entered password before showing the locked workspace again.
0104 |   Future<void> unlock() async {
0105 |     if (password.text.isEmpty) return;
0106 |     setState(() {
0107 |       busy = true;
0108 |       error = null;
0109 |     });
0110 |     try {
0111 |       await context.read<AuthProvider>().unlock(password.text);
0112 |     } catch (e) {
0113 |       if (mounted) setState(() => error = readableApiError(e));
0114 |     } finally {
0115 |       if (mounted) setState(() => busy = false);
0116 |     }
0117 |   }
0118 |
0119 |   // Build the visible layout from the current values and connect its user actions.
0120 |   @override
0121 |   Widget build(BuildContext context) => PopScope(
0122 |       canPop: false,
0123 |       child: Scaffold(
0124 |           body: SafeArea(
0125 |               child: Center(
0126 |                   child: SingleChildScrollView(
0127 |                       padding: const EdgeInsets.all(24),
0128 |                       child: ConstrainedBox(
0129 |                           constraints: const BoxConstraints(maxWidth: 420),
0130 |                           child: Column(
0131 |                               crossAxisAlignment: CrossAxisAlignment.stretch,
0132 |                               children: [
0133 |                                 const Icon(Icons.lock_outline, size: 56),
0134 |                                 const SizedBox(height: 20),
0135 |                                 Text('Your workspace is locked',
0136 |                                     style: Theme.of(context)
0137 |                                         .textTheme
0138 |                                         .headlineSmall,
0139 |                                     textAlign: TextAlign.center),
0140 |                                 const SizedBox(height: 10),
0141 |                                 const Text('Enter your password to continue.',
0142 |                                     textAlign: TextAlign.center),
0143 |                                 const SizedBox(height: 24),
0144 |                                 TextField(
0145 |                                     controller: password,
0146 |                                     obscureText: true,
0147 |                                     decoration: const InputDecoration(
0148 |                                         labelText: 'Password'),
0149 |                                     onSubmitted: (_) => busy ? null : unlock()),
0150 |                                 const SizedBox(height: 16),
0151 |                                 if (error != null)
0152 |                                   Text(error!,
0153 |                                       style: TextStyle(
0154 |                                           color: Theme.of(context)
0155 |                                               .colorScheme
0156 |                                               .error)),
0157 |                                 FilledButton(
0158 |                                     onPressed: busy ? null : unlock,
0159 |                                     child:
0160 |                                         Text(busy ? 'Unlocking…' : 'Unlock')),
0161 |                                 OutlinedButton.icon(
0162 |                                     onPressed: busy ? null : deviceUnlock,
0163 |                                     icon: const Icon(Icons.fingerprint),
0164 |                                     label: const Text(
0165 |                                         'Use fingerprint or device lock')),
0166 |                                 TextButton(
0167 |                                     onPressed: busy
0168 |                                         ? null
0169 |                                         : context.read<AuthProvider>().logout,
0170 |                                     child: const Text('Sign out instead'))
0171 |                               ])))))));
0172 | }
```

## mobile/claimlens_mobile/lib/widgets/status_chip.dart

42 lines. SHA-256: `6146b5d4d444b8ba57a73b1218f58603ed68beef4aec4d7d727f61b9036e40bc`.

Symbols: `StatusChip`: L6

```dart
0001 | // File purpose: Shows each claim status as a readable coloured label.
0002 |
0003 | import 'package:flutter/material.dart';
0004 |
0005 | // Defines the status chip used in this part of the app.
0006 | class StatusChip extends StatelessWidget {
0007 |   const StatusChip({super.key, required this.status});
0008 |   final String status;
0009 |
0010 |   // Build the visible layout from the current values and connect its user actions.
0011 |   @override
0012 |   Widget build(BuildContext context) {
0013 |     final color = switch (status) {
0014 |       'VERIFIED' || 'APPROVED' || 'PAID' => Colors.green,
0015 |       'REVIEW_REQUIRED' ||
0016 |       'INFORMATION_REQUIRED' ||
0017 |       'PAYMENT_PENDING' =>
0018 |         Colors.orange,
0019 |       'PROCESSING_FAILED' || 'REJECTED' => Colors.red,
0020 |       'INFORMATION_RECEIVED' => Colors.teal,
0021 |       'PROCESSING' => Colors.blue,
0022 |       _ => Colors.blueGrey,
0023 |     };
0024 |     return Container(
0025 |       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
0026 |       decoration: BoxDecoration(
0027 |         color: color.withValues(alpha: .12),
0028 |         borderRadius: BorderRadius.circular(99),
0029 |       ),
0030 |       child: Text(
0031 |         status.replaceAll('_', ' '),
0032 |         style: TextStyle(
0033 |           color: Theme.of(context).brightness == Brightness.dark
0034 |               ? color.shade200
0035 |               : color.shade700,
0036 |           fontSize: 11,
0037 |           fontWeight: FontWeight.w700,
0038 |         ),
0039 |       ),
0040 |     );
0041 |   }
0042 | }
```

## mobile/claimlens_mobile/lib/widgets/workspace_form.dart

171 lines. SHA-256: `d9dc0fb25f10934f211a494c48418b0a70acee050782bb196666f7a7ebb65efa`.

Symbols: `FormEntry`: L8; `_WorkspaceForm`: L42; `_WorkspaceFormState`: L58

```dart
0001 | // File purpose: Builds shared forms from field descriptions and returns the entered values.
0002 |
0003 | import 'package:flutter/material.dart';
0004 | import '../services/api_client.dart';
0005 | import '../services/workspace_service.dart';
0006 |
0007 | // Defines the form entry used in this part of the app.
0008 | class FormEntry {
0009 |   const FormEntry(this.keyName, this.label,
0010 |       {this.value = '',
0011 |       this.options,
0012 |       this.required = true,
0013 |       this.secret = false,
0014 |       this.lines = 1,
0015 |       this.numeric = false});
0016 |   final String keyName, label, value;
0017 |   final Map<String, String>? options;
0018 |   final bool required, secret, numeric;
0019 |   final int lines;
0020 | }
0021 |
0022 | // Show a shared form using the supplied fields and save action.
0023 | Future<bool?> workspaceForm(BuildContext context,
0024 |         {required String title,
0025 |         required List<FormEntry> fields,
0026 |         required Future<void> Function(Map<String, String>) submit,
0027 |         String button = 'Save changes',
0028 |         String? explanation}) =>
0029 |     showModalBottomSheet<bool>(
0030 |       context: context,
0031 |       isScrollControlled: true,
0032 |       useSafeArea: true,
0033 |       builder: (_) => _WorkspaceForm(
0034 |           title: title,
0035 |           fields: fields,
0036 |           submit: submit,
0037 |           button: button,
0038 |           explanation: explanation),
0039 |     );
0040 |
0041 | // Defines the workspace form used in this part of the app.
0042 | class _WorkspaceForm extends StatefulWidget {
0043 |   const _WorkspaceForm(
0044 |       {required this.title,
0045 |       required this.fields,
0046 |       required this.submit,
0047 |       required this.button,
0048 |       this.explanation});
0049 |   final String title, button;
0050 |   final String? explanation;
0051 |   final List<FormEntry> fields;
0052 |   final Future<void> Function(Map<String, String>) submit;
0053 |   @override
0054 |   State<_WorkspaceForm> createState() => _WorkspaceFormState();
0055 | }
0056 |
0057 | // Keeps the changing values and actions for this screen or widget.
0058 | class _WorkspaceFormState extends State<_WorkspaceForm> {
0059 |   final key = GlobalKey<FormState>();
0060 |   late final values = {
0061 |     for (final field in widget.fields) field.keyName: field.value
0062 |   };
0063 |   bool busy = false;
0064 |   String? error;
0065 |   // Build the visible layout from the current values and connect its user actions.
0066 |   @override
0067 |   Widget build(BuildContext context) => Padding(
0068 |         padding: EdgeInsets.fromLTRB(
0069 |             24,
0070 |             24,
0071 |             24,
0072 |             MediaQuery.viewInsetsOf(context).bottom +
0073 |                 MediaQuery.paddingOf(context).bottom +
0074 |                 24),
0075 |         child: SingleChildScrollView(
0076 |             child: Form(
0077 |                 key: key,
0078 |                 child: Column(
0079 |                     mainAxisSize: MainAxisSize.min,
0080 |                     crossAxisAlignment: CrossAxisAlignment.stretch,
0081 |                     children: [
0082 |                       Text(widget.title,
0083 |                           style: Theme.of(context).textTheme.headlineSmall),
0084 |                       if (widget.explanation != null)
0085 |                         Padding(
0086 |                             padding: const EdgeInsets.only(top: 12),
0087 |                             child: Text(widget.explanation!)),
0088 |                       const SizedBox(height: 20),
0089 |                       for (final field in widget.fields)
0090 |                         Padding(
0091 |                             padding: const EdgeInsets.only(bottom: 16),
0092 |                             child: field.options != null
0093 |                                 ? DropdownButtonFormField<String>(
0094 |                                     isExpanded: true,
0095 |                                     initialValue:
0096 |                                         field.options!.containsKey(field.value)
0097 |                                             ? field.value
0098 |                                             : null,
0099 |                                     decoration:
0100 |                                         InputDecoration(labelText: field.label),
0101 |                                     items: field.options!.entries
0102 |                                         .map((entry) => DropdownMenuItem(
0103 |                                             value: entry.key,
0104 |                                             child: Text(entry.value,
0105 |                                                 overflow:
0106 |                                                     TextOverflow.ellipsis)))
0107 |                                         .toList(),
0108 |                                     onChanged: busy
0109 |                                         ? null
0110 |                                         : (v) =>
0111 |                                             values[field.keyName] = v ?? '',
0112 |                                     validator: (v) =>
0113 |                                         field.required && (v == null || v.isEmpty)
0114 |                                             ? 'Choose ${field.label.toLowerCase()}'
0115 |                                             : null)
0116 |                                 : TextFormField(
0117 |                                     initialValue: field.value,
0118 |                                     enabled: !busy,
0119 |                                     obscureText: field.secret,
0120 |                                     maxLines: field.secret ? 1 : field.lines,
0121 |                                     keyboardType: field.numeric ? const TextInputType.numberWithOptions(decimal: true) : null,
0122 |                                     decoration: InputDecoration(labelText: field.label),
0123 |                                     onChanged: (v) => values[field.keyName] = v,
0124 |                                     validator: (v) => field.required && (v == null || v.trim().isEmpty) ? 'Enter ${field.label.toLowerCase()}' : null)),
0125 |                       if (error != null)
0126 |                         Padding(
0127 |                             padding: const EdgeInsets.only(bottom: 16),
0128 |                             child: Text(error!,
0129 |                                 style: TextStyle(
0130 |                                     color:
0131 |                                         Theme.of(context).colorScheme.error))),
0132 |                       FilledButton(
0133 |                           onPressed: busy
0134 |                               ? null
0135 |                               : () async {
0136 |                                   if (!key.currentState!.validate()) return;
0137 |                                   setState(() {
0138 |                                     busy = true;
0139 |                                     error = null;
0140 |                                   });
0141 |                                   try {
0142 |                                     await widget.submit(values);
0143 |                                     if (context.mounted) {
0144 |                                       Navigator.pop(context, true);
0145 |                                     }
0146 |                                   } catch (exception) {
0147 |                                     if (mounted) {
0148 |                                       setState(() {
0149 |                                         busy = false;
0150 |                                         error = readableApiError(exception);
0151 |                                       });
0152 |                                     }
0153 |                                   }
0154 |                                 },
0155 |                           child: busy
0156 |                               ? const SizedBox(
0157 |                                   width: 20,
0158 |                                   height: 20,
0159 |                                   child:
0160 |                                       CircularProgressIndicator(strokeWidth: 2))
0161 |                               : Text(widget.button)),
0162 |                       TextButton(
0163 |                           onPressed: busy ? null : () => Navigator.pop(context),
0164 |                           child: const Text('Cancel')),
0165 |                     ]))),
0166 |       );
0167 | }
0168 |
0169 | // Pair saved option codes with their readable display labels.
0170 | Map<String, String> labelOptions(Iterable<String> values) =>
0171 |     {for (final value in values) value: friendlyLabel(value)};
```

## mobile/claimlens_mobile/pubspec.yaml

42 lines. SHA-256: `0869b026be11cdcfd85aced49a8c69585c464a95710d409795180a70a2f98723`.

Symbols: Configuration/resource file.

```text
0001 | # File purpose: Declares the Dart package, Flutter dependencies, assets, and app version.
0002 |
0003 | name: claimlens
0004 | description: ClaimLens mobile client for claim submission and review.
0005 | publish_to: none
0006 | version: 1.2.0+3
0007 |
0008 | environment:
0009 |   sdk: ">=3.4.0 <4.0.0"
0010 |
0011 | dependencies:
0012 |   # Build the phone screens and use Flutter's standard controls.
0013 |   flutter:
0014 |     sdk: flutter
0015 |   # Send API requests and upload files with progress updates.
0016 |   dio: ^5.7.0
0017 |   # Select documents from the phone's files.
0018 |   file_picker: ^8.1.4
0019 |   # Store session tokens using protected device storage.
0020 |   flutter_secure_storage: ^9.2.2
0021 |   # Set the correct content type for uploaded documents.
0022 |   http_parser: ^4.1.2
0023 |   # Capture a camera photo or select an image from the photo library.
0024 |   image_picker: ^1.1.2
0025 |   # Format dates and money for display.
0026 |   intl: ^0.20.2
0027 |   # Share account and claim state between screens.
0028 |   provider: ^6.1.2
0029 |   # Prepare Firebase and receive device push notifications.
0030 |   firebase_core: ^5.2.0
0031 |   firebase_messaging: ^17.1.0
0032 |   # Let Android confirm the device owner when unlocking the app.
0033 |   local_auth: ^3.0.2
0034 |
0035 | dev_dependencies:
0036 |   # Test widgets and check common Dart coding mistakes during development.
0037 |   flutter_test:
0038 |     sdk: flutter
0039 |   flutter_lints: ^5.0.0
0040 |
0041 | flutter:
0042 |   uses-material-design: true
```

## services/api/app/__init__.py

1 lines. SHA-256: `c44bf24d9ed34ffff601d45e6db44761a155ebb64144e2c903a36682a7bb319d`.

Symbols: Configuration/resource file.

```python
0001 | # File purpose: Marks this folder as the API's Python package.
```

## services/api/app/backups.py

163 lines. SHA-256: `63a157cd944d6969b049d6e484bb4bce507481a5a9ec4340fc051dc7aaa0452d`.

Symbols: `derive`: L26–L29; `create_backup`: L33–L59; `open_backup`: L63–L93; `main`: L97–L159

```python
0001 | # File purpose: Creates encrypted backups and provides commands to inspect or restore saved data.
0002 |
0003 | """Operator-only encrypted backup and restore of Firestore application data/files.
0004 |
0005 | Passwords are entered interactively; they are never command-line arguments.
0006 | Firebase Authentication accounts remain managed by Firebase and are not exported.
0007 | """
0008 | import argparse
0009 | from getpass import getpass
0010 | import json
0011 | import os
0012 | from pathlib import Path, PurePosixPath
0013 | import secrets
0014 | import tempfile
0015 | import zipfile
0016 |
0017 | from cryptography.hazmat.primitives import hashes
0018 | from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
0019 | from cryptography.hazmat.primitives.kdf.pbkdf2 import PBKDF2HMAC
0020 |
0021 | COLLECTIONS = ['profiles', 'claims', 'claim_documents', 'claim_extracted_fields', 'claim_processing_jobs', 'processing_queue', 'document_fingerprints', 'claim_information_requests', 'claim_appeals', 'audit_events', 'notifications', 'configuration', 'support_threads', 'support_messages', 'support_message_requests']
0022 | MAGIC = b'CLB1'
0023 |
0024 |
0025 | # Turn the backup passphrase and salt into an encryption key.
0026 | def derive(password, salt):
0027 |     if len(password) < 12:
0028 |         raise ValueError('Use a backup passphrase of at least 12 characters.')
0029 |     return PBKDF2HMAC(algorithm=hashes.SHA256(), length=32, salt=salt, iterations=600_000).derive(password.encode())
0030 |
0031 |
0032 | # Package the database records and stored documents into an encrypted backup file.
0033 | def create_backup(root, records, project, output, password):
0034 |     root, output = Path(root), Path(output)
0035 |     salt, nonce = secrets.token_bytes(16), secrets.token_bytes(12)
0036 |     key = derive(password, salt)
0037 |     with tempfile.TemporaryFile() as temporary:
0038 |         with zipfile.ZipFile(temporary, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
0039 |             archive.writestr('database.json', json.dumps({'version': 1, 'project': project, 'collections': records}, default=str))
0040 |             for folder in ('files', 'metadata'):
0041 |                 base = root / folder
0042 |                 if base.exists():
0043 |                     for file in base.rglob('*'):
0044 |                         if file.is_file() and not file.is_symlink():
0045 |                             archive.write(file, 'storage/' + file.relative_to(root).as_posix())
0046 |             for name in ('.signing-key', '.encryption-key'):
0047 |                 if (root/name).exists():
0048 |                     archive.write(root/name, 'storage/' + name)
0049 |         temporary.seek(0)
0050 |         encryptor = Cipher(algorithms.AES(key), modes.GCM(nonce)).encryptor()
0051 |         header = MAGIC+salt+nonce
0052 |         encryptor.authenticate_additional_data(header)
0053 |         with output.open('xb') as target:
0054 |             os.chmod(output, 0o600)
0055 |             target.write(header)
0056 |             while chunk := temporary.read(1024*1024):
0057 |                 target.write(encryptor.update(chunk))
0058 |             target.write(encryptor.finalize())
0059 |             target.write(encryptor.tag)
0060 |
0061 |
0062 | # Check and decrypt a backup into temporary storage before reading its contents.
0063 | def open_backup(path, password):
0064 |     temporary = tempfile.TemporaryFile()
0065 |     try:
0066 |         with Path(path).open('rb') as source:
0067 |             header = source.read(32)
0068 |             if header[:4] != MAGIC:
0069 |                 raise ValueError('This is not a ClaimLens backup.')
0070 |             source.seek(-16, 2); tag = source.read(16)
0071 |             length = source.tell()-48
0072 |             source.seek(32)
0073 |             decryptor = Cipher(algorithms.AES(derive(password, header[4:20])), modes.GCM(header[20:32], tag)).decryptor()
0074 |             decryptor.authenticate_additional_data(header)
0075 |             while length > 0:
0076 |                 chunk = source.read(min(length, 1024*1024))
0077 |                 if not chunk:
0078 |                     raise ValueError('The backup is incomplete.')
0079 |                 temporary.write(decryptor.update(chunk)); length -= len(chunk)
0080 |             temporary.write(decryptor.finalize())
0081 |         temporary.seek(0)
0082 |         archive = zipfile.ZipFile(temporary)
0083 |         for name in archive.namelist():
0084 |             path = PurePosixPath(name)
0085 |             if path.is_absolute() or '..' in path.parts or '\\' in name or ':' in name:
0086 |                 raise ValueError('Unsafe backup path.')
0087 |         manifest = json.loads(archive.read('database.json'))
0088 |         if manifest.get('version') != 1 or set(manifest.get('collections', {})) - set(COLLECTIONS):
0089 |             raise ValueError('Unsupported backup schema.')
0090 |         return temporary, archive, manifest
0091 |     except Exception:
0092 |         temporary.close()
0093 |         raise
0094 |
0095 |
0096 | # Run the requested backup command using the supplied file paths and passphrase.
0097 | def main():
0098 |     parser = argparse.ArgumentParser(description=__doc__)
0099 |     parser.add_argument('action', choices=['create', 'verify', 'restore'])
0100 |     parser.add_argument('file')
0101 |     parser.add_argument('--destination', help='A new empty directory for recovered storage.')
0102 |     parser.add_argument('--apply-database', action='store_true', help='Create missing database records; never overwrite conflicting records.')
0103 |     args = parser.parse_args()
0104 |     password = getpass('Backup passphrase: ')
0105 |     from .config import get_settings
0106 |     settings = get_settings()
0107 |     if args.action == 'create':
0108 |         if password != getpass('Confirm backup passphrase: '):
0109 |             raise ValueError('Passphrases do not match.')
0110 |         from .firebase import firebase_app
0111 |         from firebase_admin import firestore
0112 |         db = firestore.client(firebase_app())
0113 |         records = {name: {row.id: row.to_dict() for row in db.collection(name).stream()} for name in COLLECTIONS}
0114 |         create_backup(settings.document_storage_path, records, settings.firebase_project_id, args.file, password)
0115 |         print('Encrypted backup created. Keep the passphrase separately and verify the backup before relying on it.')
0116 |         return
0117 |     temporary, archive, manifest = open_backup(args.file, password)
0118 |     try:
0119 |         print('Backup verified:', sum(len(rows) for rows in manifest['collections'].values()), 'database records.')
0120 |         if args.action != 'restore':
0121 |             return
0122 |         if not args.destination:
0123 |             raise ValueError('Supply --destination with a new empty storage directory.')
0124 |         destination = Path(args.destination).resolve()
0125 |         if destination.exists() and any(destination.iterdir()):
0126 |             raise ValueError('The recovery destination must be empty.')
0127 |         if manifest['project'] != settings.firebase_project_id:
0128 |             raise ValueError('The backup belongs to a different Firebase project.')
0129 |         db = None
0130 |         if args.apply_database:
0131 |             from .firebase import firebase_app
0132 |             from firebase_admin import firestore
0133 |             db = firestore.client(firebase_app())
0134 |             for name, rows in manifest['collections'].items():
0135 |                 for identifier, record in rows.items():
0136 |                     existing = db.collection(name).document(identifier).get()
0137 |                     if existing.exists and existing.to_dict() != record:
0138 |                         raise ValueError('Conflicting database records exist. Restore into an empty recovery project or resolve conflicts first.')
0139 |         destination.mkdir(parents=True, exist_ok=True, mode=0o700)
0140 |         for name in archive.namelist():
0141 |             if name.startswith('storage/'):
0142 |                 target = destination.joinpath(*PurePosixPath(name).parts[1:])
0143 |                 target.parent.mkdir(parents=True, exist_ok=True)
0144 |                 with target.open('xb') as output:
0145 |                     os.chmod(target, 0o600)
0146 |                     with archive.open(name) as source:
0147 |                         while chunk := source.read(1024*1024):
0148 |                             output.write(chunk)
0149 |         if db:
0150 |             from google.api_core.exceptions import AlreadyExists
0151 |             for name, rows in manifest['collections'].items():
0152 |                 for identifier, record in rows.items():
0153 |                     try:
0154 |                         db.collection(name).document(identifier).create(record)
0155 |                     except AlreadyExists:
0156 |                         pass
0157 |         print('Recovery files written. Point DOCUMENT_STORAGE_PATH to the recovered directory after verification. Firebase Authentication accounts are not restored by this command.')
0158 |     finally:
0159 |         archive.close(); temporary.close()
0160 |
0161 |
0162 | if __name__ == '__main__':
0163 |     main()
```

## services/api/app/config.py

57 lines. SHA-256: `4638c534d059c6bdb016c70e8648129cccec4fc9b8c6ee6be3f5f977ed5fda6b`.

Symbols: `Settings`: L18–L46; `get_settings`: L51–L52; `maintenance_mode`: L56–L57; `cors_origins`: L43–L46

```python
0001 | # File purpose: Loads server settings from the environment and checks maintenance and allowed website settings.
0002 |
0003 | from __future__ import annotations
0004 |
0005 | import os
0006 | from dataclasses import dataclass
0007 | from functools import lru_cache
0008 | from pathlib import Path
0009 |
0010 | from dotenv import load_dotenv
0011 |
0012 |
0013 | load_dotenv(Path(__file__).resolve().parents[1] / ".env", encoding="utf-8-sig")
0014 |
0015 |
0016 | # Server settings read from environment variables, with defaults and validation.
0017 | @dataclass(frozen=True)
0018 | class Settings:
0019 |     # Only an explicit local demo setting turns off the email confirmation requirement.
0020 |     require_email_verification: bool = os.getenv("REQUIRE_EMAIL_VERIFICATION", "true").lower() != "false"
0021 |     firebase_project_id: str = os.getenv("FIREBASE_PROJECT_ID", "claimelens")
0022 |     firebase_api_key: str = os.getenv("FIREBASE_API_KEY", "")
0023 |     firebase_credentials: str = os.getenv("GOOGLE_APPLICATION_CREDENTIALS", "")
0024 |     document_storage_path: str = os.getenv(
0025 |         "DOCUMENT_STORAGE_PATH",
0026 |         str(
0027 |             Path(os.getenv("LOCALAPPDATA", str(Path.home() / ".local/share")))
0028 |             / "claimelens/documents"
0029 |         ),
0030 |     )
0031 |     public_api_url: str = (
0032 |         os.getenv("PUBLIC_API_URL")
0033 |         or os.getenv("RENDER_EXTERNAL_URL")
0034 |         or "http://127.0.0.1:8000"
0035 |     )
0036 |     max_file_bytes: int = int(os.getenv("MAX_UPLOAD_BYTES", str(10 * 1024 * 1024)))
0037 |     max_claim_documents: int = int(os.getenv("MAX_CLAIM_DOCUMENTS", "10"))
0038 |     paddle_device: str = os.getenv("PADDLE_DEVICE", "cpu")
0039 |     cors_origins_raw: str = os.getenv("CORS_ORIGINS", "http://localhost:3000")
0040 |
0041 |     # Convert the configured website list into separate allowed addresses.
0042 |     @property
0043 |     def cors_origins(self) -> list[str]:
0044 |         return [
0045 |             value.strip() for value in self.cors_origins_raw.split(",") if value.strip()
0046 |         ]
0047 |
0048 |
0049 | # Load and reuse the validated server settings.
0050 | @lru_cache
0051 | def get_settings() -> Settings:
0052 |     return Settings()
0053 |
0054 |
0055 | # Check whether the server is configured to pause normal app work.
0056 | def maintenance_mode() -> bool:
0057 |     return os.getenv("CLAIMLENS_MAINTENANCE", "false").lower() == "true"
```

## services/api/app/documents.py

191 lines. SHA-256: `c5f8865792c36523433397b94f719036a7e9b00963d6c0fd565fbb2fdb6b2c7d`.

Symbols: `LocalDocuments`: L29–L168; `document_store`: L172–L174; `download_document`: L179–L191; `__init__`: L31–L33; `file`: L36–L47; `_metadata`: L50–L55; `_cipher`: L58–L72; `_key`: L75–L85; `upload`: L88–L103; `download`: L106–L120; `delete`: L123–L125; `_signature`: L128–L131; `signed_url`: L134–L148; `verify`: L151–L168

```python
0001 | # File purpose: Stores encrypted documents locally and checks permission or a signed link before download.
0002 |
0003 | """Private local document storage for the no-billing development setup."""
0004 |
0005 | from __future__ import annotations
0006 |
0007 | import base64
0008 | import hashlib
0009 | import hmac
0010 | import json
0011 | import os
0012 | from pathlib import Path
0013 | import secrets
0014 | from threading import Lock
0015 | import time
0016 | from urllib.parse import urlencode, quote
0017 |
0018 | from fastapi import APIRouter, HTTPException
0019 | from fastapi.responses import Response
0020 | from cryptography.fernet import Fernet, InvalidToken
0021 |
0022 | from .config import get_settings
0023 |
0024 | _key_lock = Lock()
0025 | router = APIRouter(prefix="/documents", tags=["documents"])
0026 |
0027 |
0028 | # Local storage that protects document bytes and keeps their metadata.
0029 | class LocalDocuments:
0030 |     # Keep the settings and connections needed by this object.
0031 |     def __init__(self, root: str | Path, public_api_url: str):
0032 |         self.root = Path(root).resolve()
0033 |         self.public_api_url = public_api_url.rstrip("/")
0034 |
0035 |     # Find the local file path while keeping it inside the storage folder.
0036 |     def file(self, path: str) -> Path:
0037 |         # Storage paths are constructed by the API as uid/claim-id/random-name.
0038 |         parts = path.split("/")
0039 |         if len(parts) != 3 or any(
0040 |             p in {"", ".", ".."} or "\\" in p or ":" in p for p in parts
0041 |         ):
0042 |             raise HTTPException(403, "Invalid document link.")
0043 |         base = (self.root / "files").resolve()
0044 |         target = base.joinpath(*parts).resolve()
0045 |         if not target.is_relative_to(base):
0046 |             raise HTTPException(403, "Invalid document link.")
0047 |         return target
0048 |
0049 |     # Find the metadata path for this stored document.
0050 |     def _metadata(self, path: str) -> Path:
0051 |         return (
0052 |             self.root
0053 |             / "metadata"
0054 |             / (hashlib.sha256(path.encode()).hexdigest() + ".json")
0055 |         )
0056 |
0057 |     # Build the encryption tool used to protect stored document bytes.
0058 |     def _cipher(self):
0059 |         key = os.getenv("DOCUMENT_ENCRYPTION_KEY")
0060 |         if key:
0061 |             return Fernet(key.encode())
0062 |         with _key_lock:
0063 |             self.root.mkdir(parents=True, exist_ok=True)
0064 |             path = self.root / ".encryption-key"
0065 |             try:
0066 |                 descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
0067 |             except FileExistsError:
0068 |                 pass
0069 |             else:
0070 |                 with os.fdopen(descriptor, "wb") as stream:
0071 |                     stream.write(Fernet.generate_key())
0072 |             return Fernet(path.read_bytes())
0073 |
0074 |     # Load or create the private key used to sign document links.
0075 |     def _key(self) -> bytes:
0076 |         with _key_lock:
0077 |             self.root.mkdir(parents=True, exist_ok=True)
0078 |             key_path = self.root / ".signing-key"
0079 |             if not key_path.exists():
0080 |                 descriptor = os.open(
0081 |                     key_path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600
0082 |                 )
0083 |                 with os.fdopen(descriptor, "wb") as stream:
0084 |                     stream.write(secrets.token_bytes(32))
0085 |             return key_path.read_bytes()
0086 |
0087 |     # Save document bytes and their metadata in the configured document store.
0088 |     def upload(self, path: str, content: bytes, content_type: str):
0089 |         target = self.file(path)
0090 |         target.parent.mkdir(parents=True, exist_ok=True)
0091 |         encrypted = self._cipher().encrypt(content)
0092 |         with target.open("xb") as stream:
0093 |             stream.write(encrypted)
0094 |         metadata = self._metadata(path)
0095 |         metadata.parent.mkdir(parents=True, exist_ok=True)
0096 |         try:
0097 |             metadata.write_text(
0098 |                 json.dumps({"content_type": content_type, "encrypted": True}),
0099 |                 encoding="utf-8",
0100 |             )
0101 |         except Exception:
0102 |             target.unlink(missing_ok=True)
0103 |             raise
0104 |
0105 |     # Read and decrypt this document from the local store.
0106 |     def download(self, path: str) -> bytes:
0107 |         target = self.file(path)
0108 |         if not target.is_file():
0109 |             raise HTTPException(404, "Document not found on this API server.")
0110 |         content = target.read_bytes()
0111 |         metadata = json.loads(self._metadata(path).read_text(encoding="utf-8"))
0112 |         if metadata.get("encrypted"):
0113 |             try:
0114 |                 return self._cipher().decrypt(content)
0115 |             except InvalidToken:
0116 |                 raise HTTPException(
0117 |                     503,
0118 |                     "The document cannot be decrypted. Contact your administrator to check the storage key.",
0119 |                 )
0120 |         return content
0121 |
0122 |     # Delete this stored document and its metadata.
0123 |     def delete(self, path: str):
0124 |         self.file(path).unlink(missing_ok=True)
0125 |         self._metadata(path).unlink(missing_ok=True)
0126 |
0127 |     # Sign the document path and expiry so a link cannot be silently changed.
0128 |     def _signature(self, path: str, expires: int) -> str:
0129 |         return hmac.new(
0130 |             self._key(), f"{path}\n{expires}".encode(), hashlib.sha256
0131 |         ).hexdigest()
0132 |
0133 |     # Create a temporary download link for a stored document.
0134 |     def signed_url(self, path: str, expires_in: int = 300) -> str:
0135 |         self.file(path)
0136 |         expires = int(time.time()) + min(300, max(1, expires_in))
0137 |         encoded = base64.urlsafe_b64encode(path.encode()).decode()
0138 |         return (
0139 |             self.public_api_url
0140 |             + "/api/v1/documents/download?"
0141 |             + urlencode(
0142 |                 {
0143 |                     "document": encoded,
0144 |                     "expires": expires,
0145 |                     "signature": self._signature(path, expires),
0146 |                 }
0147 |             )
0148 |         )
0149 |
0150 |     # Reject an expired or changed signed document link.
0151 |     def verify(self, document: str, expires: int, signature: str) -> tuple[Path, str]:
0152 |         try:
0153 |             path = base64.b64decode(
0154 |                 document.encode(), altchars=b"-_", validate=True
0155 |             ).decode()
0156 |         except (ValueError, UnicodeError):
0157 |             raise HTTPException(403, "Invalid document link.")
0158 |         if expires < time.time() or not hmac.compare_digest(
0159 |             self._signature(path, expires), signature
0160 |         ):
0161 |             raise HTTPException(
0162 |                 403, "Document link has expired or is invalid. Open the claim again."
0163 |             )
0164 |         target = self.file(path)
0165 |         if not target.is_file():
0166 |             raise HTTPException(404, "Document not found on this API server.")
0167 |         metadata = json.loads(self._metadata(path).read_text(encoding="utf-8"))
0168 |         return target, metadata["content_type"]
0169 |
0170 |
0171 | # Open the local document store using the configured storage folder.
0172 | def document_store():
0173 |     settings = get_settings()
0174 |     return LocalDocuments(settings.document_storage_path, settings.public_api_url)
0175 |
0176 |
0177 | # Check document access before sending the stored file to the caller.
0178 | @router.get("/download")
0179 | def download_document(document: str, expires: int, signature: str):
0180 |     store = document_store()
0181 |     target, content_type = store.verify(document, expires, signature)
0182 |     path = target.relative_to(store.root / "files").as_posix()
0183 |     return Response(
0184 |         store.download(path),
0185 |         media_type=content_type,
0186 |         headers={
0187 |             "Cache-Control": "private, no-store",
0188 |             "X-Content-Type-Options": "nosniff",
0189 |             "Content-Disposition": "attachment; filename*=UTF-8''" + quote(target.name),
0190 |         },
0191 |     )
```

## services/api/app/extraction.py

430 lines. SHA-256: `e500ebf79bf7e53c8b907a7158daeda20ceaf02ef027677d4e84b52713d1cd89`.

Symbols: `TextDocument`: L13–L17; `ExtractedValue`: L22–L29; `classify_document`: L167–L171; `normalize_money`: L175–L187; `detected_currency`: L191–L205; `after_label`: L209–L219; `patient_candidate`: L223–L238; `provider_from_heading`: L242–L279; `ranked_amount`: L283–L314; `valid_service_date`: L318–L336; `extract_fields`: L340–L430

```python
0001 | # File purpose: Finds document types, patient and provider names, dates, currencies, and amounts in extracted text.
0002 |
0003 | from __future__ import annotations
0004 |
0005 | import re
0006 | from dataclasses import dataclass
0007 | from decimal import Decimal, InvalidOperation
0008 | from datetime import datetime
0009 |
0010 |
0011 | # Document text and the source information used during field extraction.
0012 | @dataclass(frozen=True)
0013 | class TextDocument:
0014 |     document_id: str
0015 |     text: str
0016 |     method: str = "pdf_text"
0017 |     source_confidence: float = 1.0
0018 |
0019 |
0020 | # A proposed field value, its source wording, and its reading score.
0021 | @dataclass(frozen=True)
0022 | class ExtractedValue:
0023 |     field_name: str
0024 |     raw_value: str
0025 |     normalized_value: str
0026 |     confidence: float
0027 |     extraction_method: str
0028 |     document_id: str
0029 |     page_number: int = 1
0030 |
0031 |
0032 | DOCUMENT_RULES = (
0033 |     (
0034 |         "PHARMACY_RECEIPT",
0035 |         re.compile(
0036 |             r"\b(pharmacy|chemist|dispensary)\b[\s\S]{0,500}\b(receipt|total|paid|amount)\b",
0037 |             re.I,
0038 |         ),
0039 |         0.91,
0040 |         True,
0041 |     ),
0042 |     ("INVOICE", re.compile(r"\b(invoice|facture|bill)\b", re.I), 0.94, True),
0043 |     (
0044 |         "RECEIPT",
0045 |         re.compile(r"\b(receipt|received\s+with\s+thanks|paid)\b", re.I),
0046 |         0.92,
0047 |         True,
0048 |     ),
0049 |     (
0050 |         "PRESCRIPTION",
0051 |         re.compile(r"\b(prescription|rx|prescribed)\b", re.I),
0052 |         0.88,
0053 |         False,
0054 |     ),
0055 |     (
0056 |         "MEDICAL_CERTIFICATE",
0057 |         re.compile(r"\bmedical\s+certificate|unfit\s+for\s+work|sick\s+leave\b", re.I),
0058 |         0.94,
0059 |         False,
0060 |     ),
0061 |     (
0062 |         "CLAIM_FORM",
0063 |         re.compile(
0064 |             r"\bclaim\s+(?:form|number|details)|policy\s+number|amount\s+claimed\b",
0065 |             re.I,
0066 |         ),
0067 |         0.89,
0068 |         False,
0069 |     ),
0070 |     (
0071 |         "MEDICAL_MEMO",
0072 |         re.compile(
0073 |             r"\b(medical\s+(?:memo|report|note)|treatment\s+note|consultation)\b", re.I
0074 |         ),
0075 |         0.82,
0076 |         True,
0077 |     ),
0078 | )
0079 |
0080 | TOTAL_LABELS = (
0081 |     "Invoice total", "Grand total", "Sum total", "Total amount payable",
0082 |     "Total amount", "Total payable", "Net amount", "Net payable",
0083 |     "Amount payable", "Amount due", "Total due", "Montant total",
0084 |     "Total à payer", "Total a payer", "Somme totale", "Total", "Sum",
0085 |     "Amount", "Amt", "Montant", "Somme",
0086 | )
0087 |
0088 | FIELD_SPECS = (
0089 |     (
0090 |         "patient_name",
0091 |         (
0092 |             "Patient / Patient(e)",
0093 |             "Patient name",
0094 |             "Patient(e)",
0095 |             "Patient",
0096 |             "Received with thanks from",
0097 |             "Mr/Mrs/Miss",
0098 |             "Nom du patient",
0099 |             "Patient's name",
0100 |             "Patient full name", "Name of patient", "Patient Name/Nom",
0101 |             "Patien name", "Patien", "Pt name", "Pt.",
0102 |             "Help seeker name", "Help seeker", "Help seekeer",
0103 |             "Care recipient", "Beneficiary name", "Beneficiary",
0104 |             "Client name", "Client", "Nom et prénom", "Nom et prenom",
0105 |             "Nom du malade", "Nom", "Full name", "Name",
0106 |         ),
0107 |         0.96,
0108 |         False,
0109 |     ),
0110 |     (
0111 |         "member_number",
0112 |         ("Member number", "Membership number", "Insurance Member ID"),
0113 |         0.94,
0114 |         False,
0115 |     ),
0116 |     ("provider_name", ("Provider name", "Provider", "Facility", "Hospital name", "Clinic name", "Doctor name", "Doctor", "Médecin", "Medecin", "Établissement"), 0.90, False),
0117 |     (
0118 |         "invoice_number",
0119 |         (
0120 |             "No. facture / Invoice No.",
0121 |             "Invoice number",
0122 |             "Invoice no.",
0123 |             "Receipt No.",
0124 |             "No.",
0125 |         ),
0126 |         0.95,
0127 |         False,
0128 |     ),
0129 |     (
0130 |         "service_date",
0131 |         ("Service date", "Date of service", "Treatment Date", "Date"),
0132 |         0.91,
0133 |         False,
0134 |     ),
0135 |     (
0136 |         "invoice_total",
0137 |         TOTAL_LABELS,
0138 |         0.93,
0139 |         True,
0140 |     ),
0141 |     (
0142 |         "claimed_amount",
0143 |         (
0144 |             "Claimed amount",
0145 |             "Claim amount",
0146 |             "Amount claimed",
0147 |         ) + TOTAL_LABELS,
0148 |         0.92,
0149 |         True,
0150 |     ),
0151 | )
0152 |
0153 | MONEY_PATTERN = re.compile(
0154 |     r"(?:(?:\b(?:MUR|USD|EUR|GBP|UGX|KES|TZS)|Rs\.?|Shs\.?)\s*(?:\d{1,3}(?:[ ,]\d{3})+|\d+)(?:\.\d{1,2})?|(?:\d{1,3}(?:[ ,]\d{3})+|\d+)\.\d{1,2}(?:\s+(?:MUR|USD|EUR|GBP|UGX|KES|TZS)\b)?)",
0155 |     re.I,
0156 | )
0157 | TOTAL_CONTEXT = re.compile(
0158 |     r"\b(total|payable|due|reimburs(?:e|ement)|claim(?:ed)?|net\s+amount|settlement|sum|montant|somme)\b",
0159 |     re.I,
0160 | )
0161 | NON_AMOUNT_CONTEXT = re.compile(
0162 |     r"\b(date|reference|member|policy|phone|fax|balance)\b", re.I
0163 | )
0164 |
0165 |
0166 | # Match document wording to a type and suggest whether it may contribute an amount.
0167 | def classify_document(text: str) -> tuple[str, float, bool]:
0168 |     for document_type, pattern, confidence, payable in DOCUMENT_RULES:
0169 |         if pattern.search(text):
0170 |             return document_type, confidence, payable
0171 |     return "SUPPORTING_DOCUMENT", 0.55, False
0172 |
0173 |
0174 | # Convert a readable money value into a consistent decimal string.
0175 | def normalize_money(raw: str | None) -> str | None:
0176 |     if not raw:
0177 |         return None
0178 |     match = re.search(
0179 |         r"(?:MUR|Rs\.?|UGX|KES|TZS|Shs\.?)?\s*([0-9][0-9, ]*(?:\.\d{1,2})?)", raw, re.I
0180 |     )
0181 |     if not match:
0182 |         return None
0183 |     try:
0184 |         amount = Decimal(match.group(1).replace(",", "").replace(" ", ""))
0185 |     except InvalidOperation:
0186 |         return None
0187 |     return f"{amount:.2f}" if amount >= 0 else None
0188 |
0189 |
0190 | # Find a currency code from currency wording and supported location clues.
0191 | def detected_currency(text: str) -> str | None:
0192 |     match = re.search(r"\bcurrenc(?:y|ies)\b\s*(?::|-)?\s*([A-Z]{3})", text, re.I)
0193 |     if match:
0194 |         return match.group(1).upper()
0195 |     if re.search(r"\bRs\.?\s*\d", text, re.I):
0196 |         return "MUR"
0197 |     if re.search(r"\bShs\.?\s*\d", text, re.I):
0198 |         if re.search(r"\b(Uganda|Kampala|Kayunga)\b|\+?256\b", text, re.I):
0199 |             return "UGX"
0200 |         if re.search(r"\b(Kenya|Nairobi)\b|\+?254\b", text, re.I):
0201 |             return "KES"
0202 |         if re.search(r"\b(Tanzania|Dar\s+es\s+Salaam)\b|\+?255\b", text, re.I):
0203 |             return "TZS"
0204 |     match = re.search(r"\b(MUR|USD|EUR|GBP|UGX|KES|TZS)\b", text, re.I)
0205 |     return match.group(1).upper() if match else None
0206 |
0207 |
0208 | # Look for a value next to one of the supported field labels.
0209 | def after_label(text: str, labels: tuple[str, ...]) -> str | None:
0210 |     for label in labels:
0211 |         label_pattern = r"[ \t]+".join(re.escape(part) for part in label.split())
0212 |         pattern = re.compile(
0213 |             rf"(?:^|\n)[ \t]*{label_pattern}(?![\w])[ \t]*(?::|=|-|\.{{2,}})?[ \t]*(?:\n[ \t]*)?([^\n]+)",
0214 |             re.I | re.M,
0215 |         )
0216 |         match = pattern.search(text)
0217 |         if match and match.group(1).strip():
0218 |             return match.group(1).strip()
0219 |     return None
0220 |
0221 |
0222 | # Reject likely headings and unrelated labels when choosing a patient name.
0223 | def patient_candidate(raw: str | None) -> str | None:
0224 |     """Abstain when a patient label points to a provider or another field."""
0225 |     if not raw:
0226 |         return None
0227 |     # A line can contain several labelled fields in a PDF or photographed form.
0228 |     raw = re.split(
0229 |         r"\s+(?=(?:date|dob|age|gender|sex|provider|doctor|invoice|member|policy|address)\s*:)",
0230 |         raw, maxsplit=1, flags=re.I,
0231 |     )[0].strip()
0232 |     if re.search(r"\b(?:hospital|clinic|centre|center|pharmacy|laboratory|doctor|provider|facility)\b|^Dr\.?\s", raw, re.I):
0233 |         return None
0234 |     if re.match(r"(?:name|number|no\.?|id|ref|age|address|adress|date|gender|sex|tel|phone)\b", raw, re.I):
0235 |         return None
0236 |     if ':' in raw or not re.search(r"[^\W\d_]", raw, re.UNICODE):
0237 |         return None
0238 |     return raw
0239 |
0240 |
0241 | # Look for the doctor or care provider in document headings.
0242 | def provider_from_heading(text: str) -> str | None:
0243 |     lines = [line.strip() for line in text.splitlines() if line.strip()]
0244 |     # Printed letterheads can be interleaved with address columns by OCR.
0245 |     # Prefer a doctor heading over the first arbitrary line or a fuzzy stamp.
0246 |     for line in lines[:8]:
0247 |         if re.match(r"^Dr\.?\s*[A-Z]", line, re.I) and not re.search(r"\b(?:patient|name\s*:)\b", line, re.I):
0248 |             return line
0249 |     for line in lines:
0250 |         match = re.search(r"\bFor\s*:\s*(.+)$", line, re.I)
0251 |         if match:
0252 |             return match.group(1).strip()
0253 |     title_index = next(
0254 |         (
0255 |             i
0256 |             for i, line in enumerate(lines)
0257 |             if re.search(
0258 |                 r"\b(invoice|facture|receipt|claim\s+form|medical\s+certificate)\b",
0259 |                 line,
0260 |                 re.I,
0261 |             )
0262 |         ),
0263 |         min(len(lines), 6),
0264 |     )
0265 |     excluded = re.compile(
0266 |         r"\b(address|adress|cnr|corner|streets?|road|tel|phone|fax|email|brn|date|patient|member|invoice|payment|cash|cheque|balance|thanks|sign)\b",
0267 |         re.I,
0268 |     )
0269 |     return next(
0270 |         (
0271 |             line
0272 |             for line in lines[:title_index]
0273 |             if 3 <= len(line) <= 120
0274 |             and re.search(r"[a-z]{3}", line, re.I)
0275 |             and not excluded.search(line)
0276 |             and not line[0].isdigit()
0277 |         ),
0278 |         None,
0279 |     )
0280 |
0281 |
0282 | # Prefer amounts near total wording and reject misleading number contexts.
0283 | def ranked_amount(doc: TextDocument) -> tuple[str, str, int] | None:
0284 |     lines = [line.strip() for line in doc.text.splitlines() if line.strip()]
0285 |     values: list[tuple[str, str, int]] = []
0286 |     for index, line in enumerate(lines):
0287 |         for match in MONEY_PATTERN.finditer(line):
0288 |             raw = match.group(0).strip()
0289 |             normalized = normalize_money(raw)
0290 |             if not normalized:
0291 |                 continue
0292 |             context = " ".join(lines[max(0, index - 2) : index + 2])
0293 |             score = (
0294 |                 2
0295 |                 + (5 if TOTAL_CONTEXT.search(context) else 0)
0296 |                 + (3 if re.search(r"\btotal\b", context, re.I) else 0)
0297 |             )
0298 |             score += 2 if re.search(r"\b[A-Z]{3}\b", raw) else 0
0299 |             score += 1 if index >= int(len(lines) * 0.6) else 0
0300 |             score -= (
0301 |                 4
0302 |                 if NON_AMOUNT_CONTEXT.search(context)
0303 |                 and not TOTAL_CONTEXT.search(context)
0304 |                 else 0
0305 |             )
0306 |             values.append((raw, normalized, score))
0307 |     if not values:
0308 |         return None
0309 |     largest = max(Decimal(item[1]) for item in values)
0310 |     values = [
0311 |         (raw, value, score + (2 if Decimal(value) == largest else 0))
0312 |         for raw, value, score in values
0313 |     ]
0314 |     return max(values, key=lambda item: (item[2], Decimal(item[1])))
0315 |
0316 |
0317 | # Check the date text against the supported calendar formats.
0318 | def valid_service_date(raw: str | None) -> str | None:
0319 |     """Do not turn illegible OCR characters or impossible dates into facts."""
0320 |     if not raw:
0321 |         return None
0322 |     if re.fullmatch(r"\d{4}-\d{2}-\d{2}", raw.strip()):
0323 |         try:
0324 |             datetime.strptime(raw.strip(), "%Y-%m-%d")
0325 |             return raw.strip()
0326 |         except ValueError:
0327 |             return None
0328 |     match = re.fullmatch(r"\s*(\d{1,2})\s*[/.-]\s*(\d{1,2})\s*[/.-]\s*(\d{4}|\d{2})\s*", raw)
0329 |     if not match:
0330 |         return None
0331 |     day, month, year = match.groups()
0332 |     try:
0333 |         datetime.strptime(f"{day}/{month}/{year}", "%d/%m/%Y" if len(year) == 4 else "%d/%m/%y")
0334 |     except ValueError:
0335 |         return None
0336 |     return raw.strip()
0337 |
0338 |
0339 | # Build suggested claim fields from the document text and keep their source details.
0340 | def extract_fields(
0341 |     doc: TextDocument,
0342 | ) -> tuple[list[ExtractedValue], str | None, str | None, int]:
0343 |     fields: list[ExtractedValue] = []
0344 |     for name, labels, confidence, monetary in FIELD_SPECS:
0345 |         raw = None
0346 |         # Validate each candidate before falling back to a less specific alias.
0347 |         ordered_labels = sorted(labels, key=len, reverse=True) if name == "patient_name" else labels
0348 |         for label in ordered_labels:
0349 |             candidate = after_label(doc.text, (label,))
0350 |             if name == "patient_name":
0351 |                 candidate = patient_candidate(candidate)
0352 |                 provider = after_label(doc.text, ("Doctor name", "Doctor", "Provider name", "Provider", "Facility"))
0353 |                 if candidate and provider and candidate.casefold() == provider.casefold():
0354 |                     candidate = None
0355 |             if name == "service_date":
0356 |                 candidate = valid_service_date(candidate)
0357 |             if monetary and candidate:
0358 |                 # A short alias must not consume "Amount VAT", "Total tax", etc.
0359 |                 if not re.match(r"(?:MUR|USD|EUR|GBP|UGX|KES|TZS|Rs\.?|Shs\.?)?\s*\d", candidate, re.I):
0360 |                     candidate = None
0361 |             if candidate:
0362 |                 raw = candidate
0363 |                 if label in {"Name", "Full name", "Nom", "Amount", "Amt", "Sum", "Somme", "Montant"}:
0364 |                     confidence = min(confidence, 0.65)
0365 |                 break
0366 |         if name == "patient_name":
0367 |             raw = patient_candidate(raw)
0368 |         normalized = normalize_money(raw) if monetary else raw
0369 |         if raw and normalized:
0370 |             fields.append(
0371 |                 ExtractedValue(
0372 |                     name,
0373 |                     raw,
0374 |                     normalized,
0375 |                     min(confidence, doc.source_confidence),
0376 |                     f"{doc.method}_label_rule",
0377 |                     doc.document_id,
0378 |                 )
0379 |             )
0380 |     doctor_heading = next((line.strip() for line in doc.text.splitlines()[:8] if re.match(r"^\s*Dr\.?\s*[A-Z]", line, re.I)), None)
0381 |     if doctor_heading and any(field.field_name == "provider_name" and field.extraction_method.endswith("_label_rule") for field in fields):
0382 |         # An explicit provider field stays authoritative; a generic stamp label
0383 |         # such as Medecin is only a fallback when there is no clear heading.
0384 |         if not after_label(doc.text, ("Provider name", "Provider", "Facility", "Hospital name", "Clinic name", "Doctor name", "Doctor")):
0385 |             fields = [field for field in fields if field.field_name != "provider_name"]
0386 |     if not any(field.field_name == "provider_name" for field in fields):
0387 |         raw = provider_from_heading(doc.text)
0388 |         if raw:
0389 |             fields.append(
0390 |                 ExtractedValue(
0391 |                     "provider_name",
0392 |                     raw,
0393 |                     raw,
0394 |                     min(0.88, doc.source_confidence),
0395 |                     f"{doc.method}_heading_rule",
0396 |                     doc.document_id,
0397 |                 )
0398 |             )
0399 |     if not any(field.field_name == "claimed_amount" for field in fields):
0400 |         candidate = ranked_amount(doc)
0401 |         if candidate and candidate[2] >= 4:
0402 |             raw, normalized, score = candidate
0403 |             fields.append(
0404 |                 ExtractedValue(
0405 |                     "claimed_amount",
0406 |                     raw,
0407 |                     normalized,
0408 |                     min(0.94, 0.70 + score * 0.02, doc.source_confidence),
0409 |                     f"{doc.method}_ranked_monetary_candidate",
0410 |                     doc.document_id,
0411 |                 )
0412 |             )
0413 |     claimed = next(
0414 |         (
0415 |             field.normalized_value
0416 |             for field in fields
0417 |             if field.field_name == "claimed_amount"
0418 |         ),
0419 |         None,
0420 |     )
0421 |     invoice = next(
0422 |         (
0423 |             field.normalized_value
0424 |             for field in fields
0425 |             if field.field_name == "invoice_total"
0426 |         ),
0427 |         None,
0428 |     )
0429 |     warnings = 1 if claimed and invoice and claimed != invoice else 0
0430 |     return fields, claimed, detected_currency(doc.text), warnings
```

## services/api/app/firebase.py

580 lines. SHA-256: `48dd4dfb58531cfae26fc3cc2289bf1bc6b35936e5e65d3495317f98bb194de0`.

Symbols: `firebase_app`: L25–L34; `now`: L38–L39; `can_access_claim`: L43–L53; `FirebaseGateway`: L57–L580; `__init__`: L59–L63; `_user`: L66–L69; `profile`: L72–L76; `ensure_profile`: L79–L102; `records`: L105–L265; `complete_upload`: L268–L317; `upload`: L320–L323; `download`: L326–L327; `delete_objects`: L330–L334; `signed_url`: L337–L339; `acquire_processing`: L342–L359; `reserve_draft_deletion`: L362–L374; `confirm`: L377–L580; `ensure`: L86–L100; `run`: L125–L263; `save`: L291–L314; `acquire`: L348–L357; `reserve`: L367–L373; `confirm`: L389–L578

```python
0001 | # File purpose: Connects to Firebase and reads or updates Firestore records with claim access checks.
0002 |
0003 | """Firebase Admin persistence. Client authorization is enforced here and in routes."""
0004 |
0005 | from __future__ import annotations
0006 |
0007 | import asyncio
0008 | from datetime import datetime, timezone
0009 | from decimal import Decimal
0010 | from functools import lru_cache
0011 | import uuid
0012 | import hashlib
0013 | from google.api_core.exceptions import AlreadyExists
0014 |
0015 | from fastapi import HTTPException
0016 | from firebase_admin import credentials, firestore, initialize_app
0017 | from google.cloud.firestore_v1.base_query import FieldFilter
0018 |
0019 | from .config import get_settings
0020 | from .documents import document_store
0021 |
0022 |
0023 | # Open the configured Firebase project once and reuse its connection.
0024 | @lru_cache
0025 | def firebase_app():
0026 |     settings = get_settings()
0027 |     credential = (
0028 |         credentials.Certificate(settings.firebase_credentials)
0029 |         if settings.firebase_credentials
0030 |         else credentials.ApplicationDefault()
0031 |     )
0032 |     return initialize_app(
0033 |         credential, {"projectId": settings.firebase_project_id}, name="claimelens"
0034 |     )
0035 |
0036 |
0037 | # Return the current time in a consistent UTC format for saved records.
0038 | def now():
0039 |     return datetime.now(timezone.utc).isoformat()
0040 |
0041 |
0042 | # Check whether the owner or this staff role may view the claim.
0043 | def can_access_claim(user, claim):
0044 |     if user.profile.role == "client":
0045 |         return claim.get("client_id") == user.id
0046 |     if user.profile.role == "claims_officer":
0047 |         return claim.get("assigned_to") == user.id or (
0048 |             claim.get("assigned_to") is None
0049 |             and claim.get("status") in {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"}
0050 |         )
0051 |     if user.profile.role == "finance":
0052 |         return claim.get("status") in {"APPROVED", "PAYMENT_PENDING", "PAID"}
0053 |     return user.profile.role in {"supervisor", "administrator"}
0054 |
0055 |
0056 | # Shared access to Firestore and documents for the current request.
0057 | class FirebaseGateway:
0058 |     # Keep the settings and connections needed by this object.
0059 |     def __init__(self, request):
0060 |         self.settings = get_settings()
0061 |         self.app = firebase_app()
0062 |         self.db = firestore.client(self.app)
0063 |         self.user = getattr(request.state, "current_user", None)
0064 |
0065 |     # Require a signed-in user before reading protected records.
0066 |     def _user(self):
0067 |         if self.user is None:
0068 |             raise HTTPException(401, "Authentication required.")
0069 |         return self.user
0070 |
0071 |     # Return the saved profile for the requested or signed-in user.
0072 |     async def profile(self, uid):
0073 |         snapshot = await asyncio.to_thread(
0074 |             self.db.collection("profiles").document(uid).get
0075 |         )
0076 |         return snapshot.to_dict() if snapshot.exists else None
0077 |
0078 |     # Create a client profile only if the Firebase user has no saved profile yet.
0079 |     async def ensure_profile(
0080 |         self, uid, display_name, email, *, verification_required=False
0081 |     ):
0082 |         ref = self.db.collection("profiles").document(uid)
0083 |
0084 |         # Create the missing client profile within the same database transaction.
0085 |         @firestore.transactional
0086 |         def ensure(transaction):
0087 |             snapshot = ref.get(transaction=transaction)
0088 |             if snapshot.exists:
0089 |                 return snapshot.to_dict()
0090 |             value = {
0091 |                 "id": uid,
0092 |                 "display_name": display_name or email.split("@")[0],
0093 |                 "email": email,
0094 |                 "role": "client",
0095 |                 "status": "active",
0096 |                 "created_at": now(),
0097 |                 "verification_required": verification_required,
0098 |             }
0099 |             transaction.set(ref, value)
0100 |             return value
0101 |
0102 |         return await asyncio.to_thread(ensure, self.db.transaction())
0103 |
0104 |     # Read or change supported Firestore collections and apply claim access checks.
0105 |     async def records(
0106 |         self, method, collection, *, service=False, params=None, json=None
0107 |     ):
0108 |         """Small internal CRUD interface used by the processing pipeline.
0109 |
0110 |         Filter expressions are generated by server code, never accepted from HTTP.
0111 |         Unprivileged requests are always scoped to their authenticated claim owner.
0112 |         """
0113 |         if collection not in {
0114 |             "claims",
0115 |             "claim_documents",
0116 |             "claim_extracted_fields",
0117 |             "claim_processing_jobs",
0118 |             "audit_events",
0119 |         }:
0120 |             raise ValueError("Unsupported collection")
0121 |         user = None if service else self._user()
0122 |         params = params or {}
0123 |
0124 |         # Run the checked database operation in a worker thread so the API can handle other requests.
0125 |         def run():
0126 |             query = self.db.collection(collection)
0127 |             for key, expression in params.items():
0128 |                 if key in {"order", "limit", "or"}:
0129 |                     continue
0130 |                 operator, value = expression.split(".", 1)
0131 |                 if operator == "eq":
0132 |                     query = query.where(filter=FieldFilter(key, "==", value))
0133 |                 elif operator == "in":
0134 |                     query = query.where(
0135 |                         filter=FieldFilter(key, "in", value.strip("()").split(","))
0136 |                     )
0137 |                 else:
0138 |                     raise ValueError("Unsupported internal filter")
0139 |             # Scope the database query before reading client documents.
0140 |             if user and collection == "claims":
0141 |                 if user.profile.role == "client":
0142 |                     query = query.where(filter=FieldFilter("client_id", "==", user.id))
0143 |             if user and collection != "claims":
0144 |                 claim_id = params.get("claim_id") or (
0145 |                     json.get("claim_id") if isinstance(json, dict) else None
0146 |                 )
0147 |                 if isinstance(claim_id, str) and claim_id.startswith("eq."):
0148 |                     claim_id = claim_id[3:]
0149 |                 parent = (
0150 |                     self.db.collection("claims").document(claim_id).get()
0151 |                     if claim_id
0152 |                     else None
0153 |                 )
0154 |                 if (
0155 |                     not parent
0156 |                     or not parent.exists
0157 |                     or not can_access_claim(user, parent.to_dict())
0158 |                 ):
0159 |                     raise HTTPException(404, "Claim not found.")
0160 |             if method == "POST":
0161 |                 if user and collection not in {
0162 |                     "claims",
0163 |                     "claim_documents",
0164 |                     "audit_events",
0165 |                 }:
0166 |                     raise HTTPException(403, "Operation not permitted.")
0167 |                 items = json if isinstance(json, list) else [json]
0168 |                 result = []
0169 |                 for item in items:
0170 |                     item = dict(item)
0171 |                     identifier = str(uuid.uuid4())
0172 |                     if collection == "claims" and item.get("request_key") and user:
0173 |                         identifier = str(
0174 |                             uuid.UUID(
0175 |                                 hashlib.sha256(
0176 |                                     (user.id + ":" + item["request_key"]).encode()
0177 |                                 ).hexdigest()[:32]
0178 |                             )
0179 |                         )
0180 |                     item.update(id=identifier, created_at=now())
0181 |                     if collection == "claims":
0182 |                         if user and (
0183 |                             user.profile.role != "client"
0184 |                             or item.get("client_id") != user.id
0185 |                         ):
0186 |                             raise HTTPException(
0187 |                                 403, "Only clients can create their own claims."
0188 |                             )
0189 |                         item.update(
0190 |                             reference="CLM-"
0191 |                             + datetime.now(timezone.utc).strftime("%Y%m%d")
0192 |                             + "-"
0193 |                             + identifier[:8].upper(),
0194 |                             warning_count=0,
0195 |                             claimed_amount=None,
0196 |                             assigned_to=None,
0197 |                         )
0198 |                     if collection == "claim_documents":
0199 |                         item.update(extraction_status="PENDING", include_in_total=False)
0200 |                     ref = self.db.collection(collection).document(identifier)
0201 |                     try:
0202 |                         ref.create(item)
0203 |                     except AlreadyExists:
0204 |                         if collection != "claims" or not item.get("request_key"):
0205 |                             raise
0206 |                         existing = ref.get().to_dict()
0207 |                         if not existing or existing.get("client_id") != user.id:
0208 |                             raise HTTPException(409, "Upload conflict. Please retry.")
0209 |                         return [{**existing, "_reused": True}]
0210 |                     result.append(item)
0211 |                 return result
0212 |             rows = [s.to_dict() for s in query.stream()]
0213 |             if user and collection == "claims":
0214 |                 rows = [row for row in rows if can_access_claim(user, row)]
0215 |             if "or" in params:
0216 |                 term = params["or"].split("*")[1].lower()
0217 |                 rows = [
0218 |                     r
0219 |                     for r in rows
0220 |                     if any(
0221 |                         term in str(r.get(k, "")).lower()
0222 |                         for k in ("reference", "patient_name", "provider_name")
0223 |                     )
0224 |                 ]
0225 |             if "order" in params:
0226 |                 key, direction = params["order"].split(".")
0227 |                 rows.sort(
0228 |                     key=lambda r: str(r.get(key, "")), reverse=direction == "desc"
0229 |                 )
0230 |             if "limit" in params:
0231 |                 rows = rows[: int(params["limit"])]
0232 |             if method == "GET":
0233 |                 return rows
0234 |             if user and method != "DELETE":
0235 |                 raise HTTPException(403, "Operation not permitted.")
0236 |             for row in rows:
0237 |                 ref = self.db.collection(collection).document(row["id"])
0238 |                 if method == "PATCH":
0239 |                     ref.update(json)
0240 |                 elif method == "DELETE":
0241 |                     if user and (
0242 |                         collection != "claims"
0243 |                         or row.get("status") not in {"UPLOADED", "PROCESSING_FAILED"}
0244 |                         or row.get("client_id") != user.id
0245 |                     ):
0246 |                         raise HTTPException(403, "Operation not permitted.")
0247 |                     ref.delete()
0248 |                     if collection == "claims":
0249 |                         for child in (
0250 |                             "claim_documents",
0251 |                             "claim_extracted_fields",
0252 |                             "claim_processing_jobs",
0253 |                             "audit_events",
0254 |                         ):
0255 |                             for document in (
0256 |                                 self.db.collection(child)
0257 |                                 .where(filter=FieldFilter("claim_id", "==", row["id"]))
0258 |                                 .stream()
0259 |                             ):
0260 |                                 document.reference.delete()
0261 |                 else:
0262 |                     raise ValueError("Unsupported method")
0263 |             return rows
0264 |
0265 |         return await asyncio.to_thread(run)
0266 |
0267 |     # Save all upload records together instead of waiting for each database write.
0268 |     async def complete_upload(self, claim_id, documents):
0269 |         user = self._user()
0270 |         if user.profile.role != "client":
0271 |             raise HTTPException(403, "Only clients can upload their own claims.")
0272 |         claim_ref = self.db.collection("claims").document(claim_id)
0273 |         created_at = now()
0274 |         rows = []
0275 |         for document in documents:
0276 |             if (
0277 |                 document.get("claim_id") != claim_id
0278 |                 or document.get("uploaded_by") != user.id
0279 |                 or not document.get("storage_path", "").startswith(f"{user.id}/{claim_id}/")
0280 |             ):
0281 |                 raise HTTPException(403, "Invalid document owner.")
0282 |             rows.append({
0283 |                 **document,
0284 |                 "id": str(uuid.uuid4()),
0285 |                 "created_at": created_at,
0286 |                 "extraction_status": "PENDING",
0287 |                 "include_in_total": False,
0288 |             })
0289 |
0290 |         @firestore.transactional
0291 |         def save(transaction):
0292 |             # Recheck ownership and state before publishing the finished upload.
0293 |             snapshot = claim_ref.get(transaction=transaction)
0294 |             claim = snapshot.to_dict() if snapshot.exists else None
0295 |             if not claim or claim.get("client_id") != user.id:
0296 |                 raise HTTPException(404, "Claim not found.")
0297 |             if claim.get("status") != "UPLOADED" or claim.get("upload_complete"):
0298 |                 raise HTTPException(409, "This upload cannot be saved again.")
0299 |             for row in rows:
0300 |                 transaction.create(self.db.collection("claim_documents").document(row["id"]), row)
0301 |                 event_ref = self.db.collection("audit_events").document()
0302 |                 transaction.create(event_ref, {
0303 |                     "claim_id": claim_id, "actor_id": user.id,
0304 |                     "id": event_ref.id, "created_at": created_at,
0305 |                     "event_type": "DOCUMENT_UPLOADED",
0306 |                     "metadata": {"document_id": row["id"], "name": row["original_name"]},
0307 |                 })
0308 |             event_ref = self.db.collection("audit_events").document()
0309 |             transaction.create(event_ref, {
0310 |                 "id": event_ref.id, "claim_id": claim_id, "actor_id": user.id,
0311 |                 "created_at": created_at, "event_type": "CLAIM_CREATED",
0312 |                 "metadata": {"document_count": len(rows)},
0313 |             })
0314 |             transaction.update(claim_ref, {"upload_complete": True})
0315 |
0316 |         await asyncio.to_thread(save, self.db.transaction())
0317 |         return rows
0318 |
0319 |     # Save document bytes and their metadata in the configured document store.
0320 |     async def upload(self, path, content, content_type):
0321 |         if not path.startswith(self._user().id + "/"):
0322 |             raise HTTPException(403, "Invalid document path.")
0323 |         await asyncio.to_thread(document_store().upload, path, content, content_type)
0324 |
0325 |     # Read a stored document through the shared document store.
0326 |     async def download(self, path):
0327 |         return await asyncio.to_thread(document_store().download, path)
0328 |
0329 |     # Remove the stored files listed by their object paths.
0330 |     async def delete_objects(self, paths):
0331 |         for path in paths:
0332 |             if not path.startswith(self._user().id + "/"):
0333 |                 raise HTTPException(403, "Invalid document path.")
0334 |             await asyncio.to_thread(document_store().delete, path)
0335 |
0336 |     # Create a temporary download link for a stored document.
0337 |     async def signed_url(self, path, expires_in=300):
0338 |         # Called only after the claim route has authorized access to its documents.
0339 |         return await asyncio.to_thread(document_store().signed_url, path, expires_in)
0340 |
0341 |     # Reserve a claim for OCR so two requests do not process it at once.
0342 |     async def acquire_processing(self, claim_id):
0343 |         user = self._user()
0344 |         ref = self.db.collection("claims").document(claim_id)
0345 |
0346 |         # Reserve processing only if the claim is still in an eligible stage.
0347 |         @firestore.transactional
0348 |         def acquire(transaction):
0349 |             snapshot = ref.get(transaction=transaction)
0350 |             claim = snapshot.to_dict() if snapshot.exists else None
0351 |             if not claim or not can_access_claim(user, claim):
0352 |                 raise HTTPException(404, "Claim not found.")
0353 |             if claim["status"] not in {"UPLOADED", "PROCESSING_FAILED"}:
0354 |                 raise HTTPException(409, "This claim is not available for processing.")
0355 |             if claim.get("upload_complete") is False:
0356 |                 raise HTTPException(409, "The document upload has not finished.")
0357 |             transaction.update(ref, {"status": "PROCESSING"})
0358 |
0359 |         await asyncio.to_thread(acquire, self.db.transaction())
0360 |
0361 |     # Reserve an editable draft before deleting its files and records.
0362 |     async def reserve_draft_deletion(self, claim_id):
0363 |         user = self._user()
0364 |         ref = self.db.collection('claims').document(claim_id)
0365 |         # Reserve draft deletion only if its state still allows removal.
0366 |         @firestore.transactional
0367 |         def reserve(transaction):
0368 |             snapshot = ref.get(transaction=transaction)
0369 |             claim = snapshot.to_dict() if snapshot.exists else {}
0370 |             if user.profile.role != 'client' or claim.get('client_id') != user.id or claim.get('status') not in {'UPLOADED', 'PROCESSING_FAILED'} or claim.get('submitted_at') or claim.get('needs_reconfirmation'):
0371 |                 raise HTTPException(409, 'This draft is no longer available for deletion.')
0372 |             transaction.update(ref, {'status': 'DELETING'})
0373 |             return claim['status']
0374 |         return await asyncio.to_thread(reserve, self.db.transaction())
0375 |
0376 |     # Check document ownership and chosen amounts before saving the confirmed claim.
0377 |     async def confirm(self, claim_id, payload):
0378 |         user = self._user()
0379 |         if (get_settings().require_email_verification
0380 |                 and user.profile.verification_required and not user.profile.email_verified):
0381 |             raise HTTPException(403, "Verify your email before submitting a claim.")
0382 |         from .routers.claim_tools import business_settings
0383 |
0384 |         policy = await business_settings(self)
0385 |         ref = self.db.collection("claims").document(claim_id)
0386 |
0387 |         # Check document ownership and chosen amounts before saving the confirmed claim.
0388 |         @firestore.transactional
0389 |         def confirm(transaction):
0390 |             snapshot = ref.get(transaction=transaction)
0391 |             claim = snapshot.to_dict() if snapshot.exists else None
0392 |             if (
0393 |                 not claim
0394 |                 or claim.get("client_id") != user.id
0395 |                 or user.profile.role != "client"
0396 |             ):
0397 |                 raise HTTPException(403, "Only the claim owner can confirm this draft.")
0398 |             if claim['status'] not in {'UPLOADED', 'PROCESSING_FAILED'} or claim.get('needs_reconfirmation') or claim.get('submitted_at'):
0399 |                 raise HTTPException(
0400 |                     409, "This claim has already been submitted or is processing."
0401 |                 )
0402 |             if claim.get("upload_complete") is False:
0403 |                 raise HTTPException(409, "Wait for all documents to finish uploading.")
0404 |             docs = list(
0405 |                 self.db.collection("claim_documents")
0406 |                 .where(filter=FieldFilter("claim_id", "==", claim_id))
0407 |                 .stream(transaction=transaction)
0408 |             )
0409 |             fields = list(
0410 |                 self.db.collection("claim_extracted_fields")
0411 |                 .where(filter=FieldFilter("claim_id", "==", claim_id))
0412 |                 .stream(transaction=transaction)
0413 |             )
0414 |             watchers = [
0415 |                 snapshot.id
0416 |                 for snapshot in self.db.collection("profiles")
0417 |                 .where(
0418 |                     filter=FieldFilter(
0419 |                         "role", "in", ["claims_officer", "supervisor", "administrator"]
0420 |                     )
0421 |                 )
0422 |                 .stream(transaction=transaction)
0423 |                 if snapshot.to_dict().get("status") == "active"
0424 |             ]
0425 |             by_id = {d.id: d for d in docs}
0426 |             information = claim.get("information") or {}
0427 |             if (
0428 |                 policy["require_member_number"]
0429 |                 and not information.get("member_number", "").strip()
0430 |             ):
0431 |                 raise HTTPException(422, "Add your member number before submission.")
0432 |             if (
0433 |                 policy["require_policy_number"]
0434 |                 and not information.get("policy_number", "").strip()
0435 |             ):
0436 |                 raise HTTPException(422, "Add your policy number before submission.")
0437 |             fingerprints = []
0438 |             import hashlib
0439 |
0440 |             for item in payload.documents:
0441 |                 original = by_id.get(item.id)
0442 |                 content_hash = (
0443 |                     original.to_dict().get("content_sha256") if original else None
0444 |                 )
0445 |                 if item.include and content_hash:
0446 |                     fingerprint = self.db.collection("document_fingerprints").document(
0447 |                         hashlib.sha256(
0448 |                             (user.id + ":" + content_hash).encode()
0449 |                         ).hexdigest()
0450 |                     )
0451 |                     previous = fingerprint.get(transaction=transaction)
0452 |                     if (
0453 |                         previous.exists
0454 |                         and previous.to_dict().get("claim_id") != claim_id
0455 |                     ):
0456 |                         raise HTTPException(
0457 |                             409,
0458 |                             "This payable document was already submitted. Check your existing claims or request an appeal.",
0459 |                         )
0460 |                     fingerprints.append(fingerprint)
0461 |             field_ids = {d.id: d for d in fields}
0462 |             if len({d.id for d in payload.documents}) != len(payload.documents) or set(
0463 |                 by_id
0464 |             ) != {d.id for d in payload.documents}:
0465 |                 raise HTTPException(422, "Confirm each document exactly once.")
0466 |             updates = []
0467 |             total = Decimal("0")
0468 |             currencies = set()
0469 |             for item in payload.documents:
0470 |                 source = by_id[item.id].to_dict()
0471 |                 extracted = source.get('extracted_amount')
0472 |                 disputed = bool(item.include and extracted is not None and
0473 |                                 item.amount != Decimal(str(extracted)))
0474 |                 if item.include:
0475 |                     original = by_id[item.id].to_dict()
0476 |                     if (
0477 |                         original.get("duplicate_of")
0478 |                         or item.amount is None
0479 |                         or item.amount <= 0
0480 |                         or item.amount.as_tuple().exponent < -2
0481 |                         or not item.currency
0482 |                         or len(item.currency) != 3
0483 |                         or item.currency.upper() not in policy["allowed_currencies"]
0484 |                     ):
0485 |                         raise HTTPException(
0486 |                             422,
0487 |                             "Included documents need a positive amount, a three-letter currency, and must not be duplicates.",
0488 |                         )
0489 |                     total += item.amount
0490 |                     currencies.add(item.currency.upper())
0491 |                 updates.append(
0492 |                     (
0493 |                         by_id[item.id].reference,
0494 |                         {
0495 |                             "include_in_total": item.include,
0496 |                             "client_proposed_amount": str(item.amount) if item.include else None,
0497 |                             "client_proposed_currency": item.currency.upper() if item.include else None,
0498 |                             "client_reported_incorrect_amount": disputed,
0499 |                             "confirmed_amount": str(item.amount)
0500 |                             if item.include
0501 |                             else None,
0502 |                             "confirmed_currency": item.currency.upper()
0503 |                             if item.include
0504 |                             else None,
0505 |                         },
0506 |                     )
0507 |                 )
0508 |             if total <= 0 or len(currencies) != 1:
0509 |                 raise HTTPException(
0510 |                     422,
0511 |                     "Include at least one payable document; all amounts must use the same currency.",
0512 |                 )
0513 |             if len({str(f.id) for f in payload.fields}) != len(payload.fields):
0514 |                 raise HTTPException(422, "Duplicate corrected fields.")
0515 |             for correction in payload.fields:
0516 |                 if not correction.value.strip():
0517 |                     raise HTTPException(422, "Corrected values cannot be blank.")
0518 |                 field = field_ids.get(str(correction.id))
0519 |                 if not field:
0520 |                     raise HTTPException(
0521 |                         422, "Corrected field does not belong to this claim."
0522 |                     )
0523 |                 updates.append(
0524 |                     (
0525 |                         field.reference,
0526 |                         {
0527 |                             "normalized_value": correction.value.strip(),
0528 |                             "extraction_method": "human_corrected",
0529 |                             "confidence": 0,
0530 |                         },
0531 |                     )
0532 |                 )
0533 |                 audit = self.db.collection("audit_events").document()
0534 |                 transaction.set(
0535 |                     audit,
0536 |                     {
0537 |                         "id": audit.id,
0538 |                         "claim_id": claim_id,
0539 |                         "actor_id": user.id,
0540 |                         "event_type": "FIELD_CORRECTED",
0541 |                         "created_at": now(),
0542 |                         "metadata": {
0543 |                             "previous_value": field.to_dict().get("normalized_value"),
0544 |                             "corrected_value": correction.value.strip(),
0545 |                         },
0546 |                     },
0547 |                 )
0548 |             for target, update in updates:
0549 |                 transaction.update(target, update)
0550 |             transaction.update(
0551 |                 ref,
0552 |                 {
0553 |                     "patient_name": payload.patient_name.strip(),
0554 |                     "provider_name": payload.provider_name.strip(),
0555 |                     "claimed_amount": str(total),
0556 |                     "currency": next(iter(currencies)),
0557 |                     "status": "REVIEW_REQUIRED",
0558 |                     "submitted_at": now(),
0559 |                 },
0560 |             )
0561 |             from .workflow import write_event
0562 |
0563 |             for fingerprint in fingerprints:
0564 |                 transaction.set(
0565 |                     fingerprint,
0566 |                     {"claim_id": claim_id, "client_id": user.id, "created_at": now()},
0567 |                 )
0568 |
0569 |             write_event(
0570 |                 self.db,
0571 |                 transaction,
0572 |                 claim,
0573 |                 user.id,
0574 |                 "CLAIM_CONFIRMED",
0575 |                 {"total": str(total), "disputed_document_ids": [target.id for target, update in updates if update.get('client_reported_incorrect_amount')]},
0576 |                 watchers=watchers,
0577 |             )
0578 |             return "REVIEW_REQUIRED"
0579 |
0580 |         return await asyncio.to_thread(confirm, self.db.transaction())
```

## services/api/app/hardening.py

80 lines. SHA-256: `4d283c10d386bd162e3071dff9f93f822179438e1bc492b3d4e83bc432d93f84`.

Symbols: `consume`: L17–L36; `security_defaults`: L40–L80

```python
0001 | # File purpose: Limits repeated requests and adds security headers and maintenance checks.
0002 |
0003 | """Request limits and safe response defaults for the single-instance pilot API."""
0004 |
0005 | import asyncio
0006 | import hashlib
0007 | from pathlib import Path
0008 | import sqlite3
0009 | import time
0010 | import uuid
0011 | from fastapi import Request
0012 | from fastapi.responses import JSONResponse
0013 | from .config import get_settings, maintenance_mode
0014 |
0015 |
0016 | # Count requests in a time window and refuse requests above the limit.
0017 | def consume(key, limit, seconds):
0018 |     path = Path(get_settings().document_storage_path) / "request-limits.sqlite3"
0019 |     path.parent.mkdir(parents=True, exist_ok=True)
0020 |     now = time.time()
0021 |     with sqlite3.connect(path, timeout=10) as connection:
0022 |         connection.execute(
0023 |             "CREATE TABLE IF NOT EXISTS limits (key TEXT PRIMARY KEY, count INTEGER, reset REAL)"
0024 |         )
0025 |         connection.execute("BEGIN IMMEDIATE")
0026 |         row = connection.execute(
0027 |             "SELECT count, reset FROM limits WHERE key=?", (key,)
0028 |         ).fetchone()
0029 |         count, reset = row if row and row[1] > now else (0, now + seconds)
0030 |         if count >= limit:
0031 |             return max(1, int(reset - now))
0032 |         connection.execute(
0033 |             "INSERT OR REPLACE INTO limits VALUES (?, ?, ?)", (key, count + 1, reset)
0034 |         )
0035 |         connection.execute("DELETE FROM limits WHERE reset < ?", (now - 3600,))
0036 |     return 0
0037 |
0038 |
0039 | # Apply request limits, maintenance checks, and response security headers.
0040 | async def security_defaults(request: Request, call_next):
0041 |     route = request.url.path
0042 |     request_id = uuid.uuid4().hex
0043 |     if maintenance_mode() and route.startswith("/api/v1/") and route != "/api/v1/health":
0044 |         return JSONResponse(
0045 |             {"detail": "ClaimLens is undergoing maintenance. Please try again shortly."},
0046 |             status_code=503,
0047 |             headers={"Retry-After": "60", "Cache-Control": "no-store", "X-Request-ID": request_id},
0048 |         )
0049 |     if request.method == "POST" and (
0050 |         route
0051 |         in {
0052 |             "/api/v1/auth/login",
0053 |             "/api/v1/auth/signup",
0054 |             "/api/v1/auth/forgot-password",
0055 |             "/api/v1/auth/mfa/verify",
0056 |             "/api/v1/profile/unlock",
0057 |             "/api/v1/auth/verification-email",
0058 |             "/api/v1/profile/password",
0059 |         }
0060 |         or route.endswith("/password")
0061 |     ):
0062 |         # Forwarded client headers are deliberately not trusted. Production reverse
0063 |         # proxy configuration must supply a trusted client address to the ASGI server.
0064 |         address = request.client.host if request.client else "unknown"
0065 |         key = hashlib.sha256((address + ":" + route).encode()).hexdigest()
0066 |         wait = await asyncio.to_thread(
0067 |             consume, key, 30 if route.endswith("/login") else 10, 60
0068 |         )
0069 |         if wait:
0070 |             return JSONResponse(
0071 |                 {"detail": "Too many attempts. Please wait and try again."},
0072 |                 status_code=429,
0073 |                 headers={"Retry-After": str(wait), "Cache-Control": "no-store"},
0074 |             )
0075 |     response = await call_next(request)
0076 |     response.headers["X-Request-ID"] = request_id
0077 |     response.headers["X-Content-Type-Options"] = "nosniff"
0078 |     response.headers["Referrer-Policy"] = "no-referrer"
0079 |     response.headers["Cache-Control"] = "no-store"
0080 |     return response
```

## services/api/app/jobs.py

136 lines. SHA-256: `48c9641bdeff2135bb680800f463f3acfb11f1fbb0e1c7b9e8417896f7fbd2bb`.

Symbols: `queue_record`: L18–L26; `enqueue`: L30–L34; `take_job`: L38–L88; `heartbeat`: L92–L97; `worker_loop`: L101–L136; `acquire`: L50–L83

```python
0001 | # File purpose: Saves OCR jobs in Firestore and retries interrupted work using temporary worker leases.
0002 |
0003 | """Durable Firestore OCR queue with leases and bounded recovery after a restart."""
0004 |
0005 | import asyncio
0006 | import logging
0007 | import secrets
0008 | import time
0009 | from types import SimpleNamespace
0010 | from firebase_admin import firestore
0011 | from google.cloud.firestore_v1.base_query import FieldFilter
0012 | from .firebase import FirebaseGateway, now
0013 |
0014 | log = logging.getLogger(__name__)
0015 |
0016 |
0017 | # Prepare the initial saved state for a new OCR job.
0018 | def queue_record(claim, actor):
0019 |     return {
0020 |         "claim_id": claim["id"],
0021 |         "actor_id": actor,
0022 |         "state": "QUEUED",
0023 |         "attempts": 0,
0024 |         "lease_until": 0,
0025 |         "created_at": now(),
0026 |     }
0027 |
0028 |
0029 | # Save the claim's OCR job so work can continue outside the upload request.
0030 | async def enqueue(gateway, claim, actor):
0031 |     await asyncio.to_thread(
0032 |         gateway.db.collection("processing_queue").document(claim["id"]).set,
0033 |         queue_record(claim, actor),
0034 |     )
0035 |
0036 |
0037 | # Find eligible queued work and reserve one job for this worker.
0038 | def take_job(store, worker):
0039 |     candidates = list(
0040 |         store.db.collection("processing_queue")
0041 |         .where(filter=FieldFilter("state", "in", ["QUEUED", "RUNNING"]))
0042 |         .limit(100)
0043 |         .stream()
0044 |     )
0045 |     candidates.sort(key=lambda s: s.to_dict().get("created_at", ""))
0046 |     for candidate in candidates:
0047 |
0048 |         # Claim this queued job only if its previous worker lease has ended.
0049 |         @firestore.transactional
0050 |         def acquire(transaction):
0051 |             record = candidate.reference.get(transaction=transaction).to_dict() or {}
0052 |             if (
0053 |                 record.get("state") not in {"QUEUED", "RUNNING"}
0054 |                 or record.get("lease_until", 0) > time.time()
0055 |             ):
0056 |                 return None
0057 |             ref = store.db.collection("claims").document(record["claim_id"])
0058 |             claim = ref.get(transaction=transaction).to_dict()
0059 |             if not claim:
0060 |                 transaction.update(candidate.reference, {"state": "CANCELLED"})
0061 |                 return None
0062 |             if claim.get("status") != "PROCESSING":
0063 |                 transaction.update(
0064 |                     candidate.reference, {"state": "CANCELLED", "finished_at": now()}
0065 |                 )
0066 |                 return None
0067 |             if record.get("attempts", 0) >= 3:
0068 |                 transaction.update(
0069 |                     candidate.reference, {"state": "FAILED", "finished_at": now()}
0070 |                 )
0071 |                 transaction.update(ref, {"status": "PROCESSING_FAILED"})
0072 |                 return None
0073 |             transaction.update(
0074 |                 candidate.reference,
0075 |                 {
0076 |                     "state": "RUNNING",
0077 |                     "worker": worker,
0078 |                     "lease_until": time.time() + 90,
0079 |                     "attempts": record.get("attempts", 0) + 1,
0080 |                 },
0081 |             )
0082 |             transaction.update(ref, {"status": "PROCESSING"})
0083 |             return {**record, "claim": claim, "reference": candidate.reference}
0084 |
0085 |         job = acquire(store.db.transaction())
0086 |         if job:
0087 |             return job
0088 |     return None
0089 |
0090 |
0091 | # Extend the worker's lease while its OCR job is still running.
0092 | async def heartbeat(job):
0093 |     while True:
0094 |         await asyncio.sleep(20)
0095 |         await asyncio.to_thread(
0096 |             job["reference"].update, {"lease_until": time.time() + 90}
0097 |         )
0098 |
0099 |
0100 | # Repeatedly take queued OCR jobs and record success or failure.
0101 | async def worker_loop():
0102 |     worker = secrets.token_hex(12)
0103 |     while True:
0104 |         try:
0105 |             store = FirebaseGateway(SimpleNamespace(state=SimpleNamespace()))
0106 |             job = await asyncio.to_thread(take_job, store, worker)
0107 |             if not job:
0108 |                 await asyncio.sleep(5)
0109 |                 continue
0110 |             pulse = asyncio.create_task(heartbeat(job))
0111 |             try:
0112 |                 from .routers.claims import finish_processing
0113 |
0114 |                 await finish_processing(store, job["claim"], job["actor_id"])
0115 |                 await asyncio.to_thread(
0116 |                     job["reference"].update,
0117 |                     {"state": "COMPLETED", "lease_until": 0, "finished_at": now()},
0118 |                 )
0119 |             except asyncio.CancelledError:
0120 |                 raise
0121 |             except Exception:
0122 |                 log.exception(
0123 |                     "OCR job failed for a claim; details are available to authorized reviewers."
0124 |                 )
0125 |                 await asyncio.to_thread(
0126 |                     job["reference"].update,
0127 |                     {"state": "FAILED", "lease_until": 0, "finished_at": now()},
0128 |                 )
0129 |             finally:
0130 |                 pulse.cancel()
0131 |                 await asyncio.gather(pulse, return_exceptions=True)
0132 |         except asyncio.CancelledError:
0133 |             raise
0134 |         except Exception:
0135 |             log.exception("Processing worker unavailable; retrying.")
0136 |             await asyncio.sleep(15)
```

## services/api/app/main.py

105 lines. SHA-256: `8ed593c971dc6a045bcf0b5cdb5260f476ad215dfd742bc97539609c26ce21d5`.

Symbols: `lifespan`: L27–L50; `validation_error`: L64–L66; `root`: L90–L95; `health_check`: L100–L105

```python
0001 | # File purpose: Creates the FastAPI app, connects routes, starts workers, and exposes health checks.
0002 |
0003 | from contextlib import asynccontextmanager
0004 | import asyncio
0005 | import os
0006 |
0007 | import httpx
0008 | from fastapi import FastAPI
0009 | from fastapi.middleware.cors import CORSMiddleware
0010 | from fastapi.exceptions import RequestValidationError
0011 | from fastapi.responses import JSONResponse
0012 |
0013 | from .config import get_settings, maintenance_mode
0014 | from .routers import auth, claims, profile, workspace
0015 | from .documents import router as documents_router
0016 | from .routers.claim_tools import router as claim_tools_router
0017 | from .push import router as push_router
0018 | from .routers.chat import router as chat_router
0019 |
0020 |
0021 | APP_NAME = "ClaimLens API"
0022 | APP_VERSION = "1.2.0"
0023 |
0024 |
0025 | # Start the HTTP client and background workers, then close them when the server stops.
0026 | @asynccontextmanager
0027 | async def lifespan(application: FastAPI):
0028 |     application.state.http = httpx.AsyncClient(timeout=httpx.Timeout(60.0))
0029 |     from .jobs import worker_loop
0030 |
0031 |     worker = (
0032 |         asyncio.create_task(worker_loop())
0033 |         if not maintenance_mode() and os.getenv("PROCESSING_WORKER_ENABLED", "true").lower() == "true"
0034 |         else None
0035 |     )
0036 |     from .push import push_loop
0037 |
0038 |     push_worker = (
0039 |         asyncio.create_task(push_loop())
0040 |         if not maintenance_mode() and os.getenv("PUSH_WORKER_ENABLED", "true").lower() == "true"
0041 |         else None
0042 |     )
0043 |     yield
0044 |     if worker:
0045 |         worker.cancel()
0046 |         await asyncio.gather(worker, return_exceptions=True)
0047 |     if push_worker:
0048 |         push_worker.cancel()
0049 |         await asyncio.gather(push_worker, return_exceptions=True)
0050 |     await application.state.http.aclose()
0051 |
0052 |
0053 | app = FastAPI(
0054 |     title=APP_NAME,
0055 |     description="Firebase API for ClaimLens",
0056 |     version=APP_VERSION,
0057 |     lifespan=lifespan,
0058 | )
0059 |
0060 | settings = get_settings()
0061 |
0062 | # Return form validation errors without echoing private input values.
0063 | @app.exception_handler(RequestValidationError)
0064 | async def validation_error(request, error):
0065 |     # Do not echo passwords, tokens or medical input in validation errors.
0066 |     return JSONResponse({'detail': [{'loc': list(item['loc']), 'msg': item['msg'], 'type': item['type']} for item in error.errors()]}, status_code=422)
0067 | from .hardening import security_defaults
0068 |
0069 | app.middleware("http")(security_defaults)
0070 | app.add_middleware(
0071 |     CORSMiddleware,
0072 |     allow_origins=settings.cors_origins,
0073 |     allow_credentials=True,
0074 |     allow_methods=["*"],
0075 |     allow_headers=["*"],
0076 | )
0077 |
0078 | app.include_router(auth.router, prefix="/api/v1")
0079 | app.include_router(profile.router, prefix="/api/v1")
0080 | app.include_router(claims.router, prefix="/api/v1")
0081 | app.include_router(documents_router, prefix="/api/v1")
0082 | app.include_router(workspace.router, prefix="/api/v1")
0083 | app.include_router(claim_tools_router, prefix="/api/v1")
0084 | app.include_router(push_router, prefix="/api/v1")
0085 | app.include_router(chat_router, prefix="/api/v1")
0086 |
0087 |
0088 | # Return the API name, version, and running status.
0089 | @app.get("/", tags=["service"])
0090 | def root() -> dict[str, str]:
0091 |     return {
0092 |         "name": APP_NAME,
0093 |         "version": APP_VERSION,
0094 |         "status": "running",
0095 |     }
0096 |
0097 |
0098 | # Return a small response so the app can check that this is a working ClaimLens server.
0099 | @app.get("/api/v1/health", tags=["service"])
0100 | def health_check() -> dict[str, str]:
0101 |     return {
0102 |         "status": "healthy",
0103 |         "service": APP_NAME,
0104 |         "version": APP_VERSION,
0105 |     }
```

## services/api/app/ocr.py

59 lines. SHA-256: `b0e89cf7d2b22d6c84b49d6342ab20f7f098e388d0b538a692169942a6e863c3`.

Symbols: `_engine`: L16–L28; `extract_image`: L32–L59

```python
0001 | # File purpose: Loads the PaddleOCR models and reads text from correctly oriented document images.
0002 |
0003 | """Lazy, serialized PaddleOCR inference for uploaded images and rasterized PDFs."""
0004 |
0005 | from functools import lru_cache
0006 | import os
0007 | from threading import Lock
0008 |
0009 | from .config import get_settings
0010 |
0011 | _inference_lock = Lock()
0012 |
0013 |
0014 | # Load and reuse the PaddleOCR detector and text reader.
0015 | @lru_cache(maxsize=1)
0016 | def _engine():
0017 |     # Keep text-only PDF/DOCX extraction usable without loading the OCR models.
0018 |     os.environ.setdefault("PADDLE_PDX_DISABLE_MODEL_SOURCE_CHECK", "True")
0019 |     from paddleocr import PaddleOCR
0020 |
0021 |     return PaddleOCR(
0022 |         device=get_settings().paddle_device,
0023 |         text_detection_model_name="PP-OCRv5_mobile_det",
0024 |         text_recognition_model_name="en_PP-OCRv5_mobile_rec",
0025 |         use_doc_orientation_classify=False,
0026 |         use_doc_unwarping=False,
0027 |         use_textline_orientation=False,
0028 |     )
0029 |
0030 |
0031 | # Correct image orientation and ask PaddleOCR for text and reading scores.
0032 | def extract_image(content: bytes) -> tuple[str, str, float]:
0033 |     from PIL import Image, ImageOps, UnidentifiedImageError
0034 |     from io import BytesIO
0035 |
0036 |     try:
0037 |         with Image.open(BytesIO(content)) as source:
0038 |             if source.width * source.height > 25_000_000:
0039 |                 raise ValueError('This image is too large. Use an image under 25 megapixels.')
0040 |             # Phone photos often store rotation as metadata rather than pixels.
0041 |             # Decode once and apply it before supplying BGR pixels to Paddle.
0042 |             oriented = ImageOps.exif_transpose(source).convert("RGB")
0043 |     except (UnidentifiedImageError, Image.DecompressionBombError) as exc:
0044 |         raise ValueError('The image could not be decoded. Upload a JPEG or PNG image.') from exc
0045 |     import cv2
0046 |     import numpy as np
0047 |
0048 |     image = cv2.cvtColor(np.asarray(oriented), cv2.COLOR_RGB2BGR)
0049 |     # A cached Paddle predictor must not be used by concurrent processing threads.
0050 |     with _inference_lock:
0051 |         results = list(_engine().predict(image))
0052 |     lines: list[str] = []
0053 |     scores: list[float] = []
0054 |     for result in results:
0055 |         for text, score in zip(result["rec_texts"], result["rec_scores"], strict=True):
0056 |             if text.strip():
0057 |                 lines.append(text.strip())
0058 |                 scores.append(float(score))
0059 |     return "\n".join(lines), "paddleocr", sum(scores) / len(scores) if scores else 0.0
```

## services/api/app/permissions.py

45 lines. SHA-256: `95e6f4761afada375b53404e1ac0160955852e0b55bc2d3c8d1f4d9352a9a6e7`.

Symbols: `permissions`: L32–L37; `require`: L41–L45

```python
0001 | # File purpose: Defines role permissions and checks whether a user has a required right.
0002 |
0003 | """Server-side permissions: administrative access does not imply clinical authority."""
0004 |
0005 | from fastapi import HTTPException
0006 |
0007 | PERMISSIONS = {
0008 |     "claims.review",
0009 |     "claims.assign",
0010 |     "claims.decide",
0011 |     "payments.record",
0012 |     "users.manage",
0013 |     "analytics.view",
0014 |     "audit.view",
0015 | }
0016 | DEFAULTS = {
0017 |     "client": set(),
0018 |     "claims_officer": {"claims.review", "analytics.view", "audit.view"},
0019 |     "supervisor": {
0020 |         "claims.review",
0021 |         "claims.assign",
0022 |         "claims.decide",
0023 |         "analytics.view",
0024 |         "audit.view",
0025 |     },
0026 |     "finance": {"payments.record", "analytics.view", "audit.view"},
0027 |     "administrator": {"users.manage", "claims.assign", "analytics.view", "audit.view"},
0028 | }
0029 |
0030 |
0031 | # Combine the role's default rights with its allowed account permission changes.
0032 | def permissions(profile):
0033 |     if profile.role == "client":
0034 |         return set()
0035 |     return DEFAULTS.get(profile.role, set()) | (
0036 |         set(getattr(profile, "permissions", [])) & PERMISSIONS
0037 |     )
0038 |
0039 |
0040 | # Stop the request if the current user does not have the required permission.
0041 | def require(user, permission):
0042 |     if permission not in permissions(user.profile):
0043 |         raise HTTPException(
0044 |             403, "Your account does not have permission for this action."
0045 |         )
```

## services/api/app/processing.py

314 lines. SHA-256: `a9ac3e1b6a04e6cd45ed58796fb3725ad3d8897825f23c77e18d608a3010a62a`.

Symbols: `_extract_docx`: L19–L27; `_ocr_image`: L31–L34; `_extract_pdf`: L38–L59; `extract_document_text`: L63–L73; `process_claim`: L77–L314

```python
0001 | # File purpose: Reads PDFs, Word files, and images, then saves OCR fields and document processing results.
0002 |
0003 | from __future__ import annotations
0004 |
0005 | import asyncio
0006 | import hashlib
0007 | import io
0008 | from datetime import datetime, timezone
0009 | from typing import Any
0010 |
0011 | from fastapi import HTTPException
0012 |
0013 | from .extraction import TextDocument, classify_document, extract_fields
0014 | from .schemas import ProcessResult
0015 | from .firebase import FirebaseGateway
0016 |
0017 |
0018 | # Read text from Word paragraphs and table cells.
0019 | def _extract_docx(content: bytes) -> tuple[str, str, float]:
0020 |     from docx import Document
0021 |
0022 |     document = Document(io.BytesIO(content))
0023 |     parts = [paragraph.text for paragraph in document.paragraphs]
0024 |     for table in document.tables:
0025 |         for row in table.rows:
0026 |             parts.append("\t".join(cell.text for cell in row.cells))
0027 |     return "\n".join(value for value in parts if value.strip()), "docx_text", 0.98
0028 |
0029 |
0030 | # Pass image bytes to the shared PaddleOCR reader.
0031 | def _ocr_image(content: bytes) -> tuple[str, str, float]:
0032 |     from .ocr import extract_image
0033 |
0034 |     return extract_image(content)
0035 |
0036 |
0037 | # Use PDF text when available; otherwise read rendered pages with OCR.
0038 | def _extract_pdf(content: bytes) -> tuple[str, str, float]:
0039 |     import pymupdf
0040 |
0041 |     with pymupdf.open(stream=content, filetype="pdf") as document:
0042 |         if document.needs_pass or len(document) > 30:
0043 |             raise ValueError("Use an unprotected PDF with at most 30 pages.")
0044 |         text = "\n".join(page.get_text("text") for page in document).strip()
0045 |         if len(text) >= 40:
0046 |             return text, "pdf_text", 0.99
0047 |         pages: list[str] = []
0048 |         confidences: list[float] = []
0049 |         for page in document:
0050 |             scale = min(2, 2500/max(page.rect.width, page.rect.height, 1))
0051 |             pixmap = page.get_pixmap(matrix=pymupdf.Matrix(scale, scale), alpha=False)
0052 |             page_text, _, confidence = _ocr_image(pixmap.tobytes("png"))
0053 |             pages.append(page_text)
0054 |             confidences.append(confidence)
0055 |         return (
0056 |             "\n".join(pages),
0057 |             "paddleocr",
0058 |             (sum(confidences) / len(confidences) if confidences else 0.55),
0059 |         )
0060 |
0061 |
0062 | # Choose the correct text reader for the uploaded file type.
0063 | def extract_document_text(content: bytes, mime_type: str) -> tuple[str, str, float]:
0064 |     if mime_type == "application/pdf":
0065 |         return _extract_pdf(content)
0066 |     if (
0067 |         mime_type
0068 |         == "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
0069 |     ):
0070 |         return _extract_docx(content)
0071 |     if mime_type in {"image/jpeg", "image/png"}:
0072 |         return _ocr_image(content)
0073 |     raise ValueError(f"Unsupported document type: {mime_type}")
0074 |
0075 |
0076 | # Read each claim document and save its type, suggested fields, and processing outcome.
0077 | async def process_claim(
0078 |     gateway: FirebaseGateway,
0079 |     claim: dict[str, Any],
0080 |     actor_id: str,
0081 |     *,
0082 |     return_status: str = "UPLOADED",
0083 | ) -> ProcessResult:
0084 |     claim_id = claim["id"]
0085 |     reference = claim["reference"]
0086 |     now = datetime.now(timezone.utc).isoformat()
0087 |     jobs = await gateway.records(
0088 |         "POST",
0089 |         "claim_processing_jobs",
0090 |         service=True,
0091 |         json={
0092 |             "claim_id": claim_id,
0093 |             "created_by": actor_id,
0094 |             "status": "RUNNING",
0095 |             "attempt_count": 1,
0096 |             "started_at": now,
0097 |         },
0098 |     )
0099 |     job_id = jobs[0]["id"]
0100 |     try:
0101 |         await gateway.records(
0102 |             "PATCH",
0103 |             "claims",
0104 |             service=True,
0105 |             params={"id": f"eq.{claim_id}"},
0106 |             json={"status": "PROCESSING"},
0107 |         )
0108 |         await gateway.records(
0109 |             "POST",
0110 |             "audit_events",
0111 |             service=True,
0112 |             json={
0113 |                 "claim_id": claim_id,
0114 |                 "actor_id": actor_id,
0115 |                 "event_type": "PROCESSING_STARTED",
0116 |             },
0117 |         )
0118 |     except Exception as exc:
0119 |         error = str(exc)[:1000]
0120 |         await gateway.records(
0121 |             "PATCH",
0122 |             "claims",
0123 |             service=True,
0124 |             params={"id": f"eq.{claim_id}"},
0125 |             json={"status": "PROCESSING_FAILED"},
0126 |         )
0127 |         await gateway.records(
0128 |             "PATCH",
0129 |             "claim_processing_jobs",
0130 |             service=True,
0131 |             params={"id": f"eq.{job_id}"},
0132 |             json={
0133 |                 "status": "FAILED",
0134 |                 "last_error": error,
0135 |                 "finished_at": datetime.now(timezone.utc).isoformat(),
0136 |             },
0137 |         )
0138 |         raise HTTPException(status_code=422, detail=error) from exc
0139 |     try:
0140 |         documents = await gateway.records(
0141 |             "GET",
0142 |             "claim_documents",
0143 |             service=True,
0144 |             params={"claim_id": f"eq.{claim_id}", "order": "created_at.asc"},
0145 |         )
0146 |         additional_evidence = return_status == "INFORMATION_RECEIVED"
0147 |         if not additional_evidence:
0148 |             await gateway.records(
0149 |                 "DELETE",
0150 |                 "claim_extracted_fields",
0151 |                 service=True,
0152 |                 params={"claim_id": f"eq.{claim_id}"},
0153 |             )
0154 |         hashes: dict[str, str] = {}
0155 |         field_count = 0
0156 |         warning_count = claim.get("warning_count", 0) if additional_evidence else 0
0157 |         for document in documents:
0158 |             # Compare file contents so the same evidence is not counted twice.
0159 |             content = await gateway.download(document["storage_path"])
0160 |             digest = hashlib.sha256(content).hexdigest()
0161 |             duplicate_of = hashes.get(digest)
0162 |             hashes.setdefault(digest, document["id"])
0163 |             if additional_evidence and document.get("extraction_status") not in {
0164 |                 "PENDING",
0165 |                 "FAILED",
0166 |             }:
0167 |                 # Previously reviewed evidence and human corrections must survive
0168 |                 # a response containing additional documents.
0169 |                 continue
0170 |             try:
0171 |                 # Read the file outside the API's main request loop.
0172 |                 text, method, confidence = await asyncio.to_thread(
0173 |                     extract_document_text, content, document["mime_type"]
0174 |                 )
0175 |                 if not text.strip():
0176 |                     raise ValueError(
0177 |                         "No readable text was found. Upload a clearer image or enter the values manually."
0178 |                     )
0179 |                 document_type, _, payable = classify_document(text)
0180 |                 # Save suggestions for review; OCR does not approve the claim.
0181 |                 fields, amount, currency, warnings = extract_fields(
0182 |                     TextDocument(document["id"], text, method, confidence)
0183 |                 )
0184 |                 warning_count += warnings + (1 if duplicate_of else 0)
0185 |                 field_rows = [
0186 |                     {
0187 |                         "claim_id": claim_id,
0188 |                         "document_id": field.document_id,
0189 |                         "field_name": field.field_name,
0190 |                         "raw_value": field.raw_value,
0191 |                         "normalized_value": field.normalized_value,
0192 |                         "confidence": field.confidence,
0193 |                         "extraction_method": field.extraction_method,
0194 |                         "page_number": field.page_number,
0195 |                     }
0196 |                     for field in fields
0197 |                 ]
0198 |                 if field_rows:
0199 |                     await gateway.records(
0200 |                         "POST", "claim_extracted_fields", service=True, json=field_rows
0201 |                     )
0202 |                 field_count += len(field_rows)
0203 |                 amount_field = next(
0204 |                     (field for field in fields if field.field_name == "claimed_amount"),
0205 |                     None,
0206 |                 )
0207 |                 status = "COMPLETED" if amount and currency else "NEEDS_CONFIRMATION"
0208 |                 notes = (
0209 |                     None
0210 |                     if amount
0211 |                     else "No reliable payable total was found; please enter the document amount."
0212 |                 )
0213 |                 await gateway.records(
0214 |                     "PATCH",
0215 |                     "claim_documents",
0216 |                     service=True,
0217 |                     params={"id": f"eq.{document['id']}"},
0218 |                     json={
0219 |                         "document_type": document_type,
0220 |                         "content_sha256": digest,
0221 |                         "extracted_amount": amount,
0222 |                         "extracted_currency": currency,
0223 |                         "amount_confidence": amount_field.confidence
0224 |                         if amount_field
0225 |                         else None,
0226 |                         "include_in_total": bool(
0227 |                             payable and amount and not duplicate_of
0228 |                         ),
0229 |                         "duplicate_of": duplicate_of,
0230 |                         "extraction_status": status,
0231 |                         "extraction_notes": notes,
0232 |                         "extracted_at": now,
0233 |                     },
0234 |                 )
0235 |             except Exception as exc:
0236 |                 warning_count += 1
0237 |                 await gateway.records(
0238 |                     "PATCH",
0239 |                     "claim_documents",
0240 |                     service=True,
0241 |                     params={"id": f"eq.{document['id']}"},
0242 |                     json={
0243 |                         "extraction_status": "FAILED",
0244 |                         "extraction_notes": str(exc)[:500],
0245 |                         "extracted_at": now,
0246 |                     },
0247 |                 )
0248 |
0249 |         await gateway.records(
0250 |             "PATCH",
0251 |             "claims",
0252 |             service=True,
0253 |             params={"id": f"eq.{claim_id}"},
0254 |             json={"status": return_status, "warning_count": warning_count},
0255 |         )
0256 |         await gateway.records(
0257 |             "PATCH",
0258 |             "claim_processing_jobs",
0259 |             service=True,
0260 |             params={"id": f"eq.{job_id}"},
0261 |             json={
0262 |                 "status": "COMPLETED",
0263 |                 "finished_at": datetime.now(timezone.utc).isoformat(),
0264 |             },
0265 |         )
0266 |         await gateway.records(
0267 |             "POST",
0268 |             "audit_events",
0269 |             service=True,
0270 |             json={
0271 |                 "claim_id": claim_id,
0272 |                 "actor_id": actor_id,
0273 |                 "event_type": "PROCESSING_COMPLETED",
0274 |                 "metadata": {"documents": len(documents), "fields": field_count},
0275 |             },
0276 |         )
0277 |         return ProcessResult(
0278 |             claim_reference=reference,
0279 |             status=return_status,
0280 |             document_count=len(documents),
0281 |             extracted_field_count=field_count,
0282 |         )
0283 |     except Exception as exc:
0284 |         error = str(exc)[:1000]
0285 |         await gateway.records(
0286 |             "PATCH",
0287 |             "claims",
0288 |             service=True,
0289 |             params={"id": f"eq.{claim_id}"},
0290 |             json={"status": "PROCESSING_FAILED"},
0291 |         )
0292 |         await gateway.records(
0293 |             "PATCH",
0294 |             "claim_processing_jobs",
0295 |             service=True,
0296 |             params={"id": f"eq.{job_id}"},
0297 |             json={
0298 |                 "status": "FAILED",
0299 |                 "last_error": error,
0300 |                 "finished_at": datetime.now(timezone.utc).isoformat(),
0301 |             },
0302 |         )
0303 |         await gateway.records(
0304 |             "POST",
0305 |             "audit_events",
0306 |             service=True,
0307 |             json={
0308 |                 "claim_id": claim_id,
0309 |                 "actor_id": actor_id,
0310 |                 "event_type": "PROCESSING_FAILED",
0311 |                 "metadata": {"error": error},
0312 |             },
0313 |         )
0314 |         raise HTTPException(status_code=422, detail=error) from exc
```

## services/api/app/provision_staff.py

86 lines. SHA-256: `b872b38a850ad32cc679ba495d2fd7804c61f3f7aee925a20961e67844d67c4e`.

Symbols: `main`: L18–L82; `assign`: L47–L63

```python
0001 | # File purpose: Provides a command to create or assign the initial staff accounts and their roles.
0002 |
0003 | """Provision staff from a trusted operator terminal, never from public signup."""
0004 |
0005 | import argparse
0006 | from datetime import datetime, timezone
0007 | import os
0008 | from pathlib import Path
0009 | import re
0010 | import secrets
0011 |
0012 | from firebase_admin import auth, firestore
0013 |
0014 | from .firebase import firebase_app
0015 |
0016 |
0017 | # Read the staff setup options and apply the requested initial account roles.
0018 | def main():
0019 |     parser = argparse.ArgumentParser(description=__doc__)
0020 |     parser.add_argument("--email", required=True)
0021 |     parser.add_argument(
0022 |         "--role",
0023 |         required=True,
0024 |         choices=["administrator", "claims_officer", "supervisor"],
0025 |     )
0026 |     args = parser.parse_args()
0027 |     email = args.email.strip().lower()
0028 |     if not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", email):
0029 |         parser.error("Enter a valid email.")
0030 |     app = firebase_app()
0031 |     password = None
0032 |     try:
0033 |         user = auth.get_user_by_email(email, app=app)
0034 |     except auth.UserNotFoundError:
0035 |         password = secrets.token_urlsafe(24)
0036 |         user = auth.create_user(
0037 |             email=email,
0038 |             password=password,
0039 |             display_name=args.role.replace("_", " ").title(),
0040 |             app=app,
0041 |         )
0042 |     db = firestore.client(app)
0043 |     ref = db.collection("profiles").document(user.uid)
0044 |
0045 |     # Save the chosen role and permissions for an initial staff account.
0046 |     @firestore.transactional
0047 |     def assign(transaction):
0048 |         snapshot = ref.get(transaction=transaction)
0049 |         if snapshot.exists:
0050 |             transaction.update(ref, {"role": args.role})
0051 |         else:
0052 |             transaction.set(
0053 |                 ref,
0054 |                 {
0055 |                     "id": user.uid,
0056 |                     "email": email,
0057 |                     "display_name": user.display_name
0058 |                     or args.role.replace("_", " ").title(),
0059 |                     "role": args.role,
0060 |                     "status": "active",
0061 |                     "created_at": datetime.now(timezone.utc).isoformat(),
0062 |                 },
0063 |             )
0064 |
0065 |     assign(db.transaction())
0066 |     if password:
0067 |         private_dir = (
0068 |             Path(os.getenv("LOCALAPPDATA", str(Path.home() / ".local/share")))
0069 |             / "claimelens"
0070 |         )
0071 |         private_dir.mkdir(parents=True, exist_ok=True)
0072 |         output = private_dir / "staff-first-login.txt"
0073 |         descriptor = os.open(output, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o600)
0074 |         with os.fdopen(descriptor, "a", encoding="utf-8") as stream:
0075 |             stream.write(
0076 |                 f"Account: {email}\nRole: {args.role}\nInitial password: {password}\n\n"
0077 |             )
0078 |         print(f"Created {email} as {args.role}. Initial password saved to {output}")
0079 |     else:
0080 |         print(
0081 |             f"Existing account {email} assigned {args.role}; its password was retained."
0082 |         )
0083 |
0084 |
0085 | if __name__ == "__main__":
0086 |     main()
```

## services/api/app/push.py

124 lines. SHA-256: `5654bc4f652340ed54d27dcddce9409274eeabdaed732c7c4328f73d12fbdfb4`.

Symbols: `Device`: L21–L22; `register`: L27–L37; `unregister`: L42–L53; `deliver_pending`: L57–L111; `push_loop`: L115–L124

```python
0001 | # File purpose: Registers device tokens and sends pending notification messages through Firebase.
0002 |
0003 | """Private device registration and generic, nonmedical push messages."""
0004 |
0005 | import asyncio
0006 | import hashlib
0007 | import logging
0008 | from types import SimpleNamespace
0009 | from fastapi import APIRouter, Depends, HTTPException, Request
0010 | from firebase_admin import messaging
0011 | from google.cloud.firestore_v1.base_query import FieldFilter
0012 | from pydantic import BaseModel, Field
0013 | from .firebase import FirebaseGateway, now
0014 | from .security import CurrentUser, get_current_user
0015 |
0016 | router = APIRouter(tags=["devices"])
0017 | log = logging.getLogger(__name__)
0018 |
0019 |
0020 | # The installation identity and Firebase token used to register a device for push messages.
0021 | class Device(BaseModel):
0022 |     token: str = Field(min_length=20, max_length=4096)
0023 |
0024 |
0025 | # Save this installation's push token for the signed-in user.
0026 | @router.post("/devices")
0027 | async def register(
0028 |     payload: Device, request: Request, user: CurrentUser = Depends(get_current_user)
0029 | ):
0030 |     store = FirebaseGateway(request)
0031 |     ref = store.db.collection("device_tokens").document(
0032 |         hashlib.sha256(payload.token.encode()).hexdigest()
0033 |     )
0034 |     await asyncio.to_thread(
0035 |         ref.set, {"uid": user.id, "token": payload.token, "updated_at": now()}
0036 |     )
0037 |     return {"message": "Device registered."}
0038 |
0039 |
0040 | # Remove this installation's push registration.
0041 | @router.delete("/devices")
0042 | async def unregister(
0043 |     payload: Device, request: Request, user: CurrentUser = Depends(get_current_user)
0044 | ):
0045 |     store = FirebaseGateway(request)
0046 |     ref = store.db.collection("device_tokens").document(
0047 |         hashlib.sha256(payload.token.encode()).hexdigest()
0048 |     )
0049 |     snapshot = await asyncio.to_thread(ref.get)
0050 |     if snapshot.exists and snapshot.to_dict().get("uid") != user.id:
0051 |         raise HTTPException(404, "Device not found.")
0052 |     await asyncio.to_thread(ref.delete)
0053 |     return {"message": "Device removed."}
0054 |
0055 |
0056 | # Send queued notices to the recipient's registered devices and record the outcome.
0057 | def deliver_pending(store):
0058 |     for snapshot in (
0059 |         store.db.collection("notifications")
0060 |         .where(filter=FieldFilter("push_state", "==", "PENDING"))
0061 |         .limit(30)
0062 |         .stream()
0063 |     ):
0064 |         notice = snapshot.to_dict()
0065 |         uid = notice["recipient_id"]
0066 |         profile = store.db.collection("profiles").document(uid).get().to_dict() or {}
0067 |         devices = list(
0068 |             store.db.collection("device_tokens")
0069 |             .where(filter=FieldFilter("uid", "==", uid))
0070 |             .stream()
0071 |         )
0072 |         if (
0073 |             profile.get("status") != "active"
0074 |             or not profile.get("notifications_enabled", True)
0075 |             or not devices
0076 |         ):
0077 |             snapshot.reference.update({"push_state": "SKIPPED"})
0078 |             continue
0079 |         try:
0080 |             message = messaging.MulticastMessage(
0081 |                 fids=[s.to_dict()["token"] for s in devices[:100]],
0082 |                 notification=messaging.Notification(
0083 |                     title="ClaimLens update",
0084 |                     body="Open ClaimLens to securely view an update to your workspace.",
0085 |                 ),
0086 |                 data={"reference": notice.get("reference", "")},
0087 |                 android=messaging.AndroidConfig(
0088 |                     notification=messaging.AndroidNotification(visibility="private", tag=snapshot.id, icon="ic_stat_claimlens")
0089 |                 ),
0090 |             )
0091 |             result = messaging.send_each_for_multicast(message, app=store.app)
0092 |             for device, response in zip(devices, result.responses):
0093 |                 if isinstance(response.exception, messaging.UnregisteredError):
0094 |                     device.reference.delete()
0095 |             snapshot.reference.update(
0096 |                 {
0097 |                     "push_state": "SENT" if result.success_count else "FAILED",
0098 |                     "push_completed_at": now(),
0099 |                 }
0100 |             )
0101 |         except Exception:
0102 |             attempts = notice.get("push_attempts", 0) + 1
0103 |             snapshot.reference.update(
0104 |                 {
0105 |                     "push_attempts": attempts,
0106 |                     "push_state": "FAILED" if attempts >= 3 else "PENDING",
0107 |                 }
0108 |             )
0109 |             log.warning(
0110 |                 "A push notification could not be delivered. In-app notifications remain available."
0111 |             )
0112 |
0113 |
0114 | # Keep looking for notices waiting to be sent as push messages.
0115 | async def push_loop():
0116 |     while True:
0117 |         try:
0118 |             store = FirebaseGateway(SimpleNamespace(state=SimpleNamespace()))
0119 |             await asyncio.to_thread(deliver_pending, store)
0120 |         except asyncio.CancelledError:
0121 |             raise
0122 |         except Exception:
0123 |             log.warning("Push delivery unavailable; retrying later.")
0124 |         await asyncio.sleep(30)
```

## services/api/app/routers/__init__.py

3 lines. SHA-256: `07eac4ea6e6277999ce9b3084add48482c7396bfc3c4631d50bc37702ad27016`.

Symbols: Configuration/resource file.

```python
0001 | # File purpose: Marks the folder containing API endpoint groups as a Python package.
0002 |
0003 | """HTTP route modules for the mobile gateway."""
```

## services/api/app/routers/auth.py

176 lines. SHA-256: `b6c3d508c4f8694d3495664b5ec9a5986406dd8a9af89b4a9cf6e8efc13600b6`.

Symbols: `firebase_request`: L21–L50; `session`: L54–L76; `login`: L81–L91; `refresh`: L96–L103; `signup`: L108–L139; `forgot_password`: L144–L156; `logout`: L161–L163; `send_verification`: L168–L176

```python
0001 | # File purpose: Handles client sign-up, sign-in, token refresh, sign-out, and account emails through Firebase.
0002 |
0003 | import asyncio
0004 | from fastapi import APIRouter, Depends, HTTPException, Request, Response
0005 | from firebase_admin import auth
0006 | from ..config import get_settings
0007 | from ..firebase import FirebaseGateway, firebase_app
0008 | from ..schemas import (
0009 |     AuthSession,
0010 |     LoginRequest,
0011 |     RefreshRequest,
0012 |     SignupRequest,
0013 |     EmailRequest,
0014 | )
0015 | from ..security import CurrentUser, get_current_user
0016 |
0017 | router = APIRouter(prefix="/auth", tags=["authentication"])
0018 |
0019 |
0020 | # Send an authentication request to Firebase and translate known errors into readable messages.
0021 | async def firebase_request(request, action, payload, *, refresh=False):
0022 |     key = get_settings().firebase_api_key
0023 |     if not key:
0024 |         raise HTTPException(503, "Authentication is not configured on the server.")
0025 |     url = (
0026 |         f"https://securetoken.googleapis.com/v1/token?key={key}"
0027 |         if refresh
0028 |         else f"https://identitytoolkit.googleapis.com/v1/accounts:{action}?key={key}"
0029 |     )
0030 |     response = await request.app.state.http.post(
0031 |         url, **({"data": payload} if refresh else {"json": payload})
0032 |     )
0033 |     if not response.is_success:
0034 |         code = response.json().get("error", {}).get("message", "AUTHENTICATION_FAILED")
0035 |         messages = {
0036 |             "INVALID_LOGIN_CREDENTIALS": "Invalid email or password.",
0037 |             "EMAIL_NOT_FOUND": "Invalid email or password.",
0038 |             "INVALID_PASSWORD": "Invalid email or password.",
0039 |             "EMAIL_EXISTS": "An account already exists. Sign in or reset your password.",
0040 |             "TOO_MANY_ATTEMPTS_TRY_LATER": "Too many attempts. Please try again later.",
0041 |             "OPERATION_NOT_ALLOWED": "Email sign-in is not enabled.",
0042 |             "USER_DISABLED": "This account is disabled.",
0043 |         }
0044 |         raise HTTPException(
0045 |             400,
0046 |             messages.get(
0047 |                 code, "Authentication request could not be completed. Please try again."
0048 |             ),
0049 |         )
0050 |     return response.json()
0051 |
0052 |
0053 | # Check the Firebase account and return its tokens with the saved app profile.
0054 | async def session(request, data):
0055 |     token = data.get("idToken") or data.get("id_token")
0056 |     uid = data.get("localId") or data.get("user_id")
0057 |     firebase_user = await asyncio.to_thread(auth.get_user, uid, app=firebase_app())
0058 |     if firebase_user.disabled:
0059 |         raise HTTPException(403, "This account is disabled.")
0060 |     profile = await FirebaseGateway(request).ensure_profile(
0061 |         uid, firebase_user.display_name, firebase_user.email or ""
0062 |     )
0063 |     profile = {
0064 |         **profile,
0065 |         "email_verified": firebase_user.email_verified,
0066 |         "verification_required": bool(profile.get("verification_required"))
0067 |         and get_settings().require_email_verification,
0068 |     }
0069 |     if profile.get("status") != "active":
0070 |         raise HTTPException(403, "This account is not active.")
0071 |     return AuthSession(
0072 |         access_token=token,
0073 |         refresh_token=data.get("refreshToken") or data.get("refresh_token"),
0074 |         expires_in=int(data.get("expiresIn") or data.get("expires_in", 3600)),
0075 |         user=profile,
0076 |     )
0077 |
0078 |
0079 | # Check the email and password with Firebase and return the user's session.
0080 | @router.post("/login", response_model=AuthSession)
0081 | async def login(payload: LoginRequest, request: Request):
0082 |     data = await firebase_request(
0083 |         request,
0084 |         "signInWithPassword",
0085 |         {
0086 |             "email": payload.email.strip().lower(),
0087 |             "password": payload.password,
0088 |             "returnSecureToken": True,
0089 |         },
0090 |     )
0091 |     return await session(request, data)
0092 |
0093 |
0094 | # Exchange a refresh token for a new signed-in session.
0095 | @router.post("/refresh", response_model=AuthSession)
0096 | async def refresh(payload: RefreshRequest, request: Request):
0097 |     data = await firebase_request(
0098 |         request,
0099 |         "",
0100 |         {"grant_type": "refresh_token", "refresh_token": payload.refresh_token},
0101 |         refresh=True,
0102 |     )
0103 |     return await session(request, data)
0104 |
0105 |
0106 | # Create a client account, save its profile, and request an email confirmation.
0107 | @router.post("/signup")
0108 | async def signup(payload: SignupRequest, request: Request):
0109 |     data = await firebase_request(
0110 |         request,
0111 |         "signUp",
0112 |         {
0113 |             "email": payload.email.strip().lower(),
0114 |             "password": payload.password,
0115 |             "displayName": payload.display_name.strip(),
0116 |             "returnSecureToken": True,
0117 |         },
0118 |     )
0119 |     await FirebaseGateway(request).ensure_profile(
0120 |         data["localId"],
0121 |         payload.display_name.strip(),
0122 |         payload.email.strip().lower(),
0123 |         verification_required=get_settings().require_email_verification,
0124 |     )
0125 |     if not get_settings().require_email_verification:
0126 |         return {"message": "Account created. You can now sign in."}
0127 |     try:
0128 |         await firebase_request(
0129 |             request,
0130 |             "sendOobCode",
0131 |             {"requestType": "VERIFY_EMAIL", "idToken": data["idToken"]},
0132 |         )
0133 |     except HTTPException:
0134 |         return {
0135 |             "message": "Account created. You can sign in. The confirmation email could not be sent yet."
0136 |         }
0137 |     return {
0138 |         "message": "Account created. Check your email for confirmation, then sign in."
0139 |     }
0140 |
0141 |
0142 | # Request a reset email without revealing whether an account exists.
0143 | @router.post("/forgot-password")
0144 | async def forgot_password(payload: EmailRequest, request: Request):
0145 |     try:
0146 |         await firebase_request(
0147 |             request,
0148 |             "sendOobCode",
0149 |             {"requestType": "PASSWORD_RESET", "email": payload.email.strip().lower()},
0150 |         )
0151 |     except HTTPException as error:
0152 |         if error.detail != "Invalid email or password.":
0153 |             raise
0154 |     return {
0155 |         "message": "If an account exists, Firebase will email you a password reset link. Open it to choose a new password, then return here to sign in."
0156 |     }
0157 |
0158 |
0159 | # Revoke this user's refresh tokens so they cannot create new sessions.
0160 | @router.post("/logout", status_code=204)
0161 | async def logout(user: CurrentUser = Depends(get_current_user)):
0162 |     await asyncio.to_thread(auth.revoke_refresh_tokens, user.id, app=firebase_app())
0163 |     return Response(status_code=204)
0164 |
0165 |
0166 | # Send an email confirmation unless this email is already verified.
0167 | @router.post("/verification-email")
0168 | async def send_verification(
0169 |     request: Request, user: CurrentUser = Depends(get_current_user)
0170 | ):
0171 |     if user.profile.email_verified:
0172 |         return {"message": "Your email is already verified."}
0173 |     await firebase_request(
0174 |         request, "sendOobCode", {"requestType": "VERIFY_EMAIL", "idToken": user.token}
0175 |     )
0176 |     return {"message": "Verification email sent. Check your inbox and spam folder."}
```

## services/api/app/routers/chat.py

380 lines. SHA-256: `cbcd863d2728cb10bbaa7271189c609e5a9d181ee3f7f79e7c52a3cde4c73e2e`.

Symbols: `allowed`: L21–L25; `membership`: L29–L34; `visible`: L38–L50; `NewConversation`: L54–L63; `NewMessage`: L67–L77; `ReadMessages`: L81–L82; `thread_reference`: L86–L89; `create_conversation`: L94–L129; `conversations`: L134–L179; `messages`: L184–L235; `send_message`: L240–L340; `mark_read`: L345–L380; `clean`: L60–L63; `clean`: L74–L77; `create`: L110–L127; `load`: L144–L177; `load`: L199–L233; `send`: L266–L338; `read`: L357–L378

```python
0001 | # File purpose: Handles support conversations, messages, read markers, and access checks.
0002 |
0003 | """Private client support threads with a shared, attributed staff inbox."""
0004 |
0005 | import asyncio
0006 | import hashlib
0007 | from datetime import datetime
0008 |
0009 | from fastapi import APIRouter, Depends, HTTPException, Request, Query
0010 | from pydantic import BaseModel, Field, field_validator
0011 | from firebase_admin import firestore
0012 |
0013 | from ..firebase import FirebaseGateway, now
0014 | from ..security import CurrentUser, get_current_user
0015 |
0016 | router = APIRouter(prefix="/chat", tags=["support chat"])
0017 | STAFF = {"administrator", "supervisor", "claims_officer"}
0018 |
0019 |
0020 | # Check that this role is allowed to use support chat.
0021 | def allowed(user):
0022 |     if user.profile.role not in STAFF | {"client"}:
0023 |         raise HTTPException(
0024 |             403, "Support chat is available to clients and support staff."
0025 |         )
0026 |
0027 |
0028 | # Check who may participate in the requested conversation.
0029 | def membership(user, thread):
0030 |     allowed(user)
0031 |     if not thread or (
0032 |         user.profile.role == "client" and thread.get("client_id") != user.id
0033 |     ):
0034 |         raise HTTPException(404, "Conversation not found.")
0035 |
0036 |
0037 | # Hide other participants' read markers and calculate this user's unread count.
0038 | def visible(thread, user):
0039 |     result = {
0040 |         key: value
0041 |         for key, value in thread.items()
0042 |         if key not in {"staff_seen", "client_seen"}
0043 |     }
0044 |     seen = (
0045 |         thread.get("client_seen", 0)
0046 |         if user.profile.role == "client"
0047 |         else thread.get("staff_seen", {}).get(user.id, 0)
0048 |     )
0049 |     result["unread_count"] = max(0, thread.get("last_sequence", 0) - seen)
0050 |     return result
0051 |
0052 |
0053 | # Details accepted when a client opens a support conversation.
0054 | class NewConversation(BaseModel):
0055 |     subject: str = Field(default="Claim questions", min_length=2, max_length=120)
0056 |
0057 |     # Trim the entered chat text and reject invalid or empty content.
0058 |     @field_validator("subject")
0059 |     @classmethod
0060 |     def clean(cls, value):
0061 |         if len(value.strip()) < 2:
0062 |             raise ValueError("Enter a subject with at least two characters.")
0063 |         return value.strip()
0064 |
0065 |
0066 | # The message text and request identifier used to prevent duplicate sends.
0067 | class NewMessage(BaseModel):
0068 |     client_message_id: str = Field(pattern=r"^[a-f0-9]{32}$")
0069 |     text: str = Field(min_length=1, max_length=4000)
0070 |
0071 |     # Trim the entered chat text and reject invalid or empty content.
0072 |     @field_validator("text")
0073 |     @classmethod
0074 |     def clean(cls, value):
0075 |         if not value.strip():
0076 |             raise ValueError("Enter a message.")
0077 |         return value.strip()
0078 |
0079 |
0080 | # The read position submitted by a participant in a conversation.
0081 | class ReadMessages(BaseModel):
0082 |     through_sequence: int = Field(ge=0, le=999999999999)
0083 |
0084 |
0085 | # Validate the conversation ID before looking up its Firestore document.
0086 | def thread_reference(store, identifier):
0087 |     if len(identifier) != 64 or any(c not in "0123456789abcdef" for c in identifier):
0088 |         raise HTTPException(404, "Conversation not found.")
0089 |     return store.db.collection("support_threads").document(identifier)
0090 |
0091 |
0092 | # Create or reuse the client's support conversation.
0093 | @router.post("/conversations", status_code=201)
0094 | async def create_conversation(
0095 |     payload: NewConversation,
0096 |     request: Request,
0097 |     user: CurrentUser = Depends(get_current_user),
0098 | ):
0099 |     allowed(user)
0100 |     if user.profile.role != "client":
0101 |         raise HTTPException(
0102 |             403, "Clients start support conversations; staff reply from the inbox."
0103 |         )
0104 |     store = FirebaseGateway(request)
0105 |     identifier = hashlib.sha256(user.id.encode()).hexdigest()
0106 |     ref = thread_reference(store, identifier)
0107 |
0108 |     # Create or reuse the conversation inside the database transaction.
0109 |     @firestore.transactional
0110 |     def create(tx):
0111 |         old = ref.get(transaction=tx)
0112 |         if old.exists:
0113 |             return visible(old.to_dict(), user)
0114 |         record = {
0115 |             "id": identifier,
0116 |             "client_id": user.id,
0117 |             "client_name": user.profile.display_name,
0118 |             "subject": payload.subject,
0119 |             "created_at": now(),
0120 |             "updated_at": now(),
0121 |             "last_sequence": 0,
0122 |             "last_message": "",
0123 |             "staff_seen": {},
0124 |             "client_seen": 0,
0125 |         }
0126 |         tx.set(ref, record)
0127 |         return visible(record, user)
0128 |
0129 |     return await asyncio.to_thread(create, store.db.transaction())
0130 |
0131 |
0132 | # List visible conversations with their latest message and read state.
0133 | @router.get("/conversations")
0134 | async def conversations(
0135 |     request: Request,
0136 |     before: str | None = None,
0137 |     limit: int = Query(default=30, ge=1, le=100),
0138 |     user: CurrentUser = Depends(get_current_user),
0139 | ):
0140 |     allowed(user)
0141 |     store = FirebaseGateway(request)
0142 |
0143 |     # Read the requested page of allowed chat records from Firestore.
0144 |     def load():
0145 |         if user.profile.role == "client":
0146 |             identifier = hashlib.sha256(user.id.encode()).hexdigest()
0147 |             snap = thread_reference(store, identifier).get()
0148 |             rows = [snap.to_dict()] if snap.exists else []
0149 |             return {
0150 |                 "conversations": [visible(r, user) for r in rows],
0151 |                 "next_before": None,
0152 |             }
0153 |         query = store.db.collection("support_threads").order_by(
0154 |             "updated_at", direction=firestore.Query.DESCENDING
0155 |         )
0156 |         if before:
0157 |             try:
0158 |                 stamp, identifier = before.split("|", 1)
0159 |                 datetime.fromisoformat(stamp)
0160 |                 ref = thread_reference(store, identifier)
0161 |             except (ValueError, HTTPException):
0162 |                 raise HTTPException(422, "Invalid conversation page cursor.")
0163 |             query = query.order_by(
0164 |                 "__name__", direction=firestore.Query.DESCENDING
0165 |             ).start_after({"updated_at": stamp, "__name__": ref})
0166 |         else:
0167 |             query = query.order_by("__name__", direction=firestore.Query.DESCENDING)
0168 |         rows = [s.to_dict() for s in query.limit(limit + 1).stream()]
0169 |         cursor = (
0170 |             f"{rows[limit - 1]['updated_at']}|{rows[limit - 1]['id']}"
0171 |             if len(rows) > limit
0172 |             else None
0173 |         )
0174 |         return {
0175 |             "conversations": [visible(r, user) for r in rows[:limit]],
0176 |             "next_before": cursor,
0177 |         }
0178 |
0179 |     return await asyncio.to_thread(load)
0180 |
0181 |
0182 | # Return an allowed page of messages from this conversation.
0183 | @router.get("/conversations/{identifier}/messages")
0184 | async def messages(
0185 |     identifier: str,
0186 |     request: Request,
0187 |     after: int | None = Query(default=None, ge=0, le=999999999999),
0188 |     before: int | None = Query(default=None, ge=1, le=999999999999),
0189 |     limit: int = Query(default=50, ge=1, le=100),
0190 |     user: CurrentUser = Depends(get_current_user),
0191 | ):
0192 |     allowed(user)
0193 |     if after is not None and before is not None:
0194 |         raise HTTPException(422, "Use either before or after, not both.")
0195 |     store = FirebaseGateway(request)
0196 |     ref = thread_reference(store, identifier)
0197 |
0198 |     # Read the requested page of allowed chat records from Firestore.
0199 |     def load():
0200 |         snap = ref.get()
0201 |         thread = snap.to_dict() if snap.exists else None
0202 |         membership(user, thread)
0203 |         if after is not None and after >= thread.get("last_sequence", 0):
0204 |             return {
0205 |                 "conversation": visible(thread, user),
0206 |                 "messages": [],
0207 |                 "has_more": False,
0208 |             }
0209 |         collection = store.db.collection("support_messages")
0210 |         # Sequence IDs are allocated atomically with each message. Bounded batch
0211 |         # reads avoid downloading the whole history or requiring custom indexes.
0212 |         last = thread.get("last_sequence", 0)
0213 |         if after is not None:
0214 |             low, high = after + 1, min(last, after + limit)
0215 |             more = high < last
0216 |         else:
0217 |             high = min(last, before - 1 if before is not None else last)
0218 |             low = max(1, high - limit + 1)
0219 |             more = low > 1
0220 |         references = [
0221 |             collection.document(f"{identifier}_{n:012d}") for n in range(low, high + 1)
0222 |         ]
0223 |         rows = (
0224 |             [s.to_dict() for s in store.db.get_all(references) if s.exists]
0225 |             if references
0226 |             else []
0227 |         )
0228 |         rows.sort(key=lambda row: row["sequence"])
0229 |         return {
0230 |             "conversation": visible(thread, user),
0231 |             "messages": rows,
0232 |             "has_more": more,
0233 |         }
0234 |
0235 |     return await asyncio.to_thread(load)
0236 |
0237 |
0238 | # Save an allowed reply and update the conversation's latest message information.
0239 | @router.post("/conversations/{identifier}/messages", status_code=201)
0240 | async def send_message(
0241 |     identifier: str,
0242 |     payload: NewMessage,
0243 |     request: Request,
0244 |     user: CurrentUser = Depends(get_current_user),
0245 | ):
0246 |     allowed(user)
0247 |     from .. import hardening
0248 |
0249 |     wait = await asyncio.to_thread(hardening.consume, "chat:" + user.id, 60, 60)
0250 |     if wait:
0251 |         raise HTTPException(
0252 |             429,
0253 |             "Too many messages. Please wait before sending again.",
0254 |             headers={"Retry-After": str(wait)},
0255 |         )
0256 |     store = FirebaseGateway(request)
0257 |     ref = thread_reference(store, identifier)
0258 |     # Retries keep the same request key. The key is scoped to sender + thread.
0259 |     key = hashlib.sha256(
0260 |         f"{identifier}:{user.id}:{payload.client_message_id}".encode()
0261 |     ).hexdigest()
0262 |     receipt = store.db.collection("support_message_requests").document(key)
0263 |
0264 |     # Save the message and conversation update together so retries cannot create duplicate replies.
0265 |     @firestore.transactional
0266 |     def send(tx):
0267 |         snap = ref.get(transaction=tx)
0268 |         thread = snap.to_dict() if snap.exists else None
0269 |         membership(user, thread)
0270 |         prior = receipt.get(transaction=tx)
0271 |         if prior.exists:
0272 |             prior_message = (
0273 |                 store.db.collection("support_messages")
0274 |                 .document(prior.to_dict()["message_id"])
0275 |                 .get(transaction=tx)
0276 |                 .to_dict()
0277 |             )
0278 |             if prior_message["text"] != payload.text:
0279 |                 raise HTTPException(
0280 |                     409, "This send key was used for a different message."
0281 |                 )
0282 |             return prior_message
0283 |         sequence = thread.get("last_sequence", 0) + 1
0284 |         if sequence > 999999999999:
0285 |             raise HTTPException(
0286 |                 409, "Conversation limit reached. Contact your administrator."
0287 |             )
0288 |         message_ref = store.db.collection("support_messages").document(
0289 |             f"{identifier}_{sequence:012d}"
0290 |         )
0291 |         message = {
0292 |             "id": message_ref.id,
0293 |             "conversation_id": identifier,
0294 |             "sequence": sequence,
0295 |             "client_message_id": payload.client_message_id,
0296 |             "sender_id": user.id,
0297 |             "sender_name": user.profile.display_name,
0298 |             "sender_role": user.profile.role,
0299 |             "text": payload.text,
0300 |             "sent_at": now(),
0301 |         }
0302 |         patch = {
0303 |             "last_sequence": sequence,
0304 |             "last_message": payload.text[:160],
0305 |             "last_sender_name": user.profile.display_name,
0306 |             "last_sender_role": user.profile.role,
0307 |             "updated_at": message["sent_at"],
0308 |         }
0309 |         if user.profile.role == "client":
0310 |             patch["client_seen"] = sequence
0311 |             patch["client_name"] = user.profile.display_name
0312 |         else:
0313 |             patch["staff_seen"] = {**thread.get("staff_seen", {}), user.id: sequence}
0314 |         audit = store.db.collection("audit_events").document()
0315 |         tx.set(message_ref, message)
0316 |         tx.set(
0317 |             receipt,
0318 |             {
0319 |                 "message_id": message_ref.id,
0320 |                 "conversation_id": identifier,
0321 |                 "sender_id": user.id,
0322 |             },
0323 |         )
0324 |         tx.update(ref, patch)
0325 |         tx.set(
0326 |             audit,
0327 |             {
0328 |                 "id": audit.id,
0329 |                 "actor_id": user.id,
0330 |                 "event_type": "CHAT_MESSAGE_SENT",
0331 |                 "created_at": message["sent_at"],
0332 |                 "metadata": {
0333 |                     "conversation_id": identifier,
0334 |                     "message_id": message_ref.id,
0335 |                 },
0336 |             },
0337 |         )
0338 |         return message
0339 |
0340 |     return await asyncio.to_thread(send, store.db.transaction())
0341 |
0342 |
0343 | # Save how far this user has read in the conversation.
0344 | @router.post("/conversations/{identifier}/read")
0345 | async def mark_read(
0346 |     identifier: str,
0347 |     payload: ReadMessages,
0348 |     request: Request,
0349 |     user: CurrentUser = Depends(get_current_user),
0350 | ):
0351 |     allowed(user)
0352 |     store = FirebaseGateway(request)
0353 |     ref = thread_reference(store, identifier)
0354 |
0355 |     # Update this participant's read marker inside the database transaction.
0356 |     @firestore.transactional
0357 |     def read(tx):
0358 |         snap = ref.get(transaction=tx)
0359 |         thread = snap.to_dict() if snap.exists else None
0360 |         membership(user, thread)
0361 |         if payload.through_sequence > thread.get("last_sequence", 0):
0362 |             raise HTTPException(422, "Read position is beyond the conversation.")
0363 |         if user.profile.role == "client":
0364 |             patch = {
0365 |                 "client_seen": max(
0366 |                     thread.get("client_seen", 0), payload.through_sequence
0367 |                 )
0368 |             }
0369 |         else:
0370 |             seen = thread.get("staff_seen", {})
0371 |             patch = {
0372 |                 "staff_seen": {
0373 |                     **seen,
0374 |                     user.id: max(seen.get(user.id, 0), payload.through_sequence),
0375 |                 }
0376 |             }
0377 |         tx.update(ref, patch)
0378 |         return {"message": "Read position saved."}
0379 |
0380 |     return await asyncio.to_thread(read, store.db.transaction())
```

## services/api/app/routers/claim_tools.py

339 lines. SHA-256: `7373a96f6a4a70dd2dfef9a03a5316a3792cdd251016df7e27458446566db677`.

Symbols: `ClaimInformation`: L24–L28; `BusinessSettings`: L32–L49; `business_settings`: L53–L59; `settings`: L64–L65; `edit_settings`: L70–L91; `information`: L96–L126; `Appeal`: L130–L131; `appeal`: L136–L193; `preview`: L198–L267; `receipt`: L272–L314; `receipt_preview`: L319–L339; `save`: L112–L123; `submit`: L151–L190; `render`: L220–L256; `create`: L281–L304; `render`: L325–L333

```python
0001 | # File purpose: Handles draft details, business settings, source previews, receipts, and appeals.
0002 |
0003 | """Claim information, source previews, receipts, and controlled appeals."""
0004 |
0005 | import asyncio
0006 | from datetime import date
0007 | from io import BytesIO
0008 |
0009 | from fastapi import APIRouter, Depends, HTTPException, Query, Request
0010 | from fastapi.responses import Response
0011 | from firebase_admin import firestore
0012 | from pydantic import BaseModel, Field
0013 |
0014 | from ..firebase import FirebaseGateway, now
0015 | from ..security import CurrentUser, get_current_user
0016 | from ..workflow import write_event
0017 | from .claims import accessible_claim
0018 | from .workspace import administrator
0019 |
0020 | router = APIRouter(tags=["claim tools"])
0021 |
0022 |
0023 | # Member, policy, treatment, and description fields for an editable draft.
0024 | class ClaimInformation(BaseModel):
0025 |     member_number: str = Field(default="", max_length=80)
0026 |     policy_number: str = Field(default="", max_length=80)
0027 |     treatment_date: date | None = None
0028 |     description: str = Field(default="", max_length=2000)
0029 |
0030 |
0031 | # Configurable claim requirements, currencies, appeal limits, and help text.
0032 | class BusinessSettings(BaseModel):
0033 |     require_member_number: bool = False
0034 |     require_policy_number: bool = False
0035 |     required_documents: list[str] = Field(
0036 |         default_factory=lambda: ["Invoice or receipt", "Supporting medical evidence"],
0037 |         max_length=20,
0038 |     )
0039 |     allowed_currencies: list[str] = Field(
0040 |         default_factory=lambda: ["MUR", "USD", "EUR", "GBP"],
0041 |         min_length=1,
0042 |         max_length=20,
0043 |     )
0044 |     maximum_appeals: int = Field(default=1, ge=0, le=3)
0045 |     support_email: str = Field(default="", max_length=254)
0046 |     privacy_notice: str = Field(
0047 |         default="Use ClaimLens only for claims you are authorized to submit. Uploaded medical evidence is shared with authorized reviewers for claim processing.",
0048 |         max_length=8000,
0049 |     )
0050 |
0051 |
0052 | # Load saved claim requirements or use the defined defaults.
0053 | async def business_settings(store):
0054 |     snapshot = await asyncio.to_thread(
0055 |         store.db.collection("configuration").document("business").get
0056 |     )
0057 |     return BusinessSettings.model_validate(
0058 |         snapshot.to_dict() if snapshot.exists else {}
0059 |     ).model_dump(mode="json")
0060 |
0061 |
0062 | # Return the business settings used by the app's help and claim forms.
0063 | @router.get("/settings")
0064 | async def settings(request: Request, user: CurrentUser = Depends(get_current_user)):
0065 |     return await business_settings(FirebaseGateway(request))
0066 |
0067 |
0068 | # Validate and save administrator changes to the business settings.
0069 | @router.put("/settings")
0070 | async def edit_settings(
0071 |     payload: BusinessSettings,
0072 |     request: Request,
0073 |     user: CurrentUser = Depends(get_current_user),
0074 | ):
0075 |     administrator(user)
0076 |     currencies = sorted(set(c.strip().upper() for c in payload.allowed_currencies))
0077 |     if any(len(c) != 3 or not c.isalpha() for c in currencies):
0078 |         raise HTTPException(422, "Currencies must be three-letter codes.")
0079 |     if payload.support_email and (
0080 |         "@" not in payload.support_email or "\n" in payload.support_email
0081 |     ):
0082 |         raise HTTPException(422, "Enter a valid support email.")
0083 |     store = FirebaseGateway(request)
0084 |     values = {**payload.model_dump(mode="json"), "allowed_currencies": currencies}
0085 |     await asyncio.to_thread(
0086 |         store.db.collection("configuration").document("business").set, values
0087 |     )
0088 |     from .workspace import account_event
0089 |
0090 |     await account_event(store, user.id, "BUSINESS_SETTINGS_UPDATED", user.id)
0091 |     return values
0092 |
0093 |
0094 | # Save the owner's editable draft information after checking the claim stage.
0095 | @router.put("/claims/{reference}/information")
0096 | async def information(
0097 |     reference: str,
0098 |     payload: ClaimInformation,
0099 |     request: Request,
0100 |     user: CurrentUser = Depends(get_current_user),
0101 | ):
0102 |     store = FirebaseGateway(request)
0103 |     claim = await accessible_claim(store, reference)
0104 |     if user.profile.role != "client" or claim.get("client_id") != user.id:
0105 |         raise HTTPException(403, "Only the claim owner can update draft information.")
0106 |     if payload.treatment_date and payload.treatment_date > date.today():
0107 |         raise HTTPException(422, "The treatment date cannot be in the future.")
0108 |     ref = store.db.collection("claims").document(claim["id"])
0109 |
0110 |     # Recheck the draft stage and save the entered claim details together.
0111 |     @firestore.transactional
0112 |     def save(transaction):
0113 |         current = ref.get(transaction=transaction).to_dict()
0114 |         if current.get("status") not in {
0115 |             "UPLOADED",
0116 |             "PROCESSING_FAILED",
0117 |         } or current.get("needs_reconfirmation"):
0118 |             raise HTTPException(
0119 |                 409, "Submitted claim information cannot be changed as a draft."
0120 |             )
0121 |         transaction.update(
0122 |             ref, {"information": payload.model_dump(mode="json"), "updated_at": now()}
0123 |         )
0124 |
0125 |     await asyncio.to_thread(save, store.db.transaction())
0126 |     return {"message": "Draft information saved."}
0127 |
0128 |
0129 | # The explanation accepted when the client challenges an eligible rejection.
0130 | class Appeal(BaseModel):
0131 |     reason: str = Field(min_length=10, max_length=2000)
0132 |
0133 |
0134 | # Reopen an eligible rejected claim within the configured appeal limit.
0135 | @router.post("/claims/{reference}/appeal")
0136 | async def appeal(
0137 |     reference: str,
0138 |     payload: Appeal,
0139 |     request: Request,
0140 |     user: CurrentUser = Depends(get_current_user),
0141 | ):
0142 |     store = FirebaseGateway(request)
0143 |     claim = await accessible_claim(store, reference)
0144 |     if user.profile.role != "client" or claim.get("client_id") != user.id:
0145 |         raise HTTPException(403, "Only the claim owner can request an appeal.")
0146 |     policy = await business_settings(store)
0147 |     ref = store.db.collection("claims").document(claim["id"])
0148 |
0149 |     # Check appeal eligibility and save the reopened claim and its appeal record together.
0150 |     @firestore.transactional
0151 |     def submit(transaction):
0152 |         current = ref.get(transaction=transaction).to_dict()
0153 |         if (
0154 |             current["status"] != "REJECTED"
0155 |             or current.get("appeal_count", 0) >= policy["maximum_appeals"]
0156 |         ):
0157 |             raise HTTPException(409, "An appeal is not available for this claim.")
0158 |         row = store.db.collection("claim_appeals").document()
0159 |         transaction.set(
0160 |             row,
0161 |             {
0162 |                 "id": row.id,
0163 |                 "claim_id": claim["id"],
0164 |                 "reason": payload.reason.strip(),
0165 |                 "previous_decision": current.get("decision_notes"),
0166 |                 "created_at": now(),
0167 |                 "created_by": user.id,
0168 |             },
0169 |         )
0170 |         transaction.update(
0171 |             ref,
0172 |             {
0173 |                 "status": "REVIEW_REQUIRED",
0174 |                 "assigned_to": None,
0175 |                 "verified_by": None,
0176 |                 "verified_at": None,
0177 |                 "decision_notes": None,
0178 |                 "approved_amount": None,
0179 |                 "appeal_count": current.get("appeal_count", 0) + 1,
0180 |                 "updated_at": now(),
0181 |             },
0182 |         )
0183 |         write_event(
0184 |             store.db,
0185 |             transaction,
0186 |             current,
0187 |             user.id,
0188 |             "APPEAL_SUBMITTED",
0189 |             {"reason": payload.reason.strip()},
0190 |         )
0191 |
0192 |     await asyncio.to_thread(submit, store.db.transaction())
0193 |     return {"message": "Appeal submitted to the review queue."}
0194 |
0195 |
0196 | # Return an allowed source document for review without making it public.
0197 | @router.get("/claims/{reference}/documents/{identifier}/preview")
0198 | async def preview(
0199 |     reference: str,
0200 |     identifier: str,
0201 |     request: Request,
0202 |     page: int = Query(default=1, ge=1, le=100),
0203 |     user: CurrentUser = Depends(get_current_user),
0204 | ):
0205 |     if user.profile.role == "finance":
0206 |         raise HTTPException(403, "Medical document access requires review permission.")
0207 |     store = FirebaseGateway(request)
0208 |     claim = await accessible_claim(store, reference)
0209 |     rows = await store.records(
0210 |         "GET",
0211 |         "claim_documents",
0212 |         params={"claim_id": f"eq.{claim['id']}", "id": f"eq.{identifier}"},
0213 |     )
0214 |     if not rows:
0215 |         raise HTTPException(404, "Document not found.")
0216 |     row = rows[0]
0217 |     content = await store.download(row["storage_path"])
0218 |
0219 |     # Build the requested document or receipt response after the access checks.
0220 |     def render():
0221 |         if row["mime_type"] == "application/pdf":
0222 |             import pymupdf
0223 |
0224 |             with pymupdf.open(stream=content, filetype="pdf") as document:
0225 |                 if document.needs_pass or page > len(document):
0226 |                     raise HTTPException(
0227 |                         422,
0228 |                         "This page is unavailable or the document is password protected.",
0229 |                     )
0230 |                 return (
0231 |                     document[page - 1]
0232 |                     .get_pixmap(matrix=pymupdf.Matrix(1.5, 1.5), alpha=False)
0233 |                     .tobytes("png"),
0234 |                     "image/png",
0235 |                     len(document),
0236 |                 )
0237 |         if row["mime_type"].startswith("image/"):
0238 |             from PIL import Image
0239 |
0240 |             with Image.open(BytesIO(content)) as image:
0241 |                 image.thumbnail((2048, 2048))
0242 |                 output = BytesIO()
0243 |                 image.convert("RGB").save(output, format="PNG")
0244 |                 return output.getvalue(), "image/png", 1
0245 |         from docx import Document
0246 |
0247 |         document = Document(BytesIO(content))
0248 |         text = "\n".join(
0249 |             [p.text for p in document.paragraphs]
0250 |             + [
0251 |                 " | ".join(c.text for c in row.cells)
0252 |                 for table in document.tables
0253 |                 for row in table.rows
0254 |             ]
0255 |         )
0256 |         return text.encode(), "text/plain; charset=utf-8", 1
0257 |
0258 |     data, mime, pages = await asyncio.to_thread(render)
0259 |     return Response(
0260 |         data,
0261 |         media_type=mime,
0262 |         headers={
0263 |             "Cache-Control": "private, no-store",
0264 |             "X-Document-Pages": str(pages),
0265 |             "X-Content-Type-Options": "nosniff",
0266 |         },
0267 |     )
0268 |
0269 |
0270 | # Create a receipt from the saved claim information.
0271 | @router.get("/claims/{reference}/receipt")
0272 | async def receipt(
0273 |     reference: str, request: Request, user: CurrentUser = Depends(get_current_user)
0274 | ):
0275 |     store = FirebaseGateway(request)
0276 |     claim = await accessible_claim(store, reference)
0277 |     if claim["status"] in {"UPLOADED", "PROCESSING", "PROCESSING_FAILED"}:
0278 |         raise HTTPException(409, "A receipt is available after submission.")
0279 |
0280 |     # Render the claim receipt using the saved claim values.
0281 |     def create():
0282 |         import pymupdf
0283 |
0284 |         document = pymupdf.open()
0285 |         page = document.new_page()
0286 |         lines = [
0287 |             "ClaimLens",
0288 |             "Claim submission receipt",
0289 |             "",
0290 |             f"Reference: {claim['reference']}",
0291 |             f"Patient: {claim.get('patient_name', '')}",
0292 |             f"Provider: {claim.get('provider_name', '')}",
0293 |             f"Claimed: {claim.get('currency', 'MUR')} {claim.get('claimed_amount', '')}",
0294 |             f"Status: {claim['status'].replace('_', ' ')}",
0295 |             f"Submitted: {claim.get('submitted_at', claim['created_at'])[:10]}",
0296 |             "",
0297 |             "This receipt confirms submission. It is not an approval or a promise of payment.",
0298 |         ]
0299 |         page.insert_textbox(
0300 |             pymupdf.Rect(45, 45, 550, 780), "\n".join(lines), fontsize=12
0301 |         )
0302 |         result = document.tobytes()
0303 |         document.close()
0304 |         return result
0305 |
0306 |     data = await asyncio.to_thread(create)
0307 |     return Response(
0308 |         data,
0309 |         media_type="application/pdf",
0310 |         headers={
0311 |             "Content-Disposition": f'attachment; filename="{reference}-receipt.pdf"',
0312 |             "Cache-Control": "private, no-store",
0313 |         },
0314 |     )
0315 |
0316 |
0317 | # Return the claim receipt as a file that the mobile app can display.
0318 | @router.get("/claims/{reference}/receipt/preview")
0319 | async def receipt_preview(
0320 |     reference: str, request: Request, user: CurrentUser = Depends(get_current_user)
0321 | ):
0322 |     pdf = await receipt(reference, request, user)
0323 |
0324 |     # Build the requested document or receipt response after the access checks.
0325 |     def render():
0326 |         import pymupdf
0327 |
0328 |         with pymupdf.open(stream=pdf.body, filetype="pdf") as document:
0329 |             return (
0330 |                 document[0]
0331 |                 .get_pixmap(matrix=pymupdf.Matrix(1.5, 1.5), alpha=False)
0332 |                 .tobytes("png")
0333 |             )
0334 |
0335 |     return Response(
0336 |         await asyncio.to_thread(render),
0337 |         media_type="image/png",
0338 |         headers={"X-Document-Pages": "1", "Cache-Control": "private, no-store"},
0339 |     )
```

## services/api/app/routers/claims.py

463 lines. SHA-256: `b51b2f7535f65c5aebac43fb93c7154109cfc54cbb7011b117ac12b5f20f2c24`.

Symbols: `summary`: L55–L56; `valid_signature`: L60–L81; `accessible_claim`: L85–L93; `list_claims`: L98–L139; `dashboard`: L144–L175; `create_claim`: L180–L288; `delete_draft`: L293–L316; `get_claim`: L321–L376; `process`: L381–L417; `finish_processing`: L421–L440; `confirm_claim`: L445–L463

```python
0001 | # File purpose: Handles claim lists, dashboard totals, document uploads, processing requests, and confirmation.
0002 |
0003 | from __future__ import annotations
0004 |
0005 | import re
0006 | import asyncio
0007 | import uuid
0008 | import zipfile
0009 | import hashlib
0010 | from collections import Counter
0011 | from io import BytesIO
0012 | from pathlib import Path
0013 | from typing import Any, Annotated
0014 | from typing import Literal
0015 |
0016 | from fastapi import (
0017 |     APIRouter,
0018 |     BackgroundTasks,
0019 |     Depends,
0020 |     File,
0021 |     HTTPException,
0022 |     Query,
0023 |     Request,
0024 |     UploadFile,
0025 |     Header,
0026 |     Form,
0027 | )
0028 |
0029 | from ..processing import process_claim
0030 | from ..schemas import (
0031 |     ClaimDetails,
0032 |     ClaimDocument,
0033 |     ClaimSummary,
0034 |     ConfirmClaimRequest,
0035 |     DashboardSummary,
0036 |     ExtractedField,
0037 |     ProcessResult,
0038 | )
0039 | from ..security import CurrentUser, get_current_user
0040 | from ..firebase import FirebaseGateway
0041 | from ..workflow import workflow_details
0042 |
0043 |
0044 | router = APIRouter(prefix="/claims", tags=["claims"])
0045 | ALLOWED_MIME_TYPES = {
0046 |     "application/pdf": ".pdf",
0047 |     "image/jpeg": ".jpg",
0048 |     "image/png": ".png",
0049 |     "application/vnd.openxmlformats-officedocument.wordprocessingml.document": ".docx",
0050 | }
0051 | CLAIM_SELECT = "id,reference,patient_name,provider_name,claimed_amount,currency,status,warning_count,created_at,assigned_to"
0052 |
0053 |
0054 | # Select the claim fields returned in list and dashboard responses.
0055 | def summary(row: dict[str, Any]) -> ClaimSummary:
0056 |     return ClaimSummary(**{key: row.get(key) for key in CLAIM_SELECT.split(",")})
0057 |
0058 |
0059 | # Check that the file's real format agrees with its declared type.
0060 | def valid_signature(content: bytes, mime_type: str) -> bool:
0061 |     if mime_type == "application/pdf":
0062 |         return content.startswith(b"%PDF-")
0063 |     if mime_type == "image/png":
0064 |         return content.startswith(b"\x89PNG\r\n\x1a\n")
0065 |     if mime_type == "image/jpeg":
0066 |         return content.startswith(b"\xff\xd8\xff")
0067 |     if (
0068 |         mime_type
0069 |         == "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
0070 |     ):
0071 |         try:
0072 |             with zipfile.ZipFile(BytesIO(content)) as archive:
0073 |                 items = archive.infolist()
0074 |                 return (
0075 |                     len(items) <= 1024
0076 |                     and sum(item.file_size for item in items) <= 50 * 1024 * 1024
0077 |                     and "word/document.xml" in archive.namelist()
0078 |                 )
0079 |         except zipfile.BadZipFile:
0080 |             return False
0081 |     return False
0082 |
0083 |
0084 | # Load a claim by reference and hide it if this user is not allowed to access it.
0085 | async def accessible_claim(gateway: FirebaseGateway, reference: str) -> dict[str, Any]:
0086 |     rows = await gateway.records(
0087 |         "GET",
0088 |         "claims",
0089 |         params={"reference": f"eq.{reference}", "limit": "1"},
0090 |     )
0091 |     if not rows:
0092 |         raise HTTPException(status_code=404, detail="Claim not found.")
0093 |     return rows[0]
0094 |
0095 |
0096 | # Return claims visible to this user, with the requested search and status filters.
0097 | @router.get("", response_model=list[ClaimSummary])
0098 | async def list_claims(
0099 |     request: Request,
0100 |     status: str | None = Query(default=None),
0101 |     search: str | None = Query(default=None, max_length=100),
0102 |     scope: Literal["all", "mine", "unassigned"] = "all",
0103 |     view: Literal["all", "review"] = "all",
0104 |     limit: int = Query(default=50, ge=1, le=200),
0105 |     user: CurrentUser = Depends(get_current_user),
0106 | ) -> list[ClaimSummary]:
0107 |     gateway = FirebaseGateway(request)
0108 |     params: dict[str, str] = {"order": "created_at.desc"}
0109 |     if status:
0110 |         params["status"] = f"eq.{status.upper()}"
0111 |     if search and search.strip():
0112 |         safe = re.sub(r"[^\w\s-]", "", search.strip())
0113 |         if safe:
0114 |             params["or"] = (
0115 |                 f"(reference.ilike.*{safe}*,patient_name.ilike.*{safe}*,provider_name.ilike.*{safe}*)"
0116 |             )
0117 |     rows = await gateway.records("GET", "claims", params=params)
0118 |     if scope == "mine" and user.profile.role != "client":
0119 |         rows = [r for r in rows if r.get("assigned_to") == user.id]
0120 |     if scope == "unassigned":
0121 |         rows = [
0122 |             r
0123 |             for r in rows
0124 |             if not r.get("assigned_to")
0125 |             and r["status"] in {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"}
0126 |         ]
0127 |     if view == "review":
0128 |         rows = [
0129 |             r
0130 |             for r in rows
0131 |             if r["status"]
0132 |             in {
0133 |                 "REVIEW_REQUIRED",
0134 |                 "INFORMATION_RECEIVED",
0135 |                 "INFORMATION_REQUIRED",
0136 |                 "VERIFIED",
0137 |             }
0138 |         ]
0139 |     return [summary(row) for row in rows[:limit]]
0140 |
0141 |
0142 | # Calculate the dashboard totals and recent claims visible to this user.
0143 | @router.get("/dashboard", response_model=DashboardSummary)
0144 | async def dashboard(
0145 |     request: Request,
0146 |     user: CurrentUser = Depends(get_current_user),
0147 | ) -> DashboardSummary:
0148 |     gateway = FirebaseGateway(request)
0149 |     params: dict[str, str] = {"order": "created_at.desc"}
0150 |     rows = await gateway.records("GET", "claims", params=params)
0151 |     counts = Counter(row["status"] for row in rows)
0152 |     action_statuses = {
0153 |         "client": {"UPLOADED", "INFORMATION_REQUIRED", "PROCESSING_FAILED"},
0154 |         "claims_officer": {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"},
0155 |         "supervisor": {"VERIFIED", "REVIEW_REQUIRED", "INFORMATION_RECEIVED"},
0156 |         "administrator": {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"},
0157 |         "finance": {"APPROVED", "PAYMENT_PENDING"},
0158 |     }.get(user.profile.role, set())
0159 |     return DashboardSummary(
0160 |         action_required_claims=[
0161 |             summary(row) for row in rows if row["status"] in action_statuses
0162 |         ][:5],
0163 |         unassigned=sum(
0164 |             not row.get("assigned_to")
0165 |             and row["status"] in {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"}
0166 |             for row in rows
0167 |         ),
0168 |         by_status=dict(counts),
0169 |         total_claims=len(rows),
0170 |         processing=counts["PROCESSING"],
0171 |         review_required=counts["REVIEW_REQUIRED"],
0172 |         verified=counts["VERIFIED"],
0173 |         processing_failed=counts["PROCESSING_FAILED"],
0174 |         recent_claims=[summary(row) for row in rows[:5]],
0175 |     )
0176 |
0177 |
0178 | # Validate uploaded files and create the draft and its document records.
0179 | @router.post("", response_model=ClaimDetails, status_code=201)
0180 | async def create_claim(
0181 |     request: Request,
0182 |     files: list[UploadFile] = File(...),
0183 |     idempotency_key: str | None = Header(default=None, min_length=16, max_length=100),
0184 |     user: CurrentUser = Depends(get_current_user),
0185 |     information: Annotated[str | None, Form()] = None,
0186 | ) -> ClaimDetails:
0187 |     from datetime import date
0188 |     from pydantic import ValidationError
0189 |     from .claim_tools import ClaimInformation, information as save_information
0190 |
0191 |     gateway = FirebaseGateway(request)
0192 |     settings = gateway.settings
0193 |     # Check optional claim details before creating any records or saving files.
0194 |     try:
0195 |         details = ClaimInformation.model_validate_json(information) if information is not None else ClaimInformation()
0196 |     except ValidationError:
0197 |         raise HTTPException(422, "Check the member, policy, date and notes fields.")
0198 |     if details.treatment_date and details.treatment_date > date.today():
0199 |         raise HTTPException(422, "The treatment date cannot be in the future.")
0200 |     if not files or len(files) > settings.max_claim_documents:
0201 |         raise HTTPException(
0202 |             status_code=422,
0203 |             detail=f"Upload between 1 and {settings.max_claim_documents} documents.",
0204 |         )
0205 |     prepared: list[tuple[UploadFile, bytes]] = []
0206 |     for upload in files:
0207 |         content = await upload.read(settings.max_file_bytes + 1)
0208 |         if upload.content_type not in ALLOWED_MIME_TYPES:
0209 |             raise HTTPException(
0210 |                 status_code=422,
0211 |                 detail=f"{upload.filename or 'Document'} is not a PDF, PNG, JPEG, or DOCX file.",
0212 |             )
0213 |         if not content or len(content) > settings.max_file_bytes:
0214 |             raise HTTPException(
0215 |                 status_code=422,
0216 |                 detail=f"{upload.filename or 'Document'} must be smaller than {settings.max_file_bytes // (1024 * 1024)} MB.",
0217 |             )
0218 |         if not valid_signature(content, upload.content_type):
0219 |             raise HTTPException(
0220 |                 status_code=422,
0221 |                 detail=f"{upload.filename or 'Document'} does not match its reported file type.",
0222 |             )
0223 |         prepared.append((upload, content))
0224 |
0225 |     rows = await gateway.records(
0226 |         "POST",
0227 |         "claims",
0228 |         json={
0229 |             "created_by": user.id,
0230 |             "client_id": user.id,
0231 |             "patient_name": "",
0232 |             "provider_name": "",
0233 |             "currency": "MUR",
0234 |             "status": "UPLOADED",
0235 |             "request_key": idempotency_key,
0236 |             "upload_complete": False,
0237 |             "information": details.model_dump(mode="json"),
0238 |         },
0239 |     )
0240 |     claim = rows[0]
0241 |     if claim.pop("_reused", False):
0242 |         if not claim.get("upload_complete"):
0243 |             raise HTTPException(
0244 |                 409,
0245 |                 "This upload is already being saved. Check your drafts before trying again.",
0246 |             )
0247 |         # Keep retry edits without creating another claim or uploading the files again.
0248 |         if information is not None and claim.get("information") != details.model_dump(mode="json"):
0249 |             await save_information(claim["reference"], details, request, user)
0250 |         return await get_claim(claim["reference"], request, user)
0251 |     documents: list[dict[str, Any]] = []
0252 |     uploaded_paths: list[str] = []
0253 |     try:
0254 |         for upload, content in prepared:
0255 |             original = Path(
0256 |                 upload.filename or f"document{ALLOWED_MIME_TYPES[upload.content_type]}"
0257 |             ).name
0258 |             safe_name = re.sub(r"[^A-Za-z0-9._-]", "_", original)[:160]
0259 |             storage_path = f"{user.id}/{claim['id']}/{uuid.uuid4().hex}-{safe_name}"
0260 |             await gateway.upload(storage_path, content, upload.content_type)
0261 |             uploaded_paths.append(storage_path)
0262 |             documents.append({
0263 |                     "claim_id": claim["id"],
0264 |                     "uploaded_by": user.id,
0265 |                     "document_type": "UNKNOWN",
0266 |                     "original_name": original,
0267 |                     "storage_path": storage_path,
0268 |                     "mime_type": upload.content_type,
0269 |                     "size_bytes": len(content),
0270 |                     "content_sha256": hashlib.sha256(content).hexdigest(),
0271 |                 })
0272 |         # Publish document records, audit events, and completion in one transaction.
0273 |         documents = await gateway.complete_upload(claim["id"], documents)
0274 |     except Exception:
0275 |         try:
0276 |             await gateway.delete_objects(uploaded_paths)
0277 |             await gateway.records(
0278 |                 "DELETE", "claims", params={"id": f"eq.{claim['id']}"}
0279 |             )
0280 |         except Exception:
0281 |             pass
0282 |         raise
0283 |     return ClaimDetails(
0284 |         **summary(claim).model_dump(),
0285 |         documents=[ClaimDocument(**document, fields=[]) for document in documents],
0286 |         audit_events=[],
0287 |         information=claim.get("information") or {},
0288 |     )
0289 |
0290 |
0291 | # Remove an allowed draft after reserving it against competing changes.
0292 | @router.delete("/{reference}")
0293 | async def delete_draft(
0294 |     reference: str, request: Request, user: CurrentUser = Depends(get_current_user)
0295 | ):
0296 |     gateway = FirebaseGateway(request)
0297 |     claim = await accessible_claim(gateway, reference)
0298 |     if (
0299 |         user.profile.role != "client"
0300 |         or claim.get("client_id") != user.id
0301 |         or claim["status"] not in {"UPLOADED", "PROCESSING_FAILED"}
0302 |         or claim.get("submitted_at")
0303 |         or claim.get("needs_reconfirmation")
0304 |     ):
0305 |         raise HTTPException(403, "Only your unsubmitted drafts can be deleted.")
0306 |     documents = await gateway.records(
0307 |         "GET", "claim_documents", params={"claim_id": f"eq.{claim['id']}"}
0308 |     )
0309 |     old_status = await gateway.reserve_draft_deletion(claim['id'])
0310 |     try:
0311 |         await gateway.delete_objects([d["storage_path"] for d in documents])
0312 |         await gateway.records("DELETE", "claims", service=True, params={"id": f"eq.{claim['id']}"})
0313 |     except Exception:
0314 |         await asyncio.to_thread(gateway.db.collection('claims').document(claim['id']).update, {'status': old_status})
0315 |         raise
0316 |     return {"message": "Draft and its documents deleted."}
0317 |
0318 |
0319 | # Return the allowed claim with its documents, extracted fields, and workflow details.
0320 | @router.get("/{reference}", response_model=ClaimDetails)
0321 | async def get_claim(
0322 |     reference: str,
0323 |     request: Request,
0324 |     user: CurrentUser = Depends(get_current_user),
0325 | ) -> ClaimDetails:
0326 |     gateway = FirebaseGateway(request)
0327 |     claim = await accessible_claim(gateway, reference)
0328 |     documents = await gateway.records(
0329 |         "GET",
0330 |         "claim_documents",
0331 |         params={"claim_id": f"eq.{claim['id']}", "order": "created_at.asc"},
0332 |     )
0333 |     fields = await gateway.records(
0334 |         "GET",
0335 |         "claim_extracted_fields",
0336 |         params={"claim_id": f"eq.{claim['id']}", "order": "created_at.asc"},
0337 |     )
0338 |     audit = await gateway.records(
0339 |         "GET",
0340 |         "audit_events",
0341 |         params={
0342 |             "claim_id": f"eq.{claim['id']}",
0343 |             "order": "created_at.desc",
0344 |             "limit": "100",
0345 |         },
0346 |     )
0347 |     grouped: dict[str, list[ExtractedField]] = {}
0348 |     for field in fields:
0349 |         grouped.setdefault(field.get("document_id") or "", []).append(
0350 |             ExtractedField(**field)
0351 |         )
0352 |     response_documents = []
0353 |     if user.profile.role == "finance":
0354 |         documents = []
0355 |         audit = [
0356 |             event
0357 |             for event in audit
0358 |             if event.get("event_type")
0359 |             in {"CLAIM_APPROVED", "CLAIM_PAYMENT_PENDING", "CLAIM_PAID"}
0360 |         ]
0361 |     for document in documents:
0362 |         signed_url = await gateway.signed_url(document["storage_path"])
0363 |         response_documents.append(
0364 |             ClaimDocument(
0365 |                 **document,
0366 |                 signed_url=signed_url,
0367 |                 fields=grouped.get(document["id"], []),
0368 |             )
0369 |         )
0370 |     return ClaimDetails(
0371 |         **summary(claim).model_dump(),
0372 |         documents=response_documents,
0373 |         audit_events=audit,
0374 |         **(await workflow_details(gateway, claim)),
0375 |         information=claim.get("information") or {},
0376 |     )
0377 |
0378 |
0379 | # Reserve the claim and queue its document reading job.
0380 | @router.post("/{reference}/process", response_model=ProcessResult)
0381 | async def process(
0382 |     reference: str,
0383 |     request: Request,
0384 |     background_tasks: BackgroundTasks,
0385 |     background: bool = False,
0386 |     user: CurrentUser = Depends(get_current_user),
0387 | ) -> ProcessResult:
0388 |     gateway = FirebaseGateway(request)
0389 |     claim = await accessible_claim(gateway, reference)
0390 |     if claim["status"] not in {"UPLOADED", "PROCESSING_FAILED"}:
0391 |         raise HTTPException(
0392 |             status_code=409, detail="This claim is not available for processing."
0393 |         )
0394 |     await gateway.acquire_processing(claim["id"])
0395 |     if background:
0396 |         from ..jobs import enqueue
0397 |
0398 |         try:
0399 |             await enqueue(gateway, claim, user.id)
0400 |         except Exception:
0401 |             await gateway.records(
0402 |                 "PATCH",
0403 |                 "claims",
0404 |                 service=True,
0405 |                 params={"id": f"eq.{claim['id']}"},
0406 |                 json={"status": "PROCESSING_FAILED"},
0407 |             )
0408 |             raise HTTPException(
0409 |                 503, "The processing queue is unavailable. Please retry."
0410 |             )
0411 |         return ProcessResult(
0412 |             claim_reference=reference,
0413 |             status="PROCESSING",
0414 |             document_count=0,
0415 |             extracted_field_count=0,
0416 |         )
0417 |     return await finish_processing(gateway, claim, user.id)
0418 |
0419 |
0420 | # Complete OCR work and update the claim after its saved processing job runs.
0421 | async def finish_processing(gateway, claim, actor_id):
0422 |     try:
0423 |         return await process_claim(
0424 |             gateway,
0425 |             claim,
0426 |             actor_id,
0427 |             return_status="INFORMATION_RECEIVED"
0428 |             if claim.get("needs_reconfirmation")
0429 |             else "UPLOADED",
0430 |         )
0431 |     except Exception:
0432 |         # A failure before the processing job is created must release the claim.
0433 |         await gateway.records(
0434 |             "PATCH",
0435 |             "claims",
0436 |             service=True,
0437 |             params={"id": f"eq.{claim['id']}"},
0438 |             json={"status": "PROCESSING_FAILED"},
0439 |         )
0440 |         raise
0441 |
0442 |
0443 | # Validate the client's chosen documents and fields, then submit the confirmed claim.
0444 | @router.post("/{reference}/confirm")
0445 | async def confirm_claim(
0446 |     reference: str,
0447 |     payload: ConfirmClaimRequest,
0448 |     request: Request,
0449 |     user: CurrentUser = Depends(get_current_user),
0450 | ) -> dict[str, str]:
0451 |     gateway = FirebaseGateway(request)
0452 |     claim = await accessible_claim(gateway, reference)
0453 |     if (
0454 |         user.profile.role != "client"
0455 |         or claim.get("client_id") != user.id
0456 |         or claim.get('status') not in {'UPLOADED', 'PROCESSING_FAILED'}
0457 |         or claim.get('needs_reconfirmation')
0458 |         or claim.get('submitted_at')
0459 |     ):
0460 |         raise HTTPException(
0461 |             status_code=403, detail="Only the claim owner can confirm this draft."
0462 |         )
0463 |     return {"status": await gateway.confirm(claim["id"], payload)}
```

## services/api/app/routers/profile.py

122 lines. SHA-256: `a879032f396d664b1eb69c6e5f7ae8fe426cbd1de873a2f14324c32b917ee49c`.

Symbols: `profile`: L20–L21; `ProfileEdit`: L25–L29; `edit_profile`: L34–L52; `PasswordEdit`: L56–L58; `UnlockRequest`: L62–L63; `unlock`: L68–L82; `change_password`: L87–L122

```python
0001 | # File purpose: Handles the current user's profile, app unlock, and password changes.
0002 |
0003 | import asyncio
0004 | from typing import Literal
0005 | from fastapi import APIRouter, Depends, Request
0006 | from firebase_admin import auth
0007 | from pydantic import BaseModel, Field
0008 |
0009 | from ..schemas import Profile
0010 | from ..security import CurrentUser, get_current_user
0011 | from ..firebase import FirebaseGateway
0012 | from .auth import firebase_request, session
0013 |
0014 |
0015 | router = APIRouter(tags=["profile"])
0016 |
0017 |
0018 | # Return the saved profile for the requested or signed-in user.
0019 | @router.get("/profile", response_model=Profile)
0020 | async def profile(user: CurrentUser = Depends(get_current_user)) -> Profile:
0021 |     return user.profile
0022 |
0023 |
0024 | # Profile and preference values the signed-in user may change.
0025 | class ProfileEdit(BaseModel):
0026 |     display_name: str = Field(min_length=2, max_length=120)
0027 |     phone: str = Field(default="", max_length=32)
0028 |     theme: Literal["system", "light", "dark"] = "system"
0029 |     notifications_enabled: bool = True
0030 |
0031 |
0032 | # Save allowed changes to the signed-in user's profile and preferences.
0033 | @router.put("/profile", response_model=Profile)
0034 | async def edit_profile(
0035 |     payload: ProfileEdit,
0036 |     request: Request,
0037 |     user: CurrentUser = Depends(get_current_user),
0038 | ):
0039 |     store = FirebaseGateway(request)
0040 |     update = payload.model_dump()
0041 |     update["display_name"] = payload.display_name.strip()
0042 |     if len(update["display_name"]) < 2:
0043 |         from fastapi import HTTPException
0044 |
0045 |         raise HTTPException(422, "Enter a valid display name.")
0046 |     await asyncio.to_thread(
0047 |         auth.update_user, user.id, display_name=update["display_name"], app=store.app
0048 |     )
0049 |     await asyncio.to_thread(
0050 |         store.db.collection("profiles").document(user.id).update, update
0051 |     )
0052 |     return {**user.profile.model_dump(), **update}
0053 |
0054 |
0055 | # The current and replacement passwords needed for a user password change.
0056 | class PasswordEdit(BaseModel):
0057 |     current_password: str = Field(min_length=1, max_length=128)
0058 |     new_password: str = Field(min_length=12, max_length=128)
0059 |
0060 |
0061 | # The password checked before unlocking the staff workspace.
0062 | class UnlockRequest(BaseModel):
0063 |     password: str = Field(min_length=1, max_length=128)
0064 |
0065 |
0066 | # Verify the account password before unlocking the app workspace.
0067 | @router.post("/profile/unlock")
0068 | async def unlock(
0069 |     payload: UnlockRequest,
0070 |     request: Request,
0071 |     user: CurrentUser = Depends(get_current_user),
0072 | ):
0073 |     from fastapi import HTTPException
0074 |
0075 |     verified = await firebase_request(
0076 |         request,
0077 |         "signInWithPassword",
0078 |         {"email": user.email, "password": payload.password, "returnSecureToken": True},
0079 |     )
0080 |     if verified.get("localId") != user.id:
0081 |         raise HTTPException(403, "Please sign in again.")
0082 |     return {"message": "Session unlocked."}
0083 |
0084 |
0085 | # Verify the old password, set the new one, and return replacement session tokens.
0086 | @router.post("/profile/password")
0087 | async def change_password(
0088 |     payload: PasswordEdit,
0089 |     request: Request,
0090 |     user: CurrentUser = Depends(get_current_user),
0091 | ):
0092 |     if payload.current_password == payload.new_password:
0093 |         from fastapi import HTTPException
0094 |
0095 |         raise HTTPException(
0096 |             422, "Choose a new password different from your current password."
0097 |         )
0098 |     verified = await firebase_request(
0099 |         request,
0100 |         "signInWithPassword",
0101 |         {
0102 |             "email": user.email,
0103 |             "password": payload.current_password,
0104 |             "returnSecureToken": True,
0105 |         },
0106 |     )
0107 |     result = await firebase_request(
0108 |         request,
0109 |         "update",
0110 |         {
0111 |             "idToken": verified["idToken"],
0112 |             "password": payload.new_password,
0113 |             "returnSecureToken": True,
0114 |         },
0115 |     )
0116 |     result["localId"] = user.id
0117 |     store = FirebaseGateway(request)
0118 |     await asyncio.to_thread(
0119 |         store.db.collection("profiles").document(user.id).update,
0120 |         {"must_change_password": False},
0121 |     )
0122 |     return await session(request, result)
```

## services/api/app/routers/workspace.py

625 lines. SHA-256: `fd602a046a886092d66f6602fe8450d2edfcdab7360e1dc7fe2cbcf4604fef21`.

Symbols: `staff`: L37–L39; `administrator`: L43–L45; `officers`: L50–L68; `claim_action`: L73–L83; `information_response`: L88–L234; `finish_information_processing`: L238–L245; `notifications`: L250–L265; `read_notice`: L270–L284; `audit`: L289–L318; `analytics`: L323–L363; `UserCreate`: L367–L381; `UserEdit`: L385–L400; `users`: L405–L417; `create_user`: L422–L455; `account_event`: L459–L470; `change_user`: L474–L528; `edit_user`: L533–L542; `delete_user`: L547–L557; `user_reset`: L562–L575; `AdminPassword`: L579–L581; `set_user_password`: L586–L625; `load`: L55–L66; `load`: L256–L263; `mark`: L276–L281; `load`: L298–L316; `valid_permissions`: L376–L381; `valid_name`: L397–L400; `change`: L479–L526; `submit`: L147–L208

```python
0001 | # File purpose: Handles staff claim actions, information requests, notifications, reports, and administrator account tasks.
0002 |
0003 | import asyncio
0004 | from collections import Counter, defaultdict
0005 | from datetime import date
0006 | from decimal import Decimal
0007 | from pathlib import Path
0008 | from typing import Literal
0009 | import re
0010 | import uuid
0011 |
0012 | from fastapi import (
0013 |     APIRouter,
0014 |     BackgroundTasks,
0015 |     Depends,
0016 |     File,
0017 |     Form,
0018 |     HTTPException,
0019 |     Request,
0020 |     UploadFile,
0021 | )
0022 | from firebase_admin import auth, firestore
0023 | from google.cloud.firestore_v1.base_query import FieldFilter
0024 | from pydantic import BaseModel, Field, field_validator
0025 |
0026 | from ..firebase import FirebaseGateway, now
0027 | from ..schemas import SignupRequest
0028 | from ..permissions import PERMISSIONS, require
0029 | from ..security import CurrentUser, get_current_user
0030 | from ..workflow import WorkflowInput, apply_action, write_event, STAFF
0031 | from .claims import accessible_claim, valid_signature, ALLOWED_MIME_TYPES
0032 |
0033 | router = APIRouter(tags=["workspace"])
0034 |
0035 |
0036 | # Require an allowed staff role for this workspace operation.
0037 | def staff(user):
0038 |     if user.profile.role not in STAFF:
0039 |         raise HTTPException(403, "Staff permission required.")
0040 |
0041 |
0042 | # Require administrator access before changing managed accounts or settings.
0043 | def administrator(user):
0044 |     if user.profile.role != "administrator":
0045 |         raise HTTPException(403, "Administrator permission required.")
0046 |
0047 |
0048 | # List active claims officers who can receive assignments.
0049 | @router.get("/workspace/officers")
0050 | async def officers(request: Request, user: CurrentUser = Depends(get_current_user)):
0051 |     staff(user)
0052 |     store = FirebaseGateway(request)
0053 |
0054 |     # Read the workspace records after applying this endpoint's access filters.
0055 |     def load():
0056 |         rows = [
0057 |             s.to_dict()
0058 |             for s in store.db.collection("profiles")
0059 |             .where(filter=FieldFilter("role", "==", "claims_officer"))
0060 |             .stream()
0061 |         ]
0062 |         return [
0063 |             {"id": r["id"], "display_name": r["display_name"]}
0064 |             for r in rows
0065 |             if r.get("status") == "active"
0066 |         ]
0067 |
0068 |     return await asyncio.to_thread(load)
0069 |
0070 |
0071 | # Check staff access and send the requested action through the shared claim workflow.
0072 | @router.post("/claims/{reference}/actions/{action}")
0073 | async def claim_action(
0074 |     reference: str,
0075 |     action: str,
0076 |     payload: WorkflowInput,
0077 |     request: Request,
0078 |     user: CurrentUser = Depends(get_current_user),
0079 | ):
0080 |     store = FirebaseGateway(request)
0081 |     claim = await accessible_claim(store, reference)
0082 |     updated = await apply_action(store, claim["id"], action, payload)
0083 |     return {"status": updated["status"], "message": "Claim updated successfully."}
0084 |
0085 |
0086 | # Validate the client's reply and any additional files for an open information request.
0087 | @router.post("/claims/{reference}/information/{request_id}/respond")
0088 | async def information_response(
0089 |     reference: str,
0090 |     request_id: str,
0091 |     request: Request,
0092 |     background_tasks: BackgroundTasks,
0093 |     background: bool = Form(default=False),
0094 |     response_text: str = Form(default="", max_length=4000),
0095 |     files: list[UploadFile] = File(default=[]),
0096 |     user: CurrentUser = Depends(get_current_user),
0097 | ):
0098 |     store = FirebaseGateway(request)
0099 |     claim = await accessible_claim(store, reference)
0100 |     if (
0101 |         user.profile.role != "client"
0102 |         or claim.get("client_id") != user.id
0103 |         or claim["status"] != "INFORMATION_REQUIRED"
0104 |     ):
0105 |         raise HTTPException(
0106 |             403, "Only the claim owner can respond to this information request."
0107 |         )
0108 |     if not response_text.strip() and not files:
0109 |         raise HTTPException(422, "Enter a response or attach supporting documents.")
0110 |     if len(files) > store.settings.max_claim_documents:
0111 |         raise HTTPException(422, "Too many documents in this response.")
0112 |     existing = await store.records(
0113 |         "GET", "claim_documents", params={"claim_id": f"eq.{claim['id']}"}
0114 |     )
0115 |     if len(existing) + len(files) > store.settings.max_claim_documents:
0116 |         raise HTTPException(422, "A claim can have at most ten documents.")
0117 |     prepared = []
0118 |     for upload in files:
0119 |         content = await upload.read(store.settings.max_file_bytes + 1)
0120 |         if (
0121 |             upload.content_type not in ALLOWED_MIME_TYPES
0122 |             or not content
0123 |             or len(content) > store.settings.max_file_bytes
0124 |             or not valid_signature(content, upload.content_type)
0125 |         ):
0126 |             raise HTTPException(
0127 |                 422, "Attach valid PDF, Word, PNG, or JPEG files under 10 MB."
0128 |             )
0129 |         name = re.sub(
0130 |             r"[^A-Za-z0-9._-]", "_", Path(upload.filename or "document").name
0131 |         )[:160]
0132 |         path = f"{user.id}/{claim['id']}/{uuid.uuid4().hex}-{name}"
0133 |         prepared.append((path, content, upload.content_type, name, str(uuid.uuid4())))
0134 |     uploaded = []
0135 |     committed = False
0136 |     try:
0137 |         for path, content, mime, _, _ in prepared:
0138 |             await store.upload(path, content, mime)
0139 |             uploaded.append(path)
0140 |         ref = store.db.collection("claims").document(claim["id"])
0141 |         info_ref = store.db.collection("claim_information_requests").document(
0142 |             request_id
0143 |         )
0144 |
0145 |         # Save the information reply and claim state together in the database transaction.
0146 |         @firestore.transactional
0147 |         def submit(transaction):
0148 |             current = ref.get(transaction=transaction).to_dict()
0149 |             info = info_ref.get(transaction=transaction)
0150 |             if (
0151 |                 not current
0152 |                 or current.get("client_id") != user.id
0153 |                 or current["status"] != "INFORMATION_REQUIRED"
0154 |                 or not info.exists
0155 |                 or info.to_dict().get("claim_id") != claim["id"]
0156 |                 or info.to_dict().get("status") != "OPEN"
0157 |             ):
0158 |                 raise HTTPException(409, "This information request is no longer open.")
0159 |             transaction.update(
0160 |                 info_ref,
0161 |                 {
0162 |                     "status": "ANSWERED",
0163 |                     "response_text": response_text.strip(),
0164 |                     "responded_at": now(),
0165 |                     "document_count": len(prepared),
0166 |                 },
0167 |             )
0168 |             transaction.update(
0169 |                 ref,
0170 |                 {
0171 |                     "status": "PROCESSING" if prepared else "INFORMATION_RECEIVED",
0172 |                     "needs_reconfirmation": bool(prepared),
0173 |                     "updated_at": now(),
0174 |                 },
0175 |             )
0176 |             for path, content, mime, name, identifier in prepared:
0177 |                 transaction.set(
0178 |                     store.db.collection("claim_documents").document(identifier),
0179 |                     {
0180 |                         "id": identifier,
0181 |                         "claim_id": claim["id"],
0182 |                         "uploaded_by": user.id,
0183 |                         "information_request_id": request_id,
0184 |                         "original_name": name,
0185 |                         "storage_path": path,
0186 |                         "mime_type": mime,
0187 |                         "size_bytes": len(content),
0188 |                         "document_type": "UNKNOWN",
0189 |                         "extraction_status": "PENDING",
0190 |                         "include_in_total": False,
0191 |                         "created_at": now(),
0192 |                     },
0193 |                 )
0194 |             write_event(
0195 |                 store.db,
0196 |                 transaction,
0197 |                 current,
0198 |                 user.id,
0199 |                 "INFORMATION_RECEIVED",
0200 |                 {"document_count": len(prepared)},
0201 |             )
0202 |             if prepared and background:
0203 |                 from ..jobs import queue_record
0204 |
0205 |                 transaction.set(
0206 |                     store.db.collection("processing_queue").document(claim["id"]),
0207 |                     queue_record({**current, "needs_reconfirmation": True}, user.id),
0208 |                 )
0209 |
0210 |         await asyncio.to_thread(submit, store.db.transaction())
0211 |         committed = True
0212 |         if prepared:
0213 |             if background:
0214 |                 return {
0215 |                     "message": "Your response was submitted. Supporting documents are being processed."
0216 |                 }
0217 |             # Process the added evidence without returning the submitted claim to draft.
0218 |             from ..processing import process_claim
0219 |
0220 |             try:
0221 |                 await process_claim(
0222 |                     store, claim, user.id, return_status="INFORMATION_RECEIVED"
0223 |                 )
0224 |             except Exception:
0225 |                 await asyncio.to_thread(
0226 |                     ref.update, {"status": "PROCESSING_FAILED", "updated_at": now()}
0227 |                 )
0228 |                 return {
0229 |                     "message": "Your response was saved. Document processing needs a retry from the claim page."
0230 |                 }
0231 |         return {"message": "Your response was submitted to the review team."}
0232 |     finally:
0233 |         if not committed and uploaded:
0234 |             await store.delete_objects(uploaded)
0235 |
0236 |
0237 | # Process additional documents and return the reply to staff for review.
0238 | async def finish_information_processing(store, claim, actor):
0239 |     from .claims import finish_processing
0240 |
0241 |     try:
0242 |         await finish_processing(store, {**claim, "needs_reconfirmation": True}, actor)
0243 |     except Exception:
0244 |         # finish_processing records PROCESSING_FAILED; the response remains saved.
0245 |         pass
0246 |
0247 |
0248 | # List update notices addressed to the signed-in user.
0249 | @router.get("/notifications")
0250 | async def notifications(
0251 |     request: Request, user: CurrentUser = Depends(get_current_user)
0252 | ):
0253 |     store = FirebaseGateway(request)
0254 |
0255 |     # Read the workspace records after applying this endpoint's access filters.
0256 |     def load():
0257 |         rows = [
0258 |             s.to_dict()
0259 |             for s in store.db.collection("notifications")
0260 |             .where(filter=FieldFilter("recipient_id", "==", user.id))
0261 |             .stream()
0262 |         ]
0263 |         return sorted(rows, key=lambda r: r.get("created_at", ""), reverse=True)[:100]
0264 |
0265 |     return await asyncio.to_thread(load)
0266 |
0267 |
0268 | # Mark this user's notice as read.
0269 | @router.post("/notifications/{identifier}/read")
0270 | async def read_notice(
0271 |     identifier: str, request: Request, user: CurrentUser = Depends(get_current_user)
0272 | ):
0273 |     store = FirebaseGateway(request)
0274 |
0275 |     # Mark the selected notice as read only if it belongs to this user.
0276 |     def mark():
0277 |         ref = store.db.collection("notifications").document(identifier)
0278 |         snapshot = ref.get()
0279 |         if not snapshot.exists or snapshot.to_dict().get("recipient_id") != user.id:
0280 |             raise HTTPException(404, "Notification not found.")
0281 |         ref.update({"read": True})
0282 |
0283 |     await asyncio.to_thread(mark)
0284 |     return {"message": "Notification marked as read."}
0285 |
0286 |
0287 | # Return permitted audit entries using the requested workspace filters.
0288 | @router.get("/workspace/audit")
0289 | async def audit(
0290 |     request: Request, search: str = "", user: CurrentUser = Depends(get_current_user)
0291 | ):
0292 |     require(user, "audit.view")
0293 |     store = FirebaseGateway(request)
0294 |     claims = await store.records("GET", "claims")
0295 |     allowed = {c["id"]: c["reference"] for c in claims}
0296 |
0297 |     # Read the workspace records after applying this endpoint's access filters.
0298 |     def load():
0299 |         rows = []
0300 |         for snapshot in store.db.collection("audit_events").stream():
0301 |             value = snapshot.to_dict()
0302 |             if value.get("claim_id") in allowed or (
0303 |                 user.profile.role == "administrator" and not value.get("claim_id")
0304 |             ):
0305 |                 value["reference"] = allowed.get(
0306 |                     value.get("claim_id"), "Account administration"
0307 |                 )
0308 |                 if (
0309 |                     not search
0310 |                     or search.lower()
0311 |                     in (value["reference"] + " " + value["event_type"]).lower()
0312 |                 ):
0313 |                     rows.append(value)
0314 |         return sorted(rows, key=lambda row: row.get("created_at", ""), reverse=True)[
0315 |             :200
0316 |         ]
0317 |
0318 |     return await asyncio.to_thread(load)
0319 |
0320 |
0321 | # Summarize claim and payment activity for authorized staff.
0322 | @router.get("/workspace/analytics")
0323 | async def analytics(
0324 |     request: Request,
0325 |     from_date: date | None = None,
0326 |     to_date: date | None = None,
0327 |     user: CurrentUser = Depends(get_current_user),
0328 | ):
0329 |     require(user, "analytics.view")
0330 |     if from_date and to_date and from_date > to_date:
0331 |         raise HTTPException(422, "Start date must be before the end date.")
0332 |     rows = await FirebaseGateway(request).records("GET", "claims")
0333 |     rows = [
0334 |         r
0335 |         for r in rows
0336 |         if (not from_date or r["created_at"][:10] >= from_date.isoformat())
0337 |         and (not to_date or r["created_at"][:10] <= to_date.isoformat())
0338 |     ]
0339 |     totals = defaultdict(
0340 |         lambda: {"claimed": Decimal(0), "approved": Decimal(0), "paid": Decimal(0)}
0341 |     )
0342 |     for row in rows:
0343 |         currency = row.get("currency", "MUR")
0344 |         totals[currency]["claimed"] += Decimal(str(row.get("claimed_amount") or 0))
0345 |         totals[currency]["approved"] += Decimal(str(row.get("approved_amount") or 0))
0346 |         if row["status"] == "PAID":
0347 |             totals[currency]["paid"] += Decimal(str(row.get("approved_amount") or 0))
0348 |     return {
0349 |         "total": len(rows),
0350 |         "by_status": dict(Counter(r["status"] for r in rows)),
0351 |         "monthly": dict(sorted(Counter(r["created_at"][:7] for r in rows).items())),
0352 |         "amounts": {
0353 |             k: {n: str(v) for n, v in amounts.items()} for k, amounts in totals.items()
0354 |         },
0355 |         "unassigned": sum(
0356 |             not r.get("assigned_to")
0357 |             and r["status"] in {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"}
0358 |             for r in rows
0359 |         ),
0360 |         "scope": "Assigned and unassigned review claims"
0361 |         if user.profile.role == "claims_officer"
0362 |         else "All accessible claims",
0363 |     }
0364 |
0365 |
0366 | # Account details and role choices an administrator may use when creating a user.
0367 | class UserCreate(SignupRequest):
0368 |     role: Literal[
0369 |         "client", "claims_officer", "supervisor", "administrator", "finance"
0370 |     ] = "client"
0371 |     permissions: list[str] = Field(default_factory=list, max_length=7)
0372 |
0373 |     # Reject permission names that this account form is not allowed to assign.
0374 |     @field_validator("permissions")
0375 |     @classmethod
0376 |     def valid_permissions(cls, values):
0377 |         if set(values) - PERMISSIONS or "users.manage" in values:
0378 |             raise ValueError(
0379 |                 "Choose valid claim, finance, analytics or audit permissions. User administration requires the administrator role."
0380 |             )
0381 |         return sorted(set(values))
0382 |
0383 |
0384 | # Account details and permission changes an administrator may edit.
0385 | class UserEdit(BaseModel):
0386 |     display_name: str = Field(min_length=2, max_length=120)
0387 |     role: Literal["client", "claims_officer", "supervisor", "administrator", "finance"]
0388 |     permissions: list[str] = Field(default_factory=list, max_length=7)
0389 |     valid_permissions = field_validator("permissions")(
0390 |         UserCreate.valid_permissions.__func__
0391 |     )
0392 |     status: Literal["active", "inactive"]
0393 |
0394 |     # Reject a blank or too-short name before saving the request.
0395 |     @field_validator("display_name")
0396 |     @classmethod
0397 |     def valid_name(cls, value):
0398 |         if len(value.strip()) < 2:
0399 |             raise ValueError("Enter a name with at least two characters.")
0400 |         return value.strip()
0401 |
0402 |
0403 | # List accounts for an authorized administrator.
0404 | @router.get("/users")
0405 | async def users(request: Request, user: CurrentUser = Depends(get_current_user)):
0406 |     administrator(user)
0407 |     store = FirebaseGateway(request)
0408 |     return await asyncio.to_thread(
0409 |         lambda: sorted(
0410 |             [
0411 |                 s.to_dict()
0412 |                 for s in store.db.collection("profiles").stream()
0413 |                 if not s.to_dict().get("deleted")
0414 |             ],
0415 |             key=lambda row: row.get("display_name", "").lower(),
0416 |         )
0417 |     )
0418 |
0419 |
0420 | # Create a managed Firebase account and save its assigned role and temporary-password state.
0421 | @router.post("/users", status_code=201)
0422 | async def create_user(
0423 |     payload: UserCreate, request: Request, user: CurrentUser = Depends(get_current_user)
0424 | ):
0425 |     administrator(user)
0426 |     store = FirebaseGateway(request)
0427 |     try:
0428 |         created = await asyncio.to_thread(
0429 |             auth.create_user,
0430 |             email=payload.email.strip().lower(),
0431 |             password=payload.password,
0432 |             display_name=payload.display_name.strip(),
0433 |             app=store.app,
0434 |         )
0435 |     except auth.EmailAlreadyExistsError:
0436 |         raise HTTPException(409, "This email already has an account.")
0437 |     try:
0438 |         record = {
0439 |             "id": created.uid,
0440 |             "display_name": payload.display_name.strip(),
0441 |             "email": payload.email.strip().lower(),
0442 |             "role": payload.role,
0443 |             "status": "active",
0444 |             "created_at": now(),
0445 |             "permissions": [] if payload.role == "client" else payload.permissions,
0446 |             "must_change_password": True,
0447 |         }
0448 |         await asyncio.to_thread(
0449 |             store.db.collection("profiles").document(created.uid).create, record
0450 |         )
0451 |     except Exception:
0452 |         await asyncio.to_thread(auth.delete_user, created.uid, app=store.app)
0453 |         raise
0454 |     await account_event(store, user.id, "USER_CREATED", created.uid)
0455 |     return record
0456 |
0457 |
0458 | # Record which administrator changed which account and what action was taken.
0459 | async def account_event(store, actor, event, target):
0460 |     ref = store.db.collection("audit_events").document()
0461 |     await asyncio.to_thread(
0462 |         ref.set,
0463 |         {
0464 |             "id": ref.id,
0465 |             "actor_id": actor,
0466 |             "event_type": event,
0467 |             "metadata": {"target_user_id": target},
0468 |             "created_at": now(),
0469 |         },
0470 |     )
0471 |
0472 |
0473 | # Apply permitted account changes while protecting important administrator access rules.
0474 | async def change_user(store, user, uid, payload, delete=False):
0475 |     ref = store.db.collection("profiles").document(uid)
0476 |
0477 |     # Recheck protected account rules and save the profile changes together.
0478 |     @firestore.transactional
0479 |     def change(transaction):
0480 |         snapshot = ref.get(transaction=transaction)
0481 |         if not snapshot.exists:
0482 |             raise HTTPException(404, "User not found.")
0483 |         old = snapshot.to_dict()
0484 |         if uid == user.id and (
0485 |             delete or payload.role != "administrator" or payload.status != "active"
0486 |         ):
0487 |             # Keep the administrator from removing their own access by mistake.
0488 |             raise HTTPException(
0489 |                 422,
0490 |                 "You cannot disable, delete, or demote your own administrator account.",
0491 |             )
0492 |         admins = list(
0493 |             store.db.collection("profiles")
0494 |             .where(filter=FieldFilter("role", "==", "administrator"))
0495 |             .stream(transaction=transaction)
0496 |         )
0497 |         if (
0498 |             old.get("role") == "administrator"
0499 |             and old.get("status") == "active"
0500 |             and (
0501 |                 delete or payload.role != "administrator" or payload.status != "active"
0502 |             )
0503 |             and sum(a.to_dict().get("status") == "active" for a in admins) <= 1
0504 |         ):
0505 |             # Someone must retain administrator access after this change.
0506 |             raise HTTPException(422, "At least one active administrator must remain.")
0507 |         update = (
0508 |             {"status": "inactive", "deleted": True} if delete else payload.model_dump()
0509 |         )
0510 |         transaction.update(ref, update)
0511 |         event = store.db.collection("audit_events").document()
0512 |         transaction.set(
0513 |             event,
0514 |             {
0515 |                 "id": event.id,
0516 |                 "actor_id": user.id,
0517 |                 "event_type": "USER_DELETED" if delete else "USER_ACCESS_UPDATED",
0518 |                 "metadata": {
0519 |                     "target_user_id": uid,
0520 |                     "previous_role": old.get("role"),
0521 |                     "new_role": update.get("role", old.get("role")),
0522 |                     "status": update["status"],
0523 |                 },
0524 |                 "created_at": now(),
0525 |             },
0526 |         )
0527 |
0528 |     await asyncio.to_thread(change, store.db.transaction())
0529 |
0530 |
0531 | # Validate an administrator's account edits and apply them to the selected user.
0532 | @router.put("/users/{uid}")
0533 | async def edit_user(
0534 |     uid: str,
0535 |     payload: UserEdit,
0536 |     request: Request,
0537 |     user: CurrentUser = Depends(get_current_user),
0538 | ):
0539 |     administrator(user)
0540 |     store = FirebaseGateway(request)
0541 |     await change_user(store, user, uid, payload)
0542 |     return {"message": "User access updated."}
0543 |
0544 |
0545 | # Delete the selected managed account after checking administrator safeguards.
0546 | @router.delete("/users/{uid}")
0547 | async def delete_user(
0548 |     uid: str, request: Request, user: CurrentUser = Depends(get_current_user)
0549 | ):
0550 |     administrator(user)
0551 |     store = FirebaseGateway(request)
0552 |     await change_user(store, user, uid, None, delete=True)
0553 |     try:
0554 |         await asyncio.to_thread(auth.delete_user, uid, app=store.app)
0555 |     except auth.UserNotFoundError:
0556 |         pass
0557 |     return {"message": "Login account deleted. Claim and audit records are retained."}
0558 |
0559 |
0560 | # Ask Firebase to email a password reset link for the managed user.
0561 | @router.post("/users/{uid}/password-reset")
0562 | async def user_reset(
0563 |     uid: str, request: Request, user: CurrentUser = Depends(get_current_user)
0564 | ):
0565 |     administrator(user)
0566 |     store = FirebaseGateway(request)
0567 |     target = await asyncio.to_thread(auth.get_user, uid, app=store.app)
0568 |     link = await asyncio.to_thread(
0569 |         auth.generate_password_reset_link, target.email, app=store.app
0570 |     )
0571 |     await account_event(store, user.id, "PASSWORD_RECOVERY_CREATED", uid)
0572 |     return {
0573 |         "link": link,
0574 |         "message": "Share this recovery link privately with the account owner.",
0575 |     }
0576 |
0577 |
0578 | # The replacement password an administrator may set for a managed account.
0579 | class AdminPassword(BaseModel):
0580 |     new_password: str = Field(min_length=12, max_length=128)
0581 |     admin_password: str = Field(min_length=1, max_length=128)
0582 |
0583 |
0584 | # Set an administrator-chosen password and require the user to replace it.
0585 | @router.post("/users/{uid}/password")
0586 | async def set_user_password(
0587 |     uid: str,
0588 |     payload: AdminPassword,
0589 |     request: Request,
0590 |     user: CurrentUser = Depends(get_current_user),
0591 | ):
0592 |     administrator(user)
0593 |     if uid == user.id:
0594 |         raise HTTPException(422, "Use Account → Change password for your own account.")
0595 |     from .auth import firebase_request
0596 |
0597 |     verified = await firebase_request(
0598 |         request,
0599 |         "signInWithPassword",
0600 |         {
0601 |             "email": user.email,
0602 |             "password": payload.admin_password,
0603 |             "returnSecureToken": True,
0604 |         },
0605 |     )
0606 |     if verified.get("localId") != user.id:
0607 |         raise HTTPException(403, "Administrator authentication failed.")
0608 |     store = FirebaseGateway(request)
0609 |     profile = await store.profile(uid)
0610 |     if not profile or profile.get("deleted"):
0611 |         raise HTTPException(404, "User not found.")
0612 |     await asyncio.to_thread(
0613 |         auth.update_user, uid, password=payload.new_password, app=store.app
0614 |     )
0615 |     # Firebase invalidates existing refresh tokens when the password changes.
0616 |     # Avoid a second, local-clock revocation after the update: clock skew could
0617 |     # otherwise invalidate a user's immediate sign-in with the new password.
0618 |     await asyncio.to_thread(
0619 |         store.db.collection("profiles").document(uid).update,
0620 |         {"must_change_password": True},
0621 |     )
0622 |     await account_event(store, user.id, "TEMPORARY_PASSWORD_SET", uid)
0623 |     return {
0624 |         "message": "Temporary password set. The user must change it when they sign in."
0625 |     }
```

## services/api/app/schemas.py

172 lines. SHA-256: `a4eac6b1d4bf30d6eb118638a1a601650d5e8e18eebbe0c9f89816445cd1c7bd`.

Symbols: `Profile`: L17–L29; `LoginRequest`: L33–L35; `RefreshRequest`: L39–L40; `AuthSession`: L44–L49; `ExtractedField`: L53–L61; `ClaimDocument`: L65–L84; `ClaimSummary`: L88–L98; `ClaimDetails`: L102–L108; `DocumentConfirmation`: L112–L116; `FieldCorrection`: L120–L122; `ConfirmClaimRequest`: L126–L130; `ProcessResult`: L134–L138; `DashboardSummary`: L142–L151; `EmailRequest`: L155–L158; `SignupRequest`: L162–L172; `valid_name`: L169–L172

```python
0001 | # File purpose: Defines the fields and validation rules accepted or returned by the API.
0002 |
0003 | from __future__ import annotations
0004 |
0005 | from datetime import datetime
0006 | from decimal import Decimal
0007 | from typing import Any, Literal
0008 | from uuid import UUID
0009 |
0010 | from pydantic import BaseModel, Field, field_validator
0011 |
0012 |
0013 | Role = Literal["client", "claims_officer", "supervisor", "administrator", "finance"]
0014 |
0015 |
0016 | # Profile fields returned for a signed-in client or staff member.
0017 | class Profile(BaseModel):
0018 |     id: str
0019 |     display_name: str
0020 |     role: Role
0021 |     status: str
0022 |     email: str | None = None
0023 |     phone: str = ""
0024 |     theme: Literal["system", "light", "dark"] = "system"
0025 |     notifications_enabled: bool = True
0026 |     permissions: list[str] = Field(default_factory=list)
0027 |     email_verified: bool = False
0028 |     must_change_password: bool = False
0029 |     verification_required: bool = False
0030 |
0031 |
0032 | # The email and password accepted by sign-in.
0033 | class LoginRequest(BaseModel):
0034 |     email: str = Field(min_length=3)
0035 |     password: str = Field(min_length=1)
0036 |
0037 |
0038 | # The refresh token used to request a new session.
0039 | class RefreshRequest(BaseModel):
0040 |     refresh_token: str = Field(min_length=1)
0041 |
0042 |
0043 | # The tokens, expiry, and user profile returned after successful authentication.
0044 | class AuthSession(BaseModel):
0045 |     access_token: str
0046 |     refresh_token: str
0047 |     expires_in: int
0048 |     token_type: str = "bearer"
0049 |     user: Profile
0050 |
0051 |
0052 | # One proposed OCR field with its value, reading score, and source.
0053 | class ExtractedField(BaseModel):
0054 |     id: str | None = None
0055 |     document_id: str | None = None
0056 |     field_name: str
0057 |     raw_value: str
0058 |     normalized_value: str
0059 |     confidence: float
0060 |     extraction_method: str
0061 |     page_number: int = 1
0062 |
0063 |
0064 | # One uploaded document and its extraction and amount review information.
0065 | class ClaimDocument(BaseModel):
0066 |     id: str
0067 |     original_name: str
0068 |     document_type: str
0069 |     mime_type: str
0070 |     size_bytes: int
0071 |     extraction_status: str
0072 |     extracted_amount: Decimal | None = None
0073 |     extracted_currency: str | None = None
0074 |     confirmed_amount: Decimal | None = None
0075 |     confirmed_currency: str | None = None
0076 |     client_proposed_amount: Decimal | None = None
0077 |     client_proposed_currency: str | None = None
0078 |     client_reported_incorrect_amount: bool = False
0079 |     amount_confidence: float | None = None
0080 |     include_in_total: bool = False
0081 |     duplicate_of: str | None = None
0082 |     extraction_notes: str | None = None
0083 |     signed_url: str | None = None
0084 |     fields: list[ExtractedField] = Field(default_factory=list)
0085 |
0086 |
0087 | # The short claim information used in lists and cards.
0088 | class ClaimSummary(BaseModel):
0089 |     id: str
0090 |     reference: str
0091 |     patient_name: str
0092 |     provider_name: str
0093 |     claimed_amount: Decimal | None = None
0094 |     currency: str
0095 |     status: str
0096 |     warning_count: int = 0
0097 |     created_at: datetime
0098 |     assigned_to: str | None = None
0099 |
0100 |
0101 | # A full claim response including documents, fields, and workflow information.
0102 | class ClaimDetails(ClaimSummary):
0103 |     information: dict[str, Any] = Field(default_factory=dict)
0104 |     documents: list[ClaimDocument] = Field(default_factory=list)
0105 |     audit_events: list[dict[str, Any]] = Field(default_factory=list)
0106 |     available_actions: list[str] = Field(default_factory=list)
0107 |     information_requests: list[dict[str, Any]] = Field(default_factory=list)
0108 |     workflow: dict[str, Any] = Field(default_factory=dict)
0109 |
0110 |
0111 | # The client's choice to include a document and its checked amount and currency.
0112 | class DocumentConfirmation(BaseModel):
0113 |     id: str
0114 |     include: bool
0115 |     amount: Decimal | None = None
0116 |     currency: str | None = None
0117 |
0118 |
0119 | # The identity of an OCR field and the replacement value entered by a reviewer.
0120 | class FieldCorrection(BaseModel):
0121 |     id: UUID
0122 |     value: str = Field(min_length=1, max_length=500)
0123 |
0124 |
0125 | # Names, document choices, and corrected fields submitted for confirmation.
0126 | class ConfirmClaimRequest(BaseModel):
0127 |     patient_name: str = Field(min_length=2, max_length=200)
0128 |     provider_name: str = Field(min_length=2, max_length=200)
0129 |     documents: list[DocumentConfirmation]
0130 |     fields: list[FieldCorrection] = Field(default_factory=list)
0131 |
0132 |
0133 | # The claim status and result returned after document processing.
0134 | class ProcessResult(BaseModel):
0135 |     claim_reference: str
0136 |     status: str
0137 |     document_count: int
0138 |     extracted_field_count: int
0139 |
0140 |
0141 | # Claim counts and recent claims returned for the dashboard.
0142 | class DashboardSummary(BaseModel):
0143 |     action_required_claims: list[ClaimSummary] = Field(default_factory=list)
0144 |     unassigned: int = 0
0145 |     by_status: dict[str, int] = Field(default_factory=dict)
0146 |     total_claims: int
0147 |     processing: int
0148 |     review_required: int
0149 |     verified: int
0150 |     processing_failed: int
0151 |     recent_claims: list[ClaimSummary]
0152 |
0153 |
0154 | # An email address accepted for an account email request.
0155 | class EmailRequest(BaseModel):
0156 |     email: str = Field(
0157 |         min_length=3, max_length=254, pattern=r"^[^\s@]+@[^\s@]+\.[^\s@]+$"
0158 |     )
0159 |
0160 |
0161 | # The name, email, and password accepted for a new client account.
0162 | class SignupRequest(EmailRequest):
0163 |     display_name: str = Field(min_length=2, max_length=120)
0164 |     password: str = Field(min_length=12, max_length=128)
0165 |
0166 |     # Reject a blank or too-short name before saving the request.
0167 |     @field_validator("display_name")
0168 |     @classmethod
0169 |     def valid_name(cls, value):
0170 |         if len(value.strip()) < 2:
0171 |             raise ValueError("Enter a name with at least two characters.")
0172 |         return value.strip()
```

## services/api/app/security.py

73 lines. SHA-256: `bf26f4f655079444c923f9bcd8a577ea355c69382c651576476a052cd6926106`.

Symbols: `CurrentUser`: L22–L26; `get_current_user`: L30–L73

```python
0001 | # File purpose: Verifies Firebase tokens and checks the signed-in account before protected requests.
0002 |
0003 | from __future__ import annotations
0004 |
0005 | from dataclasses import dataclass
0006 | import asyncio
0007 | from firebase_admin import auth
0008 |
0009 | from fastapi import Depends, HTTPException, Request, status
0010 | from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
0011 |
0012 | from .schemas import Profile
0013 | from .firebase import FirebaseGateway, firebase_app
0014 | from .config import get_settings
0015 |
0016 |
0017 | bearer = HTTPBearer(auto_error=False)
0018 |
0019 |
0020 | # The verified user identity, token, and profile used during this request.
0021 | @dataclass(frozen=True)
0022 | class CurrentUser:
0023 |     id: str
0024 |     email: str | None
0025 |     token: str
0026 |     profile: Profile
0027 |
0028 |
0029 | # Verify the token and account status before allowing a protected API request.
0030 | async def get_current_user(
0031 |     request: Request,
0032 |     credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
0033 | ) -> CurrentUser:
0034 |     if not credentials or credentials.scheme.lower() != "bearer":
0035 |         raise HTTPException(
0036 |             status_code=status.HTTP_401_UNAUTHORIZED, detail="Authentication required."
0037 |         )
0038 |
0039 |     try:
0040 |         user = await asyncio.to_thread(
0041 |             auth.verify_id_token,
0042 |             credentials.credentials,
0043 |             app=firebase_app(),
0044 |             check_revoked=True,
0045 |         )
0046 |     except (auth.InvalidIdTokenError, auth.UserNotFoundError, ValueError):
0047 |         raise HTTPException(401, "Your session has expired. Please sign in again.")
0048 |     gateway = FirebaseGateway(request)
0049 |     record = await gateway.profile(user["uid"])
0050 |     if not record or record.get("status") != "active":
0051 |         raise HTTPException(
0052 |             status_code=status.HTTP_403_FORBIDDEN, detail="This account is not active."
0053 |         )
0054 |     profile = Profile(**record)
0055 |     profile.email_verified = bool(user.get("email_verified", False))
0056 |     profile.verification_required = (
0057 |         profile.verification_required and get_settings().require_email_verification
0058 |     )
0059 |     if profile.must_change_password and request.url.path not in {
0060 |         "/api/v1/profile",
0061 |         "/api/v1/profile/password",
0062 |         "/api/v1/profile/unlock",
0063 |         "/api/v1/auth/logout",
0064 |     }:
0065 |         raise HTTPException(403, "Change your temporary password before continuing.")
0066 |     current = CurrentUser(
0067 |         id=user["uid"],
0068 |         email=user.get("email"),
0069 |         token=credentials.credentials,
0070 |         profile=profile,
0071 |     )
0072 |     request.state.current_user = current
0073 |     return current
```

## services/api/app/serve.py

29 lines. SHA-256: `11307c222e58ca98ed2008c29ee9306dd8d02bee0b3bfebc810da3aed65fbb23`.

Symbols: `main`: L15–L25

```python
0001 | # File purpose: Loads OCR before starting the API server so uploads can be processed when it is ready.
0002 |
0003 | """Start the mobile API after PaddleOCR models are ready."""
0004 |
0005 | import argparse
0006 | import logging
0007 | import os
0008 |
0009 | import uvicorn
0010 |
0011 | from .ocr import _engine
0012 |
0013 |
0014 | # Warm up OCR models and then start the API on the requested address and port.
0015 | def main() -> None:
0016 |     parser = argparse.ArgumentParser(description=__doc__)
0017 |     parser.add_argument("--host", default="127.0.0.1")
0018 |     parser.add_argument("--port", type=int, default=os.getenv("PORT", "8000"))
0019 |     args = parser.parse_args()
0020 |     logging.basicConfig(level=logging.INFO)
0021 |     logging.getLogger("httpx").setLevel(logging.WARNING)
0022 |     logging.info("Loading PaddleOCR models before accepting uploads...")
0023 |     _engine()
0024 |     logging.info("PaddleOCR models are ready.")
0025 |     uvicorn.run("app.main:app", host=args.host, port=args.port)
0026 |
0027 |
0028 | if __name__ == "__main__":
0029 |     main()
```

## services/api/app/workflow.py

467 lines. SHA-256: `ce0d398254a93d18a8dd9f83ff4516f6933c0c79d6a39ae823a585dfa318232c`.

Symbols: `WorkflowInput`: L25–L59; `available_actions`: L63–L96; `workflow_patch`: L100–L196; `write_event`: L200–L232; `apply_action`: L236–L410; `workflow_details`: L414–L467; `checked_documents`: L46–L50; `checked_fields`: L55–L59; `run`: L243–L408; `load`: L416–L465

```python
0001 | # File purpose: Enforces claim stages, role rights, staff corrections, decisions, payments, and audit records.
0002 |
0003 | """Role-aware claim workflow shared by the API and its regression tests."""
0004 |
0005 | import asyncio
0006 | from datetime import date, datetime
0007 | from decimal import Decimal
0008 | from zoneinfo import ZoneInfo
0009 |
0010 | from fastapi import HTTPException
0011 | from firebase_admin import firestore
0012 | from google.cloud.firestore_v1.base_query import FieldFilter
0013 | from pydantic import BaseModel, Field, field_validator
0014 | from .schemas import DocumentConfirmation, FieldCorrection
0015 |
0016 | from .firebase import can_access_claim, now
0017 | from .permissions import permissions
0018 |
0019 | STAFF = {"claims_officer", "supervisor", "administrator", "finance"}
0020 | MANAGEMENT = {"supervisor", "administrator"}
0021 | REVIEWABLE = {"REVIEW_REQUIRED", "INFORMATION_RECEIVED"}
0022 |
0023 |
0024 | # Values accepted for a staff action, such as a correction, decision, or payment.
0025 | class WorkflowInput(BaseModel):
0026 |     assignee: str | None = None
0027 |     notes: str = Field(default="", max_length=2000)
0028 |     approved_amount: Decimal | None = Field(
0029 |         default=None, gt=0, max_digits=14, decimal_places=2
0030 |     )
0031 |     patient_name: str | None = Field(default=None, min_length=2, max_length=200)
0032 |     provider_name: str | None = Field(default=None, min_length=2, max_length=200)
0033 |     reason: str = Field(default="", max_length=500)
0034 |     questions: str = Field(default="", max_length=2000)
0035 |     required_documents: str = Field(default="", max_length=1000)
0036 |     response_deadline: date | None = None
0037 |     internal_note: str = Field(default="", max_length=2000)
0038 |     documents: list[dict] = Field(default_factory=list, max_length=10)
0039 |     fields: list[dict] = Field(default_factory=list, max_length=100)
0040 |     payment_reference: str = Field(default="", max_length=120)
0041 |     payment_method: str = Field(default="", max_length=60)
0042 |
0043 |     # Validate each submitted document choice before accepting the workflow request.
0044 |     @field_validator("documents", mode="before")
0045 |     @classmethod
0046 |     def checked_documents(cls, values):
0047 |         return [
0048 |             DocumentConfirmation.model_validate(value).model_dump(mode="json")
0049 |             for value in values
0050 |         ]
0051 |
0052 |     # Validate each corrected OCR field before accepting the workflow request.
0053 |     @field_validator("fields", mode="before")
0054 |     @classmethod
0055 |     def checked_fields(cls, values):
0056 |         return [
0057 |             FieldCorrection.model_validate(value).model_dump(mode="json")
0058 |             for value in values
0059 |         ]
0060 |
0061 |
0062 | # List the actions allowed by this user's rights and the claim's current stage.
0063 | def available_actions(user, claim):
0064 |     # A role alone is not enough: the current claim stage must allow the action too.
0065 |     role = user.profile.role
0066 |     status = claim["status"]
0067 |     result = []
0068 |     if role == "client":
0069 |         if status == "INFORMATION_REQUIRED":
0070 |             result.append("respond")
0071 |         return result
0072 |     if role not in STAFF:
0073 |         return result
0074 |     assigned = claim.get("assigned_to")
0075 |     rights = permissions(user.profile)
0076 |     if status in REVIEWABLE:
0077 |         if "claims.assign" in rights:
0078 |             result.append("assign")
0079 |         elif assigned is None and "claims.review" in rights:
0080 |             result.append("claim")
0081 |         if "claims.review" in rights and (
0082 |             role != "claims_officer" or assigned == user.id
0083 |         ):
0084 |             result += ["correct", "verify", "request-information"]
0085 |     if (
0086 |         "claims.decide" in rights
0087 |         and status == "VERIFIED"
0088 |         and claim.get("verified_by") != user.id
0089 |     ):
0090 |         # The person approving or rejecting must be different from the verifier.
0091 |         result += ["approve", "reject"]
0092 |     if "payments.record" in rights and status == "APPROVED":
0093 |         result.append("payment-pending")
0094 |     if "payments.record" in rights and status == "PAYMENT_PENDING":
0095 |         result.append("paid")
0096 |     return result
0097 |
0098 |
0099 | # Check an action's rules and prepare the claim changes and audit event name.
0100 | def workflow_patch(user, claim, action, payload):
0101 |     if action not in available_actions(user, claim):
0102 |         raise HTTPException(
0103 |             403,
0104 |             "This action is not available for your role or the current claim status.",
0105 |         )
0106 |     patch = {"updated_at": now()}
0107 |     event = ""
0108 |     if action in {"assign", "claim"}:
0109 |         assignee = user.id if action == "claim" else payload.assignee
0110 |         if not assignee:
0111 |             raise HTTPException(422, "Choose an active claims officer.")
0112 |         patch["assigned_to"] = assignee
0113 |         event = "CLAIM_ASSIGNED"
0114 |     elif action == "correct":
0115 |         if (
0116 |             not payload.patient_name
0117 |             or not payload.patient_name.strip()
0118 |             or not payload.provider_name
0119 |             or not payload.provider_name.strip()
0120 |         ):
0121 |             raise HTTPException(422, "Enter patient and provider names.")
0122 |         patch.update(
0123 |             patient_name=payload.patient_name.strip(),
0124 |             provider_name=payload.provider_name.strip(),
0125 |             needs_reconfirmation=False,
0126 |             status="REVIEW_REQUIRED",
0127 |         )
0128 |         event = "CLAIM_CORRECTED"
0129 |     elif action == "verify":
0130 |         if (
0131 |             not claim.get("patient_name")
0132 |             or not claim.get("provider_name")
0133 |             or Decimal(str(claim.get("claimed_amount") or 0)) <= 0
0134 |             or claim.get("needs_reconfirmation")
0135 |         ):
0136 |             raise HTTPException(
0137 |                 422,
0138 |                 "Review the patient, provider, and document amounts before verifying.",
0139 |             )
0140 |         patch.update(status="VERIFIED", verified_by=user.id, verified_at=now())
0141 |         event = "CLAIM_VERIFIED"
0142 |     elif action in {"approve", "reject"}:
0143 |         if len(payload.notes.strip()) < 5:
0144 |             raise HTTPException(422, "Enter decision notes of at least 5 characters.")
0145 |         if action == "approve" and (
0146 |             payload.approved_amount is None
0147 |             or payload.approved_amount > Decimal(str(claim.get("claimed_amount") or 0))
0148 |         ):
0149 |             raise HTTPException(
0150 |                 422,
0151 |                 "Approved amount must be positive and no greater than the claim total.",
0152 |             )
0153 |         patch.update(
0154 |             status="APPROVED" if action == "approve" else "REJECTED",
0155 |             decision_notes=payload.notes.strip(),
0156 |             approved_amount=str(payload.approved_amount)
0157 |             if action == "approve"
0158 |             else None,
0159 |             decided_by=user.id,
0160 |             decided_at=now(),
0161 |         )
0162 |         event = "CLAIM_" + patch["status"]
0163 |     elif action in {"payment-pending", "paid"}:
0164 |         if action == "paid" and (
0165 |             len(payload.payment_reference.strip()) < 3
0166 |             or not payload.payment_method.strip()
0167 |         ):
0168 |             raise HTTPException(
0169 |                 422,
0170 |                 "Enter a payment reference and payment method before recording settlement.",
0171 |             )
0172 |         patch.update(
0173 |             status="PAYMENT_PENDING" if action == "payment-pending" else "PAID"
0174 |         )
0175 |         if action == "paid":
0176 |             patch["paid_at"] = now()
0177 |             patch.update(
0178 |                 payment_reference=payload.payment_reference.strip(),
0179 |                 payment_method=payload.payment_method.strip(),
0180 |                 paid_by=user.id,
0181 |             )
0182 |         event = "CLAIM_" + patch["status"]
0183 |     elif action == "request-information":
0184 |         if len(payload.reason.strip()) < 5 or len(payload.questions.strip()) < 5:
0185 |             raise HTTPException(
0186 |                 422, "Enter a clear reason and questions of at least 5 characters."
0187 |             )
0188 |         if (
0189 |             payload.response_deadline
0190 |             and payload.response_deadline
0191 |             < datetime.now(ZoneInfo("Indian/Mauritius")).date()
0192 |         ):
0193 |             raise HTTPException(422, "The response deadline cannot be in the past.")
0194 |         patch.update(status="INFORMATION_REQUIRED")
0195 |         event = "INFORMATION_REQUESTED"
0196 |     return patch, event
0197 |
0198 |
0199 | # Save the audit event and create update notices for the relevant users.
0200 | def write_event(db, transaction, claim, actor, event, metadata=None, watchers=()):
0201 |     ref = db.collection("audit_events").document()
0202 |     transaction.set(
0203 |         ref,
0204 |         {
0205 |             "id": ref.id,
0206 |             "claim_id": claim["id"],
0207 |             "actor_id": actor,
0208 |             "event_type": event,
0209 |             "metadata": metadata or {},
0210 |             "created_at": now(),
0211 |         },
0212 |     )
0213 |     for uid in (
0214 |         ({claim.get("client_id"), claim.get("assigned_to"), *watchers} - {None})
0215 |         if event != "FIELD_CORRECTED"
0216 |         else []
0217 |     ):
0218 |         notice = db.collection("notifications").document()
0219 |         transaction.set(
0220 |             notice,
0221 |             {
0222 |                 "id": notice.id,
0223 |                 "recipient_id": uid,
0224 |                 "claim_id": claim["id"],
0225 |                 "reference": claim["reference"],
0226 |                 "title": event.replace("_", " ").title(),
0227 |                 "body": f"{claim['reference']} has an update. Open the claim to see the details.",
0228 |                 "read": False,
0229 |                 "push_state": "PENDING",
0230 |                 "created_at": now(),
0231 |             },
0232 |         )
0233 |
0234 |
0235 | # Recheck the claim inside a transaction before saving the staff action and its audit history.
0236 | async def apply_action(gateway, claim_id, action, payload):
0237 |     user = gateway._user()
0238 |     db = gateway.db
0239 |     ref = db.collection("claims").document(claim_id)
0240 |
0241 |     # Read the current claim, validate the requested action, and save its related changes together.
0242 |     @firestore.transactional
0243 |     def run(transaction):
0244 |         snapshot = ref.get(transaction=transaction)
0245 |         claim = snapshot.to_dict() if snapshot.exists else None
0246 |         if not claim or not can_access_claim(user, claim):
0247 |             raise HTTPException(404, "Claim not found.")
0248 |         patch, event = workflow_patch(user, claim, action, payload)
0249 |         watchers = []
0250 |         if action == "verify":
0251 |             watchers = [
0252 |                 snapshot.id
0253 |                 for snapshot in db.collection("profiles")
0254 |                 .where(
0255 |                     filter=FieldFilter("role", "in", ["supervisor", "administrator"])
0256 |                 )
0257 |                 .stream(transaction=transaction)
0258 |                 if snapshot.to_dict().get("status") == "active"
0259 |             ]
0260 |         docs = []
0261 |         fields = []
0262 |         if action in {"assign", "claim"}:
0263 |             assignee = (
0264 |                 db.collection("profiles")
0265 |                 .document(patch["assigned_to"])
0266 |                 .get(transaction=transaction)
0267 |             )
0268 |             if (
0269 |                 not assignee.exists
0270 |                 or assignee.to_dict().get("role") != "claims_officer"
0271 |                 or assignee.to_dict().get("status") != "active"
0272 |             ):
0273 |                 raise HTTPException(422, "Choose an active claims officer.")
0274 |         if action == "correct":
0275 |             docs = list(
0276 |                 db.collection("claim_documents")
0277 |                 .where(filter=FieldFilter("claim_id", "==", claim_id))
0278 |                 .stream(transaction=transaction)
0279 |             )
0280 |             fields = list(
0281 |                 db.collection("claim_extracted_fields")
0282 |                 .where(filter=FieldFilter("claim_id", "==", claim_id))
0283 |                 .stream(transaction=transaction)
0284 |             )
0285 |             if payload.documents:
0286 |                 # Review every file once, so no document is silently omitted or repeated.
0287 |                 by_id = {d.id: d for d in docs}
0288 |                 if len(payload.documents) != len(by_id) or {
0289 |                     d.get("id") for d in payload.documents
0290 |                 } != set(by_id):
0291 |                     raise HTTPException(422, "Review every document exactly once.")
0292 |                 total = Decimal("0")
0293 |                 currencies = set()
0294 |                 for item in payload.documents:
0295 |                     if item.get("include") is True:
0296 |                         try:
0297 |                             amount = Decimal(str(item.get("amount")))
0298 |                         except Exception:
0299 |                             raise HTTPException(422, "Enter valid document amounts.")
0300 |                         currency = str(item.get("currency", "")).upper()
0301 |                         if (
0302 |                             not amount.is_finite()
0303 |                             or amount <= 0
0304 |                             or amount.as_tuple().exponent < -2
0305 |                             or len(currency) != 3
0306 |                             or by_id[item["id"]].to_dict().get("duplicate_of")
0307 |                         ):
0308 |                             raise HTTPException(
0309 |                                 422,
0310 |                                 "Included documents need valid amounts, currencies, and must not be duplicates.",
0311 |                             )
0312 |                         total += amount
0313 |                         currencies.add(currency)
0314 |                 if total <= 0 or len(currencies) != 1:
0315 |                     # Do not add different currencies together as if they were the same money.
0316 |                     raise HTTPException(
0317 |                         422, "Include payable documents in one currency."
0318 |                     )
0319 |                 patch.update(claimed_amount=str(total), currency=next(iter(currencies)))
0320 |             elif claim.get("needs_reconfirmation"):
0321 |                 raise HTTPException(
0322 |                     422,
0323 |                     "Review every document amount after additional files were received.",
0324 |                 )
0325 |             by_field = {f.id: f for f in fields}
0326 |             if len({f.get("id") for f in payload.fields}) != len(payload.fields):
0327 |                 raise HTTPException(422, "Duplicate corrected fields.")
0328 |             for item in payload.fields:
0329 |                 if (
0330 |                     item.get("id") not in by_field
0331 |                     or not str(item.get("value", "")).strip()
0332 |                 ):
0333 |                     raise HTTPException(
0334 |                         422,
0335 |                         "Corrected field does not belong to this claim or has an empty value.",
0336 |                     )
0337 |         if action == "correct":
0338 |             for item in payload.documents:
0339 |                 document = next(d for d in docs if d.id == item["id"])
0340 |                 transaction.update(
0341 |                     document.reference,
0342 |                     {
0343 |                         "include_in_total": item.get("include") is True,
0344 |                         "confirmed_amount": str(item["amount"])
0345 |                         if item.get("include") is True
0346 |                         else None,
0347 |                         "confirmed_currency": str(item.get("currency", "")).upper()
0348 |                         if item.get("include") is True
0349 |                         else None,
0350 |                     },
0351 |                 )
0352 |             by_field = {f.id: f for f in fields}
0353 |             for item in payload.fields:
0354 |                 old = by_field[item["id"]]
0355 |                 transaction.update(
0356 |                     old.reference,
0357 |                     {
0358 |                         "normalized_value": str(item["value"]).strip(),
0359 |                         "confidence": 0,
0360 |                         "extraction_method": "staff_corrected",
0361 |                     },
0362 |                 )
0363 |                 write_event(
0364 |                     db,
0365 |                     transaction,
0366 |                     claim,
0367 |                     user.id,
0368 |                     "FIELD_CORRECTED",
0369 |                     {
0370 |                         "field_name": old.to_dict().get("field_name"),
0371 |                         "previous_value": old.to_dict().get("normalized_value"),
0372 |                         "corrected_value": str(item["value"]).strip(),
0373 |                     },
0374 |                 )
0375 |         if action == "request-information":
0376 |             info = db.collection("claim_information_requests").document()
0377 |             transaction.set(
0378 |                 info,
0379 |                 {
0380 |                     "id": info.id,
0381 |                     "claim_id": claim_id,
0382 |                     "requested_by": user.id,
0383 |                     "reason": payload.reason.strip(),
0384 |                     "questions": payload.questions.strip(),
0385 |                     "required_documents": payload.required_documents.strip(),
0386 |                     "response_deadline": payload.response_deadline.isoformat()
0387 |                     if payload.response_deadline
0388 |                     else None,
0389 |                     "internal_note": payload.internal_note.strip(),
0390 |                     "status": "OPEN",
0391 |                     "created_at": now(),
0392 |                 },
0393 |             )
0394 |         transaction.update(ref, patch)
0395 |         write_event(
0396 |             db,
0397 |             transaction,
0398 |             {**claim, **patch},
0399 |             user.id,
0400 |             event,
0401 |             {
0402 |                 "notes": payload.notes.strip(),
0403 |                 "assignee": patch.get("assigned_to"),
0404 |                 "approved_amount": patch.get("approved_amount"),
0405 |             },
0406 |             watchers=watchers,
0407 |         )
0408 |         return {**claim, **patch}
0409 |
0410 |     return await asyncio.to_thread(run, db.transaction())
0411 |
0412 |
0413 | # Load the claim's allowed actions and related workflow history for the details screen.
0414 | async def workflow_details(gateway, claim):
0415 |     # Read the related information requests and workflow records for the claim.
0416 |     def load():
0417 |         rows = [
0418 |             s.to_dict()
0419 |             for s in gateway.db.collection("claim_information_requests")
0420 |             .where(filter=FieldFilter("claim_id", "==", claim["id"]))
0421 |             .stream()
0422 |         ]
0423 |         rows.sort(key=lambda row: row.get("created_at", ""), reverse=True)
0424 |         if gateway._user().profile.role == "finance":
0425 |             rows = []
0426 |         if gateway._user().profile.role == "client":
0427 |             for row in rows:
0428 |                 row.pop("internal_note", None)
0429 |         workflow = {
0430 |             key: claim.get(key)
0431 |             for key in (
0432 |                 "client_id",
0433 |                 "assigned_to",
0434 |                 "verified_by",
0435 |                 "verified_at",
0436 |                 "decision_notes",
0437 |                 "approved_amount",
0438 |                 "decided_at",
0439 |                 "paid_at",
0440 |                 "needs_reconfirmation",
0441 |                 "payment_reference",
0442 |                 "payment_method",
0443 |                 "appeal_count",
0444 |                 "submitted_at",
0445 |             )
0446 |         }
0447 |         for key, label in [
0448 |             ("client_id", "client_name"),
0449 |             ("assigned_to", "assigned_officer_name"),
0450 |         ]:
0451 |             profile = (
0452 |                 gateway.db.collection("profiles").document(claim[key]).get()
0453 |                 if claim.get(key)
0454 |                 else None
0455 |             )
0456 |             workflow[label] = (
0457 |                 profile.to_dict().get("display_name")
0458 |                 if profile and profile.exists
0459 |                 else None
0460 |             )
0461 |         return {
0462 |             "available_actions": available_actions(gateway._user(), claim),
0463 |             "information_requests": rows,
0464 |             "workflow": workflow,
0465 |         }
0466 |
0467 |     return await asyncio.to_thread(load)
```

## services/api/requirements.txt

25 lines. SHA-256: `a12ea2b1f88f6c044e4a23b4858c75f2950c2db3c73efed6fcf81149786aeea1`.

Symbols: Configuration/resource file.

```text
0001 | # Build the HTTP API and run its server.
0002 | fastapi==0.141.1
0003 | uvicorn==0.52.1
0004 | # Call Firebase authentication endpoints from the server.
0005 | httpx==0.28.1
0006 | # Read private server settings from the local environment file.
0007 | python-dotenv==1.2.2
0008 | # Accept file uploads sent by the phone.
0009 | python-multipart==0.0.32
0010 | # Read PDF text and render scanned pages for OCR.
0011 | PyMuPDF==1.28.2
0012 | # Prepare image pixels and run PaddleOCR's detection and text recognition models.
0013 | numpy==1.26.4
0014 | opencv-contrib-python==4.10.0.84
0015 | paddlepaddle==3.2.2
0016 | paddleocr==3.7.0
0017 | # Decode phone images and apply their saved rotation.
0018 | Pillow==12.1.1
0019 | # Read text from Word documents.
0020 | python-docx==1.2.0
0021 | # Manage Firebase accounts, Firestore records, and push messages on the server.
0022 | firebase-admin==7.8.0
0023 |
0024 | # Encrypt private documents and backups.
0025 | cryptography==50.0.2
```

## Test-file inventory

- `experiments/handwriting/test_amount_regions.py`
- `experiments/handwriting/test_dataset.py`
- `experiments/handwriting/test_metrics.py`
- `experiments/handwriting/test_rimes_training.py`
- `mobile/claimlens_mobile/test/account_forms_test.dart`
- `mobile/claimlens_mobile/test/chat_test.dart`
- `mobile/claimlens_mobile/test/claim_model_test.dart`
- `mobile/claimlens_mobile/test/dashboard_layout_test.dart`
- `mobile/claimlens_mobile/test/extraction_workflow_test.dart`
- `mobile/claimlens_mobile/test/logo_layout_test.dart`
- `mobile/claimlens_mobile/test/network_recovery_test.dart`
- `mobile/claimlens_mobile/test/ocr_review_workflow_test.dart`
- `mobile/claimlens_mobile/test/readiness_ui_test.dart`
- `mobile/claimlens_mobile/test/server_configuration_test.dart`
- `mobile/claimlens_mobile/test/signup_navigation_test.dart`
- `mobile/claimlens_mobile/test/staff_review_layout_test.dart`
- `mobile/claimlens_mobile/test/upload_progress_test.dart`
- `mobile/claimlens_mobile/test/workspace_navigation_test.dart`
- `services/api/tests/conftest.py`
- `services/api/tests/test_auth_guard.py`
- `services/api/tests/test_chat.py`
- `services/api/tests/test_chat_live.py`
- `services/api/tests/test_cloud_startup.py`
- `services/api/tests/test_extraction.py`
- `services/api/tests/test_firebase_auth.py`
- `services/api/tests/test_firebase_live.py`
- `services/api/tests/test_health.py`
- `services/api/tests/test_internet_live.py`
- `services/api/tests/test_interrupted_upload_live.py`
- `services/api/tests/test_job_recovery.py`
- `services/api/tests/test_local_documents.py`
- `services/api/tests/test_multi_expense_live.py`
- `services/api/tests/test_paddle_integration.py`
- `services/api/tests/test_paddle_ocr.py`
- `services/api/tests/test_queue_live.py`
- `services/api/tests/test_readiness.py`
- `services/api/tests/test_upload_completion.py`
- `services/api/tests/test_workflow.py`
- `services/api/tests/test_workspace_accounts_live.py`
