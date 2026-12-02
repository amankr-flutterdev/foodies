# Foodies — Flutter app + Node.js API

This archive includes the Flutter Android app and the Node.js/Express + SQLite backend.

## Important configuration before running

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml` (Dart `^3.13.1`).
- Node.js 18 or newer.
- Phone and development PC on the same Wi-Fi when testing on a physical Android phone.
- Razorpay **Test Mode** credentials to test checkout. SMTP and Firebase credentials are optional integrations.

## Start the backend on Windows

1. Run `START_FOODIES_BACKEND.bat` or open a terminal in `backend`.
2. On first run, `.env` is created and a private JWT secret is generated. Add your Razorpay Test Mode `RAZORPAY_KEY_ID` and `RAZORPAY_KEY_SECRET` to `backend/.env` before testing payments. Configure SMTP and `PASSWORD_RESET_BASE_URL` if you want email delivery/password reset links.
3. Install packages and start the API:

```powershell
cd backend
npm install
npm start
```

4. Open `http://127.0.0.1:3000/health` on the same PC. It should return `{ "ok": true, ... }`.

The database is created automatically at `backend/data/foodies.sqlite`. Keep `backend/.env` private; never share secrets or upload them to source control.

## Connect Flutter to the backend

The app accepts `API_BASE_URL` at build/run time. The configured development PC Wi-Fi IPv4 is `192.168.29.33`. If it changes, update this URL using `ipconfig`:

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=http://192.168.29.33:3000
```

For the Android emulator, use `http://10.0.2.2:3000`. A physical phone cannot use `127.0.0.1` to reach the PC. Allow inbound TCP port 3000 in Windows Firewall if the phone cannot connect. Local HTTP is enabled for development only; use HTTPS for public/production hosting.

## Implemented API

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Backend health check |
| POST | `/auth/register` | Create account, bcrypt password hash, return JWT |
| POST | `/auth/login` | Authenticate email/mobile and password, return JWT |
| GET | `/auth/me` | Current authenticated user |
| POST | `/auth/forgot-password` | Request a time-limited reset link by email |
| POST | `/auth/reset-password` | Consume reset token and set a new password |
| GET | `/foods` | Active food catalog |
| POST | `/orders` | Create order; total is calculated on the server |
| POST | `/payment/create` | Create Razorpay order for the authenticated user's order |
| POST | `/payment/verify` | Verify signature and captured payment before confirmation |
| GET | `/orders` | List the authenticated user's orders |
| GET | `/orders/:id` | Read only the authenticated user's order |
| POST | `/users/fcm-token` | Save authenticated user's FCM token |

Order and payment endpoints require `Authorization: Bearer <JWT>`. Passwords are hashed with bcrypt; order ownership is enforced by the API. Existing SQLite databases are migrated to include user ownership, but historical orders created before accounts existed cannot automatically be assigned to a new user.

## Integrations and limitations

- Razorpay is **not ready for payment until valid Test Mode keys are entered**. Keep the key secret only on the backend.
- SMTP email is optional and only works with valid SMTP credentials/app password.
- Password reset email needs a working `PASSWORD_RESET_BASE_URL` page that accepts `token` and `email` and calls `/auth/reset-password` with the new password. The backend endpoints are included; this ZIP does not include a hosted reset webpage.
- FCM tokens can be registered, but actual server-originated push delivery still requires Firebase Admin/service-account configuration and notification-send logic. Local/in-app notifications are separate.
- The app has no admin dashboard/food-management API or COD payment flow in this version.
- No software archive can guarantee zero issues across every PC, network, Android version, or third-party account. Run the setup and tests in your environment before publishing.
