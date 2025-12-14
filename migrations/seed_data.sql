-- ============================================================================
-- Library Management System - Sample Data (Seed Data)
-- Database: PostgreSQL (Supabase)
-- ============================================================================
-- This script creates comprehensive sample data for testing and development.
-- 
-- IMPORTANT NOTES:
-- 1. This script assumes the schema has already been created (run schema.sql first)
-- 2. For user_profiles, you need to create users via Supabase Auth first
-- 3. This script is idempotent - it uses INSERT with ON CONFLICT to avoid duplicates
-- 4. You can run this script multiple times safely
-- 
-- QUICK START:
-- 1. Run schema.sql first to create tables
-- 2. Create test users in Supabase Dashboard > Authentication > Users
--    OR use the helper queries below to create users programmatically
-- 3. Get auth user IDs using the helper query below
-- 4. Update the user_profiles section with actual auth.users.id values
-- 5. Run this script
-- ============================================================================

-- ============================================================================
-- STEP 1: CREATE TEST USERS IN SUPABASE AUTH (if not already created)
-- ============================================================================
-- Option A: Create users via Supabase Dashboard
--   Go to: Authentication > Users > Add User
--   Create users with these emails:
--     - reader1@library.test
--     - reader2@library.test
--     - reader3@library.test
--     - librarian@library.test
--     - admin@library.test
--
-- Option B: Use Supabase Management API or SQL (requires service_role key)
--   Note: Direct INSERT into auth.users is not recommended
--   Use Supabase Auth API or Dashboard instead
--
-- Option C: Get existing user IDs
--   Run the query below to see all existing auth users
-- ============================================================================

-- Helper: View all auth users and their IDs
-- Uncomment to see existing users:
-- SELECT id, email, created_at, email_confirmed_at 
-- FROM auth.users 
-- ORDER BY created_at;

-- ============================================================================
-- STEP 2: SAMPLE CATEGORIES
-- ============================================================================

INSERT INTO categories (id, name) VALUES
    ('550e8400-e29b-41d4-a716-446655440001', 'Tiểu thuyết'),
    ('550e8400-e29b-41d4-a716-446655440002', 'Khoa học'),
    ('550e8400-e29b-41d4-a716-446655440003', 'Lịch sử'),
    ('550e8400-e29b-41d4-a716-446655440004', 'Văn học'),
    ('550e8400-e29b-41d4-a716-446655440005', 'Kỹ thuật'),
    ('550e8400-e29b-41d4-a716-446655440006', 'Thiếu nhi'),
    ('550e8400-e29b-41d4-a716-446655440007', 'Tâm lý học'),
    ('550e8400-e29b-41d4-a716-446655440008', 'Kinh tế'),
    ('550e8400-e29b-41d4-a716-446655440009', 'Tự truyện'),
    ('550e8400-e29b-41d4-a716-446655440010', 'Khoa học viễn tưởng')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

-- ============================================================================
-- STEP 3: SAMPLE BOOKS
-- ============================================================================

