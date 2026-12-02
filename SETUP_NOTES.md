# Foodies setup notes

## Backend

The backend uses Node.js + Express + SQLite. No MySQL installation is required. Run `START_FOODIES_BACKEND.bat` from the project root. It creates `backend/.env` on first run and generates a private JWT secret. Enter Razorpay Test Mode credentials before testing payments. Keep `.env` private.

## Flutter connection

For a physical Android phone, run from the project root:

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=http://192.168.29.33:3000
```

The configured PC Wi-Fi IPv4 is `192.168.29.33`; phone and PC must share the same Wi-Fi. If your PC address changes, update the URL using `ipconfig`. For Android Emulator, use `http://10.0.2.2:3000`. Windows Firewall may need an inbound TCP rule for port 3000. Use HTTPS for public hosting.

## Security and integrations

- Signup/Login are server-side endpoints (`/auth/register`, `/auth/login`) with bcrypt password hashes and JWT sessions.
- Order and payment endpoints require a bearer token and verify order ownership.
- Razorpay Test Mode keys are required for payment testing; never put the secret in Flutter.
- SMTP is optional. Password reset emails require a working `PASSWORD_RESET_BASE_URL` webpage that reads the `token` and `email` query parameters and calls `/auth/reset-password` with the new password.
- FCM token registration is implemented; actual server push delivery needs Firebase Admin credentials and send logic. Local notifications are separate.
- No admin dashboard, admin food management, or COD flow is included in this version.
