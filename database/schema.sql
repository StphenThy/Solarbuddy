-- ============================================
-- SolarBuddy Database Schema for Supabase
-- Authentication & User Management
-- PostgreSQL Version
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users Table (extends Supabase auth.users)
CREATE TABLE public.users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) UNIQUE NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone_number VARCHAR(20),
    profile_image_url VARCHAR(500),
    
    -- Account Status
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    is_guest BOOLEAN DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP NULL,
    email_verified_at TIMESTAMP NULL,
    
    -- Indexes for performance
    INDEX idx_email (email),
    INDEX idx_created_at (created_at),
    INDEX idx_last_login (last_login_at)
);

-- Email Verification Tokens
CREATE TABLE email_verification_tokens (
    token_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    token VARCHAR(255) UNIQUE NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_token (token),
    INDEX idx_expires (expires_at)
);

-- Password Reset Tokens
CREATE TABLE password_reset_tokens (
    token_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    token VARCHAR(255) UNIQUE NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_token (token),
    INDEX idx_expires (expires_at)
);

-- User Sessions (for tracking active sessions)
CREATE TABLE user_sessions (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    session_token VARCHAR(255) UNIQUE NOT NULL,
    device_info VARCHAR(500),
    ip_address VARCHAR(45),
    user_agent TEXT,
    
    -- Session status
    is_active BOOLEAN DEFAULT TRUE,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_activity_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_session_token (session_token),
    INDEX idx_user_id (user_id),
    INDEX idx_expires (expires_at)
);

