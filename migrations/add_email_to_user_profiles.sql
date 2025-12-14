-- ============================================================================
-- Migration: Add email field to user_profiles table
-- Database: PostgreSQL (Supabase)
-- ============================================================================
-- This script adds the email field to the existing user_profiles table.
-- 
-- IMPORTANT: Run this script in Supabase SQL Editor
-- 
-- Steps:
-- 1. Backup your database (recommended)
-- 2. Run this script in Supabase SQL Editor
-- 3. Verify the changes
-- ============================================================================

-- ============================================================================
-- STEP 1: Add email column (nullable first, we'll populate it)
-- ============================================================================

-- Check if column already exists, if not add it
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'user_profiles' 
        AND column_name = 'email'
    ) THEN
        -- Add email column as nullable first
        ALTER TABLE user_profiles 
        ADD COLUMN email VARCHAR(255);
        
        RAISE NOTICE 'Email column added successfully';
    ELSE
        RAISE NOTICE 'Email column already exists';
    END IF;
END $$;

-- ============================================================================
-- STEP 2: Populate email from auth.users (if possible)
-- ============================================================================

-- Update existing user_profiles with email from auth.users
UPDATE user_profiles up
SET email = au.email
FROM auth.users au
WHERE up.user_id = au.id
  AND up.email IS NULL;

-- Show how many records were updated
DO $$
DECLARE
    updated_count INTEGER;
BEGIN
    GET DIAGNOSTICS updated_count = ROW_COUNT;
    RAISE NOTICE 'Updated % user profiles with email from auth.users', updated_count;
END $$;

-- ============================================================================
-- STEP 3: Set email as NOT NULL and add constraints
-- ============================================================================

-- First, check if there are any NULL emails
DO $$
DECLARE
    null_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO null_count
    FROM user_profiles
    WHERE email IS NULL;
    
    IF null_count > 0 THEN
        RAISE WARNING 'Found % user profiles with NULL email. Please update them manually before proceeding.', null_count;
        RAISE NOTICE 'Run this query to see NULL emails: SELECT id, user_id, name FROM user_profiles WHERE email IS NULL;';
    ELSE
        -- All emails are populated, we can add NOT NULL constraint
        ALTER TABLE user_profiles 
        ALTER COLUMN email SET NOT NULL;
        
        RAISE NOTICE 'Email column set to NOT NULL';
    END IF;
END $$;

-- ============================================================================
-- STEP 4: Add email validation constraint
-- ============================================================================

-- Drop existing constraint if it exists
ALTER TABLE user_profiles 
DROP CONSTRAINT IF EXISTS user_profiles_email_check;

-- Add email format validation constraint
ALTER TABLE user_profiles 
ADD CONSTRAINT user_profiles_email_check 
CHECK (
    LENGTH(TRIM(email)) >= 1 
    AND email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
);

-- ============================================================================
-- STEP 5: Add unique constraint and index
-- ============================================================================

-- Drop existing unique index if it exists
DROP INDEX IF EXISTS user_profiles_email_idx;

-- Add unique index on email
CREATE UNIQUE INDEX user_profiles_email_idx ON user_profiles(email);

-- ============================================================================
-- STEP 6: Add comment
-- ============================================================================

COMMENT ON COLUMN user_profiles.email IS 'User email address - must be unique and match auth.users.email';

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Check if email column exists and has data
-- SELECT 
--     column_name, 
--     data_type, 
--     is_nullable,
--     column_default
-- FROM information_schema.columns
-- WHERE table_name = 'user_profiles' 
--   AND column_name = 'email';

-- View user profiles with emails
-- SELECT 
--     id, 
--     user_id, 
--     email, 
--     name, 
--     role, 
--     status
-- FROM user_profiles
-- ORDER BY email;

-- Check for any NULL emails (should be 0 after migration)
-- SELECT COUNT(*) as null_email_count
-- FROM user_profiles
-- WHERE email IS NULL;

-- Check for duplicate emails (should be 0)
-- SELECT email, COUNT(*) as count
-- FROM user_profiles
-- GROUP BY email
-- HAVING COUNT(*) > 1;

-- ============================================================================
-- MANUAL UPDATE (if needed)
-- ============================================================================
-- If you have user_profiles with NULL emails, update them manually:
-- 
-- UPDATE user_profiles 
-- SET email = 'user@example.com'
-- WHERE id = 'your-user-profile-id';
--
-- Or sync from auth.users:
-- UPDATE user_profiles up
-- SET email = au.email
-- FROM auth.users au
-- WHERE up.user_id = au.id
--   AND up.email IS NULL;
-- ============================================================================
