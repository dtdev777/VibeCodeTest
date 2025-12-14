# Feature Analysis - Library Management System

## Overview
This document provides a comprehensive analysis of all features extracted from the PRD, including primary user flows, alternative flows, and error/edge cases for each feature.

---

## 2.1 Quản lý Tài Khoản (Account Management)

### 2.1.1 Đăng Ký (Registration)
**Feature Name:** User Registration  
**Actor:** Everyone (No authentication required)  
**Primary User Flow:**
1. User clicks "Đăng ký" (Register)
2. User enters: Email, Name, Password, Confirm Password
3. System validates input
4. System creates account with status "Chờ xác nhận" (Pending approval)
5. Success notification shown

**Alternative Flows:**
- None

**Error/Edge Cases:**
- Email validation fails (invalid format)
- Name is empty or exceeds 50 characters
- Password doesn't meet requirements (8-16 characters)
- Password and Confirm Password don't match
- Email already exists in system

**Validation Rules:**
- Email: Valid email format
- Name: Not empty, max 50 characters
- Password: Not empty, 8-16 characters
- Confirm Password: Must match password

---

### 2.1.2 Đăng Nhập (Login)
**Feature Name:** User Login  
**Actor:** Everyone (No authentication required)  
**Primary User Flow:**
1. User enters Email and Password
2. System authenticates credentials
3. System creates JWT session token (24h validity)
4. System redirects to appropriate dashboard (Reader/Librarian)

**Alternative Flows:**
- User is redirected based on role (Reader/Librarian/Admin)

**Error/Edge Cases:**
- Invalid email format
- Password doesn't meet format requirements (8-16 characters)
- Invalid credentials (email/password mismatch)
- Account doesn't exist
- Account is disabled/pending approval

**Validation Rules:**
- Email: Valid email format
- Password: Not empty, 8-16 characters

---

### 2.1.3 Hồ Sơ Cá Nhân (Personal Profile)
**Feature Name:** Personal Profile Management  
**Actor:** Reader (must be logged in as Reader)  
**Primary User Flow:**
1. User views personal profile page
2. System displays: Name, Email, Phone, Address, Join Date, Total Borrows, Total Fines
3. User can update personal information
4. User can change password
5. System validates and saves changes

**Alternative Flows:**
- Update information only
- Change password only
- Both update information and change password

**Error/Edge Cases:**
- Name validation fails (empty or > 50 characters)
- Phone number invalid format
- Address validation fails (empty or > 255 characters)
- Current password incorrect (when changing password)
- New password doesn't meet requirements

**Validation Rules:**
- Name: Not empty, max 50 characters
- Phone: Valid phone format
- Address: Not empty, max 255 characters

---

## 2.2 Quản lý Sách (Book Management)

### 2.2.1 Quản lý thể loại sách (Category Management)
**Feature Name:** Book Category Management  
**Actor:** Librarian (must be logged in as Librarian)  
**Primary User Flow:**
1. Librarian views category list in table format
2. Librarian can edit categories directly in table
3. Librarian clicks "Thêm thể loại sách" (Add Category)
4. Librarian enters category name
5. System saves new category
6. Librarian can delete category (with confirmation) if no books belong to it

**Alternative Flows:**
- Edit existing category in table
- Delete category (only if no books in category)

**Error/Edge Cases:**
- Category name is empty
- Category name exceeds 50 characters
- Attempt to delete category with existing books (should be prevented)
- Duplicate category name

**Validation Rules:**
- Category name: Not empty, max 50 characters

---

### 2.2.2 Thêm Sách Mới (Add New Book)
**Feature Name:** Add New Book  
**Actor:** Librarian (must be logged in as Librarian)  
**Primary User Flow:**
1. Librarian clicks "Thêm Sách Mới" (Add New Book)
2. Librarian enters: Book Name, Author, Publication Year, ISBN, Category, Description, Quantity
3. System validates input
4. System saves book with status "Có sẵn" (Available)
5. Success notification "Thêm sách thành công" displayed

