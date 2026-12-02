# Foodies Offline Demo

This build has no backend and requires no MySQL or Node server. Signup accounts and orders are saved locally on this device using SharedPreferences.

## Run
1. Extract this ZIP.
2. Open a terminal in the `foodies` folder.
3. Run `flutter pub get`.
4. Run `flutter run`.

## Important limitations
- Signup/login work locally on this device; accounts are not synced across devices and passwords are stored in local app preferences, so this is a demo only. Do not use a real/reused password.
- Food list is demo data.
- Checkout creates a local order. Payment success is simulated and explicitly marked DEMO; no real payment is taken. Razorpay/live payments require a backend for secure order creation and signature verification.
- Backend folder was removed from this offline project to avoid the broken server/database setup.
