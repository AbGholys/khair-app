# Khair App Blueprint

## Overview

Khair is a Flutter application designed for managing and distributing aid. It provides functionalities for tracking beneficiaries, managing inventory, and recording distribution activities. The app is designed to be cross-platform, running on Android, iOS, and Web.

## Style, Design, and Features

### Version 1.0.0

*   **Initial Setup:**
    *   Flutter project created with the name `khair`.
    *   Basic app structure with a `main.dart` entry point.
*   **Core Functionality:**
    *   **Beneficiary Management:** Add, edit, and view beneficiary information.
    *   **Inventory Tracking:** Manage stock of aid items.
    *   **Distribution Logging:** Record what aid is given to which beneficiary.
    *   **Data Persistence:** Uses `sqflite` for local database storage.
*   **Reporting:**
    *   Generate PDF and Excel reports of distribution activities.
*   **Theming and UI:**
    *   **Color Scheme:** Material 3 design with a primary color seed of `Color(0xFF74876B)` (a shade of green).
    *   **Typography:** Uses the `google_fonts` package for custom fonts to create a clean and readable interface.
    *   **Layout:** Responsive design that adapts to different screen sizes.
*   **Platform Support:**
    *   Configured to run on Android, iOS, and Web.

## Current Plan: Change Application Name

**Request:** Change the application's display name from "myapp" to "Khair".

**Steps:**

1.  **Android:**
    *   **Action:** Modified `android/app/src/main/AndroidManifest.xml`.
    *   **Change:** Updated the `android:label` attribute from `"myapp"` to `"Khair"`.
    *   **Status:** Completed.

2.  **Web:**
    *   **Action:** Modified `web/index.html`.
    *   **Change:** Updated the `<title>` tag and the `apple-mobile-web-app-title` meta tag from `"myapp"` to `"Khair"`. Also updated the description meta tag.
    *   **Status:** Completed.
    *   **Action:** Modified `web/manifest.json`.
    *   **Change:** Updated `"name"` and `"short_name"` from `"myapp"` to `"Khair"`. Updated theme color to match the app's green theme.
    *   **Status:** Completed.

3.  **iOS:**
    *   **Problem:** The `ios` directory was missing from the project structure.
    *   **Action:** Ran `flutter create .` to regenerate the platform-specific directories and files.
    *   **Status:** Completed.
    *   **Action:** Inspected the newly created `ios/Runner/Info.plist`.
    *   **Result:** The `flutter create .` command automatically set the `CFBundleDisplayName` to `"Khair"` based on the project name in `pubspec.yaml`.
    *   **Status:** Completed.
