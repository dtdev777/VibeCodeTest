-- Migration script to create users table for Express.js backend
-- This adapts the schema.sql to work without Supabase Auth

-- Create users table (replaces auth.users dependency)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create index on email
CREATE INDEX IF NOT EXISTS users_email_idx ON users(email);

-- Update user_profiles to reference users table instead of auth.users
-- Note: This assumes user_profiles table already exists from schema.sql
-- If not, you may need to drop and recreate it

-- First, drop the foreign key constraint if it exists
DO $$ 
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'user_profiles_user_id_fkey'
    ) THEN
        ALTER TABLE user_profiles DROP CONSTRAINT user_profiles_user_id_fkey;
    END IF;
END $$;

-- Add new foreign key constraint to users table
ALTER TABLE user_profiles 
    ADD CONSTRAINT user_profiles_user_id_fkey 
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT;

-- Comment
COMMENT ON TABLE users IS 'User accounts for Express.js authentication (replaces Supabase auth.users)';
