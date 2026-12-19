# EduRise Pakistan

**Learn. Practice. Achieve.**

A responsive education website for Class 9 and Class 10 students across the eight BISE boards of Khyber Pakhtunkhwa.

## Website pages

### Public website
- Home, About, Study Material
- Class 9 and Class 10 learning hubs
- Daily Practice and Online Examinations
- Open Academic Olympiad
- Leaderboard, Results, Contact
- Login and Registration previews

### Student portal previews
- Dashboard, Profile, Learning Resources
- Practice Centre, Results, Certificates

### Admin console previews
- Dashboard, Student Management
- Learning Resources, Question Bank
- Examination Manager, Olympiad Manager
- Platform Settings

## Technology
- Frontend: HTML, CSS and JavaScript
- Planned backend: Supabase Auth and PostgreSQL
- Planned file storage: Supabase Storage
- Static hosting option: GitHub Pages

## Supabase foundation

The repository now includes:
- Supabase email/password registration and sign-in UI (requires project configuration).
- Automatic student profile creation from Auth metadata.
- Student/admin route checks.
- Initial PostgreSQL schema and Row Level Security policies in `supabase/schema.sql`.
- Setup steps in `SUPABASE_SETUP.md`.

The browser configuration file is `assets/js/config.js`. It must contain only the Supabase project URL and public anon/publishable key. Never commit a service-role key or other secret.

## Important implementation status

This repository currently contains a frontend prototype. Login, registration, student records, resource uploads, assessments, results, Olympiad registrations, payments and admin actions are **not connected to a backend**. Student and admin pages are previews only. Do not enter real personal information or passwords.

Before launch:
1. Configure Supabase Auth and database tables.
2. Add strict Row Level Security policies for every private table.
3. Keep service-role keys and secrets on trusted server-side functions only.
4. Add role-based authorization, audit logs, backups and appropriate privacy notices.
5. Test exam delivery, autosave, marking and result publication before using real examinations.

## Run / publish
Open `index.html` to preview the static site. To publish with GitHub Pages, open repository **Settings → Pages**, choose **Deploy from a branch**, select `main` and `/ (root)`, then save. A private repository may require a GitHub plan that supports Pages for private repositories; if Pages is unavailable, keep the repository private and choose an appropriate hosting plan/provider.