**Alternative Flows:**
- None

**Error/Edge Cases:**
- Book name is empty or > 100 characters
- ISBN format invalid (must be ISBN-10 or ISBN-13)
- Quantity <= 0 or not a number
- Publication year invalid (not between 1900 and current year)
- Category not selected
- Description empty or > 255 characters
- Author empty or > 100 characters

**Validation Rules:**
- Book name: Not empty, max 100 characters
- ISBN: Valid ISBN-10 or ISBN-13 format (if provided)
- Quantity: > 0, numeric
- Publication year: Valid year (1900 - current year)
- Category: Must be selected
- Description: Not empty, max 255 characters
- Author: Not empty, max 100 characters

---

### 2.2.3 Xem Danh Sách Sách (View Book List)
**Feature Name:** View Book List  
**Actor:** Everyone (no login required)  
**Primary User Flow:**
1. User views book list page
2. System displays: Book Name, Author, Publication Year, Category, Available Quantity, Borrowed Quantity
3. User can search by book name or author
4. User can filter by category
5. User can sort by: Name (A-Z), Publication Year (Newest), Borrow Count (Most Popular)
6. System paginates results (10 books per page)

**Alternative Flows:**
- Search only
- Filter only
- Sort only
- Combination of search, filter, and sort

**Error/Edge Cases:**
- No books found matching criteria
- Empty search results

**Validation Rules:**
- None (view-only feature)

---

### 2.2.4 Xem Chi Tiết Sách (View Book Details)
**Feature Name:** View Book Details  
**Actor:** Everyone (no login required)  
**Primary User Flow:**
1. User clicks on a book from the list
2. System displays: Name, Author, ISBN, Publication Year, Description, Available Quantity, Borrowed Quantity
3. If user is Librarian: System also displays borrowing history (Reader, Borrow Date, Due Date)
4. If user is Reader: "Mượn sách" (Borrow Book) button is available

**Alternative Flows:**
- Reader views details (can borrow)
- Librarian views details (can see history)
- Guest views details (read-only)

**Error/Edge Cases:**
- Book not found
- Book ID invalid

**Validation Rules:**
- None (view-only feature)

---

### 2.2.5 Sửa & Xóa Sách (Edit & Delete Book)
**Feature Name:** Edit & Delete Book  
**Actor:** Librarian (must be logged in as Librarian)  
**Primary User Flow - Edit:**
1. Librarian views book details
2. Librarian clicks "Sửa" (Edit)
3. Librarian modifies book information
4. Librarian clicks "Lưu" (Save)
5. System validates and saves changes

**Primary User Flow - Delete:**
1. Librarian views book details
2. Librarian clicks "Xóa" (Delete)
3. System shows confirmation dialog
4. Librarian confirms deletion
5. System checks if book has active borrowings
6. If no active borrowings: System deletes book
7. If active borrowings exist: System prevents deletion and shows error

**Alternative Flows:**
- Edit without deleting
- Delete without editing

**Error/Edge Cases:**
- Book has active borrowings (cannot delete)
- Validation errors during edit (same as Add New Book)
- Book not found
- Deletion confirmation cancelled

**Validation Rules:**
- Same as Add New Book for editing

---

## 2.3 Quản lý Mượn Sách (Borrowing Management)

### 2.3.1 Mượn Sách (Độc Giả) - Borrow Book (Reader)
**Feature Name:** Borrow Book (Reader)  
**Actor:** Reader (must be logged in as Reader)  
**Primary User Flow:**
1. Reader views book details
2. Reader clicks "Mượn Sách" (Borrow Book)
3. Reader selects borrowing period (default 14 days, max 30 days)
4. System validates conditions:
   - Book is available (quantity > 0)
   - Reader hasn't exceeded max borrow limit (default 5 books)
   - Reader has no unpaid fines
5. System creates borrowing request with status "Chờ xác nhận" (Pending confirmation)

**Alternative Flows:**
- None

