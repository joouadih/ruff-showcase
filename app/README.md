# [Showcase] - RUFF - APP 🐶📱

Ruff is a playful and engaging Flutter application for connecting future dog owners with their ideal companions and the app is part of the Ruff ecosystem. 

🐶 The overview is described at [Dog Matchmaking](../README.md) 🐶

---

## ✨ Features

- **🐾 Swipe Dogs**: Browse and swipe through available dogs, similar to a matchmaking interface.  
- **📸 Create Dog Profile**: For buyers or caretakers, add new dog profiles with photos (validated using the dog identifier model).  
- **👀 Dog & Kennel Profiles**: View detailed information about dogs and kennels.  
- **🤖 AI-Powered Dog Validation**: Uses `tflite_flutter` to run the dog identifier model for image verification before creating a dog profile.  

---

## 🛠️ State Management & Storage

- **📦 Provider**: Used for efficient state management across the app.  
- **💾 Shared Preferences**: Stores local data such as authentication tokens, user settings, and session information.  

---

## ⚠️ Notes

- Has only been tested on Android. Except TensorFlow iOS installation, there should be no dependency or implementation issues.
- The API adress is manual set in `lib/https/RequestsConst.dart`. Did not add .env handling, since the usual package is using `assets` folder.

---

## ▶️ How to Run

### Flutter App

1. **Install dependencies**

   ```bash
   flutter pub get
1. **Running/installing application**

   ```bash
   flutter run
   flutter run --release (prod)
