# Backend API - Library Management System

Backend API được xây dựng với Express.js, Prisma, và PostgreSQL.

## Cài Đặt

1. Cài đặt dependencies:
```bash
npm install
```

2. Tạo file `.env`:
```bash
DATABASE_URL="postgresql://user:password@localhost:5432/library_db?schema=public"
JWT_SECRET="your-secret-key-change-in-production"
JWT_EXPIRES_IN="24h"
PORT=3001
NODE_ENV=development
```

3. Chạy database migration:
```bash
# Sử dụng file migrations/schema.sql ở thư mục gốc
psql -U your_user -d your_database -f ../migrations/schema.sql
```

4. Tạo Prisma Client:
```bash
npx prisma generate
```

5. Chạy server:
```bash
npm run dev
```

## API Endpoints

### Authentication

#### POST /api/auth/register
Đăng ký tài khoản mới.

**Request Body:**
```json
{
  "email": "user@example.com",
  "name": "Nguyễn Văn A",
  "password": "password123",
  "confirmPassword": "password123"
}
```

**Response (Success - 201):**
```json
{
  "success": true,
  "message": "Đăng ký thành công. Tài khoản đang chờ xác nhận.",
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "Nguyễn Văn A",
    "role": "reader",
    "status": "pending",
    "createdAt": "2024-01-01T00:00:00.000Z"
  }
}
```

**Response (Error - 400):**
```json
{
  "success": false,
  "message": "Dữ liệu không hợp lệ",
  "errors": [
    {
      "field": "email",
      "message": "Email không hợp lệ"
    }
  ]
}
```

**Response (Error - 409):**
```json
{
  "success": false,
  "message": "Email đã được sử dụng"
}
```

## Validation Rules

### Đăng Ký
- **Email**: Định dạng email hợp lệ, bắt buộc
- **Tên**: Không trống, tối đa 50 ký tự, bắt buộc
- **Mật khẩu**: 8-16 ký tự, bắt buộc
- **Xác nhận mật khẩu**: Phải khớp với mật khẩu, bắt buộc

## Cấu Trúc

```
backend/
├── controllers/        # Business logic
├── routes/            # API routes
├── middleware/        # Middleware (validation, auth)
├── prisma/           # Prisma schema
└── server.js         # Express server entry point
```