**Error/Edge Cases:**
- Book not available (quantity = 0)
- Reader has reached maximum borrow limit (5 books)
- Reader has unpaid fines
- Invalid borrowing period (exceeds 30 days)
- Reader already has a pending request for this book

**Validation Rules:**
- Book must be available
- Reader must not exceed max borrow limit (5 books)
- Reader must have no unpaid fines
- Borrowing period: 1-30 days

---

### 2.3.2 Mượn Sách (Nhân Viên) - Borrow Book (Librarian)
**Feature Name:** Approve/Reject Borrow Request (Librarian)  
**Actor:** Librarian (must be logged in as Librarian)  
**Primary User Flow - Approve:**
1. Librarian views list of pending borrow requests
2. Librarian clicks "Xác nhận" (Approve) on a request
3. System updates request status to "Đã mượn" (Borrowed)
4. System decreases available book quantity

**Primary User Flow - Reject:**
1. Librarian views list of pending borrow requests
2. Librarian clicks "Từ chối" (Reject) on a request
3. Librarian enters rejection reason (required)
4. System updates request status to "Bị từ chối" (Rejected) and saves reason

**Alternative Flows:**
- Approve multiple requests
- Reject multiple requests

**Error/Edge Cases:**
- Rejection reason not provided
- Book no longer available when approving
- Request not found
- Invalid request status

**Validation Rules:**
- Rejection reason: Required when rejecting

---

### 2.3.3 Xem Lịch Sử Mượn Sách (View Borrowing History)
**Feature Name:** View Borrowing History  
**Actor:** Reader (must be logged in as Reader)  
**Primary User Flow:**
1. Reader accesses "Lịch sử mượn sách" (Borrowing History) page
2. System displays:
   - Currently borrowed books (Name, Author, Borrow Date, Due Date, Days Remaining)
   - Returned books (Name, Borrow Date, Return Date)
   - Rejected requests (Name, Author, Rejection Reason)
3. Reader can filter by status: "Chờ xác nhận", "Đang mượn", "Quá hạn", "Đã trả", "Bị từ chối"
4. Reader can view rejection reasons
5. Reader can create return request for borrowed books
6. Reader can extend borrow period if not expired (+7 days, max 1 extension)

**Alternative Flows:**
- Filter by specific status
- View rejection reason details
- Create return request
- Extend borrow period

**Error/Edge Cases:**
- No borrowing history found
- Attempt to extend expired book
- Attempt to extend already extended book
- Book already has pending return request

**Validation Rules:**
- Extension: Only for non-expired books
- Extension: Maximum 1 extension per borrowing
- Extension: +7 days added to due date

---

## 2.4 Trả Sách (Return Management)

### 2.4.1 Yêu Cầu Trả Sách (Return Request)
**Feature Name:** Return Request  
**Actor:** Reader (must be logged in as Reader)  
**Primary User Flow:**
1. Reader goes to "Lịch sử mượn sách" (Borrowing History) page
2. Reader views list of currently borrowed books
3. Reader clicks "Xin trả sách" (Request Return) on desired book
4. System shows confirmation modal
5. Reader confirms return request
6. System creates return request with status "Chờ xác nhận" (Pending confirmation)

**Alternative Flows:**
- None

**Error/Edge Cases:**
- Book not currently borrowed by reader
- Return request already exists for this borrowing (pending confirmation)
- Confirmation cancelled

**Validation Rules:**
- Only one pending return request per borrowing allowed

---

### 2.4.2 Xác Nhận Trả Sách (Confirm Return)
**Feature Name:** Confirm Return  
**Actor:** Librarian (must be logged in as Librarian)  
**Primary User Flow - Normal Condition:**
1. Librarian goes to "Quản lý mượn trả" (Borrowing Management) → "Chờ xác nhận trả" (Pending Returns) tab
2. Librarian views list of pending return requests
3. Librarian receives physical book from reader
4. Librarian clicks "Xác nhận trả" (Confirm Return)
5. Librarian selects book condition: "Bình thường" (Normal)
6. System updates borrowing status to "Đã trả" (Returned)
7. System increases available book quantity
8. System decreases borrowed book quantity

