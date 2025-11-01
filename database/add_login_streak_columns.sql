-- Add login streak tracking columns to user_profiles table
-- This migration adds support for tracking daily login streaks

-- Add login_streak column (current consecutive days)
ALTER TABLE user_profiles 
ADD COLUMN IF NOT EXISTS login_streak INTEGER DEFAULT 0;

-- Add longest_streak column (best streak ever achieved)
ALTER TABLE user_profiles 
ADD COLUMN IF NOT EXISTS longest_streak INTEGER DEFAULT 0;

-- Add last_login_date column (to track when user last logged in)
ALTER TABLE user_profiles 
ADD COLUMN IF NOT EXISTS last_login_date TIMESTAMP WITH TIME ZONE;

-- Add comment to columns for documentation
COMMENT ON COLUMN user_profiles.login_streak IS 'Current consecutive days the user has logged in';
COMMENT ON COLUMN user_profiles.longest_streak IS 'Longest streak of consecutive login days ever achieved';
COMMENT ON COLUMN user_profiles.last_login_date IS 'Last date and time the user logged in (used for streak calculation)';

-- Create index for faster queries on last_login_date
CREATE INDEX IF NOT EXISTS idx_user_profiles_last_login 
ON user_profiles(last_login_date);

-- Optional: Update existing users to have today as their first login
-- UPDATE user_profiles 
-- SET last_login_date = NOW(), 
--     login_streak = 1, 
--     longest_streak = 1 
-- WHERE last_login_date IS NULL;
