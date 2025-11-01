    -- ============================================
    -- SolarBuddy Database Schema for Supabase
    -- PostgreSQL Version
    -- ============================================

    -- Enable necessary extensions
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

    -- User Profiles Table (extends Supabase auth.users)
    CREATE TABLE public.user_profiles (
        id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
        user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE NOT NULL,
        
        -- Personal Information
        first_name VARCHAR(100),
        last_name VARCHAR(100),
        phone_number VARCHAR(20),
        profile_image_url TEXT,
        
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
        
        -- Account Status
        is_guest BOOLEAN DEFAULT FALSE,
        
        -- Timestamps
        created_at TIMESTAMPTZ DEFAULT NOW(),
        updated_at TIMESTAMPTZ DEFAULT NOW()
    );

    -- Saved Educational Insights
    CREATE TABLE public.saved_insights (
        id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
        user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
        category VARCHAR(50) NOT NULL,
        title VARCHAR(255) NOT NULL,
        content TEXT NOT NULL,
        
        is_shared BOOLEAN DEFAULT FALSE,
        shared_at TIMESTAMPTZ,
        
        created_at TIMESTAMPTZ DEFAULT NOW()
    );

    -- User Activity Log
    CREATE TABLE public.user_activity_log (
        id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
        user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
        activity_type VARCHAR(50) NOT NULL, -- login, logout, password_change, profile_update
        description TEXT,
        ip_address INET,
        device_info JSONB,
        
        created_at TIMESTAMPTZ DEFAULT NOW()
    );

    -- Solar Energy Data (for monitoring)
    CREATE TABLE public.solar_energy_data (
        id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
        user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
        
        -- Energy Metrics
        energy_generated DECIMAL(10, 2), -- kWh
        energy_consumed DECIMAL(10, 2), -- kWh
        energy_exported DECIMAL(10, 2), -- kWh
        cost_saved DECIMAL(10, 2), -- PHP
        co2_saved DECIMAL(10, 2), -- kg
        
        -- Timestamp
        recorded_at TIMESTAMPTZ DEFAULT NOW(),
        date DATE DEFAULT CURRENT_DATE
    );

    -- ============================================
    -- Row Level Security (RLS) Policies
    -- ============================================

    -- Enable RLS on all tables
    ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
    ALTER TABLE public.saved_insights ENABLE ROW LEVEL SECURITY;
    ALTER TABLE public.user_activity_log ENABLE ROW LEVEL SECURITY;
    ALTER TABLE public.solar_energy_data ENABLE ROW LEVEL SECURITY;

    -- User Profiles Policies
    CREATE POLICY "Users can view their own profile"
        ON public.user_profiles FOR SELECT
        USING (auth.uid() = user_id);

    CREATE POLICY "Users can update their own profile"
        ON public.user_profiles FOR UPDATE
        USING (auth.uid() = user_id);

    CREATE POLICY "Users can insert their own profile"
        ON public.user_profiles FOR INSERT
        WITH CHECK (auth.uid() = user_id);

    -- Saved Insights Policies
    CREATE POLICY "Users can view their own insights"
        ON public.saved_insights FOR SELECT
        USING (auth.uid() = user_id);

    CREATE POLICY "Users can insert their own insights"
        ON public.saved_insights FOR INSERT
        WITH CHECK (auth.uid() = user_id);

    CREATE POLICY "Users can update their own insights"
        ON public.saved_insights FOR UPDATE
        USING (auth.uid() = user_id);

    CREATE POLICY "Users can delete their own insights"
        ON public.saved_insights FOR DELETE
        USING (auth.uid() = user_id);

    -- Activity Log Policies
    CREATE POLICY "Users can view their own activity"
        ON public.user_activity_log FOR SELECT
        USING (auth.uid() = user_id);

    CREATE POLICY "Users can insert their own activity"
        ON public.user_activity_log FOR INSERT
        WITH CHECK (auth.uid() = user_id);

    -- Solar Energy Data Policies
    CREATE POLICY "Users can view their own data"
        ON public.solar_energy_data FOR SELECT
        USING (auth.uid() = user_id);

    CREATE POLICY "Users can insert their own data"
        ON public.solar_energy_data FOR INSERT
        WITH CHECK (auth.uid() = user_id);

    -- ============================================
    -- Indexes for Performance
    -- ============================================

    CREATE INDEX idx_user_profiles_user_id ON public.user_profiles(user_id);
    CREATE INDEX idx_saved_insights_user_id ON public.saved_insights(user_id);
    CREATE INDEX idx_saved_insights_category ON public.saved_insights(category);
    CREATE INDEX idx_activity_log_user_id ON public.user_activity_log(user_id);
    CREATE INDEX idx_activity_log_type ON public.user_activity_log(activity_type);
    CREATE INDEX idx_solar_data_user_id ON public.solar_energy_data(user_id);
    CREATE INDEX idx_solar_data_date ON public.solar_energy_data(date);

    -- ============================================
    -- Functions and Triggers
    -- ============================================

    -- Function to update updated_at timestamp
    CREATE OR REPLACE FUNCTION public.handle_updated_at()
    RETURNS TRIGGER AS $$
    BEGIN
        NEW.updated_at = NOW();
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;

    -- Trigger for user_profiles
    CREATE TRIGGER set_updated_at
        BEFORE UPDATE ON public.user_profiles
        FOR EACH ROW
        EXECUTE FUNCTION public.handle_updated_at();

    -- Function to create user profile on signup
    CREATE OR REPLACE FUNCTION public.handle_new_user()
    RETURNS TRIGGER AS $$
    BEGIN
        INSERT INTO public.user_profiles (user_id, first_name, last_name)
        VALUES (
            NEW.id,
            NEW.raw_user_meta_data->>'first_name',
            NEW.raw_user_meta_data->>'last_name'
        );
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql SECURITY DEFINER;

    -- Trigger to create profile when user signs up
    CREATE TRIGGER on_auth_user_created
        AFTER INSERT ON auth.users
        FOR EACH ROW
        EXECUTE FUNCTION public.handle_new_user();

    -- ============================================
    -- Sample Queries for Flutter App
    -- ============================================

    /*
    -- 1. Get User Profile
    SELECT * FROM user_profiles WHERE user_id = auth.uid();

    -- 2. Update User Profile
    UPDATE user_profiles 
    SET first_name = ?, last_name = ?, phone_number = ?
    WHERE user_id = auth.uid();

    -- 3. Save Insight
    INSERT INTO saved_insights (user_id, category, title, content)
    VALUES (auth.uid(), ?, ?, ?);

    -- 4. Get User's Saved Insights
    SELECT * FROM saved_insights 
    WHERE user_id = auth.uid()
    ORDER BY created_at DESC;

    -- 5. Log Activity
    INSERT INTO user_activity_log (user_id, activity_type, description)
    VALUES (auth.uid(), ?, ?);

    -- 6. Get Solar Energy Data for Current Month
    SELECT * FROM solar_energy_data
    WHERE user_id = auth.uid()
    AND date >= date_trunc('month', CURRENT_DATE)
    ORDER BY date DESC;

    -- 7. Insert Solar Energy Reading
    INSERT INTO solar_energy_data 
    (user_id, energy_generated, energy_consumed, cost_saved, co2_saved)
    VALUES (auth.uid(), ?, ?, ?, ?);
    */
