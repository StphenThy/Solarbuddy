-- Create custom_appliances table for storing user-defined appliances
CREATE TABLE IF NOT EXISTS public.custom_appliances (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  appliance_name TEXT NOT NULL,
  appliance_type TEXT NOT NULL,
  power_watts NUMERIC NOT NULL CHECK (power_watts >= 10 AND power_watts <= 5000),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster user-specific queries
CREATE INDEX IF NOT EXISTS idx_custom_appliances_user_id ON public.custom_appliances(user_id);

-- Enable Row Level Security
ALTER TABLE public.custom_appliances ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for user-specific access
-- Policy: Users can view their own custom appliances
CREATE POLICY "Users can view their own custom appliances"
ON public.custom_appliances
FOR SELECT
USING (auth.uid() = user_id);

-- Policy: Users can insert their own custom appliances
CREATE POLICY "Users can insert their own custom appliances"
ON public.custom_appliances
FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Policy: Users can update their own custom appliances
CREATE POLICY "Users can update their own custom appliances"
ON public.custom_appliances
FOR UPDATE
USING (auth.uid() = user_id);

-- Policy: Users can delete their own custom appliances
CREATE POLICY "Users can delete their own custom appliances"
ON public.custom_appliances
FOR DELETE
USING (auth.uid() = user_id);

-- Comment on table
COMMENT ON TABLE public.custom_appliances IS 'Stores user-defined custom appliances with power consumption data for the Solar Energy Duration Calculator';
