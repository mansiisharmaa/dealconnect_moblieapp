# DealConnect

DealConnect is a Flutter app for managing deals with buyer, seller, and admin roles. The project uses Firebase Authentication for sign-in and Cloud Firestore for role and deal data.

## Screenshots

| Buyer dashboard · Demo data | Sign-in |
| --- | --- |
| <img src="dealconnect-dashboard-demo.jpg" alt="DealConnect buyer dashboard with fictional listings" width="300"> | <img src="dealconnect.jpg" alt="DealConnect sign-in screen" width="300"> |

Captured from the running Flutter web build at a phone-sized viewport. The dashboard uses fictional property listings and an illustrative listing photo.

<details>
  <summary>Play GIF preview</summary>
  <p><img src="dealconnect-preview.gif" alt="DealConnect sign-in and demo buyer dashboard" width="320"></p>
  <p>Slideshow of screenshots from the running Flutter app.</p>
</details>

## Workflow

1. A buyer or seller registers.
2. An admin reviews the account for approval.
3. Approved users open the dashboard for their role. Firestore listeners update deal screens when records change.

The project also includes Firebase Storage, image picking, and URL handling dependencies. The Flutter entry point is [`lib/main.dart`](lib/main.dart).

## Local setup

1. Install a Flutter SDK that satisfies the Dart constraint in [`pubspec.yaml`](pubspec.yaml), and start an Android emulator or connect an Android device.
2. Create a development Firebase project and enable Email/Password Authentication, Cloud Firestore, and Cloud Storage. With the Firebase and FlutterFire CLIs installed and authenticated, run `flutterfire configure` from the project root to generate `lib/firebase_options.dart` for your project.
3. Configure database and storage rules for your test users and create test accounts with the roles expected by the app. Account approval and deal access depend on your Firebase data and rules.
4. Install the Flutter dependencies and run the app.

```sh
flutter pub get
flutter run
```

[View the developer portfolio](https://mansiisharmaa.github.io/myportfolio/#dealconnect)


