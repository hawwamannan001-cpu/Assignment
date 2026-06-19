# Student Management App

## Project Description
This is a Flutter mobile application developed for student management, extended with full REST API CRUD operations using the JSONPlaceholder API.

The application includes:
- Register Screen
- Login Screen
- Dashboard Screen
- Form Validation
- Navigation between screens
- Course Management (Fetch, Add, Edit, Delete via API)

The app is built using Flutter and Dart with a clean modern UI.

---

# Student Information

## Student Name
Hawwa Mannan

## Student ID
SE 221073

---

# Features

- User Registration
- Login Authentication
- Email Validation
- Password Validation
- Gender Selection
- Dashboard Navigation
- Subject List
- Logout Functionality
- Fetch Courses from API (GET)
- Add New Course (POST)
- Edit Existing Course (PUT)
- Delete Course with Confirmation (DELETE)
- Loading, Success, and Error State Handling
- Pull-to-Refresh
- Clean Service Layer Architecture

---

# Technologies Used

- Flutter
- Dart
- Material Design
- HTTP Package
- JSONPlaceholder REST API

---

# API Used

**JSONPlaceholder** — `https://jsonplaceholder.typicode.com`

> A free fake REST API used for testing and development.

### Documentation Followed
https://jsonplaceholder.typicode.com/guide

### Endpoints Used

| Operation | Method | Endpoint |
|-----------|--------|----------|
| Fetch courses | GET | `/posts` |
| Add course | POST | `/posts` |
| Update course | PUT | `/posts/:id` |
| Delete course | DELETE | `/posts/:id` |

---

# Branch Name

Base assignment branch:
```
feature/course-api-integration
```

This extension (offline support, state management, repository pattern) lives on:
```
feature/offline-cache-and-state-manangement
```

---

# Project Structure

```
lib/
├── main.dart
├── validator.dart
├── core/
│   └── connectivity_service.dart        # online/offline detection
├── local/
│   └── course_local_data_source.dart    # Hive-backed local cache
├── repository/
│   └── course_repository.dart           # decides API vs local cache
├── providers/
│   └── course_provider.dart             # ChangeNotifier state management
├── models/
│   └── course.dart
├── services/
│   └── course_service.dart              # API calls only
└── Screens/
    ├── register.dart
    ├── login.dart
    ├── dashboard.dart
    ├── courses_screen.dart
    ├── course_form_screen.dart
    └── course_detail_screen.dart
```

---

# Offline Support, State Management & Repository Pattern (Extension)

This extension adds offline-first persistence, a proper state management
layer, a repository pattern, and optimistic UI updates on top of the
features above.

## Tools & Packages Added

| Concern                | Package                | Why                                                              |
|-------------------------|-------------------------|--------------------------------------------------------------------|
| State management        | `provider`              | Official, lightweight ChangeNotifier-based state management        |
| Local/offline storage   | `hive`, `hive_flutter`  | Fast key-value NoSQL store, no SQL boilerplate needed               |
| Connectivity detection  | `connectivity_plus`     | Lets the repository know whether to call the API or use the cache  |

```yaml
provider: ^6.1.2
hive: ^2.2.3
hive_flutter: ^1.1.0
path_provider: ^2.1.4
connectivity_plus: ^6.0.5
```

Run `flutter pub get` after pulling this branch.

## Architecture

Strict one-directional data flow, as required:

```
UI (CoursesScreen)
   │  reads state from / calls methods on
   ▼
CourseProvider          (State Management — ChangeNotifier)
   │  delegates data decisions to
   ▼
CourseRepository         (Repository Pattern)
   │            │
   ▼            ▼
CourseService   CourseLocalDataSource
(API / HTTP)    (Hive local DB)
```

- **`CourseService`** — API calls only (GET/POST/PUT/DELETE). No caching,
  no state.
- **`CourseLocalDataSource`** — wraps a Hive box (`courses_box`); exposes
  `cacheCourses()`, `getCachedCourses()`, `getLastSyncTime()`, `saveAll()`.
- **`ConnectivityService`** — thin wrapper over `connectivity_plus`.
- **`CourseRepository`** — the decision-maker. On `getCourses()`: checks
  connectivity → if online, fetches from the API and refreshes the Hive
  cache; if offline (or the API call fails), reads straight from Hive and
  flags the result as `fromCache: true` with a last-synced timestamp.
  Create/update/delete are forwarded to the API, with `persistLocalSnapshot()`
  letting the provider keep the cache consistent with the optimistic UI.
- **`CourseProvider`** — owns all UI-relevant state via a `CourseViewStatus`
  enum (`initial`, `loading`, `loaded`, `empty`, `error`), the current
  (search-filtered) list, `isFromCache`/`lastSyncTime`, and optimistic
  add/edit/delete methods with automatic rollback on failure.
- **`CoursesScreen`** — UI only. No direct API/Hive access; it reads
  `CourseProvider` via `Consumer`/`context.read` and renders the right
  widget for each `CourseViewStatus`.

## Offline & State Management Approach (Short Summary)

- Every successful API fetch is cached into Hive (`courses_box`) along
  with a `last_sync_at` timestamp.
- On load/refresh, the repository checks connectivity first: online →
  fetch + refresh cache; offline (or API failure) → silently fall back to
  the cached list instead of showing an error, and the UI shows an
  **"Offline — last synced Xm ago"** banner.
- `setState` was removed from the data layer entirely. All course data and
  loading/success/error/empty state now lives in `CourseProvider`
  (`ChangeNotifier`), consumed through `provider`. The UI switches on an
  explicit `CourseViewStatus` enum instead of combining ad-hoc booleans.
- **Optimistic updates:** add/edit/delete update the in-memory list and
  the UI immediately, fire the API call in the background, persist the
  confirmed list to Hive on success, and roll the list back to its
  previous state (with an error snackbar) if the API call fails.
- **Extra UX:** pull-to-refresh, a live search/filter bar (by title or
  description), a distinct empty-state UI, and a distinct error state with
  a Retry button.

## How to Test Offline Behavior

1. Launch the app with internet access so the cache gets populated.
2. Turn off Wi-Fi/mobile data.
3. Pull-to-refresh or relaunch the app — the cached course list should
   load instantly with the offline banner shown.
4. Try adding/editing/deleting a course while offline to see the
   optimistic update followed by a rollback + error snackbar.

> **Note on screenshots:** the screenshots below are from the base CRUD
> assignment. New screenshots specifically showing the **offline banner**,
> **search bar**, and **optimistic delete** should be captured on a real
> device/emulator (not available in this dev environment) and added here.

---



## Register Screen
![Register Screen](lib/screenshots/register.png)

## Login Screen
![Login Screen](lib/screenshots/login.png)

## Dashboard Screen
![Dashboard Screen](lib/screenshots/dashboard.png)

## Courses List (Read - GET)
![Courses List](lib/screenshots/courses_list.png)

## Add Course (Create - POST)
![Add Course](lib/screenshots/add_course.png)

## Edit Course (Update - PUT)
![Edit Course](lib/screenshots/edit_course.png)

## Delete Confirmation (Delete - DELETE)
![Delete Course](lib/screenshots/delete_course.png)