**Primary User Flow - Damaged Book:**
1-4. Same as Normal Condition
5. Librarian selects book condition: "Hư hỏng" (Damaged)
6. Librarian selects fine level and enters notes
7. If book is overdue: System adds "Trả muộn" (Late Return) fine
8. System creates fine for damage and late return (if applicable)
9. System updates borrowing status to "Đã trả" (Returned)

**Primary User Flow - Lost Book:**
1-4. Same as Normal Condition
5. Librarian selects book condition: "Mất" (Lost)
6. Librarian selects fine level and enters notes
7. System creates fine for lost book
8. System updates borrowing status to "Đã trả" (Returned)

**Alternative Flows:**
- Normal return
- Damaged return (with or without late fine)
- Lost return

**Error/Edge Cases:**
- Book condition not selected
- Fine level not selected when required (damaged/lost)
- Notes not provided when required (damaged/lost)
- Notes exceed 500 characters
- Invalid fine level selected

**Validation Rules:**
- Book condition: Required (Normal/Damaged/Lost)
- Fine level: Required when condition is Damaged or Lost
- Notes: Required when condition is Damaged or Lost, max 500 characters

---

## 2.5 Quản lý Nợ & Phạt (Fine Management)

### 2.5.1 Quản lý mức phạt (Fine Level Management)
**Feature Name:** Fine Level Management  
**Actor:** Admin (must be logged in as Admin)  
**Primary User Flow:**
1. Admin views fine level list in table format
2. Admin can edit fine levels directly in table
3. Admin clicks "Thêm mức phạt" (Add Fine Level)
4. Admin enters fine level information (Name, Amount, Fine Date)
5. System saves new fine level
6. Admin can delete fine level by clicking "Xóa" (Delete) in table

**Alternative Flows:**
- Edit existing fine level in table
- Delete fine level

**Error/Edge Cases:**
- Fine level name is empty or > 25 characters
- Amount <= 0 or not numeric
- Invalid date format
- Attempt to delete fine level in use

**Validation Rules:**
- Fine level name: Not empty, max 25 characters
- Amount: > 0, numeric
- Fine date: Valid date (default: current date)

---

### 2.5.2 Xem & Thanh Toán Khoản Phạt (Độc Giả) - View & Pay Fine (Reader)
**Feature Name:** View & Pay Fine (Reader)  
**Actor:** Reader (must be logged in as Reader)  
**Primary User Flow:**
1. Reader views fine list page
2. System displays: Unpaid fines (Reason, Amount, Fine Date, Status)
3. Reader selects fine with status "Chưa thanh toán" (Unpaid)
4. Reader pays via bank transfer
5. Reader clicks "Đã thanh toán" (Paid)
6. System updates fine status to "Chờ xác nhận" (Pending confirmation)

**Alternative Flows:**
- View fines only
- Pay single fine
- Pay multiple fines (one at a time)

**Error/Edge Cases:**
- No unpaid fines
- Fine not found
- Fine already paid or confirmed

**Validation Rules:**
- None (user action to mark as paid)

---

### 2.5.3 Xem & Thanh Toán Khoản Phạt (Nhân Viên) - View & Confirm Fine Payment (Librarian)
**Feature Name:** View & Confirm Fine Payment (Librarian)  
**Actor:** Librarian (must be logged in as Librarian)  
**Primary User Flow - Approve:**
1. Librarian views list of unpaid fines
2. Librarian views fine details
3. Librarian verifies payment matches amount
4. Librarian clicks "Đã thanh toán" (Paid)
5. System updates fine status to "Đã thanh toán" (Paid)

**Primary User Flow - Reject:**
1-2. Same as Approve
3. Librarian verifies payment doesn't match amount
4. Librarian clicks "Từ chối" (Reject) and enters rejection reason
5. System updates fine status to "Từ chối" (Rejected) with reason

