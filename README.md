# RideTrack

RideTrack is a role-based transit tracking platform with a Flutter mobile app and a Node.js + MongoDB backend. It supports passenger, driver, and admin experiences, including admin-managed routes, buses, schedules, and assignments.

## Features
- Role-based authentication (passenger, driver, admin)
- Admin dashboard with stats, CRUD for drivers, buses, routes, and assignments
- Driver dashboard showing assigned bus, route, and schedule
- Passenger tracking experience with map UI
- Animated toasts, polished UI, and realtime-ready backend structure

## Tech Stack
- Flutter + Riverpod + Material 3
- Node.js + Express + MongoDB + Mongoose
- JWT auth + bcrypt

## Project Structure
- [lib/](lib/) Flutter app
- [server/](server/) Node.js backend

## Setup

### Backend
1. Copy env example and update values:
	- [server/.env.example](server/.env.example)
2. Install dependencies:
	- `cd server`
	- `npm install`
3. Run server:
	- `npm run dev`

### Mobile App
1. Install Flutter dependencies:
	- `flutter pub get`
2. Update API base URL (real device):
	- [lib/core/app_config.dart](lib/core/app_config.dart)
3. Run the app:
	- `flutter run`

## Environment Variables
Set these in [server/.env](server/.env):
- `PORT`
- `MONGODB_URI`
- `JWT_SECRET`

## Development Seed (Optional)
The backend seeds a default admin/driver when the database is empty.
See [server/src/dummyData/seed.js](server/src/dummyData/seed.js).

## Notes
- Real device testing requires your PC IP in [lib/core/app_config.dart](lib/core/app_config.dart)
- Ensure port 4000 is open in your firewall if testing on a phone
