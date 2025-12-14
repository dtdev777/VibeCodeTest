# Hướng Dẫn Cài Đặt

## Yêu Cầu Hệ Thống

- Node.js v18+
- PostgreSQL
- npm hoặc yarn

## Bước 1: Cài Đặt Database

1. Tạo database PostgreSQL:
```bash
createdb library_db
```

2. Chạy migration chính:
```bash
psql -U your_user -d library_db -f migrations/schema.sql
```

3. Chạy migration để adapt cho Express.js (bỏ dependency Supabase Auth):
```bash
psql -U your_user -d library_db -f backend/migrations/adapt_schema_for_express.sql
```

## Bước 2: Cài Đặt Backend

1. Di chuyển vào thư mục backend:
```bash
cd backend
```

2. Cài đặt dependencies:
```bash
npm install
```

3. Tạo file `.env`:
```bash
cp .env.example .env
```

4. Cập nhật `DATABASE_URL` trong `.env`:
```
DATABASE_URL="postgresql://user:password@localhost:5432/library_db?schema=public"
JWT_SECRET="your-secret-key-change-in-production"
JWT_EXPIRES_IN="24h"
PORT=3001
NODE_ENV=development
```

5. Tạo Prisma Client:
```bash
npx prisma generate
```

6. Chạy backend:
```bash
npm run dev
```

Backend sẽ chạy tại `http://localhost:3001`

## Bước 3: Cài Đặt Frontend

1. Quay về thư mục gốc:
```bash
cd ..
```

2. Cài đặt dependencies:
```bash
npm install
```

3. Tạo file `.env.local`:
```
NEXT_PUBLIC_API_URL=http://localhost:3001/api
```

4. Chạy frontend:
```bash
npm run dev
```

Frontend sẽ chạy tại `http://localhost:3000`

## Kiểm Tra

1. Mở trình duyệt và truy cập `http://localhost:3000`
2. Bạn sẽ thấy landing page
3. Click "Đăng Ký" để test chức năng đăng ký
4. Điền form và submit để tạo tài khoản mới

## Lưu Ý

- Đảm bảo PostgreSQL đang chạy trước khi start backend
- Đảm bảo backend đang chạy trước khi test frontend
- Nếu gặp lỗi về database, kiểm tra lại `DATABASE_URL` trong `.env`
