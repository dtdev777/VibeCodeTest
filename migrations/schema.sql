-- ============================================================================
-- Library Management System - Database Schema Migration
-- Database: PostgreSQL (Supabase)
-- ============================================================================
-- This script creates all tables, indexes, RLS policies, and triggers
-- for the library management system.
-- 
-- Execution Order:
-- 0. Drop existing objects (for idempotency)
-- 1. Create custom types (enums)
-- 2. Create tables (in dependency order)
-- 3. Create indexes
-- 4. Create functions and triggers
-- 5. Enable Row Level Security (RLS)
-- 6. Create RLS policies
-- ============================================================================

-- ============================================================================
-- 0. DROP EXISTING OBJECTS (for idempotency)
-- ============================================================================
-- Note: Dropping tables with CASCADE will automatically drop:
-- - All policies on those tables
-- - All triggers on those tables  
-- - All indexes on those tables
-- - All foreign key constraints

-- Drop constraints explicitly first (in case tables exist but are incomplete)
DO $$ 
BEGIN
    -- Drop constraints if tables exist
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'fines') THEN
        ALTER TABLE fines DROP CONSTRAINT IF EXISTS fines_rejection_reason_check CASCADE;
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'return_requests') THEN
        ALTER TABLE return_requests DROP CONSTRAINT IF EXISTS return_requests_notes_check CASCADE;
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'borrow_requests') THEN
        ALTER TABLE borrow_requests DROP CONSTRAINT IF EXISTS borrow_requests_rejection_reason_check CASCADE;
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'books') THEN
        ALTER TABLE books DROP CONSTRAINT IF EXISTS books_title_check CASCADE;
        ALTER TABLE books DROP CONSTRAINT IF EXISTS books_author_check CASCADE;
        ALTER TABLE books DROP CONSTRAINT IF EXISTS books_description_check CASCADE;
        ALTER TABLE books DROP CONSTRAINT IF EXISTS books_copies_balance CASCADE;
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'categories') THEN
        ALTER TABLE categories DROP CONSTRAINT IF EXISTS categories_name_check CASCADE;
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'user_profiles') THEN
        ALTER TABLE user_profiles DROP CONSTRAINT IF EXISTS user_profiles_name_check CASCADE;
        ALTER TABLE user_profiles DROP CONSTRAINT IF EXISTS user_profiles_email_check CASCADE;
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'fine_types') THEN
        ALTER TABLE fine_types DROP CONSTRAINT IF EXISTS fine_types_name_check CASCADE;
    END IF;
END $$;

-- Drop tables (in reverse dependency order)
-- CASCADE will automatically drop policies, triggers, and indexes
DROP TABLE IF EXISTS fines CASCADE;
DROP TABLE IF EXISTS fine_types CASCADE;
DROP TABLE IF EXISTS return_requests CASCADE;
DROP TABLE IF EXISTS borrow_requests CASCADE;
DROP TABLE IF EXISTS books CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS user_profiles CASCADE;

