# 🔒 Enable Email Verification in Supabase

## ⚠️ IMPORTANT: Configure Email Verification

To make email verification work properly, you need to enable it in your Supabase dashboard.

### Steps to Enable Email Confirmation:

1. **Go to your Supabase Dashboard**
   - URL: https://xqinapjzstfgqgavnjmu.supabase.co

2. **Navigate to Authentication Settings**
   - Click on "Authentication" in the left sidebar
   - Click on "Providers"
   - Find "Email" provider

3. **Enable Email Confirmations**
   - Scroll down to "Email Settings"
   - Toggle ON: **"Enable email confirmations"**
   - This will require users to verify their email before they can log in

4. **Configure Email Templates (Optional)**
   - Go to "Authentication" → "Email Templates"
   - Customize the "Confirm signup" template
   - Default template works fine, but you can customize it with your branding

5. **Test the Flow**
   - Sign up with a real email address
   - Check your inbox for confirmation email
   - Click the confirmation link
   - Now you can log in!

### What Happens Now:

#### **Sign Up Flow:**
1. User fills signup form
2. App calls Supabase signup API
3. Supabase sends confirmation email
4. App shows dialog: "Verify Your Email"
5. User clicks "Go to Login"
6. User checks email and clicks confirmation link
7. User can now log in

#### **Login Flow:**
1. User enters email and password
2. If email NOT verified → Shows error
3. If email verified → Login successful
4. If wrong credentials → Shows "Wrong email or password"

### Email Configuration:

If you want to use a custom SMTP provider (instead of Supabase's default):

1. Go to "Settings" → "Authentication"
2. Scroll to "SMTP Settings"
3. Configure your own email provider (Gmail, SendGrid, etc.)

### Testing Locally:

For development/testing, you can:

1. **Check Supabase Logs**
   - Go to "Authentication" → "Users"
   - See if user was created
   - Check "email_confirmed_at" column

2. **Manually Confirm Email (Development Only)**
   - Go to "Authentication" → "Users"
   - Find your test user
   - Click on the user
   - Toggle "Email Verified" to ON

3. **Use Inbucket (if enabled)**
   - Some Supabase projects have Inbucket for testing
   - Check your project settings

### Error Messages:

The app now shows user-friendly messages:

- ✅ **Wrong credentials**: "Wrong email or password. Please try again."
- ✅ **Email not verified**: Supabase will return error, user needs to verify
- ✅ **Email already exists**: "This email is already registered. Please login instead."
- ✅ **Weak password**: "Password is too weak. Use at least 6 characters."

### Update Your Supabase Policies:

If you want to prevent unverified users from accessing data, update your RLS policies:

```sql
-- Example: Only allow verified users to read their profile
CREATE POLICY "Users can view own profile if verified"
ON public.user_profiles FOR SELECT
USING (
  auth.uid() = user_id 
  AND 
  (SELECT email_confirmed_at FROM auth.users WHERE id = auth.uid()) IS NOT NULL
);
```

---

## ✅ Quick Checklist:

- [ ] Enable "Email confirmations" in Supabase dashboard
- [ ] Test signup with real email
- [ ] Verify confirmation email arrives
- [ ] Click confirmation link
- [ ] Test login after confirmation
- [ ] Test login before confirmation (should fail)

---

**Your app now requires email verification before login! 🎉**
