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

```
feature/course-api-integration
```

---

# Project Structure

```
lib/
├── main.dart
├── validator.dart
├── models/
│   └── course.dart
├── services/
│   └── course_service.dart
└── Screens/
    ├── register.dart
    ├── login.dart
    ├── dashboard.dart
    ├── courses_screen.dart
    ├── course_form_screen.dart
    └── course_detail_screen.dart
```

---

# Screenshots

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
