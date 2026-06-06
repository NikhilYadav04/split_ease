<div align="center">

# 💸 SplitEase

### Real-time group expense splitting — built for trips, flatmates & friends

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20.x-339933?logo=node.js)](https://nodejs.org)
[![Socket.IO](https://img.shields.io/badge/Socket.IO-4.x-010101?logo=socket.io)](https://socket.io)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-4169E1?logo=postgresql)](https://postgresql.org)
[![Prisma](https://img.shields.io/badge/Prisma-5.x-2D3748?logo=prisma)](https://prisma.io)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

---

## 📸 App Screenshots

<div align="center">

<table>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/84e831e0-38f9-49c2-af49-5547cbc19327" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/dc824116-8ec8-478c-8430-a74f2a9f52b0" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/3ff40815-5274-4dfc-aaba-f212963c96a8" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/9169b698-5d8b-475f-af59-6230c0b65ae5" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/6f562422-40d6-4216-8eed-30ce5e4c3fc3" width="160"/></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/0e333981-1933-4a83-9ae9-59db5b973b6b" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/15c46f44-f4b2-4982-b54a-217a11b4acd9" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/a00eab9d-a414-4c1a-8d5f-fe6ee6960a7b" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/5eebff13-c602-47b4-a1bb-50a48b5b0b88" width="160"/></td>
    <td><img src="https://github.com/user-attachments/assets/ccef2c19-1cc0-4f50-bc32-88e51344a118" width="160"/></td>
  </tr>
</table>


</div>

---

## 📖 Overview

**SplitEase** is a full-stack mobile application for splitting shared expenses with real-time collaboration. Whether you're on a group trip, sharing a flat, or just splitting dinner — SplitEase tracks who paid, calculates who owes what, simplifies settlements using a debt-minimization algorithm, and exports a professional PDF report when the trip is done.

### ✨ Key Highlights

- **Real-time sync** — every expense added or deleted instantly pushes updated balances to all room members via WebSocket
- **Smart debt simplification** — minimises the number of transactions needed to settle a group (O(n log n) greedy algorithm)
- **Equal & custom splits** — split evenly or define exact amounts per person
- **PDF export** — one-tap export of a full expense report (Puppeteer-rendered, served as `application/pdf`)
- **QR / invite-code joining** — join a room by scanning a QR code or entering a 6-character uppercase code
- **JWT auth with auto-refresh** — 15-minute access tokens silently refreshed by the Flutter `ApiClient` interceptor

---

## 🗂️ Project Structure

```
splitease/
├── backend/          # Node.js + Express + Socket.IO API
│   ├── prisma/       # Prisma schema & migrations
│   └── src/
│       ├── index.js          # Server entry point
│       ├── middleware/        # JWT authenticate, error handler
│       ├── routes/            # REST API route handlers
│       ├── services/          # Business logic (split, balance, debt)
│       └── socket/            # Socket.IO event handlers
│
└── mobile/           # Flutter application
    └── lib/
        ├── core/              # Constants, routing, network client
        ├── shared/            # 13 reusable UI widgets
        └── features/          # Feature modules (auth, rooms, expenses…)
```

---

## 🛠️ Tech Stack

### Backend
| Layer | Technology |
|---|---|
| Runtime | Node.js 20 |
| Framework | Express 4 |
| Real-time | Socket.IO 4 |
| ORM | Prisma 5 |
| Database | PostgreSQL 15 |
| Pub/Sub scaling | Redis + `@socket.io/redis-adapter` |
| PDF generation | Puppeteer 22 |
| Auth | JWT (access 15m + refresh 7d) |
| Validation | Zod |
| Security | Helmet, express-rate-limit, bcryptjs |

### Mobile
| Layer | Technology |
|---|---|
| Framework | Flutter 3 (Dart) |
| State / DI / Routing | GetX |
| HTTP client | Dio + pretty_dio_logger |
| WebSocket client | socket_io_client |
| Secure storage | flutter_secure_storage |
| Charts | fl_chart |
| Fonts | Inter (google_fonts) |
| QR code | qr_flutter + mobile_scanner |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│                 Flutter App                      │
│  ┌──────────┐  ┌──────────┐  ┌───────────────┐  │
│  │ GetX     │  │ ApiClient│  │ SocketService │  │
│  │Controllers│  │ (Dio +  │  │ (socket_io_   │  │
│  │          │  │ refresh) │  │  client)      │  │
│  └────┬─────┘  └────┬─────┘  └──────┬────────┘  │
└───────┼─────────────┼───────────────┼────────────┘
        │  REST (JWT) │               │ WS (JWT)
        ▼             ▼               ▼
┌──────────────────────────────────────────────────┐
│              Express + Socket.IO Server           │
│  ┌─────────┐ ┌──────────┐ ┌────────────────────┐ │
│  │  Routes │ │ Services │ │   Socket Handlers  │ │
│  │ /auth   │ │SplitEngine│ │ join_room          │ │
│  │ /rooms  │ │BalanceCalc│ │ leave_room         │ │
│  │/expenses│ │DebtSimpl. │ │ expense:added  →   │ │
│  │/balances│ │           │ │ balance:updated    │ │
│  │/export  │ │           │ │ room:member_joined │ │
│  └────┬────┘ └──────┬────┘ └────────────────────┘ │
└───────┼─────────────┼──────────────────────────────┘
        ▼             ▼
   PostgreSQL      Redis (pub/sub for multi-instance scaling)
```

---

## 🚀 Getting Started

### Prerequisites

- **Node.js** ≥ 20
- **PostgreSQL** ≥ 15
- **Redis** ≥ 7 (optional — only needed for multi-instance Socket.IO)
- **Flutter SDK** ≥ 3.x
- **Android emulator** / physical device (or iOS simulator)

---

### Backend Setup

```bash
# 1. Navigate to the backend directory
cd backend

# 2. Install dependencies
npm install

# 3. Copy the example environment file and fill in your values
cp .env.example .env
```

Edit `.env`:

```env
DATABASE_URL="postgresql://postgres:password@localhost:5432/splitease"
DIRECT_URL="postgresql://postgres:password@localhost:5432/splitease"
JWT_SECRET="your-super-secret-key"
JWT_EXPIRES_IN="15m"
JWT_REFRESH_SECRET="your-refresh-secret"
JWT_REFRESH_EXPIRES_IN="7d"
REDIS_URL="redis://localhost:6379"
PORT=3000
NODE_ENV=development
```

```bash
# 4. Run database migrations
npm run db:migrate

# 5. Generate the Prisma client
npm run db:generate

# 6. (Optional) Seed sample data
npm run db:seed

# 7. Start the development server
npm run dev
```

The server starts at **`http://localhost:3000`**.

---

### Mobile Setup

```bash
# 1. Navigate to the mobile directory
cd mobile

# 2. Install Flutter dependencies
flutter pub get

# 3. Open the API base URL in your network config
#    Default: http://10.0.2.2:3000/api  (Android emulator → localhost)
#    Change in lib/core/network/api_client.dart if needed

# 4. Run the app
flutter run
```

---

## 📡 REST API Reference

All protected routes require `Authorization: Bearer <accessToken>`.

### Auth
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/auth/register` | Register a new user |
| `POST` | `/api/auth/login` | Login, receive access + refresh tokens |
| `POST` | `/api/auth/refresh` | Rotate access token using refresh token |
| `POST` | `/api/auth/logout` | Client-side token removal (stateless) |

### Rooms
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/rooms` | Create a new room (creator becomes ADMIN) |
| `GET` | `/api/rooms` | List all rooms the user is a member of |
| `GET` | `/api/rooms/:id` | Get room details + member list |
| `POST` | `/api/rooms/join` | Join room by 6-character code |
| `GET` | `/api/rooms/join/:token` | Join room by invite link token |
| `GET` | `/api/rooms/:id/members` | List members |
| `DELETE` | `/api/rooms/:id/members/:userId` | Remove member (ADMIN only) |

### Expenses
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/rooms/:id/expenses` | Add expense (triggers real-time balance broadcast) |
| `GET` | `/api/rooms/:id/expenses` | List expenses (paginated, filterable by category) |
| `GET` | `/api/rooms/:id/expenses/:expId` | Get single expense detail |
| `PUT` | `/api/rooms/:id/expenses/:expId` | Edit expense |
| `DELETE` | `/api/rooms/:id/expenses/:expId` | Delete expense |

### Balances & Settlements
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/rooms/:id/balances` | Per-member net balances |
| `GET` | `/api/rooms/:id/settlements` | Optimised settlement list |
| `POST` | `/api/rooms/:id/settlements` | Record a manual settlement |

### Export
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/rooms/:id/export/pdf` | Download full expense report as PDF |

---

## ⚡ Real-time Socket Events

Connect with `Authorization: { token: <accessToken> }` in the Socket.IO handshake.

### Client → Server
| Event | Payload | Description |
|---|---|---|
| `join_room` | `{ roomId }` | Join a room's Socket.IO channel (membership verified server-side) |
| `leave_room` | `{ roomId }` | Leave the channel |

### Server → Client
| Event | Payload | Trigger |
|---|---|---|
| `expense:added` | `{ expense }` | New expense created |
| `expense:updated` | `{ expense }` | Expense edited |
| `expense:deleted` | `{ expenseId }` | Expense deleted |
| `balance:updated` | `{ balances, settlements }` | Any expense or settlement change |
| `room:member_joined` | `{ user }` | A new member connected |
| `room:member_left` | `{ userId }` | A member disconnected |
| `room:member_removed` | `{ userId }` | Admin removed a member |
| `room:online_members` | `{ count }` | Live online count in a room |

---

## 🧮 Core Algorithms

### Split Engine (`services/splitEngine.js`)

- **EQUAL split** — divides the total evenly; floating-point rounding remainder is assigned to the first participant
- **CUSTOM split** — validates that custom amounts sum to the total (within ±0.01 tolerance), then persists as-is

### Balance Calculator (`services/balanceCalculator.js`)

Aggregates every `ExpenseSplit` row for a room to produce per-member `{ paid, owed, net }` objects.

### Debt Simplifier (`services/debtSimplifier.js`)

A **greedy min-heap algorithm** — sorts creditors and debtors, then iteratively matches the largest debtor to the largest creditor, minimising the total number of transactions required to settle the group.

---

## 🗄️ Database Schema

```
User ──< RoomMember >── Room ──< Expense ──< ExpenseSplit
                         │
                         └──< Settlement
```

| Model | Key fields |
|---|---|
| `User` | `id`, `email`, `name`, `avatarUrl`, `passwordHash` |
| `Room` | `id`, `name`, `code` (6-char unique), `inviteToken` (UUID), `isTrip` |
| `RoomMember` | `roomId`, `userId`, `role` (ADMIN\|MEMBER) — unique composite |
| `Expense` | `amount` (Decimal 12,2), `splitType` (EQUAL\|CUSTOM), `category` |
| `ExpenseSplit` | `expenseId`, `userId`, `amount` — unique per expense+user |
| `Settlement` | `roomId`, `fromUserId`, `toUserId`, `amount`, `settledAt` |

---

## 📱 Flutter App Screens

| Screen | Description |
|---|---|
| **Login / Register** | JWT auth with form validation |
| **Home** | Room list with member avatars and expense count |
| **Create Room** | Room name, type (trip / general), invite code generation |
| **Room Detail** | Expense feed + live online member bar |
| **Add Expense** | Amount input, category chips, EQUAL / CUSTOM split tabs |
| **Balances** | Net balance per member + suggested settlements |
| **Activity** | Chronological transaction history with search & filter |
| **Analytics** | Donut chart (by category) + bar chart (daily spend) |
| **Export** | PDF report preview + download / share |

All screens follow a strict **proportional sizing system** — no hardcoded pixels:
- Horizontal dimensions (font sizes, radius, widths) → `sw * factor`
- Vertical dimensions (heights, spacing) → `sh * factor`

---

## 🔒 Security

- Passwords hashed with **bcryptjs** (10 salt rounds)
- Short-lived **JWT access tokens** (15 min) + long-lived **refresh tokens** (7 days)
- All routes behind **Helmet** (security headers) and **express-rate-limit**
- Socket.IO connections verified via JWT at handshake time
- Room membership re-verified server-side on every WebSocket `join_room` event

---

## 🧪 Testing

```bash
# Run backend tests (Jest + Supertest)
cd backend
npm test
```

---

## 📄 License

MIT © 2024 — feel free to fork and build on top of this.
