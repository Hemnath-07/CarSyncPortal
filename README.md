# CarSyncPortal

A responsive Flutter Web + Mobile connected-car diagnostic and customer support portal linking **Company Owners** (`/owner`), **Dealers** (`/dealer`), and **Customers** (`/customer`).

## Key Features

- **Role-Based Portal & Auth Guard (`go_router` + `usePathUrlStrategy`)**: Clean path URLs (`/login`, `/owner`, `/dealer`, `/customer`) with built-in **Demo/Mock Repository** mode to preview all three roles immediately without Firebase credentials.
- **Responsive Multi-Theme Shell**: Dark/light dashboard shell with a 6-color accent switcher tucked behind the top-bar settings gear icon.
- **Customer Dashboard (`/customer`)**: Vehicle health card (last DTC code & warranty badge), "Report an Issue" form with Firebase Storage media helper, 4-step ticket status timeline, service slot booking picker, and Quick SOS / Roadside Assistance trigger.
- **Dealer Dashboard (`/dealer`)**: Severity-sorted service triage queue (Critical first), acknowledge/assign technician actions, slide-over ticket detail drawer with message thread, and live SLA countdown timer.
- **Company Owner Dashboard (`/owner`)**: KPI cards, interactive fault severity pie chart, dealer-wise ticket bar graph (`fl_chart`), and multi-dealer escalation table highlighting recurring DTC codes.
- **Simulate Fault Debug Panel**: Trigger sample DTC events (`P0300`, `P0420`, `B1000`, `P0171`, `C0035`, `U0100`). Critical faults automatically create a linked support ticket and surface alert banners for both the assigned dealer and owner escalation queue.
- **Firebase Data Layer & RBAC Rules**: Typed models & repositories for `organizations`, `dealers`, `vehicles`, `faultEvents`, and `supportTickets`, plus production-grade `firestore.rules`.

## Local Run

```bash
flutter pub get
flutter run -d chrome
```

For static analysis and unit tests:

```bash
flutter analyze
flutter test
```

## Connect Live Firebase (`flutterfire configure`)

1. Install Firebase & FlutterFire CLI:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
2. Log in and configure your Firebase project:
   ```bash
   firebase login
   flutterfire configure
   ```
3. Deploy Firestore security rules:
   ```bash
   firebase deploy --only firestore:rules
   ```
4. Pass `DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp(...)` in `lib/main.dart`, then toggle **Live Firebase** inside the portal settings gear icon.

## Deploy to Firebase Hosting

Production deploy (`firebase.json` runs `flutter build web --release` via `predeploy`):

```bash
firebase deploy --only hosting
```

Client demo preview channel:

```bash
firebase hosting:channel:deploy client-demo
```

## Push to GitHub

```bash
git init
git add .
git commit -m "Initial commit: CarSyncPortal Flutter Web & Mobile app"
git branch -M main
git remote add origin https://github.com/Hemnath-07/CarSyncPortal.git
git push -u origin main
```
