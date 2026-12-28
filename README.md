<div align="center">

# 🎓 UniManage

### University Management & Complaint Resolution System

A Flutter app that lets students submit complaints about campus life — and lets admins review, resolve, or remove fake ones.

[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.6-4A90E2)](https://riverpod.dev)
[![Hive](https://img.shields.io/badge/Hive-2.2-FFC107)](https://docs.hivedb.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## ✨ Features

### 👨‍🎓 For Students
- 🔐 **Email + password auth** (stored locally — no backend needed)
- 📝 **Submit complaints** with title, description, and category
- 📸 **Attach a photo** of the issue (camera or gallery)
- 📍 **Tag the location** with GPS (Google Maps preview)
- 📋 **Track your complaints** in real time — see status: `pending` → `in_progress` → `resolved`
- 💾 **Save drafts** offline with SQLite before submitting
- 🌙 **Dark mode** toggle (persisted)

### 🛡️ For Admins
- 👀 **View all complaints** from every student in one place
- ✅ **Mark complaints** as `in_progress` or `resolved`
- 🗑️ **Delete fake/invalid complaints** with confirmation dialog
- 📢 **Post notices** that appear on every student's feed

### 🧰 Under the Hood
- 🎨 **Responsive layout** — 1 column on mobile, 2 on tablet, 3 on desktop
- 📦 **Offline-first** — Hive caches API responses, SQLite holds drafts
- 🔄 **Reactive state** with Riverpod providers
- 🧱 **Clean folder structure** — `models/`, `services/`, `providers/`, `screens/`, `widgets/`

---

## 📸 Screenshots

> _Add your own screenshots here after running the app_

| Login | Complaints List | Submit Complaint | Admin Panel |
|:---:|:---:|:---:|:---:|
| ![login](docs/screenshots/login.png) | ![list](docs/screenshots/list.png) | ![submit](docs/screenshots/submit.png) | ![admin](docs/screenshots/admin.png) |

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version |
|---|---|
| Flutter SDK | ≥ 3.24 |
| Dart SDK | ≥ 3.5 |
| Chrome / Edge | (for web) |
| Android Studio / VS Code | (recommended) |

### Installation

```bash
# 1. Clone the repo
git clone https://github.com/Palentoist/university_complaint_system.git
cd university_complaint_system

# 2. Install dependencies
flutter pub get

# 3. Run on your preferred platform
flutter run -d edge        # Web
flutter run -d windows     # Windows desktop
flutter run                # Android / iOS (if device connected)