# CampusFlow 🎓

> **Digital administrative platform for colleges in Kazakhstan.**
> Eliminating paper, reducing friction, accelerating campus life.

---

## Problem

Kazakhstan college students face daily friction:

- 📄 Paper-based certificate requests take days
- 🔍 No way to track request status in real time
- 🚶 Manual *obhodnoi* (clearance) process wastes hours
- 📣 Fragmented communication between departments and students
- 🔁 Repetitive administrative tasks across every semester

## Solution

CampusFlow is a mobile-first administrative platform that digitises these workflows end-to-end. Students submit requests from their phones. Admins review and approve in one tap. Status updates arrive as notifications instantly.

---

## Features

| Feature | Details |
|---|---|
| 🏫 College selection | Searchable list, coming-soon gate for unsupported colleges |
| 🔐 Auth | Email + password · Google Sign-In · Email verification · Session persistence |
| 📧 Domain enforcement | Only `@jihc.edu.kz` emails accepted |
| 🪪 Role system | Student · Accountant · Librarian · Vice Principal |
| 📋 Certificate requests | Full CRUD – create, view, update status, delete |
| 🔴🟠🟢 Status tracking | Requested → Accepted / Declined with live Firestore stream |
| 🔔 Notifications | In-app alerts for every status change; unread badge |
| 🛤 Digital Obhodnoi | Library · Accounting · Administration clearance tracking |
| 🌙 Dark mode | System-aware, toggleable per session |
| 📱 Responsive | Works on all Android screen sizes, no overflow errors |

---

## Tech Stack

```
Flutter 3.x          – cross-platform UI framework
Firebase Auth        – authentication & session management
Cloud Firestore      – real-time NoSQL database
Google Sign-In       – OAuth flow for institutional Google accounts
google_fonts         – Plus Jakarta Sans + Inter typography
flutter_animate      – declarative entrance animations
intl                 – date formatting
uuid                 – deterministic document IDs
```

---

## Firebase Setup

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication** → Email/Password + Google
3. Enable **Cloud Firestore** (start in test mode, then apply security rules)
4. Register your Android app (`com.yourcompany.campusflow`)
5. Download `google-services.json` → place in `android/app/`
6. Run `flutterfire configure` (recommended) **or** replace the `_firebaseOptions` constant in `main.dart` with your values

### Firestore Security Rules (production)

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
      allow read: if request.auth != null;
    }

    match /requests/{id} {
      allow read, create: if request.auth != null;
      allow update: if request.auth != null;
      allow delete: if request.auth != null
        && resource.data.studentId == request.auth.uid;
    }

    match /notifications/{id} {
      allow read, update: if request.auth != null
        && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

### Firestore Indexes required

```
Collection: requests
Composite index: studentId ASC + createdAt DESC
Composite index: status ASC + createdAt DESC
```

---

## Installation

```bash
# 1. Clone
git clone https://github.com/yourorg/campusflow.git
cd campusflow

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase (see above)

# 4. Run
flutter run

# 5. Build release APK
flutter build apk --release
```

---

## Folder Structure

```
lib/
└── main.dart          # Complete single-file app
                       # Contains: models · services · screens · widgets
                       # ─ AppState (ChangeNotifier)
                       # ─ AuthService
                       # ─ RequestService
                       # ─ NotifService
                       # ─ SplashScreen
                       # ─ CollegeSelectionScreen
                       # ─ LoginScreen / RegisterScreen / ForgotPasswordScreen
                       # ─ RoleSelectionScreen
                       # ─ StudentDashboard (Home · Requests · Obhodnoi · Profile)
                       # ─ AdminDashboard  (Dashboard · All Requests · Profile)
                       # ─ CreateRequestScreen
                       # ─ RequestDetailScreen
                       # ─ NotificationsScreen
```

---

## Screenshots

| Splash | College Selection | Login |
|---|---|---|
| *dark branded splash* | *searchable list, available badge* | *institutional email gate* |

| Student Dashboard | Create Request | Admin Panel |
|---|---|---|
| *stats + quick actions* | *8 cert types, notes* | *accept/decline with reason* |

---

## Future Improvements

- [ ] QR code scanning for obhodnoi approvals (architecture ready)
- [ ] Firebase Cloud Messaging for push notifications
- [ ] Announcement broadcast from Vice Principal to all students
- [ ] PDF certificate generation with digital stamp
- [ ] iOS support (TestFlight)
- [ ] Multi-college expansion (toggle `isAvailable` per college in Firestore)
- [ ] Biometric login (Face ID / fingerprint)
- [ ] Analytics dashboard for admins (request volume trends)
- [ ] Offline mode with local queue

---

## Contributing

PRs welcome. Please open an issue first for major changes.

## License

MIT © CampusFlow 2026