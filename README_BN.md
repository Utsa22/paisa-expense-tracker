# Paisa — Smart Expense Tracker

এটি Flutter ও Dart দিয়ে তৈরি একটি Android Expense Tracker প্রজেক্ট। Visual Studio Code-এ কোড লেখা, রান ও ডিবাগ করার জন্য সাজানো হয়েছে। **Android Studio ইনস্টল করা বাধ্যতামূলক নয়**, তবে নিজের কম্পিউটারে APK build/run করতে Flutter SDK, JDK 17 এবং Android SDK Command-line Tools লাগবে।

## কী কী আছে

- Dashboard: মোট ব্যালেন্স, এই মাসের আয়-ব্যয়, সাপ্তাহিক খরচের চার্ট এবং সাম্প্রতিক লেনদেন।
- Income ও Expense যোগ, সম্পাদনা, মুছে ফেলা, সার্চ এবং ফিল্টার।
- Food, Transport, Shopping, Bills, Health ইত্যাদি ক্যাটাগরি।
- তারিখ, নোট এবং পেমেন্ট পদ্ধতি।
- Monthly budget এবং category-wise budget limit।
- Spending analytics ও category breakdown।
- Smart Insights: বাজেট শেষ হওয়ার সতর্কতা, মাস শেষে সম্ভাব্য খরচের হিসাব, সবচেয়ে বেশি খরচের ক্যাটাগরি এবং বড় লেনদেনের সতর্কতা।
- Quick Add: `Lunch 150` বা `Bus fare 50` লিখলে নাম, টাকা ও সম্ভাব্য ক্যাটাগরি নিজে থেকে বসে যাবে।
- CSV Export: Android share menu দিয়ে লেনদেনের CSV ফাইল শেয়ার করা যাবে।
- SQLite database-এ মোবাইলেই ডেটা থাকবে; কোনো অ্যাকাউন্ট বা API key দরকার নেই।

## AI সম্পর্কে

এই ভার্সনে কোনো ChatGPT/Gemini API বা trained Machine Learning model নেই। Smart Insights একটি offline rule-based analysis: আপনার দেওয়া লেনদেন থেকে বাজেটের অবস্থা, খরচের গতি ও বড় খরচের ক্যাটাগরি দেখে সহজ পরামর্শ দেয়। সব ডেটা ফোনেই থাকে; কোনো সার্ভারে পাঠানো হয় না। তাই এটিকে AI-assisted smart feature বলা যায়, কিন্তু এটি নিশ্চিত আর্থিক পূর্বাভাস নয়।

## VS Code-এ চালানোর জন্য যা লাগবে

প্রজেক্টের dependency-গুলোর জন্য Flutter 3.47+ এবং Dart 3.13+ ব্যবহার করতে হবে।

### ১. Flutter ও VS Code Extension

1. VS Code-এর Extensions থেকে **Flutter** extension ইনস্টল করো। এর সঙ্গে Dart extension-ও ইনস্টল হবে।
2. `Ctrl + Shift + P` চাপো, `Flutter: New Project` লিখে নির্বাচন করো। Flutter SDK না থাকলে **Download SDK** বেছে নাও। অথবা Flutter-এর official install guide অনুসরণ করো।
3. JDK 17 ইনস্টল করো এবং নতুন Terminal খুলে `java -version` দিয়ে পরীক্ষা করো।

### ২. Android SDK (Android Studio ছাড়াই)

Android Studio-এর বদলে Android SDK Command-line Tools ব্যবহার করা যাবে। Android Developers ওয়েবসাইট থেকে Windows-এর **Command-line Tools only** ZIP ডাউনলোড করো।

ফোল্ডার স্ট্রাকচার এমন করো:

```text
C:\Android\cmdline-tools\latest\bin
C:\Android\cmdline-tools\latest\lib
C:\Android\cmdline-tools\latest\source.properties
```

Windows Environment Variables-এ যোগ করো:

- `ANDROID_HOME` = `C:\Android`
- `Path`-এ `%ANDROID_HOME%\platform-tools`
- `Path`-এ `%ANDROID_HOME%\cmdline-tools\latest\bin`

নতুন VS Code Terminal খুলে SDK package install করো:

