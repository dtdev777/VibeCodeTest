-- Migration to adapt schema.sql for Express.js (without Supabase Auth)
-- Run this AFTER running the main schema.sql migration
-- This removes the dependency on auth.users and makes user_profiles standalone

-- Step 1: Drop the foreign key constraint to auth.users if it exists
DO $$ 
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'user_profiles_user_id_fkey'
        AND table_name = 'user_profiles'
    ) THEN
        ALTER TABLE user_profiles DROP CONSTRAINT user_profiles_user_id_fkey;
    END IF;
END $$;

-- Step 2: Modify user_profiles table to be standalone
-- Add email and password columns if they don't exist
DO $$ 
BEGIN
    -- Add email column if it doesn't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'email'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN email VARCHAR(255) UNIQUE;
    END IF;

    -- Add password column if it doesn't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'password'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN password VARCHAR(255);
    END IF;
END $$;

-- Step 3: Make email and password NOT NULL (after data migration if needed)
-- Note: Only run this if you're sure all existing records have email/password
-- ALTER TABLE user_profiles ALTER COLUMN email SET NOT NULL;
-- ALTER TABLE user_profiles ALTER COLUMN password SET NOT NULL;

-- Step 4: Update user_id to be self-referencing (id = user_id) or remove user_id
-- Option A: Make user_id nullable and use id as primary identifier
ALTER TABLE user_profiles ALTER COLUMN user_id DROP NOT NULL;

-- Step 5: Create index on email
CREATE INDEX IF NOT EXISTS user_profiles_email_idx ON user_profiles(email);

-- Step 6: Update comments
COMMENT ON COLUMN user_profiles.email IS 'User email - used for authentication';
COMMENT ON COLUMN user_profiles.password IS 'Hashed password - used for authentication';
COMMENT ON TABLE user_profiles IS 'User profiles with authentication (adapted for Express.js, no longer requires Supabase auth.users)';