**Alternative Flows:**
- Approve payment
- Reject payment with reason

**Error/Edge Cases:**
- Payment amount doesn't match fine amount
- Fine not found
- Fine already confirmed/rejected
- Rejection reason not provided

**Validation Rules:**
- Rejection reason: Required when rejecting

---

## 2.6 Quản lý Người Dùng (User Management)

### 2.6.1 Danh Sách Người Dùng (User List)
**Feature Name:** User List Management  
**Actor:** Admin (must be logged in as Admin)  
**Primary User Flow:**
1. Admin views user list page
2. System displays: Email, Name, Role (Reader/Librarian/Admin), Join Date, Status (Active/Disabled)
3. Admin can search by email/name
4. Admin can filter by role
5. Admin can enable/disable user accounts

**Alternative Flows:**
- Search only
- Filter only
- Enable/disable account only
- Combination of search, filter, and manage status

**Error/Edge Cases:**
- No users found matching criteria
- User not found when trying to enable/disable

**Validation Rules:**
- None (view and manage feature)

---

### 2.6.2 Gán Vai Trò (Assign Role)
**Feature Name:** Assign User Role  
**Actor:** Admin (must be logged in as Admin)  
**Primary User Flow:**
1. Admin views user list
2. Admin selects a user
3. Admin assigns/updates user role (Reader/Librarian/Admin)
4. System saves role assignment

**Alternative Flows:**
- Assign Reader role
- Assign Librarian role
- Assign Admin role

**Error/Edge Cases:**
- User not found
- Invalid role selected
- Cannot remove last admin

**Validation Rules:**
- Role must be one of: Reader, Librarian, Admin

**Role Permissions:**
- **Reader:** Can borrow books, view personal history
- **Librarian:** Can manage books, confirm borrow/return, track fines
- **Admin:** Full access, manage accounts, reports, settings

---

## 2.7 Báo Cáo & Thống Kê (Reports & Statistics)

### 2.7.1 Báo Cáo Tổng Quan (Dashboard)
**Feature Name:** Overview Dashboard  
**Actor:** Admin, Librarian (must be logged in as Admin or Librarian)  
**Primary User Flow:**
1. User (Admin/Librarian) accesses dashboard
2. System displays:
   - Total books: Available / Borrowed / Lost / Damaged
   - Total readers: Active / Disabled
   - Total borrow requests today
   - Top 5 most popular books
   - List of readers with overdue books

**Alternative Flows:**
- None (dashboard is read-only)

**Error/Edge Cases:**
- No data available
- System errors when calculating statistics

**Validation Rules:**
- None (display-only feature)

---

### 2.7.2 Báo Cáo Chi Tiết (Detailed Reports)
**Feature Name:** Detailed Reports  
**Actor:** Admin, Librarian (must be logged in as Admin or Librarian)  
**Primary User Flow:**
1. User accesses reports page
2. User selects report type:
   - Book Report: Total books, status, borrow count
   - Borrow/Return Report: Borrow/return counts by day/month/quarter
   - Fine Report: Total fine revenue, overdue debtors
   - Lost/Damaged Books Report: List of books needing replacement
3. User selects time period filter (Day/Week/Month/Quarter/Year)
4. System generates and displays report
5. User can export report to CSV

**Alternative Flows:**
- View different report types
- Filter by different time periods
- Export to CSV

**Error/Edge Cases:**
- No data for selected time period
- Export fails
- Invalid time period selected

**Validation Rules:**
- Time period: Must be valid (Day/Week/Month/Quarter/Year)

---

## Summary

Total Features Identified: **20 features**

- **Account Management (2.1):** 3 features
- **Book Management (2.2):** 5 features
- **Borrowing Management (2.3):** 3 features
- **Return Management (2.4):** 2 features
- **Fine Management (2.5):** 3 features
- **User Management (2.6):** 2 features
- **Reports & Statistics (2.7):** 2 features

All features have been analyzed with their primary flows, alternative flows, and error/edge cases documented.
