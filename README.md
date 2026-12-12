# PillPaalala

**A mobile medication reminder and monitoring application for seniors, caregivers, and family members.**

![Version](https://img.shields.io/badge/version-1.1.0-blue)
![Platform](https://img.shields.io/badge/platform-Android-green)
![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B)
![Firebase](https://img.shields.io/badge/backend-Firebase-FFCA28)
![Security Tests](https://img.shields.io/badge/security_tests-260%2F260-brightgreen)

## Overview

PillPaalala is a mobile application designed to help senior citizens manage their daily medication schedules while allowing caregivers and family members to monitor their medication adherence.

The application provides automatic medication reminders, accessible user interfaces, real-time synchronization, and secure role-based access. It aims to reduce missed medications, simplify medication management, and improve communication between seniors and their caregivers.

## Project Objectives

- Help seniors remember their scheduled medications.
- Simplify medication and schedule management for caregivers.
- Allow family members to monitor medication adherence remotely.
- Provide an accessible and user-friendly interface for elderly users.
- Protect personal and medication records through secure authentication and authorization.

## User Roles

| Role          | Responsibilities                                                                                        |
| ------------- | ------------------------------------------------------------------------------------------------------- |
| Caregiver     | Manages senior profiles, medications, schedules, invitations, and subscription plans.                   |
| Family Member | Monitors linked senior profiles, medication schedules, and medication history through read-only access. |
| Senior        | Receives medication reminders, views daily schedules, and records medications as taken or skipped.      |

## Key Features

### Authentication and Security

- Firebase email and password authentication
- Role-based access control (RBAC)
- Secure account registration and login
- Password reset
- Account ownership protection
- Firestore security rules
- Secure, single-use invitation codes
- Invitation expiration and revocation

### Senior Profile Management

- Create and edit senior profiles
- Archive and restore senior profiles
- Manage multiple senior profiles based on subscription limits
- Link family members and senior accounts through invitations

### Medication Management

- Add and edit medications
- Configure dosage instructions
- Set multiple daily medication schedules
- Select specific medication days
- Configure medication start and end dates
- Pause and resume medications
- Automatically generate scheduled dose records

### Medication Reminders and Alarms

- Automatic medication alarm interface
- Local scheduled notifications
- Sound and vibration alerts
- 10-minute snooze functionality
- Mark medications as taken or skipped
- Offline support for previously scheduled reminders
- Configurable reminder settings

### Medication Monitoring

- Daily medication schedule
- Medication status tracking
- Medication history
- Taken, skipped, pending, and missed dose indicators
- Medication adherence monitoring
- Real-time updates across linked accounts

### Accessibility and Personalization

- Senior-friendly interface
- Large and readable action buttons
- Four adjustable text sizes
- English, Filipino, and Cebuano language support
- Personal profile management
- Persistent language and accessibility preferences

### Offline Support and Synchronization

- Firestore offline caching
- Access to previously loaded records without an internet connection
- Synchronization of pending records after reconnecting
- Connection and synchronization status indicators

## Subscription Plans

PillPaalala provides Free and Premium plans for caregiver accounts. Senior and family accounts remain free.

| Feature                     | Free     | Premium   |
| --------------------------- | -------- | --------- |
| Monthly price               | Free     | ₱99/month |
| Senior profiles             | 1        | 10        |
| Family members per senior   | 1        | 5         |
| Medication management       | Included | Included  |
| Medication reminders        | Included | Included  |
| Automatic alarms and snooze | Included | Included  |
| Medication history          | Included | Included  |
| Accessibility features      | Included | Included  |
| Offline support             | Included | Included  |

Subscription limits are enforced through both application-level validation and Firestore security rules.

**Note:** Premium checkout is currently simulated for academic demonstration purposes. No actual payment processing is implemented.

## Technology Stack

| Technology                  | Purpose                                       |
| --------------------------- | --------------------------------------------- |
| Flutter                     | Cross-platform application framework          |
| Dart                        | Application programming language              |
| Firebase Authentication     | User authentication and account management    |
| Cloud Firestore             | Cloud database and real-time synchronization  |
| Firebase Security Rules     | Server-side authorization and data protection |
| Provider                    | Application state management                  |
| Flutter Local Notifications | Scheduled notifications and medication alarms |
| Timezone                    | Timezone-aware medication scheduling          |
| Shared Preferences          | Local application preferences                 |
| Flutter Localization        | Multilingual interface                        |
| Firebase Emulator Suite     | Isolated security and database testing        |
| Node.js                     | Automated Firestore security testing          |
| Git and GitHub              | Version control and source code management    |

## System Architecture

The application follows a layered architecture that separates the user interface, application state, business logic, and data management.

```mermaid
flowchart TD
    A[Caregiver] --> D[Flutter Application]
    B[Family Member] --> D
    C[Senior] --> D

    D --> E[User Interface]
    E --> F[Provider State Management]
    F --> G[Service Layer]

    G --> H[Firebase Authentication]
    G --> I[Cloud Firestore]
    G --> J[Local Notification Service]

    I --> K[Firestore Security Rules]
    I --> L[Offline Cache]
    J --> M[Medication Alarms]
```

## Project Structure

```text
pillpaalal_flutter_project/
├── android/
├── assets/
├── lib/
│   ├── l10n/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   ├── widgets/
│   ├── firebase_options.dart
│   └── main.dart
├── scripts/
├── tests/
│   └── firestore-rules/
├── firebase.json
├── firestore.rules
├── l10n.yaml
├── pubspec.yaml
└── README.md
```

## Database Structure

The application uses Cloud Firestore as its primary database.

```text
users/
└── {userId}/
    └── memberships/
        └── {seniorId}

seniors/
└── {seniorId}/
    ├── members/
    │   └── {userId}
    ├── medicines/
    │   └── {medicineId}
    └── doses/
        └── {doseId}

invitations/
└── {invitationCode}

subscriptions/
└── {caregiverId}

senior_quotas/
└── {caregiverId}

family_quotas/
└── {seniorId}
```

## Getting Started

### Prerequisites

Ensure the following tools are installed:

- Flutter SDK
- Dart SDK
- Android Studio and Android SDK
- Java Development Kit
- Node.js and npm
- Firebase CLI
- FlutterFire CLI
- Git

### 1. Install Dependencies

Open a terminal inside the project directory.

```bash
flutter pub get
```

### 2. Configure Firebase

For a new Firebase environment, create a Firebase project and enable Email/Password Authentication and Cloud Firestore.

Install the Firebase and FlutterFire command-line tools if necessary.

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

Authenticate and configure the project.

```bash
firebase login
flutterfire configure
```

Ensure that the correct Firestore security rules are configured before using the application with a production database.

### 3. Generate Localization Files

```bash
flutter gen-l10n
```

### 4. Run the Application

Connect an Android device or start an Android emulator.

```bash
flutter devices
flutter run
```

## Testing and Quality Assurance

PillPaalala underwent automated security testing, functional regression testing, localization testing, and physical Android device testing.

### Test Results

| Testing Category                   | Result                         |
| ---------------------------------- | ------------------------------ |
| Automated Firestore security tests | 260/260 Passed                 |
| Functional regression tests        | 30/30 Passed                   |
| Subscription localization tests    | 12/12 Passed                   |
| Flutter static code analysis       | No issues found                |
| Android device testing             | Passed based on manual testing |

### Security Testing Coverage

- Authentication and account ownership
- Unauthorized account access
- Role and privilege escalation
- Senior profile permissions
- Medication management permissions
- Medication dose record protection
- Invitation creation and redemption
- Subscription access restrictions
- Free and Premium quota enforcement
- Concurrent senior profile creation
- Concurrent family invitation redemption
- Atomic write protection
- Unauthorized quota modification
- Expired subscription restrictions

### Run Automated Security Tests

Install the testing dependencies.

```bash
npm --prefix tests/firestore-rules ci
```

Run the Firestore security tests using the Firebase Emulator Suite.

```bash
firebase emulators:exec --only firestore --project demo-pillpaalala "npm --prefix tests/firestore-rules test"
```

Expected results for version 1.1.0:

```text
Tests: 260
Passed: 260
Failed: 0
```

### Run Static Code Analysis

```bash
flutter analyze
```

## Building the Android APK

Ensure that the Android release signing configuration is properly configured before building the release APK.

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Release signing credentials and private keystore files must never be committed to the repository.

## Version History

### Version 1.1.0 — December 2026

- Implemented strict caregiver, family, and senior account roles.
- Added secure invitation-based account linking.
- Introduced automatic medication alarms and snooze functionality.
- Added real-time synchronization and offline support.
- Implemented personal profile management.
- Added multilingual support and adjustable text sizes.
- Introduced Free and Premium subscription plans.
- Implemented server-side subscription quota enforcement.
- Expanded automated security testing to 260 passing tests.
- Built a signed Android release APK.

### Version 1.0.0

- Initial application release.
- Firebase Authentication integration.
- Senior profile management.
- Medication and schedule management.
- Daily medication tracking.
- Medication history.
- Basic scheduled medication notifications.

## Current Limitations

- Premium subscription payments are simulated.
- Permanent account deletion is not yet implemented.
- Alarm behavior may vary depending on Android permissions, device manufacturers, and battery optimization settings.
- Offline access is limited to previously cached records and scheduled notifications.
- The application is not intended to replace professional medical advice or emergency medical services.

## Future Enhancements

- Real payment gateway integration
- Remote missed-medication alerts
- Advanced medication adherence analytics
- Downloadable PDF medication reports
- Account deletion and membership management
- Expanded Android device compatibility testing
- iOS support

## Developer

**Liz Zaragosa**

Bachelor of Science in Information Technology  
University of Mindanao

Developed as an academic mobile application project focused on healthcare assistance, accessibility, and medication management.

## Acknowledgments

- University of Mindanao
- Flutter and Dart development community
- Firebase development platform
- Open-source package contributors

## Disclaimer

PillPaalala is an academic medication reminder and monitoring application. It is designed to assist users in following their existing medication schedules and does not prescribe medications, provide medical diagnoses, or replace professional healthcare services.

---

**PillPaalala — Helping seniors remember, helping families care.**