-- Drop functions (they don't depend on tables, but may be used by triggers)
-- CASCADE will handle any dependencies
DROP FUNCTION IF EXISTS update_updated_at_column() CASCADE;
DROP FUNCTION IF EXISTS get_user_role(UUID) CASCADE;
DROP FUNCTION IF EXISTS is_admin(UUID) CASCADE;
DROP FUNCTION IF EXISTS is_librarian_or_admin(UUID) CASCADE;

-- Drop types (CASCADE will handle any remaining dependencies)
DROP TYPE IF EXISTS fine_status CASCADE;
DROP TYPE IF EXISTS book_condition CASCADE;
DROP TYPE IF EXISTS return_status CASCADE;
DROP TYPE IF EXISTS borrow_status CASCADE;
DROP TYPE IF EXISTS book_status CASCADE;
DROP TYPE IF EXISTS user_status CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;

-- ============================================================================
-- 1. CREATE CUSTOM TYPES (ENUMS)
-- ============================================================================

-- User roles
CREATE TYPE user_role AS ENUM ('reader', 'librarian', 'admin');

-- User account status
CREATE TYPE user_status AS ENUM ('pending', 'active', 'disabled');

-- Book availability status
CREATE TYPE book_status AS ENUM ('available', 'unavailable');

-- Borrow request status
CREATE TYPE borrow_status AS ENUM ('pending', 'approved', 'rejected', 'borrowed', 'returned', 'overdue');

-- Return request status
CREATE TYPE return_status AS ENUM ('pending', 'confirmed', 'rejected');

-- Book condition on return
CREATE TYPE book_condition AS ENUM ('normal', 'damaged', 'lost');

-- Fine payment status
CREATE TYPE fine_status AS ENUM ('unpaid', 'pending_payment', 'paid', 'rejected');

-- ============================================================================
-- 2. CREATE TABLES (in dependency order)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- user_profiles
-- Extended user profile linked to Supabase auth.users
-- ----------------------------------------------------------------------------
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE RESTRICT,
    email VARCHAR(255) NOT NULL UNIQUE,
    name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    address VARCHAR(255),
    role user_role NOT NULL DEFAULT 'reader',
    status user_status NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT user_profiles_name_check CHECK (LENGTH(TRIM(name)) >= 1 AND LENGTH(TRIM(name)) <= 50),
    CONSTRAINT user_profiles_email_check CHECK (LENGTH(TRIM(email)) >= 1 AND email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

COMMENT ON TABLE user_profiles IS 'Extended user profile information linked to Supabase Auth users';
COMMENT ON COLUMN user_profiles.user_id IS 'References auth.users.id - managed by Supabase Auth';
COMMENT ON COLUMN user_profiles.email IS 'User email address - must be unique and match auth.users.email';
COMMENT ON COLUMN user_profiles.role IS 'User role: reader, librarian, or admin';
COMMENT ON COLUMN user_profiles.status IS 'Account status: pending (awaiting approval), active, or disabled';

-- ----------------------------------------------------------------------------
-- categories
-- Book categories managed by librarians
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT categories_name_check CHECK (LENGTH(TRIM(name)) >= 1 AND LENGTH(TRIM(name)) <= 50)
);

COMMENT ON TABLE categories IS 'Book categories managed by librarians';
COMMENT ON COLUMN categories.name IS 'Category name - must be unique, max 50 characters';

-- ----------------------------------------------------------------------------
-- books
-- Books in the library catalog
-- ----------------------------------------------------------------------------
CREATE TABLE books (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100) NOT NULL,
    isbn VARCHAR(20),
    publication_year INTEGER NOT NULL CHECK (publication_year >= 1900 AND publication_year <= EXTRACT(YEAR FROM CURRENT_DATE)),
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    description TEXT NOT NULL,
    total_copies INTEGER NOT NULL DEFAULT 0 CHECK (total_copies >= 0),
    available_copies INTEGER NOT NULL DEFAULT 0 CHECK (available_copies >= 0),
    borrowed_copies INTEGER NOT NULL DEFAULT 0 CHECK (borrowed_copies >= 0),
    lost_copies INTEGER NOT NULL DEFAULT 0 CHECK (lost_copies >= 0),
    damaged_copies INTEGER NOT NULL DEFAULT 0 CHECK (damaged_copies >= 0),
    status book_status NOT NULL DEFAULT 'available',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT books_title_check CHECK (LENGTH(TRIM(title)) >= 1 AND LENGTH(TRIM(title)) <= 100),
    CONSTRAINT books_author_check CHECK (LENGTH(TRIM(author)) >= 1 AND LENGTH(TRIM(author)) <= 100),
    CONSTRAINT books_description_check CHECK (LENGTH(TRIM(description)) >= 1 AND LENGTH(TRIM(description)) <= 255),
    CONSTRAINT books_copies_balance CHECK (
        total_copies = available_copies + borrowed_copies + lost_copies + damaged_copies
    )
);

COMMENT ON TABLE books IS 'Books in the library catalog with copy tracking';
COMMENT ON COLUMN books.isbn IS 'ISBN-10 or ISBN-13 (nullable, unique if provided)';
COMMENT ON COLUMN books.total_copies IS 'Total number of copies for this book';
COMMENT ON COLUMN books.available_copies IS 'Number of copies available for borrowing';
COMMENT ON COLUMN books.borrowed_copies IS 'Number of copies currently borrowed';
COMMENT ON COLUMN books.lost_copies IS 'Number of copies lost';
COMMENT ON COLUMN books.damaged_copies IS 'Number of copies damaged';

-- Create unique partial index for ISBN (only for non-null values)
CREATE UNIQUE INDEX books_isbn_unique_idx ON books(isbn) WHERE isbn IS NOT NULL;

