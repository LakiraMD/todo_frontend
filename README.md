# 📝 Flutter Todo App

A simple and efficient **Todo application built with Flutter**, connected to a **Node.js / Express backend**.
Supports authentication and full Todo management using REST APIs.

---

## 🚀 How to Run

### 1️⃣ Setup Backend

Make sure the backend server is running.

```
http://localhost:3000
```

---

### 2️⃣ Configure API Base URL

Open:

```
lib/services/api_service.dart
```

Set `baseUrl` according to your platform:

* **Web / iOS Simulator**

  ```
  http://localhost:3000
  ```

* **Android Emulator**

  ```
  http://10.0.2.2:3000
  ```

---

### 3️⃣ Install Dependencies & Run App

```bash
flutter pub get
flutter run
```

---

## 🛠 Features

* 🔐 **Authentication** – Login & Register using JWT
* 📋 **Todo CRUD** – Create, Read, Update, Delete Todos
* ⚡ **Instant Updates** – UI refreshes after API calls
* 🎨 **Priority Levels** – Low, Medium, High

---

## 📂 Project Structure

```
lib/
├── screens/    # UI Screens (Login, Register, Home)
├── services/   # API Service & Token Storage
├── models/     # Data Models (Todo)
```

---