INSERT INTO books (id, title, author, isbn, publication_year, category_id, description, total_copies, available_copies, borrowed_copies, lost_copies, damaged_copies, status) VALUES
    ('660e8400-e29b-41d4-a716-446655440001', 'Nhà Giả Kim', 'Paulo Coelho', '9786043070896', 2018, '550e8400-e29b-41d4-a716-446655440001', 'Câu chuyện về hành trình tìm kiếm kho báu và ý nghĩa cuộc sống của cậu bé chăn cừu Santiago.', 5, 3, 2, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440002', 'Sapiens: Lược Sử Loài Người', 'Yuval Noah Harari', '9786047741234', 2020, '550e8400-e29b-41d4-a716-446655440002', 'Cuốn sách khám phá lịch sử tiến hóa và phát triển của loài người từ thời đồ đá đến hiện đại.', 3, 2, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440003', 'Đắc Nhân Tâm', 'Dale Carnegie', '9786043070897', 2019, '550e8400-e29b-41d4-a716-446655440004', 'Nghệ thuật thu phục lòng người và xây dựng mối quan hệ tốt đẹp trong cuộc sống.', 4, 4, 0, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440004', 'Lịch Sử Việt Nam', 'Nhiều tác giả', '9786043070898', 2021, '550e8400-e29b-41d4-a716-446655440003', 'Tổng hợp lịch sử Việt Nam từ thời kỳ dựng nước đến hiện đại.', 6, 5, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440005', 'Clean Code', 'Robert C. Martin', '9780132350884', 2008, '550e8400-e29b-41d4-a716-446655440005', 'Hướng dẫn viết mã nguồn sạch, dễ đọc và dễ bảo trì cho các lập trình viên.', 2, 1, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440006', 'Harry Potter và Hòn Đá Phù Thủy', 'J.K. Rowling', '9786043070899', 2017, '550e8400-e29b-41d4-a716-446655440006', 'Cuộc phiêu lưu của cậu bé phù thủy trẻ tuổi tại trường Hogwarts.', 8, 6, 2, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440007', 'Tư Duy Nhanh và Chậm', 'Daniel Kahneman', '9786043070900', 2020, '550e8400-e29b-41d4-a716-446655440007', 'Khám phá hai hệ thống tư duy của con người: nhanh và chậm.', 3, 2, 0, 1, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440008', 'Kinh Tế Học Vi Mô', 'N. Gregory Mankiw', '9786043070901', 2019, '550e8400-e29b-41d4-a716-446655440008', 'Giáo trình kinh tế học vi mô cơ bản cho sinh viên.', 5, 4, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440009', 'Dế Mèn Phiêu Lưu Ký', 'Tô Hoài', '9786043070902', 2016, '550e8400-e29b-41d4-a716-446655440006', 'Câu chuyện phiêu lưu của chú dế mèn trong thế giới tự nhiên.', 4, 3, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440010', 'Tôi Tài Giỏi, Bạn Cũng Thế', 'Adam Khoo', '9786043070903', 2018, '550e8400-e29b-41d4-a716-446655440004', 'Phương pháp học tập hiệu quả và phát triển tư duy tích cực.', 3, 2, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440011', '1984', 'George Orwell', '9786043070904', 2019, '550e8400-e29b-41d4-a716-446655440010', 'Tiểu thuyết dystopian về một xã hội bị kiểm soát bởi chính phủ toàn trị.', 4, 3, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440012', 'Steve Jobs', 'Walter Isaacson', '9786043070905', 2015, '550e8400-e29b-41d4-a716-446655440009', 'Tiểu sử của nhà sáng lập Apple, Steve Jobs.', 3, 2, 0, 0, 1, 'available'),
    ('660e8400-e29b-41d4-a716-446655440013', 'Đại Việt Sử Ký Toàn Thư', 'Ngô Sĩ Liên', NULL, 2018, '550e8400-e29b-41d4-a716-446655440003', 'Bộ sử ký toàn thư của Đại Việt, ghi chép lịch sử từ thời Hồng Bàng đến thời Lê.', 2, 1, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440014', 'Design Patterns', 'Gang of Four', '9786043070906', 2017, '550e8400-e29b-41d4-a716-446655440005', 'Các mẫu thiết kế phần mềm phổ biến trong lập trình hướng đối tượng.', 3, 2, 1, 0, 0, 'available'),
    ('660e8400-e29b-41d4-a716-446655440015', 'Người Giàu Nhất Thành Babylon', 'George S. Clason', '9786043070907', 2020, '550e8400-e29b-41d4-a716-446655440008', 'Những nguyên tắc tài chính cá nhân được trình bày qua các câu chuyện cổ xưa.', 4, 3, 1, 0, 0, 'available')
ON CONFLICT (id) DO UPDATE SET
    title = EXCLUDED.title,
    author = EXCLUDED.author,
    isbn = EXCLUDED.isbn,
    publication_year = EXCLUDED.publication_year,
    category_id = EXCLUDED.category_id,
    description = EXCLUDED.description,
    total_copies = EXCLUDED.total_copies,
    available_copies = EXCLUDED.available_copies,
    borrowed_copies = EXCLUDED.borrowed_copies,
    lost_copies = EXCLUDED.lost_copies,
    damaged_copies = EXCLUDED.damaged_copies,
    status = EXCLUDED.status;

-- ============================================================================
-- STEP 4: SAMPLE FINE TYPES
-- ============================================================================

INSERT INTO fine_types (id, name, amount) VALUES
    ('770e8400-e29b-41d4-a716-446655440001', 'Trả muộn', 10000.00),
    ('770e8400-e29b-41d4-a716-446655440002', 'Hư hỏng nhẹ', 50000.00),
    ('770e8400-e29b-41d4-a716-446655440003', 'Hư hỏng nặng', 100000.00),
    ('770e8400-e29b-41d4-a716-446655440004', 'Mất sách', 200000.00),
    ('770e8400-e29b-41d4-a716-446655440005', 'Làm mất trang', 30000.00),
    ('770e8400-e29b-41d4-a716-446655440006', 'Làm bẩn sách', 20000.00),
    ('770e8400-e29b-41d4-a716-446655440007', 'Viết vẽ trong sách', 40000.00)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    amount = EXCLUDED.amount;

-- ============================================================================
-- STEP 5: SAMPLE USER PROFILES
-- ============================================================================
-- IMPORTANT: Before running this section, you must:
-- 1. Create users in Supabase Auth (Dashboard > Authentication > Users)
-- 2. Get their user IDs using the query below
-- 3. Replace the placeholder UUIDs in the user_id column below
--
-- To get auth user IDs, run:
-- SELECT id, email, created_at FROM auth.users ORDER BY created_at;
--
-- Then update the user_id values in the INSERT statement below
-- ============================================================================

-- Helper function to get or create a test user profile
-- This will only work if you have the auth user IDs
-- Uncomment and update the user_id values after creating auth users:

/*
-- Example: If you created users with these emails, get their IDs first:
-- reader1@library.test
-- reader2@library.test  
-- reader3@library.test
-- librarian@library.test
-- admin@library.test

-- Replace YOUR_AUTH_USER_ID_* with actual IDs from auth.users table
-- Make sure the email values match the emails in auth.users
INSERT INTO user_profiles (id, user_id, email, name, phone, address, role, status) VALUES
    ('880e8400-e29b-41d4-a716-446655440001', 'YOUR_AUTH_USER_ID_1', 'reader1@library.test', 'Nguyễn Văn A', '0901234567', '123 Đường ABC, Quận 1, TP.HCM', 'reader', 'active'),
    ('880e8400-e29b-41d4-a716-446655440002', 'YOUR_AUTH_USER_ID_2', 'reader2@library.test', 'Trần Thị B', '0901234568', '456 Đường XYZ, Quận 2, TP.HCM', 'reader', 'active'),
    ('880e8400-e29b-41d4-a716-446655440003', 'YOUR_AUTH_USER_ID_3', 'reader3@library.test', 'Lê Văn C', '0901234569', '789 Đường DEF, Quận 3, TP.HCM', 'reader', 'active'),
    ('880e8400-e29b-41d4-a716-446655440004', 'YOUR_AUTH_USER_ID_4', 'librarian@library.test', 'Phạm Thị D', '0901234570', '321 Đường GHI, Quận 4, TP.HCM', 'librarian', 'active'),
    ('880e8400-e29b-41d4-a716-446655440005', 'YOUR_AUTH_USER_ID_5', 'admin@library.test', 'Hoàng Văn E', '0901234571', '654 Đường JKL, Quận 5, TP.HCM', 'admin', 'active'),
    ('880e8400-e29b-41d4-a716-446655440006', 'YOUR_AUTH_USER_ID_6', 'reader4@library.test', 'Võ Thị F', '0901234572', '987 Đường MNO, Quận 6, TP.HCM', 'reader', 'pending')
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    name = EXCLUDED.name,
    phone = EXCLUDED.phone,
    address = EXCLUDED.address,
    role = EXCLUDED.role,
    status = EXCLUDED.status;
*/

-- ============================================================================
-- STEP 6: SAMPLE BORROW REQUESTS
-- ============================================================================
-- NOTE: These require valid user_profiles.id values from step 5
-- Uncomment and update user_id values after creating user_profiles:

/*
INSERT INTO borrow_requests (
    id, user_id, book_id, borrow_duration_days, status, 
    requested_at, approved_at, rejected_at, rejection_reason, 
    borrowed_at, due_date, returned_at, extended
) VALUES
    -- Pending request (waiting for librarian approval)
    ('990e8400-e29b-41d4-a716-446655440001', '880e8400-e29b-41d4-a716-446655440001', '660e8400-e29b-41d4-a716-446655440001', 14, 'pending', 
     now() - INTERVAL '2 days', NULL, NULL, NULL, NULL, NULL, NULL, false),
    
    -- Approved and currently borrowed (active loan)
    ('990e8400-e29b-41d4-a716-446655440002', '880e8400-e29b-41d4-a716-446655440001', '660e8400-e29b-41d4-a716-446655440002', 14, 'borrowed', 
     now() - INTERVAL '10 days', now() - INTERVAL '10 days', NULL, NULL, 
     now() - INTERVAL '10 days', now() + INTERVAL '4 days', NULL, false),
    
    -- Overdue (past due date)
    ('990e8400-e29b-41d4-a716-446655440003', '880e8400-e29b-41d4-a716-446655440002', '660e8400-e29b-41d4-a716-446655440003', 14, 'overdue', 
     now() - INTERVAL '20 days', now() - INTERVAL '20 days', NULL, NULL, 
     now() - INTERVAL '20 days', now() - INTERVAL '6 days', NULL, false),
    
    -- Returned (completed loan)
    ('990e8400-e29b-41d4-a716-446655440004', '880e8400-e29b-41d4-a716-446655440002', '660e8400-e29b-41d4-a716-446655440004', 14, 'returned', 
     now() - INTERVAL '30 days', now() - INTERVAL '30 days', NULL, NULL, 
     now() - INTERVAL '30 days', now() - INTERVAL '16 days', now() - INTERVAL '15 days', false),
    
    -- Rejected (librarian rejected the request)
    ('990e8400-e29b-41d4-a716-446655440005', '880e8400-e29b-41d4-a716-446655440001', '660e8400-e29b-41d4-a716-446655440005', 14, 'rejected', 
     now() - INTERVAL '5 days', NULL, now() - INTERVAL '3 days', 'Sách đã hết, vui lòng đợi sách được trả về.', 
     NULL, NULL, NULL, false),
    
    -- Approved (ready to borrow)
    ('990e8400-e29b-41d4-a716-446655440006', '880e8400-e29b-41d4-a716-446655440003', '660e8400-e29b-41d4-a716-446655440006', 21, 'approved', 
     now() - INTERVAL '1 day', now() - INTERVAL '12 hours', NULL, NULL, 
     NULL, NULL, NULL, false),
    
    -- Borrowed with extension
    ('990e8400-e29b-41d4-a716-446655440007', '880e8400-e29b-41d4-a716-446655440003', '660e8400-e29b-41d4-a716-446655440007', 14, 'borrowed', 
     now() - INTERVAL '18 days', now() - INTERVAL '18 days', NULL, NULL, 
     now() - INTERVAL '18 days', now() + INTERVAL '3 days', NULL, true)
ON CONFLICT (id) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    book_id = EXCLUDED.book_id,
    borrow_duration_days = EXCLUDED.borrow_duration_days,
    status = EXCLUDED.status,
    requested_at = EXCLUDED.requested_at,
    approved_at = EXCLUDED.approved_at,
    rejected_at = EXCLUDED.rejected_at,
    rejection_reason = EXCLUDED.rejection_reason,
    borrowed_at = EXCLUDED.borrowed_at,
    due_date = EXCLUDED.due_date,
    returned_at = EXCLUDED.returned_at,
    extended = EXCLUDED.extended;
*/

-- ============================================================================
-- STEP 7: SAMPLE RETURN REQUESTS
-- ============================================================================
-- NOTE: These require valid borrow_requests.id values from step 6
-- Uncomment after creating borrow_requests:

/*
INSERT INTO return_requests (
    id, borrow_request_id, status, requested_at, confirmed_at, book_condition, notes
) VALUES
    -- Pending return (reader requested return, waiting for librarian confirmation)
    ('aa0e8400-e29b-41d4-a716-446655440001', '990e8400-e29b-41d4-a716-446655440002', 'pending', 
     now() - INTERVAL '1 day', NULL, NULL, NULL),
    
    -- Confirmed return - normal condition
    ('aa0e8400-e29b-41d4-a716-446655440002', '990e8400-e29b-41d4-a716-446655440004', 'confirmed', 
     now() - INTERVAL '16 days', now() - INTERVAL '15 days', 'normal', NULL),
    
    -- Confirmed return - damaged (with notes)
    ('aa0e8400-e29b-41d4-a716-446655440003', '990e8400-e29b-41d4-a716-446655440003', 'confirmed', 
     now() - INTERVAL '7 days', now() - INTERVAL '6 days', 'damaged', 
     'Sách bị rách một số trang, cần sửa chữa.'),
    
    -- Confirmed return - lost (with notes)
    ('aa0e8400-e29b-41d4-a716-446655440004', '990e8400-e29b-41d4-a716-446655440005', 'confirmed', 
     now() - INTERVAL '10 days', now() - INTERVAL '9 days', 'lost', 
     'Người mượn báo mất sách, không thể tìm thấy.')
ON CONFLICT (id) DO UPDATE SET
    borrow_request_id = EXCLUDED.borrow_request_id,
    status = EXCLUDED.status,
    requested_at = EXCLUDED.requested_at,
    confirmed_at = EXCLUDED.confirmed_at,
    book_condition = EXCLUDED.book_condition,
    notes = EXCLUDED.notes;
*/

-- ============================================================================
-- STEP 8: SAMPLE FINES
-- ============================================================================
-- NOTE: These require valid user_profiles.id, borrow_requests.id, 
-- return_requests.id, and fine_types.id values
-- Uncomment after creating the above data:

/*
INSERT INTO fines (
    id, user_id, borrow_request_id, return_request_id, fine_type_id, 
    amount, status, fine_date, paid_at, rejection_reason
) VALUES
    -- Unpaid fine for late return
    ('bb0e8400-e29b-41d4-a716-446655440001', '880e8400-e29b-41d4-a716-446655440002', 
     '990e8400-e29b-41d4-a716-446655440003', 'aa0e8400-e29b-41d4-a716-446655440003', 
     '770e8400-e29b-41d4-a716-446655440001', 10000.00, 'unpaid', 
     now() - INTERVAL '6 days', NULL, NULL),
    
    -- Unpaid fine for damage
    ('bb0e8400-e29b-41d4-a716-446655440002', '880e8400-e29b-41d4-a716-446655440002', 
     '990e8400-e29b-41d4-a716-446655440003', 'aa0e8400-e29b-41d4-a716-446655440003', 
     '770e8400-e29b-41d4-a716-446655440002', 50000.00, 'unpaid', 
     now() - INTERVAL '6 days', NULL, NULL),
    
    -- Paid fine (late return)
    ('bb0e8400-e29b-41d4-a716-446655440003', '880e8400-e29b-41d4-a716-446655440001', 
     '990e8400-e29b-41d4-a716-446655440004', 'aa0e8400-e29b-41d4-a716-446655440002', 
     '770e8400-e29b-41d4-a716-446655440001', 10000.00, 'paid', 
     now() - INTERVAL '20 days', now() - INTERVAL '18 days', NULL),
    
    -- Pending payment confirmation (user marked as paid, waiting for librarian)
    ('bb0e8400-e29b-41d4-a716-446655440004', '880e8400-e29b-41d4-a716-446655440001', 
     '990e8400-e29b-41d4-a716-446655440002', NULL, 
     '770e8400-e29b-41d4-a716-446655440001', 10000.00, 'pending_payment', 
     now() - INTERVAL '1 day', NULL, NULL),
    
    -- Fine for lost book
    ('bb0e8400-e29b-41d4-a716-446655440005', '880e8400-e29b-41d4-a716-446655440001', 
     '990e8400-e29b-41d4-a716-446655440005', 'aa0e8400-e29b-41d4-a716-446655440004', 
     '770e8400-e29b-41d4-a716-446655440004', 200000.00, 'unpaid', 
     now() - INTERVAL '9 days', NULL, NULL),
    
    -- Rejected payment (librarian rejected the payment)
    ('bb0e8400-e29b-41d4-a716-446655440006', '880e8400-e29b-41d4-a716-446655440003', 
     '990e8400-e29b-41d4-a716-446655440006', NULL, 
     '770e8400-e29b-41d4-a716-446655440001', 10000.00, 'rejected', 
     now() - INTERVAL '2 days', NULL, 'Số tiền thanh toán không khớp với số tiền phạt.')
ON CONFLICT (id) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    borrow_request_id = EXCLUDED.borrow_request_id,
    return_request_id = EXCLUDED.return_request_id,
    fine_type_id = EXCLUDED.fine_type_id,
    amount = EXCLUDED.amount,
    status = EXCLUDED.status,
    fine_date = EXCLUDED.fine_date,
    paid_at = EXCLUDED.paid_at,
    rejection_reason = EXCLUDED.rejection_reason;
*/

-- ============================================================================
-- HELPER QUERIES FOR TESTING AND VERIFICATION
-- ============================================================================

-- View all categories
-- SELECT * FROM categories ORDER BY name;

-- View all books with category names
-- SELECT 
--     b.id, 
--     b.title, 
--     b.author, 
--     c.name as category, 
--     b.total_copies, 
--     b.available_copies, 
--     b.borrowed_copies, 
--     b.lost_copies,
--     b.damaged_copies,
--     b.status
-- FROM books b
-- JOIN categories c ON b.category_id = c.id
-- ORDER BY b.title;

-- View all fine types
-- SELECT * FROM fine_types ORDER BY amount;

-- View user profiles (if created)
-- SELECT 
--     up.id, 
--     up.email,
--     up.name, 
--     up.role, 
--     up.status, 
--     up.phone,
--     up.address,
--     up.created_at
-- FROM user_profiles up
-- ORDER BY up.name;

-- View borrow requests with user and book info (if created)
-- SELECT 
--     br.id, 
--     up.name as user_name, 
--     b.title as book_title, 
--     br.status, 
--     br.requested_at, 
--     br.due_date,
--     br.borrow_duration_days,
--     br.extended
-- FROM borrow_requests br
-- JOIN user_profiles up ON br.user_id = up.id
-- JOIN books b ON br.book_id = b.id
-- ORDER BY br.requested_at DESC;

-- View return requests with details (if created)
-- SELECT 
--     rr.id,
--     br.id as borrow_request_id,
--     up.name as user_name,
--     b.title as book_title,
--     rr.status,
--     rr.book_condition,
--     rr.requested_at,
--     rr.confirmed_at
-- FROM return_requests rr
-- JOIN borrow_requests br ON rr.borrow_request_id = br.id
-- JOIN user_profiles up ON br.user_id = up.id
-- JOIN books b ON br.book_id = b.id
-- ORDER BY rr.requested_at DESC;

-- View fines with details (if created)
-- SELECT 
--     f.id, 
--     up.name as user_name, 
--     b.title as book_title, 
--     ft.name as fine_type, 
--     f.amount, 
--     f.status, 
--     f.fine_date,
--     f.paid_at,
--     f.rejection_reason
-- FROM fines f
-- JOIN user_profiles up ON f.user_id = up.id
-- JOIN borrow_requests br ON f.borrow_request_id = br.id
-- JOIN books b ON br.book_id = b.id
-- JOIN fine_types ft ON f.fine_type_id = ft.id
-- ORDER BY f.fine_date DESC;

-- View overdue books
-- SELECT 
--     br.id,
--     up.name as user_name,
--     b.title as book_title,
--     br.due_date,
--     now() - br.due_date as days_overdue
-- FROM borrow_requests br
-- JOIN user_profiles up ON br.user_id = up.id
-- JOIN books b ON br.book_id = b.id
-- WHERE br.status = 'overdue' OR (br.status = 'borrowed' AND br.due_date < now())
-- ORDER BY br.due_date;

-- View unpaid fines summary by user
-- SELECT 
--     up.name as user_name,
--     COUNT(*) as total_fines,
--     SUM(f.amount) as total_amount
-- FROM fines f
-- JOIN user_profiles up ON f.user_id = up.id
-- WHERE f.status IN ('unpaid', 'pending_payment')
-- GROUP BY up.id, up.name
-- ORDER BY total_amount DESC;

-- ============================================================================
-- END OF SAMPLE DATA SCRIPT
-- ============================================================================
