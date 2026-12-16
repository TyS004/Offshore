# Offshore

A full-stack surf journal. Log each session along with the swell, wind, and tide conditions at that moment, then see which conditions you surf best in.

> Status: in development

## Features

- Log sessions with spot, board, rating, and notes
- Conditions (wave height, swell period and direction, wind, tide) are fetched automatically and saved with each session
- Forecast dashboard for your favorite spots
- Session history with filters by spot, board, and rating
- Quiver tracker for your boards
- Insights: average rating by wave height, period, wind, and tide

## Tech Stack

**Frontend:** React, Vite, TypeScript, React Router, TanStack Query, Recharts, Tailwind CSS, React Hook Form, Zod

**Backend:** Node.js, Express, TypeScript, Prisma, Zod, JWT (httpOnly cookies), argon2

**Database:** PostgreSQL (run locally with Docker)

**Data sources:** Open-Meteo Marine and Forecast APIs, NOAA CO-OPS (tides)

**Testing and CI:** Vitest, Supertest, Playwright, GitHub Actions

## Project Structure

```
offshore/
  client/    # React + Vite app
  server/    # Express API + Prisma
  shared/    # Zod schemas and types used by both
  docker-compose.yml
```

## Getting Started

### Prerequisites

- Node.js 20+
- Docker Desktop
- Git

### Setup

1. Clone the repo and start the database:

   ```bash
   git clone https://github.com/<your-username>/offshore.git
   cd offshore
   docker compose up -d
   ```

2. Set up the server:

   ```bash
   cd server
   npm install
   cp .env.example .env
   npx prisma migrate dev
   npm run dev
   ```

3. Set up the client (in a new terminal):

   ```bash
   cd client
   npm install
   npm run dev
   ```

4. Open the URL Vite prints (usually http://localhost:5173).

### Environment Variables

Create `server/.env`:

```
DATABASE_URL="postgresql://offshore:offshore@localhost:5432/offshore"
JWT_SECRET="change-me"
```

## Design Decisions

- **Conditions are snapshotted at log time.** Forecast APIs only provide current and future data, so conditions are stored with each session. This makes the insights queries possible later.
- **The server calls external APIs, not the browser.** Responses are cached (about 30 minutes) and failures fall back gracefully.
- **Shared Zod schemas** validate data on both client and server, so the two stay in sync.

## Roadmap

- [ ] Auth (register, login, logout)
- [ ] Spots, boards, and session CRUD
- [ ] Forecast integration with caching
- [ ] Insights page
- [ ] "Should I go?" score for the next 48 hours
- [ ] Tests and CI
- [ ] Deployment

## License

MIT