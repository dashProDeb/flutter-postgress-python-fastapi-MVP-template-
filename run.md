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
├── backend/                 # FastAPI backend service
│   ├── .venv/               # Python virtual environment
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

## First-Time Setup
_Complete these steps once, on a fresh clone or new machine._

### 1. Create and Activate Python Virtual Environment

```bash
cd backend
python -m venv .venv
# Activate on Windows:
.venv\Scripts\activate
# Activate on macOS/Linux:
source .venv/bin/activate
```

### 2. Install Backend Dependencies

With the virtual environment activated, install the Python requirements:

```bash
.venv\Scripts\pip install -r requirements.txt
```

This will install:
- `fastapi`: The API framework
- `uvicorn`: The ASGI server
- `sqlalchemy`: ORM for database
- `psycopg2-binary`: PostgreSQL adapter

### 3. Set Up PostgreSQL Database

1. Start PostgreSQL service
2. Create the database **once only**:

   ```bash
   createdb mvp
   ```

   _Tip:_ If the database already exists, re-running this will show `database "mvp" already exists` — simply skip it. You can check with `psql -U postgres -l`.

### 4. Initialize the Database Tables

No manual step is needed — `main.py` line 9 runs `Base.metadata.create_all()` automatically when the backend starts for the first time.

### 5. Install Flutter Dependencies

From the project root:

```bash
flutter pub get
```

This installs `http`, `cupertino_icons`, and other dependencies. Re-run only if `pubspec.yaml` changes or after a fresh clone.

### 6. Verify the Backend Starts Correctly

```bash
cd backend
.\.venv\Scripts\python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

Visit `http://127.0.0.1:8000/docs` to see the API docs. Stop this server (Ctrl+C) — we'll start it again in the "Run After Setup" section.

## Run After Setup
_You only need to do these two steps every time you want to run the project._

### Terminal 1 — Start the Backend

```bash
cd backend
.\.venv\Scripts\activate          # Windows
# or: source .venv/bin/activate   # macOS/Linux
.\.venv\Scripts\python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

### Terminal 2 — Start the Flutter App

From the project root:

```bash
flutter run
```

_Alternatives:_ `flutter run -d <device_id>`, `flutter devices`, `flutter run -d web`.

### Connection Notes

- Android emulator: backend reachable at `http://10.0.2.2:8000/orders`
- iOS simulator: use `http://localhost:8000/orders`
- Physical device on same LAN: use `http://192.168.0.203:8000/orders` (replace with your computer's local IP if different)
- Verify the backend is running at `http://127.0.0.1:8000/docs` (or `http://0.0.0.0:8000/docs` if you started uvicorn with `--host 0.0.0.0`)

```

## Run on Physical Device

_When running the Flutter app on a physical Android phone (not an emulator)._

### 1st Time Physical Device Run
_Complete these steps the very first time you run on a physical phone._

1. **Enable USB Debugging on your phone:**
   - Settings → Developer options → USB Debugging (toggle on)
   - If Developer options is not visible: Settings → About phone → Tap "Build number" 7 times to enable developer mode.

2. **Connect phone to PC via USB cable.**

3. **Allow USB debugging permission** on your phone when prompted.

4. **Verify Flutter sees your phone:**
   ```bash
   flutter devices
   ```
   You should see your phone listed (e.g., `sdk gphone64 x86 64` or your phone's model name).

5. **Restart the backend with network binding** (crucial for physical devices):
   ```bash
   cd backend
   .\.venv\Scripts\python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```
   - The `--host 0.0.0.0` flag makes the backend listen on all network interfaces, not just localhost.

6. **Run Flutter on the physical phone:**
   ```bash
   flutter run
   ```
   - Flutter will build and install the app on your phone.

7. **Test the backend connection:**
   - On your phone, open a browser and go to:
     ```
     http://192.168.0.203:8000/docs
     ```
   - You should see the FastAPI docs page. If it loads, the connection is working.

8. **If `192.168.0.203` doesn't work:** Find your computer's actual local IP:
   ```cmd
   ipconfig
   ```
   Look for the IPv4 address under your Wi-Fi adapter, and use that IP instead of `192.168.0.203` in the steps below.

### Next Time (Subsequent) Physical Device Run
_You only need to do these steps every time after the first time._

1. **Ensure the backend is running with `0.0.0.0`:**
   - If you stopped the backend, restart it:
     ```bash
     cd backend
     .\.venv\Scripts\activate
     .\.venv\Scripts\python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
     ```

2. **Run Flutter on the physical phone:**
   ```bash
   flutter run
   ```
   - No need to re-enable USB debugging unless it was disabled.

3. **Verify connection (optional):**
   - Open `http://192.168.0.203:8000/docs` in a browser on your phone to confirm the backend is reachable.

### Connection Notes for Physical Device
- **Android emulator:** `http://10.0.2.2:8000/orders` (no extra setup needed)
- **iOS simulator:** `http://localhost:8000/orders`
- **Physical device on same LAN:** `http://192.168.0.203:8000/orders` (replace with your computer's actual local IP if different)
- Make sure both phone and computer are on the **same Wi‑Fi network**.
- Some public Wi‑Fi networks isolate clients (won't allow phone ↔ computer communication). Use a home or office Wi‑Fi for best results.

```

## UI Overview

The app displays an **Order Management** screen with:

1. **Item Name Text Field** - Enter the name of the item to order
2. **Quantity Text Field** - Enter the quantity (numeric keyboard)
3. **Place Order Button** - Elevated button to submit the order
4. **Order List** - Area below the button that shows received orders

## Backend Requirement

The app connects to a backend at `http://10.0.2.2:8000/orders` (Android emulator local IP). Make sure:

- The backend server is running on `0.0.0.0` (or your computer's local IP) so it accepts connections from other devices on the same Wi‑Fi network
- For Android emulators, the backend should be accessible at `10.0.2.2` (which redirects to the host machine's `localhost`)
- For iOS simulators, use `localhost` directly
- **For physical devices**, use your computer's local IP address on the same network (e.g., `http://192.168.0.203:8000/orders`)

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

The `material_ui` package re-exports `package:flutter.widgets.dart` and defines its own widget versions that can conflict with Flutter's built-in Material widgets. Since this app uses `package:flutter.material.dart` directly, the `material_ui` dependency was removed to ensure proper widget rendering.

If you need the `material_ui` package, it can be added back with careful coordination to use only its widgets throughout the app, or use Flutter's Material widgets exclusively (as done in this fix).

