# RideTrack Server

Express + MongoDB API for auth and dashboard data.

## Setup
1. Copy `.env.example` to `.env` and set values.
2. Install deps:
   - `npm install`
3. Run:
   - `npm run dev`

## Endpoints
- `POST /api/auth/signup`
- `POST /api/auth/login`
- `GET /api/dashboard`
- `GET /api/drivers`
- `GET /api/drivers/:id`
