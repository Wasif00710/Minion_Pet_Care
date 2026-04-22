# Minion Pet Care

Minion Pet Care is a Flutter + Firebase pet care application with modules for auth, home, shop/cart, services/booking, pets/health, profile, and orders/payment.

## Tech Stack
- Flutter
- Riverpod
- GoRouter
- Firebase Core/Auth/Firestore/Storage/Functions
- Stripe backend via Firebase Cloud Functions

## Quick Start
1. Install Flutter and Firebase CLI.
2. Open the project root.
3. Replace `lib/firebase_options.dart` with your real FlutterFire generated file, or run `flutterfire configure`.
4. Run:
   ```bash
   flutter pub get
   flutter run -d chrome
   ```
5. For backend:
   ```bash
   cd functions
   npm install
   npm run build
   cd ..
   firebase deploy --only functions,firestore:rules,firestore:indexes,storage
   ```

## Notes
- The app is structured exactly around the final architecture from the chat.
- UI and navigation are runnable without requiring every Firebase collection to exist.
- The backend Stripe flow is implemented in `functions/src` and expects real secrets.
- Demo fallback data is used in several modules so you can test the UI quickly.
