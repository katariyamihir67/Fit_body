# Firebase Setup Guide for Fit Body

To enable **Real Registration** and **Live Data**, you must connect this Flutter project to your Firebase Console.

## 1. Create a Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add Project** and follow the steps.
3. Enable **Authentication** (Email/Password method).
4. Enable **Cloud Firestore** in test mode or production mode.

## 2. Add Android App
1. In the Firebase Project Overview, click the **Android icon**.
2. **Android package name**: Use `com.example.fit_body` (found in `android/app/src/main/AndroidManifest.xml`).
3. Download the `google-services.json` file.
4. **CRITICAL**: Move `google-services.json` into the `E:/Fit_body/android/app/` directory.

## 3. Verify Dependencies
The `pubspec.yaml` and `android/build.gradle` have already been updated by me to support Firebase. You just need to provide the configuration file.

## 4. First Run
Once you add the `google-services.json` and run the app:
1. Go to the **Sign Up** screen and create a real account.
2. The app will automatically **Seed** your Firestore database with the premium workout data on the first successful home screen load.
3. You can then manage users in the Firebase Auth tab and workouts in the Firestore tab.

---
> [!IMPORTANT]
> If you encounter a "Firebase not initialized" error, it means the `google-services.json` is missing or the package name doesn't match.
