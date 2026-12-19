# EduRise Pakistan: Supabase setup

This commit upgrades the frontend with real Supabase email/password registration and sign-in, a profile bootstrap trigger, role checks for portal routes, and the first database/RLS foundation.

## 1. Create a Supabase project
Create a project in Supabase. In Project Settings > API, copy the Project URL and the public anon/publishable key.

## 2. Add public browser configuration
Edit `assets/js/config.js` and replace the two placeholders. Use only the public anon/publishable key. Never paste a service_role key, secret key, database password, or access token into GitHub.

## 3. Create the database
Open Supabase > SQL Editor, paste and run `supabase/schema.sql`.

## 4. Create the first admin safely
1. Register the intended administrator through the normal registration page.
2. Confirm the account if email confirmation is enabled.
3. In Supabase SQL Editor, run the final commented UPDATE statement from schema.sql after replacing the email address.
4. Admin access is then granted by the database role check. Never let users select their own role in the public registration form.

## 5. Test
- Register a test student using an email you control.
- Sign out and sign in again.
- Check that a student cannot open `admin/dashboard.html`.
- Promote a separate test account to admin and confirm it can open the admin dashboard.
- Keep real student data out until privacy, backups, and operational procedures have been reviewed.

## Current scope
Working after configuration: email/password registration, login, profile creation, student/admin route gating, and initial RLS-protected tables.

Still to build: admin content management screens, resource file upload UI, quiz builder, secure timed quiz runner, server-side scoring, results publishing, Olympiad workflow, and certificates. The browser must never receive the Supabase service-role key. Do not use this initial quiz schema for a high-stakes exam until server-side submission/scoring and anti-tampering controls are implemented.
