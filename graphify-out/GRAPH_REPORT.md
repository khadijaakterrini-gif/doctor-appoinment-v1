# Graph Report - .  (2026-08-08)

## Corpus Check
- Corpus is ~9,321 words - fits in a single context window. You may not need a graph.

## Summary
- 287 nodes · 319 edges · 26 communities (19 shown, 7 thin omitted)
- Extraction: 97% EXTRACTED · 3% INFERRED · 0% AMBIGUOUS · INFERRED: 10 edges (avg confidence: 0.64)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Backend Auth Controller & Routes
- Doctor & Home Dashboard Screens
- Login, Register & Role Selection
- Backend npm Dependencies
- Mobile API Service & App Entry
- iOS Runner App Delegate
- Register Screen Form
- Backend Package Metadata
- Flutter Project Configuration
- Patient Dashboard Screens
- OTP Verification Screen
- Forgot Password Screen
- Reset Password Screen
- Web PWA Manifest
- Backend Test App (test.js)
- HTTP Smoke Test (test-http.js)
- Android MainActivity
- Android Manifest & Launcher Icon
- iOS App Icon Assets
- iOS Launch Screen Image
- Web PWA App Icon

## God Nodes (most connected - your core abstractions)
1. `flutter_application_1 Package Manifest` - 9 edges
2. `scripts` - 5 edges
3. `AppDelegate` - 5 edges
4. `register()` - 4 edges
5. `forgotPassword()` - 4 edges
6. `sendOtpEmail()` - 4 edges
7. `generateOtp()` - 3 edges
8. `Flutter` - 3 edges
9. `RunnerTests` - 3 edges
10. `DoctorDashboard` - 3 edges

## Surprising Connections (you probably didn't know these)
- `Dart Analyzer Configuration` --conceptually_related_to--> `flutter_application_1 Package Manifest`  [INFERRED]
  mobile-app/analysis_options.yaml → mobile-app/pubspec.yaml
- `iOS Launch Screen Assets` --conceptually_related_to--> `flutter_application_1 Package Manifest`  [INFERRED]
  mobile-app/ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md → mobile-app/pubspec.yaml
- `flutter_application_1 Package Manifest` --references--> `Flutter Web Entry Point`  [INFERRED]
  mobile-app/pubspec.yaml → mobile-app/web/index.html
- `flutter_application_1 Package Manifest` --conceptually_related_to--> `flutter_application_1`  [EXTRACTED]
  mobile-app/pubspec.yaml → mobile-app/README.md
- `register()` --calls--> `sendOtpEmail()`  [EXTRACTED]
  backend/controllers/authController.js → backend/utils/email.js

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Core App Dependencies of flutter_application_1** — mobile_app_pubspec_flutter_application_1, mobile_app_pubspec_http, mobile_app_pubspec_shared_preferences, mobile_app_pubspec_flutter_dotenv, mobile_app_pubspec_cupertino_icons [EXTRACTED 1.00]
- **Flutter Linting Setup (analyzer + flutter_lints)** — mobile_app_analysis_options_analyzer, mobile_app_analysis_options_flutter_lints, mobile_app_pubspec_flutter_lints [EXTRACTED 1.00]

## Communities (26 total, 7 thin omitted)

### Community 0 - "Backend Auth Controller & Routes"
Cohesion: 0.08
Nodes (30): adapter, bcrypt, forgotPassword(), generateOtp(), jwt, logger, login(), { Pool } (+22 more)

### Community 1 - "Doctor & Home Dashboard Screens"
Cohesion: 0.08
Nodes (27): doctor_dashboard.dart, login_screen.dart, build, _buildAppointmentItem, _buildHomeTab, _buildProfileTab, _buildScheduleTab, _buildStatCard (+19 more)

### Community 2 - "Login, Register & Role Selection"
Cohesion: 0.08
Nodes (25): forgot_password_screen.dart, FormState, MaterialPageRoute, MyApp, build, createState, dispose, _emailController (+17 more)

### Community 3 - "Backend npm Dependencies"
Cohesion: 0.09
Nodes (23): dependencies, bcrypt, cors, dotenv, express, express-rate-limit, jsonwebtoken, nodemailer (+15 more)

### Community 4 - "Mobile API Service & App Entry"
Cohesion: 0.09
Nodes (21): dart:convert, build, isLoggedIn, load, main, prefs, token, ApiService (+13 more)

### Community 5 - "iOS Runner App Delegate"
Cohesion: 0.11
Nodes (14): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, AppDelegate (+6 more)

### Community 6 - "Register Screen Form"
Cohesion: 0.11
Nodes (19): build, createState, dispose, _dobController, _emailController, _experienceController, _formKey, _genderController (+11 more)

### Community 7 - "Backend Package Metadata"
Cohesion: 0.11
Nodes (17): author, description, devDependencies, nodemon, prisma, keywords, license, main (+9 more)

### Community 8 - "Flutter Project Configuration"
Cohesion: 0.13
Nodes (15): Dart Analyzer Configuration, flutter_lints Lint Rule Set, iOS Launch Screen Assets, cupertino_icons Package (^1.0.8), .env Asset Bundled into App, flutter_application_1 Package Manifest, flutter_dotenv Package (^6.0.1), flutter_lints Dev Dependency (^6.0.0) (+7 more)

### Community 9 - "Patient Dashboard Screens"
Cohesion: 0.17
Nodes (12): build, _buildAppointmentsTab, _buildDoctorCard, _buildHomeTab, _buildProfileTab, _buildSpecialtyCard, createState, email (+4 more)

### Community 10 - "OTP Verification Screen"
Cohesion: 0.20
Nodes (10): home_screen.dart, build, createState, dispose, email, _isLoading, _otpController, OtpScreen (+2 more)

### Community 11 - "Forgot Password Screen"
Cohesion: 0.20
Nodes (10): build, createState, dispose, _emailController, ForgotPasswordScreen, _ForgotPasswordScreenState, _isLoading, _sendResetLink (+2 more)

### Community 12 - "Reset Password Screen"
Cohesion: 0.20
Nodes (10): build, createState, dispose, email, _isLoading, _newPasswordController, _otpController, _resetPassword (+2 more)

### Community 13 - "Web PWA Manifest"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

## Knowledge Gaps
- **161 isolated node(s):** `bcrypt`, `jwt`, `{ PrismaClient }`, `{ Pool }`, `{ PrismaPg }` (+156 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `dependencies` connect `Backend npm Dependencies` to `Backend Package Metadata`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `flutter_application_1 Package Manifest` (e.g. with `Dart Analyzer Configuration` and `iOS Launch Screen Assets`) actually correct?**
  _`flutter_application_1 Package Manifest` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `bcrypt`, `jwt`, `{ PrismaClient }` to the rest of the system?**
  _161 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Backend Auth Controller & Routes` be split into smaller, more focused modules?**
  _Cohesion score 0.0773109243697479 - nodes in this community are weakly interconnected._
- **Should `Doctor & Home Dashboard Screens` be split into smaller, more focused modules?**
  _Cohesion score 0.07881773399014778 - nodes in this community are weakly interconnected._
- **Should `Login, Register & Role Selection` be split into smaller, more focused modules?**
  _Cohesion score 0.07671957671957672 - nodes in this community are weakly interconnected._
- **Should `Backend npm Dependencies` be split into smaller, more focused modules?**
  _Cohesion score 0.08695652173913043 - nodes in this community are weakly interconnected._