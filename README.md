# HealthEdConnect

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-0553B1?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

## Description of HealthEdConnect

HealthEdConnect mobile application connect patient and servicecareprovider on single app platform. and servicecare provider share health education content in different format like article , video and infographics while the patient browser the content , bookmark and engage with content by adding comment and likes all in real time

## all screens Screenshot



## Setup Instructions

### Clone HealthEdconnect repository

```bash
git clone https://github.com/Mukunzijames/HealthEdconnect.git

cd HealthEdconnect

flutter pub get

```

### Firebase Setup

1. Create a new Firebase project at [console.firebase.google.com](https://console.firebase.google.com/).
2. Enable **Auntentication method** (Email/Password and Google Sign-In providers).
3. Enable **Cloud Firestore** and create the database.
5. Register your **Android**, **iOS**, and/or **Web** apps in the Firebase console .
6. Run the flutterfire configure to simpliy connect HealthEdconnect to firebase:

   ```bash
   flutterfire configure
   ```

7. Create `.env` file under HealthEdconnect project:

   ```
   OPENAI_API_KEY= open-ai-key
   ```

### Run the App

```bash
# iOS
flutter run

# Android
flutter run -d android

# Web
flutter run -d chrome
```

## HealthConnect Features

- **Role-based access** - signup as **servicecare provider** or as **patient**
- **Auntentication** - Email/password signup , Email verification , resetting password , and google Sign-In for patients.
- **HealthConnect Validation** - here we did inline validation on signup and login with feedback as you fill in your credentials
- **Healthconnect content analytics** - Browser Recommended content, Trending doctors , latest content post with search and filtering by category of the content
- **content creation** - servicecare provider can create articles , infographics and  Video guides 
- **AI-Assisted Drafting** - to make it more easier for Service care provider they can use AI to generate description and it use title and category and it give you description Body
- **comments && likes** - user can add likes and comment on created post
- **Bookmarks** - user can bookmark post and sync via firestore
- **In-App Notifications** - real time notifications for comment , like and new content from the servicercare provider you follow
- **profile Management** - CRUD operation on profile (create,edit,view,delete)
- **settings** - preferences lile toggle light ,dark or to make it system theme mode
- **Help center** - in app FAQ and contact
- **privacy policy** - in app policy and term of service


## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
│
├── models/
│   ├── user_model.dart
│   ├── content_model.dart
│   ├── comment_model.dart
│   └── notification_model.dart
│
├── data/
│   ├── data_provider/
│   │   ├── auth_data_provider.dart
│   │   ├── content_data_provider.dart
│   │   └── notification_data_provider.dart
│   └── repository/
│       ├── auth_repository.dart
│       ├── content_repository.dart
│       └── notification_repository.dart
│
├── providers/
│   ├── auth_provider.dart
│   ├── content_provider.dart
│   ├── notification_provider.dart
│   └── settings_provider.dart
│
├── presentation/
│   └── screens/
│       ├── splash_screen.dart
│       ├── login_screen.dart
│       ├── signup_screen.dart
│       ├── forgot_password_screen.dart
│       ├── email_verification_screen.dart
│       ├── home_screen.dart
│       ├── provider_home_screen.dart
│       ├── content_creation_screen.dart
│       ├── content_detail_screen.dart
│       ├── edit_content_screen.dart
│       ├── bookmark_screen.dart
│       ├── my_profile_screen.dart
│       ├── edit_profile_screen.dart
│       ├── notification_screen.dart
│       ├── settings_screen.dart
│       ├── help_faq_screen.dart
│       ├── help_contactus_screen.dart
│       └── privacy_policy_screen.dart
│
├── services/
│   └── ai_service.dart
│
└── utils/
    └── image_utils.dart
```

## Group 36 Members

| Name | Role | Email |
|------|------|--------|
|  Mukunzi Ndahiro James    |  Team Leader/Full-Stack    |   j.mukunzi@alustudent.com     |
|  Gloire Gwiza   | frontend      |       g.gwiza@alustudent.com |
|  Sam Rurangamirwa | UI/UX designer     |   s.rurangami@alustudent.com     |
|  Gabriel sezibera  | Research/Frontend     |   g.tuyisingi@alustudent.com    |
|  Philip Grace Mulindwa  | Research/Frontend     |   p.mulindwa@alustudent.com    |