-- ----------------------------------------------------------------------------
-- borrow_requests
-- Borrowing requests and loan records
-- ----------------------------------------------------------------------------
CREATE TABLE borrow_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
    book_id UUID NOT NULL REFERENCES books(id) ON DELETE RESTRICT,
    borrow_duration_days INTEGER NOT NULL CHECK (borrow_duration_days >= 1 AND borrow_duration_days <= 30),
    status borrow_status NOT NULL DEFAULT 'pending',
    requested_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    approved_at TIMESTAMP WITH TIME ZONE,
    rejected_at TIMESTAMP WITH TIME ZONE,
    rejection_reason TEXT,
    borrowed_at TIMESTAMP WITH TIME ZONE,
    due_date TIMESTAMP WITH TIME ZONE,
    returned_at TIMESTAMP WITH TIME ZONE,
    extended BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT borrow_requests_rejection_reason_check CHECK (
        (
            (status = 'rejected' AND rejection_reason IS NOT NULL AND LENGTH(rejection_reason) <= 500) OR
            (status != 'rejected')
        )
    )
);

COMMENT ON TABLE borrow_requests IS 'Borrowing requests and loan records';
COMMENT ON COLUMN borrow_requests.borrow_duration_days IS 'Number of days to borrow (1-30)';
COMMENT ON COLUMN borrow_requests.extended IS 'Whether the borrow period has been extended (max 1 extension)';
COMMENT ON COLUMN borrow_requests.rejection_reason IS 'Required when status is rejected, max 500 characters';

-- ----------------------------------------------------------------------------
-- return_requests
-- Return requests created by readers and confirmed by librarians
-- ----------------------------------------------------------------------------
CREATE TABLE return_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    borrow_request_id UUID NOT NULL UNIQUE REFERENCES borrow_requests(id) ON DELETE CASCADE,
    status return_status NOT NULL DEFAULT 'pending',
    requested_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    confirmed_at TIMESTAMP WITH TIME ZONE,
    book_condition book_condition,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT return_requests_notes_check CHECK (
        (
            (book_condition IN ('damaged', 'lost') AND notes IS NOT NULL AND LENGTH(notes) <= 500) OR
            (book_condition NOT IN ('damaged', 'lost'))
        )
    )
);

COMMENT ON TABLE return_requests IS 'Return requests - one per borrow request';
COMMENT ON COLUMN return_requests.book_condition IS 'Condition of book when returned: normal, damaged, or lost';
COMMENT ON COLUMN return_requests.notes IS 'Required when condition is damaged or lost, max 500 characters';

-- ----------------------------------------------------------------------------
-- fine_types
-- Fine type configurations managed by admins
-- ----------------------------------------------------------------------------
CREATE TABLE fine_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(25) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT fine_types_name_check CHECK (LENGTH(TRIM(name)) >= 1 AND LENGTH(TRIM(name)) <= 25)
);

COMMENT ON TABLE fine_types IS 'Fine type configurations managed by admins';
COMMENT ON COLUMN fine_types.name IS 'Fine type name, max 25 characters';
COMMENT ON COLUMN fine_types.amount IS 'Fine amount, must be greater than 0';

-- ----------------------------------------------------------------------------
-- fines
-- Fine records for late returns, damages, or lost books
-- ----------------------------------------------------------------------------
CREATE TABLE fines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
    borrow_request_id UUID NOT NULL REFERENCES borrow_requests(id) ON DELETE CASCADE,
    return_request_id UUID REFERENCES return_requests(id) ON DELETE SET NULL,
    fine_type_id UUID NOT NULL REFERENCES fine_types(id) ON DELETE RESTRICT,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    status fine_status NOT NULL DEFAULT 'unpaid',
    fine_date TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    paid_at TIMESTAMP WITH TIME ZONE,
    rejection_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT fines_rejection_reason_check CHECK (
        (
            (status = 'rejected' AND rejection_reason IS NOT NULL AND LENGTH(rejection_reason) <= 500) OR
            (status != 'rejected')
        )
    )
);

COMMENT ON TABLE fines IS 'Fine records - multiple fines can be associated with one return';
COMMENT ON COLUMN fines.return_request_id IS 'Nullable - fines can be created before return confirmation';
COMMENT ON COLUMN fines.rejection_reason IS 'Required when status is rejected, max 500 characters';

-- ============================================================================
-- 3. CREATE INDEXES
-- ============================================================================