```powershell
sdkmanager --sdk_root="$env:ANDROID_HOME" "platform-tools" "platforms;android-36" "platforms;android-37" "build-tools;36.0.0" "build-tools;37.0.0"
flutter config --android-sdk "$env:ANDROID_HOME"
flutter doctor --android-licenses
flutter doctor -v
```

যদি কোনো SDK package version না পাওয়া যায়, `sdkmanager --list` চালিয়ে তালিকায় থাকা latest stable Android platform ও build-tools install করো। Preview platform ইনস্টল করার দরকার নেই। Android Developers-এর নতুন Android CLI-তেও SDK package management-এর সুবিধা আছে; উপরের `sdkmanager` হলো Command-line Tools-এর সঙ্গে থাকা প্রচলিত উপায়।

### ৩. প্রজেক্ট তৈরি ও রান

ZIP extract করে VS Code-এ `paisa_expense_tracker` ফোল্ডার Open Folder করো। Terminal-এ project root-এ গিয়ে চালাও:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\prepare_android.ps1
flutter pub get
flutter analyze
flutter test
```

প্রথমবার PowerShell script Android build-এর জন্য `android/` ফোল্ডার তৈরি করবে। এরপর ফোনে Developer options ও USB debugging চালু করে USB দিয়ে কম্পিউটারে যুক্ত করো। ফোনে debugging permission Allow করবে। তারপর:

```powershell
flutter devices
flutter run
```

### ৪. APK তৈরি

```powershell
flutter build apk --release
```

APK তৈরি হবে:

```text
build\app\outputs\flutter-apk\app-release.apk
```

ফাইলটি ফোনে কপি করে ইনস্টল করতে পারবে। Android Unknown app install permission চাইলে নিজের তৈরি APK-এর জন্য অনুমতি দিতে হবে।

## Android SDK ইনস্টল না করেও GitHub থেকে APK তৈরি

প্রজেক্টে `.github/workflows/android.yml` আছে। GitHub-এ push করলে workflow Flutter সেটআপ, Android folder তৈরি, analysis, tests এবং release APK build করবে।

VS Code Terminal-এ:

```powershell
git init
git add .
git commit -m "Initial Paisa expense tracker project"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/paisa-expense-tracker.git
git push -u origin main
```

`YOUR-USERNAME`-এর জায়গায় নিজের GitHub username বসাবে। তারপর GitHub repository → **Actions** → **Android APK Build** → সফল workflow run → **paisa-release-apk** Artifact download করবে। ZIP extract করলে `app-release.apk` পাবে। এই workflow ১৪ দিন Artifact রেখে দেয়।

## ডেটা কোথায় থাকে?

লেনদেন ও budget settings ফোনের SQLite database-এ থাকে। কোনো cloud sync নেই। অ্যাপ uninstall বা app data clear করলে লোকাল তথ্য হারাতে পারে। তাই Activity স্ক্রিনের Export দিয়ে CSV backup রাখবে।

## বর্তমান সীমাবদ্ধতা

- মুদ্রা আপাতত BDT (৳)।
- UI ইংরেজিতে; পরে বাংলা localization যোগ করা যাবে।
- Bank/SMS auto-reading, receipt OCR, login, cloud backup এবং multi-device sync নেই। এগুলো যোগ করলে permission, privacy ও backend complexity বাড়ে।
- পরবর্তী ভার্সনে receipt scanner, recurring bills, savings goals, biometric app lock বা optional AI chat যোগ করা যেতে পারে।

## GitHub-এ কী রাখবে?

`lib/`, `test/`, `pubspec.yaml`, `.github/`, `README.md`, `README_BN.md`, `LICENSE`, `scripts/` এবং Flutter দিয়ে তৈরি `android/` folder রাখতে পারো। `build/`, `.dart_tool/`, signing key, password বা API key GitHub-এ দেবে না। `.gitignore` এগুলোর বেশিরভাগ বাদ দেয়।

## Build verification note

এই source bundle তৈরি করার পরিবেশে Flutter SDK, Dart SDK ও Android SDK ইনস্টল করা ছিল না। তাই এখানে APK build বা `flutter test` বাস্তবে চালানো হয়নি। GitHub Actions workflow-তে `flutter analyze`, `flutter test` এবং release APK build ধাপ রাখা হয়েছে; GitHub-এর Actions run-এ প্রকৃত build ফলাফল দেখা যাবে।

## License

MIT — `LICENSE` ফাইল দেখো।
