# Frontend - Mini School Management Module

Flutter Web app for browsing, searching, filtering, and viewing school details.

## Tech Stack

- Flutter Web
- Dart with null safety
- Provider for state management
- HTTP package for API calls

## Run Locally

Start the backend first on `http://localhost:5000`, then run:

```bash
flutter pub get
flutter run -d chrome
```

## API URL Configuration

The default API base URL is:

```text
http://localhost:5000/api
```

For production builds, pass your deployed backend URL:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://your-backend.onrender.com/api
```

## Build

```bash
flutter build web --release
```

The production output will be created in `build/web`.