-- Drop existing indexes (for idempotency)
DROP INDEX IF EXISTS user_profiles_user_id_idx;
DROP INDEX IF EXISTS user_profiles_role_idx;
DROP INDEX IF EXISTS user_profiles_status_idx;
DROP INDEX IF EXISTS user_profiles_role_status_idx;
DROP INDEX IF EXISTS books_category_id_idx;
DROP INDEX IF EXISTS books_title_idx;
DROP INDEX IF EXISTS books_author_idx;
DROP INDEX IF EXISTS books_status_idx;
DROP INDEX IF EXISTS books_title_author_idx;
DROP INDEX IF EXISTS books_category_status_idx;
DROP INDEX IF EXISTS books_isbn_unique_idx;
DROP INDEX IF EXISTS borrow_requests_user_id_idx;
DROP INDEX IF EXISTS borrow_requests_book_id_idx;
DROP INDEX IF EXISTS borrow_requests_status_idx;
DROP INDEX IF EXISTS borrow_requests_due_date_idx;
DROP INDEX IF EXISTS borrow_requests_requested_at_idx;
DROP INDEX IF EXISTS borrow_requests_user_status_idx;
DROP INDEX IF EXISTS borrow_requests_book_status_idx;
DROP INDEX IF EXISTS borrow_requests_status_due_date_idx;
DROP INDEX IF EXISTS return_requests_borrow_request_id_idx;
DROP INDEX IF EXISTS return_requests_status_idx;
DROP INDEX IF EXISTS return_requests_requested_at_idx;
DROP INDEX IF EXISTS fine_types_name_idx;
DROP INDEX IF EXISTS fines_user_id_idx;
DROP INDEX IF EXISTS fines_borrow_request_id_idx;
DROP INDEX IF EXISTS fines_return_request_id_idx;
DROP INDEX IF EXISTS fines_fine_type_id_idx;
DROP INDEX IF EXISTS fines_status_idx;
DROP INDEX IF EXISTS fines_fine_date_idx;
DROP INDEX IF EXISTS fines_user_status_idx;
DROP INDEX IF EXISTS fines_status_fine_date_idx;

-- user_profiles indexes
CREATE UNIQUE INDEX user_profiles_user_id_idx ON user_profiles(user_id);
CREATE UNIQUE INDEX user_profiles_email_idx ON user_profiles(email);
CREATE INDEX user_profiles_role_idx ON user_profiles(role);
CREATE INDEX user_profiles_status_idx ON user_profiles(status);
CREATE INDEX user_profiles_role_status_idx ON user_profiles(role, status);

-- categories indexes
-- name is already unique (unique constraint creates index)

-- books indexes
CREATE INDEX books_category_id_idx ON books(category_id);
CREATE INDEX books_title_idx ON books(title);
CREATE INDEX books_author_idx ON books(author);
CREATE INDEX books_status_idx ON books(status);
CREATE INDEX books_title_author_idx ON books(title, author);
CREATE INDEX books_category_status_idx ON books(category_id, status);

-- borrow_requests indexes
CREATE INDEX borrow_requests_user_id_idx ON borrow_requests(user_id);
CREATE INDEX borrow_requests_book_id_idx ON borrow_requests(book_id);
CREATE INDEX borrow_requests_status_idx ON borrow_requests(status);
CREATE INDEX borrow_requests_due_date_idx ON borrow_requests(due_date);
CREATE INDEX borrow_requests_requested_at_idx ON borrow_requests(requested_at);
CREATE INDEX borrow_requests_user_status_idx ON borrow_requests(user_id, status);
CREATE INDEX borrow_requests_book_status_idx ON borrow_requests(book_id, status);
CREATE INDEX borrow_requests_status_due_date_idx ON borrow_requests(status, due_date);

-- return_requests indexes
CREATE UNIQUE INDEX return_requests_borrow_request_id_idx ON return_requests(borrow_request_id);
CREATE INDEX return_requests_status_idx ON return_requests(status);
CREATE INDEX return_requests_requested_at_idx ON return_requests(requested_at);

-- fine_types indexes
CREATE INDEX fine_types_name_idx ON fine_types(name);

-- fines indexes
CREATE INDEX fines_user_id_idx ON fines(user_id);
CREATE INDEX fines_borrow_request_id_idx ON fines(borrow_request_id);
CREATE INDEX fines_return_request_id_idx ON fines(return_request_id);
CREATE INDEX fines_fine_type_id_idx ON fines(fine_type_id);
CREATE INDEX fines_status_idx ON fines(status);
CREATE INDEX fines_fine_date_idx ON fines(fine_date);
CREATE INDEX fines_user_status_idx ON fines(user_id, status);
CREATE INDEX fines_status_fine_date_idx ON fines(status, fine_date);

