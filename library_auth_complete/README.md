# Library Auth - Flutter starter

This package contains the complete frontend section for:
- Login with phone + password
- Registration with name + phone + password
- Profile shared by borrower and library owner
- Edit profile and logout

## Important
The app currently uses a local in-memory demo service. It lets you test the screens,
but it does NOT create real accounts on a server and it forgets demo accounts when
the app process is restarted. Replace `AuthService` with your team's API endpoints
when the backend contract is ready.

## Open in Android Studio
1. Extract the ZIP.
2. Open the `library_auth_complete` folder (the folder containing `pubspec.yaml`).
3. Make sure Android Studio has the Flutter and Dart plugins enabled.
4. Configure the Flutter SDK path in Settings > Languages & Frameworks > Flutter.
5. In the terminal at the project root, run `flutter pub get`.
6. If this folder has no `android` platform folder, run `flutter create .` once from
   the same terminal, then run `flutter pub get` again.
7. Select your phone/emulator and press Run.

## Demo account
Register a new account from the app. You can choose Borrower or Library owner for
testing. This role picker is temporary until the backend team confirms who assigns
the role during registration.
