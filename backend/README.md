# Task Management API (Node.js + TypeScript)

A secure, robust backend for the Task Management System built with modern web technologies.

## 🚀 Tech Stack
- **Runtime**: Node.js
- **Language**: TypeScript
- **Framework**: Express.js
- **Database**: SQLite (via Prisma ORM)
- **Security**: JWT (Access & Refresh Tokens), bcryptjs
- **Validation**: Zod

## 🛠️ Setup Instructions

1. **Install Dependencies**:
   ```bash
   npm install
   ```

2. **Environment Configuration**:
   Ensure you have a `.env` file in the root with:
   ```env
   DATABASE_URL="file:./dev.db"
   JWT_ACCESS_SECRET="your-super-secret-access-key-123!"
   JWT_REFRESH_SECRET="your-super-secret-refresh-key-456!"
   PORT=3000
   ```

3. **Database Migration**:
   ```bash
   npx prisma generate
   npx prisma db push
   ```

4. **Run the Server**:
   ```bash
   npm run dev
   ```

## 🛣️ Key Endpoints

### Authentication
- `POST /auth/register`: Create a new account.
- `POST /auth/login`: Authenticate and receive tokens.
- `POST /auth/refresh`: Get a new Access Token using a Refresh Token.
- `POST /auth/logout`: End the session (client-side cleanup).

### Tasks (Protected)
- `GET /tasks`: List all tasks (includes pagination, `status` filter, and `search` query).
- `POST /tasks`: Create a new task.
- `PATCH /tasks/:id`: Update task details.
- `DELETE /tasks/:id`: Remove a task.
- `PATCH /tasks/:id/toggle`: Toggle completion status.
