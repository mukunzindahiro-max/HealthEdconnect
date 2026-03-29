# HealthEdConnect

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-0553B1?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

## Description of HealthEdConnect

HealthEdConnect mobile application connect patient and servicecareprovider on single app platform. and servicecare provider share health education content in different format like article , video and infographics while the patient browser the content , bookmark and engage with content by adding comment and likes all in real time

## all screens Screenshot

<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 07 01" src="https://github.com/user-attachments/assets/d5319ad0-88ab-4682-abdc-75ee718ca57d" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 06 53" src="https://github.com/user-attachments/assets/48ecd30a-fba1-4ce1-b0d5-fb6efa0ca239" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 10 51" src="https://github.com/user-attachments/assets/d61cffb8-47bb-41bc-a557-aa5253e8729f" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 14 18" src="https://github.com/user-attachments/assets/9869930c-cfee-4751-af33-bbb15e2d8866" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 14 40" src="https://github.com/user-attachments/assets/9482e8b5-df84-4175-8c7a-3e206ff580ea" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 14 48" src="https://github.com/user-attachments/assets/bf189639-f724-426e-9d36-da5d20583cd2" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 16 41" src="https://github.com/user-attachments/assets/09e2f903-e465-4a22-89d8-36f2ab65c16d" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 16 50" src="https://github.com/user-attachments/assets/887bd55a-62e8-4608-9667-c59cf89eca88" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 17 41" src="https://github.com/user-attachments/assets/77c4fe34-5c2d-4767-ab72-f1fab910c763" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 17 49" src="https://github.com/user-attachments/assets/c932d086-5a21-4d7f-9ede-779202713a5d" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 18 22" src="https://github.com/user-attachments/assets/bd592858-24de-4427-ae83-7d2afe33719c" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 18 30" src="https://github.com/user-attachments/assets/d90285fa-d025-4fea-8726-d745845737d1" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 18 34" src="https://github.com/user-attachments/assets/c6039669-14a3-482b-a756-9c3bc81f4dcf" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 20 09" src="https://github.com/user-attachments/assets/818d2461-2456-4fb3-93ee-423a8b187b2b" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 21 19" src="https://github.com/user-attachments/assets/799f4a83-e2d0-4fbd-b020-00b26ff816ca" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 21 22" src="https://github.com/user-attachments/assets/704c14bc-4d3b-4a08-8229-235bf48af609" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 21 25" src="https://github.com/user-attachments/assets/c1455707-05f9-4a8b-b860-5ca251527203" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 21 35" src="https://github.com/user-attachments/assets/7f64766c-b422-402a-8930-40d5a0cd28e6" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 21 40" src="https://github.com/user-attachments/assets/41fdf89b-0d41-41a2-a052-00ff8166531c" />
<img width="200" height="434" alt="Simulator Screenshot - iPhone 16e - 2026-03-29 at 13 21 44" src="https://github.com/user-attachments/assets/daaac8d0-4d4e-4ff5-a118-b96e77c1e460" />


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

