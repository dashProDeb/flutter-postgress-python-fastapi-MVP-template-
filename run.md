# How to Run the test_project App

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.10 or higher recommended)
- [Dart SDK](https://dart.dev/get-dart) (comes with Flutter)
- [Python 3.10+](https://www.python.org/downloads/) (for the backend)
- [PostgreSQL](https://www.postgresql.org/download/) (version 18 recommended)
- Android Studio or VS Code with Flutter extensions (optional, for IDE support)
- A physical device or emulator/simulator (Android/iOS/Web)

## Setup Instructions

### 1. Install Backend Dependencies

Open a terminal in the project directory and run:

```bash
cd backend
pip install -r requirements.txt
```

This will install:
- `fastapi`: The API framework
- `uvicorn`: The ASGI server
- `sqlalchemy`: ORM for database
- `psycopg2-binary`: PostgreSQL adapter

### 2. Set Up PostgreSQL Database

1. Start PostgreSQL service
2. Create the database:
   ```bash
   createdb mvp
   ```
3. The backend `database.py` connects to `postgresql://postgres@localhost/mvp` by default.

### 3. Initialize the Database

Run the backend once to create the tables:

```bash
cd backend
python -c "from database import engine, Base; Base.metadata.create_all(bind=engine)"
```

### 4. Start the Backend Server

```bash
cd backend
python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

The backend will be available at `http://127.0.0.1:8000`.

### 5. Install Flutter Dependencies

```bash
flutter pub get
```

This will install all dependencies listed in `pubspec.yaml`, including:
- `flutter`: The Flutter SDK
- `http`: ^1.2.0 - For HTTP requests to the backend
- `cupertino_icons`: ^1.0.8 - iOS style icons

### 6. Run the App

#### Option A: Run on connected device/emulator

```bash
flutter run
```

This will launch the app on the default connected device or emulator.

#### Option B: Run on a specific device

```bash
flutter run -d <device_id>
```

To list available devices:
```bash
flutter devices
```

#### Option C: Build and run web

```bash
flutter run -d web
```

The app will be available at `http://localhost:XXXX` (port assigned by Flutter).

## Project Structure

```
test_project/
├ lib/main.dart          # Main entry point - contains the UI code
├ pubspec.yaml           # Project dependencies and configuration
├ lib/                   # Dart source files
├ test/                  # Widget tests
├ android/               # Android-specific configuration
└ ios/                   # iOS-specific configuration
```

## UI Overview

The app displays an **Order Management** screen with:

1. **Item Name Text Field** - Enter the name of the item to order
2. **Quantity Text Field** - Enter the quantity (numeric keyboard)
3. **Place Order Button** - Elevated button to submit the order
4. **Order List** - Area below the button that shows received orders

## Backend Requirement

The app connects to a backend at `http://10.0.2.2:8000/orders` (Android emulator local IP). Make sure:

- The backend server is running on `localhost:8000`
- For Android emulators, the backend should be accessible at `10.0.2.2` (which redirects to the host machine's `localhost`)
- For iOS simulators, use `localhost` directly
- For physical devices, use the machine's local IP address on the same network

The backend provides these endpoints:
- `GET /orders` - Lists all orders
- `POST /orders` - Places a new order with `{ "item": "string", "qty": number }`

## Debugging

If the app doesn't show the expected UI:

1. Check the console for any Dart analysis errors
2. Run `flutter doctor` to verify the setup
3. Run `flutter pub get` to ensure all dependencies are installed
4. Try `flutter clean` followed by `flutter pub get` and `flutter run`

## Note on `material_ui` Package

This project originally included `material_ui: ^1.11.1` as a dependency. This was **removed** because it was causing the "Place Order" button (and other Material widgets) to not render properly after running the app.

The `material_ui` package re-exports `package:flutter/widgets.dart` and defines its own widget versions that can conflict with Flutter's built-in Material widgets. Since this app uses `package:flutter.material.dart` directly, the `material_ui` dependency was removed to ensure proper widget rendering.

If you need the `material_ui` package, it can be added back with careful coordination to use only its widgets throughout the app, or use Flutter's Material widgets exclusively (as done in this fix).