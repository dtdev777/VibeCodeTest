# Cấu Trúc Frontend App

## Tổng Quan
Frontend được xây dựng với **Next.js 14** (App Router) và **React 18**, sử dụng **TailwindCSS** cho styling.

## Cấu Trúc Thư Mục

```
app/                    # Next.js App Router
├── layout.tsx         # Root layout (bao bọc toàn bộ app)
├── page.tsx           # Landing page (trang chủ)
├── globals.css        # Global CSS styles với Tailwind
└── register/
    └── page.tsx       # Trang đăng ký

components/            # React Components tái sử dụng
└── Layout.tsx         # Layout component (Navigation + Footer)

contexts/              # React Context Providers
└── AuthContext.tsx    # Context quản lý authentication state

lib/                   # Utilities và helpers
└── api.ts             # Axios client để gọi API
```

## Chi Tiết Các File

### 1. `app/layout.tsx`
- **Chức năng**: Root layout của ứng dụng
- **Bao gồm**:
  - Metadata (title, description)
  - Font setup (Inter)
  - AuthProvider wrapper
  - Layout component wrapper
  - Global CSS

### 2. `app/page.tsx` (Landing Page)
- **Chức năng**: Trang chủ của ứng dụng
- **Nội dung**:
  - Hero section với CTA buttons (Đăng Ký, Đăng Nhập)
  - Features section (3 tính năng nổi bật)
  - Call-to-action section

### 3. `app/register/page.tsx`
- **Chức năng**: Trang đăng ký tài khoản
- **Tính năng**:
  - Form validation với React Hook Form
  - Real-time error handling
  - Gọi API `/api/auth/register`
  - Redirect đến trang login sau khi đăng ký thành công

### 4. `components/Layout.tsx`
- **Chức năng**: Layout component chung cho toàn ứng dụng
- **Bao gồm**:
  - Navigation bar (logo, menu)
  - Main content area
  - Footer
  - Conditional rendering dựa trên auth state

### 5. `contexts/AuthContext.tsx`
- **Chức năng**: Quản lý authentication state
- **Cung cấp**:
  - `user`: Thông tin user hiện tại
  - `token`: JWT token
  - `setUser`, `setToken`: Functions để update state
  - `logout`: Function để đăng xuất
  - Tự động load từ localStorage

### 6. `lib/api.ts`
- **Chức năng**: Axios client configuration
- **Tính năng**:
  - Base URL configuration
  - Request interceptor (thêm JWT token vào headers)
  - Response interceptor (xử lý 401 errors)
  - Centralized error handling

## Các Trang Đã Triển Khai

### ✅ Landing Page (`/`)
- Hero section
- Features showcase
- Call-to-action

### ✅ Registration Page (`/register`)
- Form đăng ký với validation
- Error handling
- Success redirect

## Các Trang Cần Triển Khai

### ⏳ Login Page (`/login`)
- Form đăng nhập
- JWT token handling
- Redirect sau khi login

### ⏳ Dashboard (`/dashboard`)
- Trang chủ sau khi đăng nhập
- Hiển thị thông tin user
- Menu navigation

## Dependencies

```json
{
  "next": "^14.0.0",
  "react": "^18.2.0",
  "react-dom": "^18.2.0",
  "axios": "^1.6.2",
  "react-hook-form": "^7.49.2",
  "tailwindcss": "^3.4.0"
}
```

## Styling

- **Framework**: TailwindCSS
- **Color Scheme**: Primary colors (blue shades)
- **Responsive**: Mobile-first design
- **Custom Colors**: Định nghĩa trong `tailwind.config.js`

## State Management

- **Context API**: Cho authentication state
- **React Hook Form**: Cho form state và validation
- **Local Storage**: Lưu token và user info

## API Integration

- **Base URL**: `http://localhost:3001/api` (config trong `.env.local`)
- **Client**: Axios với interceptors
- **Endpoints đã sử dụng**:
  - `POST /auth/register` - Đăng ký

## Environment Variables

Tạo file `.env.local` ở thư mục gốc:
```
NEXT_PUBLIC_API_URL=http://localhost:3001/api
```

## Cách Chạy

1. Cài đặt dependencies:
```bash
npm install
```

2. Tạo `.env.local` với `NEXT_PUBLIC_API_URL`

3. Chạy development server:
```bash
npm run dev
```

4. Mở trình duyệt: `http://localhost:3000`
