# How to Run the test_project App

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.10 or higher recommended)
- [Dart SDK](https://dart.dev/get-dart) (comes with Flutter)
- [Python 3.10+](https://www.python.org/downloads/) (for the backend)
- [PostgreSQL](https://www.postgresql.org/download/) (version 18 recommended)
- [Git](https://git-scm.com/downloads) (optional, for version control)
- Android Studio or VS Code with Flutter extensions (optional, for IDE support)
- A physical device or emulator/simulator (Android/iOS/Web)

## Directory Structure

```
test_project/
├── .venv/                   # Python virtual environment (created by this guide)
├── backend/                 # FastAPI backend service
│   ├── main.py              # Main backend entry point
│   ├── models.py            # SQLAlchemy models
│   ├── database.py          # Database configuration
│   └── requirements.txt     # Python dependencies
├── lib/                     # Dart source files
│   └── main.dart           # Main Flutter application code
├── pubspec.yaml             # Project dependencies and configuration
├── android/                 # Android-specific configuration
└── ios/                     # iOS-specific configuration
```

## Setup Instructions

### 1. Create and Activate Python Virtual Environment

```bash
python -m venv .venv
# Activate on Windows:
.\.venv\Scripts\activate
# Activate on macOS/Linux:
source .venv/bin/activate
```

### 2. Install Backend Dependencies

With the virtual environment activated, install the Python requirements:

```bash
cd backend
.\.venv\Scripts\pip install -r requirements.txt
```

This will install:
- `fastapi`: The API framework
- `uvicorn`: The ASGI server
- `sqlalchemy`: ORM for database
- `psycopg2-binary`: PostgreSQL adapter

### 3. Set Up PostgreSQL Database

1. Start PostgreSQL service
2. Create the database:
   ```bash
   createdb mvp
   ```
3. Verify the database was created:
   ```bash
   psql -U postgres -l
   ```

### 4. Initialize the Database Tables

```bash
cd backend
.\.venv\Scripts\python -c "from database import engine, Base; Base.metadata.create_all(bind=engine)"
```

### 5. Start the Backend Server

```bash
cd backend
.\.venv\Scripts\python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

The backend will be available at `http://127.0.0.1:8000`.

**Test the backend:**
- List orders: `curl http://127.0.0.1:8000/orders`
- Place an order: `curl -X POST http://127.0.0.1:8000/orders -H "Content-Type: application/json" -d '{"item": "Laptop", "qty": 2}'`

### 6. Install Flutter Dependencies

```bash
cd ..  # Go back to project root
flutter pub get
```

This will install all dependencies listed in `pubspec.yaml`, including:
- `flutter`: The Flutter SDK
- `http`: ^1.2.0 - For HTTP requests to the backend
- `cupertino_icons`: ^1.0.8 - iOS style icons

### 7. Run the App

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
├ .venv/                   # Python virtual environment
├── backend/               # FastAPI backend service
│   ├── main.py            # Main entry point
│   ├── models.py          # SQLAlchemy models
│   ├── database.py        # Database configuration
│   └── requirements.txt   # Python dependencies
├── lib/main.dart          # Main entry point - contains the UI code
├ pubspec.yaml             # Project dependencies and configuration
├ lib/                   # Dart source files
├ test/                  # Widget tests
├ android/               # Android-specific configuration
└── ios/                   # iOS-specific configuration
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
- `GET /orders` - Lists all orders (returns JSON array)
- `POST /orders` - Places a new order with `{ "item": "string", "qty": number }`

## Debugging

If the app doesn't show the expected UI:

1. Check the console for any Dart analysis errors
2. Run `flutter doctor` to verify the setup
3. Run `flutter pub get` to ensure all dependencies are installed
4. Try `flutter clean` followed by `flutter pub get` and `flutter run`
5. Verify the backend is running at `http://127.0.0.1:8000/docs`

## Note on `material_ui` Package

This project originally included `material_ui: ^1.11.1` as a dependency. This was **removed** because it was causing the "Place Order" button (and other Material widgets) to not render properly after running the app.

The `material_ui` package re-exports `package:flutter/widgets.dart` and defines its own widget versions that can conflict with Flutter's built-in Material widgets. Since this app uses `package:flutter.material.dart` directly, the `material_ui` dependency was removed to ensure proper widget rendering.

If you need the `material_ui` package, it can be added back with careful coordination to use only its widgets throughout the app, or use Flutter's Material widgets exclusively (as done in this fix).

## Running Both Backend and Flutter Together

1. **Terminal 1**: Start the backend
   ```bash
   cd backend
   .venv\Scripts\python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
   ```

2. **Terminal 2**: Start the Flutter app
   ```bash
   flutter run
   ```

3. The Flutter app will connect to the backend at `http://10.0.2.2:8000/orders` (Android emulator) or `http://localhost:8000/orders` (iOS simulator/physical device on same network).