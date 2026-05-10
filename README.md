# TharaGenix

A full-stack veterinary livestock management platform for tracking artificial insemination schedules, animal health records, and clinic inventory. Built with a Node.js REST API backend and a Flutter mobile application.

---

## Table of Contents

1. [About](#about)
2. [Tech Stack](#tech-stack)
3. [Architecture](#architecture)
4. [Features](#features)
5. [API Reference](#api-reference)
6. [Database Schema](#database-schema)
7. [Project Structure](#project-structure)
8. [Getting Started](#getting-started)
9. [License](#license)

---

## About

TharaGenix addresses operational challenges faced by veterinary professionals who manage large numbers of livestock across multiple farms. The platform replaces manual logbooks with a structured, searchable system for artificial insemination cycles, treatment histories, and medical inventory -- and sends automated reminders for critical events like calving windows and heat cycles.

The backend exposes a RESTful API consumed by a Flutter mobile client. Veterinarians register via OTP-based phone authentication, undergo admin approval, and then manage their farmer networks, animal records, and AI schedules through the app. The system supports three user roles -- Doctor, AI Practitioner, and Admin -- each with scoped access to relevant functionality.

The platform integrates with AWS S3 for document and image storage, Firebase Cloud Messaging for push notifications, and an SMS gateway for farmer-facing alerts. A daily cron job handles time-sensitive reminders for upcoming calving periods and heat detection windows.

---

## Tech Stack

### Backend

| Layer              | Technology                          |
|--------------------|-------------------------------------|
| Runtime            | Node.js                             |
| Framework          | Express.js 5.x                      |
| Database           | MySQL with Sequelize ORM 6.x        |
| Authentication     | JWT, bcrypt, OTP via SMS            |
| File Storage       | AWS S3 with pre-signed URLs         |
| Push Notifications | Firebase Cloud Messaging (FCM)      |
| Scheduling         | node-cron                           |
| Cloud Tasks        | Google Cloud Tasks                  |
| File Upload        | Multer (5 MB limit)                 |

### Mobile Application

| Layer              | Technology                          |
|--------------------|-------------------------------------|
| Framework          | Flutter (Dart SDK 3.7+)             |
| HTTP Client        | http 1.2                            |
| Notifications      | Firebase Messaging, flutter_local_notifications |
| Charts             | fl_chart, pie_chart                 |
| Permissions        | permission_handler                  |
| Local Storage      | shared_preferences                  |
| Contacts           | flutter_contacts                    |
| Fonts              | google_fonts                        |

---

## Architecture

```
                                 +------------------+
                                 |   AWS S3         |
                                 |   (File Storage) |
                                 +--------+---------+
                                          |
+------------------+    HTTPS    +--------+---------+    MySQL
|  Flutter Mobile  +------------>+  Express.js API  +----------->  Database
|  Application     +<------------+  (Node.js)       +<-----------
+------------------+             +----+--------+----+
                                      |        |
                              +-------+--+  +--+----------+
                              | Firebase  |  | SMS Gateway |
                              | (FCM)     |  | (OTP/Alerts)|
                              +-----------+  +-------------+
```

The backend follows a service-layer architecture:

- **Routes** define HTTP endpoints and apply middleware (authentication, role checks).
- **Controllers** handle request parsing, input validation, and response formatting.
- **Services** contain business logic, database queries, and third-party integrations.
- **Models** define Sequelize ORM schemas mapped to MySQL tables.
- **Middleware** handles JWT verification, role-based access control, and webhook authentication.

---

## Features

### Veterinarian / AI Practitioner

- Register with professional credentials (veterinary degree, registration number, specialization) and undergo admin approval.
- Manage farmer records with contact details, photos, and WhatsApp numbers.
- Register animals with species, breed, milk yield, and system-generated unique IDs.
- Record artificial insemination events with straw type, oestrus dates, calving windows, and service fees.
- Track AI status lifecycle: Injected through Success, with automated reminders at each stage.
- Log treatments with tentative diagnosis, prescribed drugs (name and quantity), and clinical notes.
- Manage medical inventory with quantity tracking, search, and full audit history.
- Receive push notifications for calving alerts and heat cycle reminders.

### Admin

- Review and approve or reject new veterinarian registrations with recorded reasons.
- Revoke active accounts with documented justification.
- View aggregate dashboard statistics across all doctors, animals, and farmers.
- Administer master data: species, breeds, calving periods, and straw types.
- Monitor active and revoked user lists.

### Farmer (via SMS)

- Receive automated SMS alerts when calving windows approach.
- Receive heat cycle detection reminders tied to insemination records.

---

## API Reference

Base path: `/api`

### Authentication

| Method | Endpoint              | Description             | Auth     |
|--------|-----------------------|-------------------------|----------|
| POST   | /auth/send-otp        | Send OTP to mobile      | Public   |
| POST   | /auth/verify-otp      | Verify OTP and login    | Public   |

### Profiles

| Method | Endpoint                          | Description                    | Auth       |
|--------|-----------------------------------|--------------------------------|------------|
| POST   | /profile                          | Create profile                 | Public     |
| POST   | /profile/check-exists             | Check if profile exists        | Public     |
| POST   | /profile/login-mobile             | Login with mobile              | Public     |
| GET    | /profile/me                       | Get current user profile       | Protected  |
| PUT    | /profile/me                       | Update current user profile    | Protected  |
| DELETE | /profile/me                       | Delete account                 | Protected  |
| GET    | /profile/:id/stats                | Dashboard statistics           | Public     |
| GET    | /profile/all                      | List all profiles              | Admin      |
| POST   | /profile/acknowledge-approval     | Acknowledge approval status    | Protected  |

### Farmers

| Method | Endpoint              | Description             | Auth       |
|--------|-----------------------|-------------------------|------------|
| GET    | /farmers              | List all farmers        | Protected  |
| POST   | /farmers              | Create farmer           | Protected  |
| GET    | /farmers/:id          | Get farmer by ID        | Protected  |
| PUT    | /farmers/:id          | Update farmer           | Protected  |
| DELETE | /farmers/:id          | Delete farmer           | Protected  |

### Animals

| Method | Endpoint                              | Description                    | Auth       |
|--------|---------------------------------------|--------------------------------|------------|
| GET    | /animals                              | List all animals               | Protected  |
| POST   | /animals                              | Create animal                  | Protected  |
| GET    | /animals/farmer/:farmerId             | Get animals by farmer          | Protected  |
| GET    | /animals/:id                          | Get animal by ID               | Protected  |
| PUT    | /animals/:id                          | Update animal                  | Protected  |
| DELETE | /animals/:id                          | Delete animal                  | Protected  |
| GET    | /animals/:id/ai-records               | Get AI records for animal      | Protected  |
| POST   | /animals/:id/ai-records               | Create AI record for animal    | Protected  |
| GET    | /animals/:id/treatment-records        | Get treatments for animal      | Protected  |
| POST   | /animals/:id/treatment-records        | Create treatment for animal    | Protected  |

### AI Records

| Method | Endpoint                  | Description             | Auth       |
|--------|---------------------------|-------------------------|------------|
| GET    | /ai-records               | List AI records         | Public     |
| POST   | /ai-records               | Create AI record        | Protected  |
| PUT    | /ai-records/:ai_id        | Update AI record        | Protected  |
| PATCH  | /ai-records/:ai_id        | Partial update          | Protected  |
| PUT    | /ai-records/:ai_id/status | Update status           | Protected  |
| DELETE | /ai-records/:ai_id        | Delete AI record        | Protected  |

### AI Schedules

| Method | Endpoint              | Description                    | Auth       |
|--------|-----------------------|--------------------------------|------------|
| GET    | /ai/schedules         | Get upcoming AI schedules      | Protected  |

### Treatment Records

| Method | Endpoint                              | Description             | Auth       |
|--------|---------------------------------------|-------------------------|------------|
| PUT    | /animals/treatment-records/:id        | Update treatment        | Protected  |
| DELETE | /animals/treatment-records/:id        | Delete treatment        | Protected  |

### Inventory

| Method | Endpoint                      | Description               | Auth       |
|--------|-------------------------------|---------------------------|------------|
| GET    | /inventory                    | List inventory items      | Protected  |
| POST   | /inventory                    | Create inventory item     | Protected  |
| GET    | /inventory/:id                | Get item by ID            | Protected  |
| PUT    | /inventory/:id                | Update inventory item     | Protected  |
| PATCH  | /inventory/:id/add-quantity   | Add quantity to item      | Protected  |
| DELETE | /inventory/:id                | Delete inventory item     | Protected  |
| GET    | /inventory/search?q=          | Search inventory          | Protected  |
| GET    | /inventory/logs               | Get all inventory logs    | Protected  |
| GET    | /inventory/:id/logs           | Get logs for item         | Protected  |

### Admin

| Method | Endpoint                      | Description                    | Auth       |
|--------|-------------------------------|--------------------------------|------------|
| GET    | /admin/dashboard-stats        | Aggregate dashboard statistics | Admin      |
| GET    | /admin/pending-approvals      | List pending registrations     | Admin      |
| GET    | /admin/pending-approvals/:id  | Get approval details           | Admin      |
| POST   | /admin/approve-user           | Approve or reject user         | Admin      |
| GET    | /admin/active-users           | List active users              | Admin      |
| GET    | /admin/revoked-users          | List revoked users             | Admin      |

### Master Data

| Method | Endpoint                          | Description               | Auth       |
|--------|-----------------------------------|---------------------------|------------|
| GET    | /master/species                   | List species              | Public     |
| POST   | /master/species                   | Create species            | Admin      |
| PUT    | /master/species/:id               | Update species            | Admin      |
| DELETE | /master/species/:id               | Delete species            | Admin      |
| POST   | /master/species/:id/breed         | Add breed to species      | Admin      |
| PUT    | /master/breed/:id                 | Update breed              | Admin      |
| DELETE | /master/breed/:id                 | Delete breed              | Admin      |
| GET    | /master/calving-periods           | List calving periods      | Public     |
| POST   | /master/calving-periods           | Create calving period     | Admin      |
| GET    | /master/straw-types               | List straw types          | Public     |

### Notifications

| Method | Endpoint                          | Description                    | Auth       |
|--------|-----------------------------------|--------------------------------|------------|
| POST   | /notifications/send-instant       | Send push notification         | Protected  |
| POST   | /notifications/remind             | Create scheduled reminder      | Protected  |
| POST   | /notifications/trigger-daily      | Trigger daily reminder job     | Webhook    |

### File Upload

| Method | Endpoint    | Description                    | Auth       |
|--------|-------------|--------------------------------|------------|
| POST   | /upload     | Upload file (5 MB limit)       | Public     |

### Health Check

| Method | Endpoint    | Description                    | Auth       |
|--------|-------------|--------------------------------|------------|
| GET    | /health     | Server health status           | Public     |

---

## Database Schema

The system uses 14 relational tables. Primary keys are UUIDs except where noted.

### Entity Relationships

```
Profile (1) ----< Farmer (1) ----< Animal (1) ----< AIRecord
   |                                  |
   |                                  +--------< Treatment
   |
   +---(practitioner)-------------< Animal
   |
   +----< Inventory ----< InventoryLog
   |
   +----< AIRecord (as creator)
   |
   +----< Treatment (as creator)

Species (1) ----< Breed
CalvingPeriod
StrawType
OTP
Reminder
```

### Key Models

**Profile** -- Veterinarian accounts with roles (`doctor`, `admin`, `ai_practitioner`). Tracks professional credentials, approval status lifecycle (`incomplete` / `under_review` / `active` / `rejected` / `revoked`), business details, and FCM tokens for push notifications.

**Farmer** -- Farmer records linked to a veterinarian's profile. Stores contact details, address, and photo. Cascade-deletes when the owning profile is removed.

**Animal** -- Individual livestock entries with system-generated IDs (e.g., `P-1001`), species, breed, milk yield, and practitioner assignment. Linked to a farmer and supports photo attachments.

**AIRecord** -- Artificial insemination records tracking dates (AI date, oestrus window, calving window, diagnosis), straw type, service fee, and status. Includes de-duplication fields for reminder scheduling.

**Treatment** -- Treatment logs with tentative diagnosis, a JSON array of prescribed drugs, treatment date, and clinical notes.

**Inventory / InventoryLog** -- Product tracking with quantity management and a complete audit trail of all changes (create, update, delete, quantity adjustments). Integer primary keys.

**OTP** -- Stores mobile OTP codes with 10-minute expiry and verification status. Integer primary key.

**Reminder** -- Scheduled push notification entries with FCM token, content, deadline date, and delivery status.

**Species, Breed, CalvingPeriod, StrawType** -- Master data lookup tables administered through the admin interface.

---

## Project Structure

```
thara-backend/
    server.js                    # Application entry point
    src/
        app.js                   # Express app setup, route mounting
        config/
            database.js          # Sequelize configuration (MySQL)
        controllers/
            admin.controller.js
            ai_record.controller.js
            animal.controller.js
            auth.controller.js
            farmer.controller.js
            inventory.controller.js
            master.controller.js
            notification.controller.js
            profile.controller.js
            treatment.controller.js
            upload.controller.js
        middleware/
            auth.middleware.js           # JWT protect, restrictTo, optionalAuth
            google-auth.middleware.js     # Google authentication
            webhook-auth.middleware.js    # Webhook secret verification
        models/
            index.js                     # Model associations and Sequelize sync
            ai_record.model.js
            animal.model.js
            breed.model.js
            calving_period.model.js
            farmer.model.js
            inventory.model.js
            inventory_log.model.js
            otp.model.js
            profile.model.js
            reminder.model.js
            species.model.js
            straw_type.model.js
            treatment.model.js
        routes/
            admin/routes.js
            ai/routes.js
            ai-records/routes.js
            animals/routes.js
            auth/routes.js
            farmers/routes.js
            inventory/routes.js
            master/routes.js
            notifications/routes.js
            profile/routes.js
            upload/routes.js
        services/
            admin.service.js
            ai_record.service.js
            animal.service.js
            cloudTasks.service.js
            cron.service.js              # Daily calving/heat reminders (13:00 IST)
            farmer.service.js
            inventory.service.js
            master.service.js
            notification.service.js      # Firebase FCM integration
            otp.service.js               # SMS gateway integration
            profile.service.js
            treatment.service.js
            upload.service.js            # AWS S3 integration
        utils/
            query.utils.js
            sync-db.js

thara-app/  (Flutter)
    lib/
        main.dart                        # App entry, Firebase initialization
        core/
            constants/
                api_config.dart          # API base URL configuration
                app_colors.dart
                app_text_styles.dart
            theme/
                app_theme.dart
            utils/
                refresh_notifier.dart
        models/
            user_profile_model.dart
            farmer_models.dart
            ai_schedule_model.dart
            inventory_model.dart
            inventory_log_model.dart
            product_model.dart
        screens/
            auth/                        # Login, signup, OTP, terms
            navigation/                  # Home dashboard, profile, settings
            admin/                       # Approvals, master data, admin dashboard
            farmer/                      # Farmer list and details
            animal/                      # Animal list and records
            ai/                          # AI schedule management
            inventory/                   # Inventory and logs
        services/
            profile_service.dart
            farmer_service.dart
            inventory_service.dart
            admin_service.dart
            notification_api_service.dart
            local_notification_service.dart
        widgets/                         # Reusable UI components
    android/
    ios/
    pubspec.yaml
```

---

## Getting Started

### Prerequisites

- Node.js 18+
- MySQL 8.x
- Flutter SDK 3.7+
- AWS account with an S3 bucket provisioned
- Firebase project with Cloud Messaging enabled
- SMS gateway credentials

### Backend Setup

```bash
cd thara-backend
npm install
```

Create a `.env` file in `thara-backend/` with the following variables:

| Variable                  | Description                                    |
|---------------------------|------------------------------------------------|
| DB_NAME                   | MySQL database name                            |
| DB_USER                   | MySQL username                                 |
| DB_PASSWORD               | MySQL password                                 |
| DB_HOST                   | MySQL host address                             |
| DB_PORT                   | MySQL port (default: 3306)                     |
| JWT_SECRET                | Secret key for signing JWT tokens              |
| PORT                      | Server port (default: 3000)                    |
| NODE_ENV                  | `development` or `production`                  |
| AWS_REGION                | AWS region for S3 (e.g., `ap-south-1`)         |
| AWS_ACCESS_KEY_ID         | AWS IAM access key                             |
| AWS_SECRET_ACCESS_KEY     | AWS IAM secret key                             |
| AWS_BUCKET_NAME           | S3 bucket name for file uploads                |
| FIREBASE_SERVICE_ACCOUNT  | Firebase service account JSON or file path     |
| WEBHOOK_SECRET            | Shared secret for webhook authentication       |
| DAILY_REMINDER_URL        | Endpoint URL for daily reminder triggers       |

Start the server:

```bash
npm start
```

Sequelize auto-syncs models and creates tables on first run. For development with auto-reload:

```bash
npm run dev
```

### Mobile App Setup

```bash
cd thara-app
flutter pub get
flutter run
```

Update the API base URL in `lib/core/constants/api_config.dart` to point to your backend instance.

---

## License

This project is proprietary. All rights reserved.
