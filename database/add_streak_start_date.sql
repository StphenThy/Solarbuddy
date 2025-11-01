-- Enhanced Login Streak Tracking Migration
-- This migration adds the streak_start_date column for accurate tracking
-- Run this AFTER running add_login_streak_columns.sql

-- Add streak_start_date column (exact date when current streak started)
ALTER TABLE user_profiles 
ADD COLUMN IF NOT EXISTS streak_start_date TIMESTAMP WITH TIME ZONE;

-- Add comment to column for documentation
COMMENT ON COLUMN user_profiles.streak_start_date IS 'Exact date when the current login streak started';

-- Create index for faster queries on streak_start_date
CREATE INDEX IF NOT EXISTS idx_user_profiles_streak_start 
ON user_profiles(streak_start_date);

-- Initialize streak_start_date for existing users with active streaks
-- This calculates the start date based on current streak and last login
UPDATE user_profiles 
SET streak_start_date = (last_login_date - (login_streak - 1) * INTERVAL '1 day')
WHERE login_streak > 0 
  AND last_login_date IS NOT NULL 
  AND streak_start_date IS NULL;

-- For users with no active streak, set streak_start_date to NULL
UPDATE user_profiles 
SET streak_start_date = NULL
WHERE login_streak = 0 
  AND streak_start_date IS NOT NULL;

-- Verify the migration
-- Uncomment the line below to check the results
-- SELECT user_id, login_streak, longest_streak, last_login_date, streak_start_date FROM user_profiles WHERE login_streak > 0 LIMIT 10;