-- User Profiles (Extended user information)
CREATE TABLE user_profiles (
    profile_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    
    -- Solar System Information
    solar_system_capacity DECIMAL(10, 2), -- in kW
    installation_date DATE,
    location_address VARCHAR(500),
    location_city VARCHAR(100) DEFAULT 'Davao',
    location_country VARCHAR(2) DEFAULT 'PH',
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Preferences
    currency VARCHAR(3) DEFAULT 'PHP',
    timezone VARCHAR(50) DEFAULT 'Asia/Manila',
    language VARCHAR(5) DEFAULT 'en',
    
    -- Notifications
    email_notifications BOOLEAN DEFAULT TRUE,
    push_notifications BOOLEAN DEFAULT TRUE,
    
    -- Energy Goals
    monthly_energy_goal DECIMAL(10, 2),
    monthly_savings_goal DECIMAL(10, 2),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Login Attempts (for security tracking)
CREATE TABLE login_attempts (
    attempt_id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    
    -- Attempt details
    is_successful BOOLEAN DEFAULT FALSE,
    failure_reason VARCHAR(100),
    
    attempted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_ip (ip_address),
    INDEX idx_attempted_at (attempted_at)
);

-- User Activity Log
CREATE TABLE user_activity_log (
    activity_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    activity_type VARCHAR(50) NOT NULL, -- login, logout, password_change, profile_update, etc.
    description TEXT,
    ip_address VARCHAR(45),
    device_info VARCHAR(500),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_activity_type (activity_type),
    INDEX idx_created_at (created_at)
);

-- OAuth Providers (for social login - future enhancement)
CREATE TABLE oauth_providers (
    oauth_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    provider VARCHAR(50) NOT NULL, -- google, facebook, apple
    provider_user_id VARCHAR(255) NOT NULL,
    access_token TEXT,
    refresh_token TEXT,
    expires_at TIMESTAMP NULL,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_provider_user (provider, provider_user_id),
    INDEX idx_user_id (user_id)
);

-- Saved Educational Insights
CREATE TABLE saved_insights (
    insight_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    category VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    
    is_shared BOOLEAN DEFAULT FALSE,
    shared_at TIMESTAMP NULL,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_category (category)
);

-- ============================================
-- Sample Data for Testing
-- ============================================

-- Insert a test user (password: "Test@1234" - hashed with bcrypt)
-- Note: Replace the password_hash with actual bcrypt hash in production
INSERT INTO users (email, password_hash, first_name, last_name, is_verified, is_guest)
VALUES 
    ('test@solarbuddy.com', '$2a$10$YourHashedPasswordHere', 'Test', 'User', TRUE, FALSE),
    ('guest@solarbuddy.com', '', 'Guest', 'User', FALSE, TRUE);

-- Insert corresponding profiles
INSERT INTO user_profiles (user_id, solar_system_capacity, location_city, location_country)
VALUES 
    (1, 5.5, 'Davao', 'PH'),
    (2, NULL, 'Davao', 'PH');

-- ============================================
-- Useful Queries for Your Flutter App
-- ============================================

-- 1. User Registration Query
/*
INSERT INTO users (email, password_hash, first_name, last_name, is_guest)
VALUES (?, ?, ?, ?, FALSE);

-- Get the inserted user_id
SET @new_user_id = LAST_INSERT_ID();

-- Create profile for new user
INSERT INTO user_profiles (user_id, location_city, location_country)
VALUES (@new_user_id, 'Davao', 'PH');
*/

-- 2. User Login Query
/*
SELECT 
    u.user_id,
    u.email,
    u.password_hash,
    u.first_name,
    u.last_name,
    u.is_active,
    u.is_verified,
    u.is_guest,
    u.profile_image_url,
    p.solar_system_capacity,
    p.location_city,
    p.timezone
FROM users u
LEFT JOIN user_profiles p ON u.user_id = p.user_id
WHERE u.email = ? AND u.is_active = TRUE;
*/

-- 3. Update Last Login
/*
UPDATE users 
SET last_login_at = CURRENT_TIMESTAMP 
WHERE user_id = ?;
*/

-- 4. Check Email Exists
/*
SELECT COUNT(*) as email_exists 
FROM users 
WHERE email = ?;
*/

-- 5. Create Session
/*
INSERT INTO user_sessions (user_id, session_token, device_info, ip_address, user_agent, expires_at)
VALUES (?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL 30 DAY));
*/

-- 6. Verify Session
/*
SELECT 
    s.session_id,
    s.user_id,
    u.email,
    u.first_name,
    u.is_active
FROM user_sessions s
JOIN users u ON s.user_id = u.user_id
WHERE s.session_token = ? 
  AND s.is_active = TRUE 
  AND s.expires_at > NOW();
*/

-- 7. Log Activity
/*
INSERT INTO user_activity_log (user_id, activity_type, description, ip_address, device_info)
VALUES (?, ?, ?, ?, ?);
*/

-- 8. Get User Profile
/*
SELECT 
    u.*,
    p.*
FROM users u
LEFT JOIN user_profiles p ON u.user_id = p.user_id
WHERE u.user_id = ?;
*/

-- ============================================
-- Security Best Practices
-- ============================================

/*
1. Always hash passwords using bcrypt with salt rounds >= 10
2. Use prepared statements to prevent SQL injection
3. Implement rate limiting on login attempts (check login_attempts table)
4. Set session expiry (recommended: 30 days for "Remember Me", 1 day otherwise)
5. Invalidate sessions on password change
6. Use HTTPS only for API endpoints
7. Implement email verification before full account access
8. Add 2FA (Two-Factor Authentication) for enhanced security
9. Regularly clean expired tokens and sessions
10. Monitor login_attempts for suspicious activity
*/

-- ============================================
-- Cleanup Jobs (Run Periodically)
-- ============================================

-- Delete expired email verification tokens
-- DELETE FROM email_verification_tokens WHERE expires_at < NOW();

-- Delete expired password reset tokens
-- DELETE FROM password_reset_tokens WHERE expires_at < NOW() AND used_at IS NOT NULL;

-- Delete expired sessions
-- DELETE FROM user_sessions WHERE expires_at < NOW();

-- Delete old login attempts (keep last 90 days)
-- DELETE FROM login_attempts WHERE attempted_at < DATE_SUB(NOW(), INTERVAL 90 DAY);
