# Medicine Verification System

Android app (Android 8.0+) for checking medicine batches against India's CDSCO NSQ alert lists.
This repository currently implements the **Role Selection, Login, and Registration** flow.

## Tech Stack
- **Flutter & Dart** (Material 3, Portrait-only)
- **Riverpod** (`flutter_riverpod`) for state management
- **go_router** for auth-aware navigation
- **Drift (SQLite)** for local user storage
- **bcrypt** for password hashing (no plain-text passwords stored)
- **flutter_secure_storage** for session persistence

## Demo Accounts (seeded once on first launch)
| Role | Email | Password |
| :--- | :--- | :--- |
| Vendor | `vendor@demo.com` | `Vendor@123` |
| Supplier | `supplier@demo.com` | `Supplier@123` |
| Shopkeeper | `shopkeeper@demo.com` | `Shop@123` |
| Customer | `customer@demo.com` | `Customer@123` |

## Run on Your Android Phone
1. Enable **Developer Options** and **USB Debugging** on your Android phone (Android 8.0+).
2. Connect your phone to your PC via USB and accept the debugging prompt.
3. Verify your device is detected:
   ```powershell
   flutter devices
   ```
4. Run the app:
   ```powershell
   flutter run
   ```

## Build an APK
To build a release APK you can install directly on any Android 8.0+ phone:
```powershell
flutter build apk --release
```
The generated APK will be at:
`build/app/outputs/flutter-apk/app-release.apk`
