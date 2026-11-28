# Shree Electricals Business Manager ⚡

An offline-first mobile and desktop application built to digitize estimation, material inventory, and billing for an electrical contracting business.

This application replaces traditional pen-and-paper workflows with a split-architecture system handling both material disbursement and labor cost calculations, complete with automated PDF invoice generation, dynamic financial tracking, and integrated SMS communication.

---

## 🚀 Key Features

* **Offline-First Architecture:** Powered by **Hive (NoSQL)** for fast local storage, allowing the app to function reliably on job sites without internet access.
* **Local Authentication:** Username/password login and account registration backed by Hive (`admin` / `admin123` default admin credentials).
* **Split-Workflow System:** Distinct flows for cataloging area-wise hardware materials (`Material List`) and calculating labor pricing (`Work Bill`).
* **Automated PDF Generation:** Dynamically generates formatted Material Lists and Work Invoices with area-wise dates and customer details using `pdf` and `printing`.
* **Bill Archives & Quick Notes:** Searchable customer manager, archived PDF invoices with one-tap sharing, and quick site notes.
* **Financial Analytics Dashboard:** Real-time charts using `fl_chart` for monthly billed revenue, received vs. pending balances, and top-used materials.
* **Automated Client Communication:** Integrated SMS support via `url_launcher` to send project completion and area advance summaries to customers.

---

## 🛠️ Tech Stack

* **Framework:** Flutter / Dart (`sdk: >=3.0.0 <4.0.0`)
* **Local Database:** `hive`, `hive_flutter`
* **Data Visualization:** `fl_chart`
* **Document & File Handling:** `pdf`, `printing`, `path_provider`, `share_plus`, `file_picker`
* **Utilities:** `url_launcher`

---

## 📁 Directory Structure

```text
shree-electricals-manager-main/
├── android/                        # Android native project files
├── ios/                            # iOS native project files
├── linux/                          # Linux desktop runner
├── macos/                          # macOS desktop runner
├── web/                            # Web build configuration
├── windows/                        # Windows desktop runner
├── assets/
│   └── app_icon.png                # App launcher icon
├── build/
│   └── app/outputs/
│       ├── flutter-apk/
│       │   ├── app-release.apk     # Direct installable Release APK
│       │   └── app-debug.apk       # Debug APK
│       └── apk/
│           ├── release/app-release.apk
│           └── debug/app-debug.apk
├── lib/
│   ├── main.dart                   # App entry point, Hive initialization, ThemeData
│   ├── models/                     # Hive data models & generated adapters (.g.dart)
│   │   ├── area_model.dart
│   │   ├── bill_model.dart
│   │   ├── customer.dart
│   │   ├── estimation_item.dart
│   │   ├── material_item.dart
│   │   ├── note_model.dart
│   │   ├── project_model.dart
│   │   └── work_item.dart
│   ├── screens/                    # UI screens
│   │   ├── analytics_screen.dart
│   │   ├── bill_archive_screen.dart
│   │   ├── dashboard_screen.dart
│   │   ├── detail_screen.dart
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── material_flow.dart
│   │   ├── notes_screen.dart
│   │   ├── project_split_screen.dart
│   │   ├── shree_dashboard_screen.dart
│   │   ├── signup_screen.dart
│   │   └── work_flow.dart
│   ├── services/                   # Auth, backup, and PDF generation services
│   │   ├── auth_service.dart
│   │   ├── backup_service.dart
│   │   ├── pdf_helper.dart
│   │   └── pdf_service.dart
│   └── utils/
│       └── color_theme.dart        # Centralized color palette tokens
├── pubspec.yaml                    # Dependencies and asset configuration
└── README.md
```

---

## 📦 Released App Location (Direct APK)

To install and test the app directly on an Android device without building from source, use the pre-built release APK:

* **Release APK:** `build/app/outputs/flutter-apk/app-release.apk` (also available at `build/app/outputs/apk/release/app-release.apk`)
* **Debug APK:** `build/app/outputs/flutter-apk/app-debug.apk`

> **Default Login Credentials:**  
> **Username:** `admin`  
> **Password:** `admin123`  
> *(You can also tap **Fill** on the Login screen or create a new account via Sign Up.)*

---

## ⚙️ Project Setup (For Checking & Running Locally)

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.0.0 < 4.0.0`)
* Dart SDK (bundled with Flutter)
* Android Studio / VS Code with Flutter & Dart extensions, plus an Android emulator, physical device (USB debugging enabled), or Windows desktop target

### Steps to Run & Verify

1. **Navigate to the project root:**
   ```bash
   cd shree-electricals-manager-main
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run static analysis to verify code health:**
   ```bash
   flutter analyze
   ```

4. **Check connected devices:**
   ```bash
   flutter devices
   ```

5. **Run the app:**
   ```bash
   flutter run
   ```

6. **(Optional) Rebuild Hive adapters if you edit any files in `lib/models/`:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

7. **(Optional) Build a fresh Release APK:**
   ```bash
   flutter build apk --release
   ```

---

*Developed by **Sidhant Mahadik***
