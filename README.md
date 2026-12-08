# HF és Órarendtervező (Flutter + Dart)
 
Egyetemi hallgatóknak: tantárgyak, házi feladat határidők, ZH-k és heti órarend,
közelgő ZH-król szóló értesítéssel. Adatok helyben mentve (shared_preferences).
 
## 1. Projekt létrehozása (egyszer)
 
A Flutter SDK-nak telepítve kell lennie (`flutter doctor`).
 
```bash
flutter create hf_tervezo --platforms=android,web
```
 
Ezután másold át ennek a mappának a `lib/` könyvtárát, a `pubspec.yaml`-t és a
`.vscode/` mappát a most létrejött `hf_tervezo/` projektbe (felülírva a
meglévőket), majd:
 
```bash
cd hf_tervezo
flutter pub get
```
 
## 2. Futtatás VS Code-ból böngészőben
 
1. Nyisd meg a `hf_tervezo` mappát VS Code-ban (Flutter + Dart kiegészítők telepítve).
2. Jobb alsó sarokban a készülék-választóban válaszd ki: **Chrome (web)**.
3. `F5` (vagy Run → Start Debugging), vagy terminálban: `flutter run -d chrome`.
 
Az alkalmazás egy böngészőfülön indul. Androidon ugyanígy futtatható
(emulátor/telefon kiválasztása után `F5`).
 
## 3. Android beállítások az értesítésekhez (egyszer)
 
**a) `android/app/build.gradle.kts`** (régebbi sablonban `build.gradle`):
 
```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true   // Groovy: coreLibraryDesugaringEnabled true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
}
 
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```
 
**b) `android/app/src/main/AndroidManifest.xml`**
 
A `<manifest>` alá (az `<application>` elé):
 
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```
 
Az `<application>` elemen belülre:
 
```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```
 
## Megjegyzés az értesítésekről
 
* **Android:** a ZH mentésekor ütemezett helyi (lokális) rendszerértesítés készül a
  megadott idővel a ZH előtt. Az első indításkor az app engedélyt kér (Android 13+).
* **Web (Chrome):** a `flutter_local_notifications` weben nem támogatott, ezért itt a
  `HomeScreen` 30 másodpercenként ellenőrzi az emlékeztetési időket, és
  az alkalmazáson belül (SnackBar) jelez. Az "Értesítés" ikon (ZH fül) Androidon
  azonnali próbaértesítést küld.
* Valódi szerver felőli push (FCM) nincs benne: ahhoz Firebase-projekt kell.
 
## Felépítés
 
```
lib/
  main.dart                      indítás, Provider, téma
  utils.dart                     formázók, színpaletta, dátum/idő választó
  models/                        Subject, Assignment, Exam, ClassSlot
  state/app_store.dart           AppStore (ChangeNotifier + mentés)
  services/notification_service.dart
  screens/                       Home, Assignments, Exams, Timetable, Subjects
  widgets/                       dialogs.dart (űrlapok), empty_state.dart
```
