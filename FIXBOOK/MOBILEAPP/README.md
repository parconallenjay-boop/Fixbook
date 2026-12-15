# FixBook Mobile

The Flutter Android/iOS client connects to the existing FixBook PHP API and MariaDB data. It supports customer and service-provider accounts, public service browsing, provider profiles and reviews, appointment requests, booking status management, profile editing and photos, provider category management, and expense tracking.

## Requirements

- Flutter 3.50 or newer (the project currently targets Dart 3.14).
- A running FixBook API server with the database configured. See the parent [API documentation](../API.md).
- Android emulator, iOS simulator, or a physical device able to reach the server.

## Run

From this directory:

```sh
flutter pub get
flutter run
```

The default API URL in `lib/core/api_client.dart` is `http://192.168.1.59/FIXBOOK/api/v1`, using this development computer's current Wi-Fi address. If the computer's IP address changes, update `defaultBaseUrl` in that file or use the settings button on the sign-in screen. The URL can be either the API root (ending in `/api/v1`) or the project root (for example `http://192.168.1.20/FIXBOOK`); the app appends `/api/v1` when needed.

You can also configure the API root at build/run time:

```sh
flutter run --dart-define=API_BASE_URL=http://192.168.1.20/FIXBOOK/api/v1
```

For a physical device, use the computer's LAN IP address, not `localhost`. The phone and computer must be on the same Wi-Fi/LAN; ensure the firewall permits the device to reach Apache. Use HTTPS for deployed servers; Android cleartext networking is enabled only in debug builds for local XAMPP development.

Bearer tokens are stored with the platform secure-storage service. The app uses the API's uniform JSON envelope and clears local credentials on sign-out or token expiry.

## Validate

```sh
flutter analyze
flutter test
```
