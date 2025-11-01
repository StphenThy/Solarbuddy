-- ============================================
-- Planner Tasks Table for SolarBuddy
-- ============================================

-- Drop table if exists (for clean reinstall)
DROP TABLE IF EXISTS public.planner_tasks;

-- Planner Tasks Table
CREATE TABLE public.planner_tasks (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    
    -- Task Details
    task_name TEXT NOT NULL,
    appliance_type TEXT,
    power_watts INTEGER,
    duration_hours NUMERIC(3, 1),
    
    -- Scheduling
    scheduled_date DATE NOT NULL,
    scheduled_time TEXT,
    is_completed BOOLEAN DEFAULT FALSE,
    
    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- Enable RLS
ALTER TABLE public.planner_tasks ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "Users can view own tasks" ON public.planner_tasks;
DROP POLICY IF EXISTS "Users can insert own tasks" ON public.planner_tasks;
DROP POLICY IF EXISTS "Users can update own tasks" ON public.planner_tasks;
DROP POLICY IF EXISTS "Users can delete own tasks" ON public.planner_tasks;

-- RLS Policies
CREATE POLICY "Users can view own tasks"
ON public.planner_tasks FOR SELECT
USING (user_id = auth.uid());

CREATE POLICY "Users can insert own tasks"
ON public.planner_tasks FOR INSERT
WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can update own tasks"
ON public.planner_tasks FOR UPDATE
USING (user_id = auth.uid());

CREATE POLICY "Users can delete own tasks"
ON public.planner_tasks FOR DELETE
USING (user_id = auth.uid());

-- Index for faster queries
CREATE INDEX IF NOT EXISTS idx_planner_tasks_user_date ON public.planner_tasks(user_id, scheduled_date);
CREATE INDEX IF NOT EXISTS idx_planner_tasks_completed ON public.planner_tasks(user_id, is_completed);

-- Trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_planner_tasks_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_planner_tasks_updated_at ON public.planner_tasks;

CREATE TRIGGER trigger_update_planner_tasks_updated_at
BEFORE UPDATE ON public.planner_tasks
FOR EACH ROW
EXECUTE FUNCTION update_planner_tasks_updated_at();

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_planner_tasks_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to automatically update updated_at
CREATE TRIGGER update_planner_tasks_updated_at
BEFORE UPDATE ON public.planner_tasks
FOR EACH ROW
EXECUTE FUNCTION update_planner_tasks_updated_at();
