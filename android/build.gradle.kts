buildscript {
    dependencies {
        classpath 'com.android.tools.build:gradle:7.3.0'
        classpath 'com.google.gms:google-services:4.4.0'  // Tambahkan ini
    }
}


### Step 4: Enable Firestore & Authentication
1. Di Firebase Console → Build → Firestore Database → Create Database
2. Pilih "Start in **test mode**" (untuk development)
3. Build → Authentication → Get Started
4. Enable "Email/Password"

## 📁 STRUKTUR PROJECT YANG SEDERHANA
```
lib/
├── main.dart
├── models/
│   ├── user_model.dart
│   ├── subject_model.dart
│   ├── quiz_model.dart
│   └── question_model.dart
├── services/
│   ├── auth_service.dart
│   └── firestore_service.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── teacher/
│   │   ├── teacher_home_screen.dart
│   │   ├── add_subject_screen.dart
│   │   ├── add_quiz_screen.dart
│   │   └── add_question_screen.dart
│   └── student/
│       ├── student_home_screen.dart
│       ├── quiz_screen.dart
│       └── result_screen.dart
└── widgets/
    └── custom_button.dart