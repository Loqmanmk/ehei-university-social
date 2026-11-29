# Mobile release signing

The repository intentionally does not contain Android keystores, passwords, or
Apple signing certificates. Production signing must be supplied by protected
GitLab variables and configured in the release job.

Before publishing:

1. Create the Android Play App Signing key and store it outside Git.
2. Add the keystore and passwords as protected/masked CI variables.
3. Configure the Android release `signingConfig` from those variables.
4. Configure the Apple Team, provisioning profile, and App Store Connect API
   key in a protected macOS runner.
5. Build with the production OIDC redirect scheme and an HTTPS API URL.

Debug builds remain available locally; a debug-signed APK must never be
uploaded to Play Store or used as a production artifact.