-- ============================================================================
-- 4. CREATE FUNCTIONS AND TRIGGERS
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_updated_at_column() IS 'Trigger function to automatically update updated_at timestamp';

-- Create triggers for updated_at on all tables
CREATE TRIGGER update_user_profiles_updated_at
    BEFORE UPDATE ON user_profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_books_updated_at
    BEFORE UPDATE ON books
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_borrow_requests_updated_at
    BEFORE UPDATE ON borrow_requests
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_return_requests_updated_at
    BEFORE UPDATE ON return_requests
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_fine_types_updated_at
    BEFORE UPDATE ON fine_types
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_fines_updated_at
    BEFORE UPDATE ON fines
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 5. ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================================================

ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE books ENABLE ROW LEVEL SECURITY;
ALTER TABLE borrow_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE return_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE fine_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE fines ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- 6. CREATE RLS POLICIES
-- ============================================================================

-- Helper function to get user role
CREATE OR REPLACE FUNCTION get_user_role(user_uuid UUID)
RETURNS user_role AS $$
BEGIN
    RETURN (SELECT role FROM user_profiles WHERE user_id = user_uuid);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION get_user_role(UUID) IS 'Helper function to get user role for RLS policies';

-- Helper function to check if user is admin
CREATE OR REPLACE FUNCTION is_admin(user_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (SELECT role = 'admin' FROM user_profiles WHERE user_id = user_uuid);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION is_admin(UUID) IS 'Helper function to check if user is admin';

-- Helper function to check if user is librarian or admin
CREATE OR REPLACE FUNCTION is_librarian_or_admin(user_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (SELECT role IN ('librarian', 'admin') FROM user_profiles WHERE user_id = user_uuid);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION is_librarian_or_admin(UUID) IS 'Helper function to check if user is librarian or admin';

-- ----------------------------------------------------------------------------
-- user_profiles RLS Policies
-- ----------------------------------------------------------------------------

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
    ON user_profiles FOR SELECT
    USING (auth.uid() = user_id);

-- Users can update their own profile
-- Note: Role change restrictions should be enforced in application logic or triggers,
-- as RLS policies cannot reliably compare old vs new values
CREATE POLICY "Users can update own profile"
    ON user_profiles FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Librarians and admins can view all profiles
CREATE POLICY "Librarians and admins can view all profiles"
    ON user_profiles FOR SELECT
    USING (is_librarian_or_admin(auth.uid()));

-- Admins can update any profile (including role)
CREATE POLICY "Admins can update any profile"
    ON user_profiles FOR UPDATE
    USING (is_admin(auth.uid()))
    WITH CHECK (is_admin(auth.uid()));

-- Public can insert (for registration)
CREATE POLICY "Public can insert profile"
    ON user_profiles FOR INSERT
    WITH CHECK (true);

-- ----------------------------------------------------------------------------
-- categories RLS Policies
-- ----------------------------------------------------------------------------

-- Public can view categories (for book browsing)
CREATE POLICY "Public can view categories"
    ON categories FOR SELECT
    USING (true);

-- Librarians and admins can insert categories
CREATE POLICY "Librarians and admins can insert categories"
    ON categories FOR INSERT
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- Librarians and admins can update categories
CREATE POLICY "Librarians and admins can update categories"
    ON categories FOR UPDATE
    USING (is_librarian_or_admin(auth.uid()))
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- Librarians and admins can delete categories
CREATE POLICY "Librarians and admins can delete categories"
    ON categories FOR DELETE
    USING (is_librarian_or_admin(auth.uid()));

-- ----------------------------------------------------------------------------
-- books RLS Policies
-- ----------------------------------------------------------------------------

-- Public can view books (for browsing)
CREATE POLICY "Public can view books"
    ON books FOR SELECT
    USING (true);

-- Librarians and admins can insert books
CREATE POLICY "Librarians and admins can insert books"
    ON books FOR INSERT
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- Librarians and admins can update books
CREATE POLICY "Librarians and admins can update books"
    ON books FOR UPDATE
    USING (is_librarian_or_admin(auth.uid()))
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- Librarians and admins can delete books
CREATE POLICY "Librarians and admins can delete books"
    ON books FOR DELETE
    USING (is_librarian_or_admin(auth.uid()));

-- ----------------------------------------------------------------------------
-- borrow_requests RLS Policies
-- ----------------------------------------------------------------------------

-- Users can view their own borrow requests
CREATE POLICY "Users can view own borrow requests"
    ON borrow_requests FOR SELECT
    USING (
        auth.uid() IN (SELECT user_id FROM user_profiles WHERE id = borrow_requests.user_id)
    );

-- Librarians and admins can view all borrow requests
CREATE POLICY "Librarians and admins can view all borrow requests"
    ON borrow_requests FOR SELECT
    USING (is_librarian_or_admin(auth.uid()));

-- Readers can insert their own borrow requests
CREATE POLICY "Readers can insert own borrow requests"
    ON borrow_requests FOR INSERT
    WITH CHECK (
        auth.uid() IN (SELECT user_id FROM user_profiles WHERE id = borrow_requests.user_id AND role = 'reader')
    );

-- Librarians and admins can update borrow requests (for approval/rejection)
CREATE POLICY "Librarians and admins can update borrow requests"
    ON borrow_requests FOR UPDATE
    USING (is_librarian_or_admin(auth.uid()))
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- ----------------------------------------------------------------------------
-- return_requests RLS Policies
-- ----------------------------------------------------------------------------

-- Users can view return requests for their own borrows
CREATE POLICY "Users can view own return requests"
    ON return_requests FOR SELECT
    USING (
        auth.uid() IN (
            SELECT up.user_id 
            FROM borrow_requests br
            JOIN user_profiles up ON br.user_id = up.id
            WHERE br.id = return_requests.borrow_request_id
        )
    );

-- Librarians and admins can view all return requests
CREATE POLICY "Librarians and admins can view all return requests"
    ON return_requests FOR SELECT
    USING (is_librarian_or_admin(auth.uid()));

-- Readers can insert return requests for their own borrows
CREATE POLICY "Readers can insert own return requests"
    ON return_requests FOR INSERT
    WITH CHECK (
        auth.uid() IN (
            SELECT up.user_id 
            FROM borrow_requests br
            JOIN user_profiles up ON br.user_id = up.id
            WHERE br.id = return_requests.borrow_request_id
            AND up.role = 'reader'
        )
    );

-- Librarians and admins can update return requests (for confirmation)
CREATE POLICY "Librarians and admins can update return requests"
    ON return_requests FOR UPDATE
    USING (is_librarian_or_admin(auth.uid()))
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- ----------------------------------------------------------------------------
-- fine_types RLS Policies
-- ----------------------------------------------------------------------------

-- Public can view fine types
CREATE POLICY "Public can view fine types"
    ON fine_types FOR SELECT
    USING (true);

-- Admins can insert fine types
CREATE POLICY "Admins can insert fine types"
    ON fine_types FOR INSERT
    WITH CHECK (is_admin(auth.uid()));

-- Admins can update fine types
CREATE POLICY "Admins can update fine types"
    ON fine_types FOR UPDATE
    USING (is_admin(auth.uid()))
    WITH CHECK (is_admin(auth.uid()));

-- Admins can delete fine types
CREATE POLICY "Admins can delete fine types"
    ON fine_types FOR DELETE
    USING (is_admin(auth.uid()));

-- ----------------------------------------------------------------------------
-- fines RLS Policies
-- ----------------------------------------------------------------------------

-- Users can view their own fines
CREATE POLICY "Users can view own fines"
    ON fines FOR SELECT
    USING (
        auth.uid() IN (SELECT user_id FROM user_profiles WHERE id = fines.user_id)
    );

-- Librarians and admins can view all fines
CREATE POLICY "Librarians and admins can view all fines"
    ON fines FOR SELECT
    USING (is_librarian_or_admin(auth.uid()));

-- Librarians and admins can insert fines
CREATE POLICY "Librarians and admins can insert fines"
    ON fines FOR INSERT
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- Users can update their own fines (for payment status)
-- Note: Status change validation (to pending_payment only) should be enforced
-- in application logic or via a trigger, as RLS policies cannot reference OLD values
CREATE POLICY "Users can update own fines for payment"
    ON fines FOR UPDATE
    USING (
        auth.uid() IN (SELECT user_id FROM user_profiles WHERE id = fines.user_id)
    )
    WITH CHECK (
        auth.uid() IN (SELECT user_id FROM user_profiles WHERE id = fines.user_id)
    );

-- Librarians and admins can update any fine
CREATE POLICY "Librarians and admins can update fines"
    ON fines FOR UPDATE
    USING (is_librarian_or_admin(auth.uid()))
    WITH CHECK (is_librarian_or_admin(auth.uid()));

-- ============================================================================
-- END OF MIGRATION
-- ============================================================================
