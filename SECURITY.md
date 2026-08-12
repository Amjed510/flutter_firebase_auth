# Security notes

## Firebase configuration values are not secrets

`lib/firebase_options.dart` and `android/app/google-services.json` contain the
Firebase `apiKey`, `appId` and `projectId`. These are client identifiers that
ship inside every build and are not credentials — they cannot be removed by
keeping them out of the repository. What protects the project is server-side
configuration:

- Restrict each API key in Google Cloud Console (Android app package + SHA-1,
  iOS bundle id, HTTP referrers for web) and limit it to the APIs actually used
  (Identity Toolkit).
- Enable Firebase App Check for the Auth provider.
- Enable only the sign-in providers you use, and keep Identity Platform quotas
  and email-enumeration protection enabled.
- Any Firestore / Storage / Functions added later must be protected by security
  rules that check `request.auth`, never by client-side checks alone.

## Client-side controls implemented here

- `AuthGate` blocks access to `HomeScreen` until `user.emailVerified` is true;
  registration sends a verification email and `VerifyEmailScreen` allows
  re-sending it.
- `InputValidators` enforces email format/length and a password policy of at
  least 8 characters containing letters and digits, with a 128-character cap.
- Passwords are passed to Firebase verbatim (they are no longer trimmed, which
  silently altered the credential the user typed).
- Auth failures return generic messages; sign-in does not distinguish between
  an unknown email and a wrong password.

## Known gaps (require project-owner action)

- `android/app/build.gradle.kts` signs release builds with the debug keystore.
  Create a real signing config and keep the keystore and `key.properties` out
  of version control (both are now git-ignored).
- `firebase_core` / `firebase_auth` are one major version behind (4.x / 6.x).
  Upgrading requires manual verification on each platform.
