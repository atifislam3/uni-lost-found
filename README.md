# UniFind (formerly UniLostFound) 🔍

A stunning, production-ready Android application built with Flutter & Firebase to help university students securely report, find, and claim lost items across campus.

## 🚀 Features
- **Universal Secure Login**: A unified login gateway for both Students and Admins (controlled via Firebase RTDB Rules).
- **Real-Time Data**: Instantly see newly reported items synced across all devices using Firebase Real-time Database.
- **Smart Filtering**: Quickly filter items by `Lost`, `Found`, or `Returned` status.
- **Offline Caching**: Built-in Hive integration ensures that students can browse previously loaded items even when the campus Wi-Fi drops out.
- **WhatsApp Integration**: Found an item? One tap securely launches WhatsApp to contact the original owner!
- **Cutting-Edge UI/UX**: Designed with a highly polished Material 3 aesthetic, Deep Teal/Emerald palettes, beautiful `Hero` transitions, and custom typography (Outfit font).
- **Admin Moderation**: Admins have a dedicated real-time dashboard to approve or reject pending items before they go public.
- **Free Image Hosting**: Integrated seamlessly with the ImgBB API to bypass Firebase Storage costs.

## 🛠 Tech Stack
* **Framework:** Flutter (Dart) 
* **State Management:** Riverpod 3.x (AsyncNotifier)
* **Backend:** Firebase Authentication & Realtime Database
* **Local Storage:** Hive
* **Image Hosting:** ImgBB API
* **Icons & Splash:** `flutter_launcher_icons`

## ⚙️ Setup & Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/uni-lost-found.git
   cd uni-lost-found
   ```

2. **Add your Firebase Config**
   - Download your `google-services.json` from the Firebase Console.
   - Place it in `android/app/google-services.json`.

3. **Configure Environment Variables**
   - Create a `.env` file in the root directory.
   - Add your ImgBB API key: `IMGBB_API_KEY=your_api_key_here`

4. **Run the App**
   ```bash
   flutter pub get
   flutter run
   ```

## 📦 Build for Production
To generate a release APK suitable for deployment:
```bash
flutter build apk --release
```

## 🔒 Security Note
This repository uses `.gitignore` best practices. `google-services.json`, `firebase_options.dart`, and `.env` files are ignored to protect database integrity and API quotas.
