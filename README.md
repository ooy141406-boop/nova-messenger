# Nova Messenger — starter foundation

This is the first development milestone, not a finished Telegram clone.

## Included
- Flutter Android starter UI
- Node.js/TypeScript API
- Email one-time-code (OTP) authentication
- PostgreSQL + Prisma schema
- Socket.IO realtime messaging foundation
- Docker Compose for local PostgreSQL
- Environment-based email provider configuration

## Requirements
- Flutter stable + Android SDK
- Node.js 20+
- PostgreSQL (or Docker)

## Backend setup
```bash
cd server
cp .env.example .env
npm install
npx prisma generate
npx prisma migrate dev --name init
npm run dev
```
Configure `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM`.
For a hosted email provider, use its SMTP credentials. Do not put credentials in the Flutter app.

## Flutter setup
```bash
cd android_app
flutter pub get
flutter run
```
Set the API base URL in `lib/config.dart`. For Android emulator, use `http://10.0.2.2:3000`.
For a physical phone, use your computer's LAN IP during local testing.

## Deployment notes
- Render Web Service runs the Node backend.
- Use a managed PostgreSQL database for persistent data.
- A 5 GB Render Key Value instance is NOT the web server; it is a separate Redis-compatible service.
- Store uploads in object storage, not the server's ephemeral filesystem.
- Add a persistent Redis/Key Value service later for queues, presence, and scaling.
- Render plan and service details must be checked in your dashboard before deployment.

## Security work required before production
Rate-limit OTP requests and verification, add abuse controls, validate uploads, enforce authorization on every chat operation, use HTTPS, rotate secrets, add backups, and conduct a security review. This starter stores hashed OTP codes and expires them.
