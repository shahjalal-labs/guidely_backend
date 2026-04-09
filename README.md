# 🤝 Guidely Backend

![README](README.png)

<div align="center">

![Node.js](https://img.shields.io/badge/Node.js-22.x-339933?logo=node.js&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-5.x-3178C6?logo=typescript&logoColor=white)
![Express](https://img.shields.io/badge/Express-4.x-000000?logo=express&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-6.x-2D3748?logo=prisma&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-6.x-47A248?logo=mongodb&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-7.x-DC382D?logo=redis&logoColor=white)
![Socket.io](https://img.shields.io/badge/Socket.io-4.x-010101?logo=socket.io&logoColor=white)
![BullMQ](https://img.shields.io/badge/BullMQ-latest-FF6C37?logo=bull&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Admin-FFCA28?logo=firebase&logoColor=black)

**A LinkedIn‑style professional networking platform for mentors and mentees.**
Connect, schedule, track progress, and communicate in real time.

[Features](#-features) • [Tech Stack](#-tech-stack) • [Getting Started](#-getting-started) • [Architecture](#-architecture) • [API Overview](#-api-overview) • [📮 Postman Docs](https://documenter.getpostman.com/view/53860662/2sBXirjoP3)

> 📮 **API Documentation:** Full Postman collection available [here](https://documenter.getpostman.com/view/53860662/2sBXirjoP3).

</div>

---

## 📌 Overview

**Guidely** is a full‑featured backend system built for a mentorship platform that bridges experienced professionals with aspiring talents. It provides intelligent matching, real‑time chat, scheduling, goal tracking, and notification services—all designed with scalability and performance in mind.

This project demonstrates production‑grade backend engineering with:

- Clean **modular architecture**
- **JWT authentication** & role‑based access (Mentor / Mentee / Admin)
- **Smart connection suggestions** based on profile compatibility
- **Real‑time communication** via WebSockets
- **Background job processing** for emails and push notifications
- **Redis caching** for frequently accessed data
- **Comprehensive error handling** and input validation

---

## ✨ Features

### 🔐 Authentication & Profile Management

- Email/Password and Google OAuth login
- JWT token generation with role embedding
- Complete profile creation with detailed preferences (career, gender, ethnicity, age range, availability)
- Profile image upload (AWS S3 / DigitalOcean Spaces)
- Password reset flow with OTP sent via email

### 🌐 Smart Networking

- **Intelligent match suggestions** using AND‑based filtering:
  - Excludes already connected / pending users
  - Matches opposite role (Mentor ↔ Mentee)
  - Filters by interests, career, ethnicity, gender preference, and age range
- Connection request system (send, accept, reject, cancel)
- Pending requests and accepted connections listing with pagination

### 📋 Mentor Progress Tracking

- Mentors can view checklists & end‑goals of connected mentees
- “Last viewed” tracking to monitor mentor engagement
- Progress percentage calculation for mentees’ checklist completion

### 📅 Scheduling

- Create one‑time events with multiple guests
- View personal schedule (upcoming + past 60 minutes)
- Monthly calendar view with highlighted dates

### 💬 Real‑Time Chat

- WebSocket server integrated with the main HTTP server
- Supports **P2P** and **Group** chat rooms
- Message read receipts and typing indicators
- Persistent storage in MongoDB

### 👥 Group Management

- Create groups with a title, photo, and initial members
- Add / remove members, leave group
- View group details and member list
- Automatically creates a group chat room

### 🔔 Notifications

- In‑app and push notifications (FCM)
- Background workers (BullMQ) handle email and push delivery
- Notification types: connection requests, request acceptance, new messages, schedule invites

### ✅ Checklist & End Goals

- Mentees can create personal checklists and long‑term end goals
- Mark checklist items as complete/incomplete
- Progress dashboard for mentees

### 🛡️ Robust Error Handling & Validation

- Centralized error handler with custom `ApiError` class
- Zod schema validation for all incoming requests
- Prisma error parsing for database‑specific issues

---

## 🧰 Tech Stack

| Category           | Technology                                             |
| ------------------ | ------------------------------------------------------ |
| **Runtime**        | Node.js (Bun compatible)                               |
| **Language**       | TypeScript                                             |
| **Framework**      | Express.js                                             |
| **Database**       | MongoDB (via Prisma ORM)                               |
| **Caching**        | Redis (ioredis)                                        |
| **Real‑time**      | WebSocket (ws)                                         |
| **Job Queue**      | BullMQ (with Bull Board UI for monitoring)             |
| **Authentication** | JWT, bcryptjs, Firebase Admin (for push notifications) |
| **File Upload**    | Multer, AWS S3 / DigitalOcean Spaces                   |
| **Email**          | Nodemailer                                             |
| **Validation**     | Zod                                                    |
| **Scheduling**     | date‑fns                                               |
| **Deployment**     | Vercel (serverless), PM2 (process manager)             |

---

## 🚀 Getting Started

### Prerequisites

- Node.js ≥ 20.x (or Bun)
- MongoDB instance (local or Atlas)
- Redis server
- AWS S3 / Spaces bucket (for file uploads)
- Firebase project (for push notifications)
- SMTP credentials (for emails)

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/mentormate-backend.git
cd mentormate-backend

# Install dependencies
npm install   # or bun install

# Set up environment variables
cp .env.example .env
# Fill in the required values (see below)

# Push Prisma schema to database
npx prisma db push

# Generate Prisma client
npx prisma generate

# Start development server (with workers)
npm run dev
```

## Environment Variables

Create a `.env` file with the following keys:

```env
# Server
PORT=6011
NODE_ENV=development

# Database
DATABASE_URL="mongodb+srv://..."

# JWT
JWT_SECRET=your_jwt_secret
JWT_EXPIRES_IN=7d
GEN_SALT=12

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=optional

# Email (Nodemailer)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your_email@gmail.com
SMTP_PASS=your_app_password

# Firebase Admin SDK (service account JSON as string or file path)
FIREBASE_SERVICE_ACCOUNT={"type":"service_account",...}

# AWS S3 / Spaces
SPACES_ENDPOINT=nyc3.digitaloceanspaces.com
SPACES_KEY=your_access_key
SPACES_SECRET=your_secret_key
SPACES_BUCKET=your_bucket_name
SPACES_REGION=nyc3
```

## Running the Application

| Command               | Description                                                             |
| --------------------- | ----------------------------------------------------------------------- |
| `npm run dev`         | Starts Express server + email worker + notification worker (watch mode) |
| `npm run build`       | Compiles TypeScript to `./dist`                                         |
| `npm start`           | Runs compiled JavaScript (production)                                   |
| `npx prisma studio`   | Opens Prisma Studio to browse data                                      |
| `npm run postinstall` | Automatically pushes schema and generates client (for Vercel)           |

## 📁 Project Structure

```text
src/
├── app/
│   ├── interfaces/         # Common TypeScript interfaces
│   ├── middlewares/        # Auth, validation, error handling, file parsing
│   ├── modules/            # Feature modules (see below)
│   └── routes/             # Central route registration
├── config/                 # App configuration & Firebase service account
├── errors/                 # Custom error classes & parsers
├── helpers/                # JWT, file uploader, email sender, OTP generator
├── interfaces/             # Global types (pagination, errors)
├── jobs/                   # BullMQ queues, workers, and Bull Board UI
├── shared/                 # Reusable utilities (prisma, redis, pagination, response formatter)
├── utils/                  # Helper functions
├── app.ts                  # Express app setup
└── server.ts               # Entry point (starts HTTP & WebSocket server)
```

## Feature Modules

| Module             | Description                                                           |
| ------------------ | --------------------------------------------------------------------- |
| `auth`             | Login, registration, profile completion, password reset, file uploads |
| `user`             | User management (admin)                                               |
| `network`          | Connection suggestions, requests, accepted connections                |
| `mentorProgress`   | Mentor's view of mentee checklists & engagement tracking              |
| `checklistEndGoal` | CRUD for mentee tasks and long-term goals                             |
| `schedule`         | Event creation and calendar views                                     |
| `group`            | Group creation, member management, group chat rooms                   |
| `chat`             | Chat room and message handling (REST endpoints)                       |
| `socket`           | WebSocket handlers for real-time messaging                            |
| `notification`     | Fetch and mark notifications as read                                  |

## 🧠 Key Engineering Decisions

### 🔍 Intelligent Suggestion Algorithm

The matching logic (`network.service.ts`) uses a strict AND filter across all user preferences and
profile attributes. This ensures high-quality recommendations while excluding already connected or
pending users. The query leverages MongoDB's native array operators (`hasSome`, `in`) for efficiency.

---

## ⚡ Redis Caching

User profile data is cached with a TTL of 1 hour. Cache invalidation occurs automatically upon
profile updates. This reduces database load for frequently accessed endpoints like `/auth/profile`.

## 🔄 Background Jobs with BullMQ

Email and push notifications are offloaded to BullMQ queues. Workers process jobs with exponential
backoff retries. A Bull Board dashboard is mounted at `/admin/queues` (protected by basic auth)
for monitoring.

## 📡 Real-Time Chat Architecture

A single WebSocket server is attached to the HTTP server. Connection management uses an in-memory
`Map` (with Redis planned for horizontal scaling). Chat rooms are persisted in MongoDB, and messages
are stored with read receipts.

## 🛡️ Security & Validation

- All endpoints (except login/register) are protected by JWT middleware.
- `profileGuard` ensures users have completed their profile before accessing core features.
- Zod schemas validate every request body, query, and param.
- Helmet.js sets secure HTTP headers.

## 📡 API Overview

The API follows RESTful conventions with JSON responses. A full collection of Hurl files (`.hurl`)
is included in each module for testing.

### Sample Endpoints

| Method | Endpoint                          | Description                              |
| ------ | --------------------------------- | ---------------------------------------- |
| `POST` | `/auth/login`                     | Email/password login                     |
| `POST` | `/auth/complete-profile`          | Complete profile after registration      |
| `GET`  | `/network/suggestions`            | Get personalized connection suggestions  |
| `POST` | `/network/request`                | Send a connection request                |
| `GET`  | `/schedule`                       | Get my upcoming schedules                |
| `POST` | `/schedule/create`                | Create a new schedule event              |
| `GET`  | `/mentor-progress/checklist-view` | Mentor's view of mentees with checklists |
| `POST` | `/group/create`                   | Create a new group                       |
| `WS`   | `ws://localhost:6011`             | WebSocket endpoint for chat              |

> **Note:** A Postman collection or OpenAPI spec can be generated from the route definitions.

## 🚢 Deployment

### Vercel (Serverless)

The project includes `vercel.json` to deploy as a serverless function. ⚠️ WebSockets are not
supported on Vercel; consider a separate service for real-time features.

### Traditional VPS (PM2)

Use the provided `ecosystem.config.js` to run with PM2:

```bash
pm2 start ecosystem.config.js
```

### Docker (Recommended for Production)

## A `Dockerfile` can be added to containerize the app along with Redis and MongoDB.

## 📈 Future Enhancements

- End-to-end encryption for chat messages
- Video call integration (Agora / WebRTC)
- Advanced analytics dashboard for admins
- Machine learning for improved match scoring
- Social login with LinkedIn

## 🤝 Contributing

Contributions are welcome! Please open an issue or submit a pull request. Make sure to follow the
existing code style and add tests for new features.

## 📄 License

This project is licensed under the **ISC License**. Feel free to use it as a portfolio piece or
foundation for your own platform.

## 👨‍💻 Author

**Md. Shahjalal** — Backend Engineer

[GitHub](#) • [LinkedIn](#)

<div align="center">
  <sub>Built with ❤️ using TypeScript, Express, and MongoDB</sub>
</div>
