# KDT – starter monorepo

A zero-cost-first, scalable foundation for a Jordanian ride-hailing platform.

## Included
- `backend/`: FastAPI + SQLAlchemy + PostgreSQL/PostGIS + Redis-ready WebSockets
- `passenger_app/`: Flutter passenger application starter
- `driver_app/`: Flutter driver application starter
- `admin_dashboard/`: Angular admin dashboard starter notes
- `infra/`: Docker Compose for local development

This is an MVP foundation, **not a production-ready Uber clone yet**. Authentication hardening,
payments, dispatch optimization, operational monitoring, backups, and production map hosting
must be completed and tested before public launch.

## Requirements
- Flutter SDK (stable)
- Python 3.11+
- Docker Desktop / Docker Engine
- Android Studio and/or Xcode for native builds

## 1. Start backend and databases locally
```bash
cd infra
docker compose up -d
cd ../backend
python -m venv .venv
# Windows:
.venv\Scripts\activate
# macOS/Linux:
# source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
API docs: http://localhost:8000/docs

PostgreSQL is exposed on `localhost:5432`; Redis on `localhost:6379`.
Default local credentials are for development only. Change them before any deployment.

## 2. Create native Flutter platform folders
The included Flutter folders contain Dart source. From each app folder run:
```bash
flutter create --platforms=android,ios .
flutter pub get
flutter run
```
For iOS builds, use macOS with Xcode. Add the required location permissions to
`ios/Runner/Info.plist` and Android manifest before enabling background driver tracking.

## 3. MapLibre configuration
Both apps expect a MapLibre style URL in `MAP_STYLE_URL`. The starter uses a placeholder:
`https://demotiles.maplibre.org/style.json`.

That URL is for development/demo use only. For production, deploy or contract a reliable
vector-tile provider and configure your own style URL. OpenStreetMap data is open, but
public OSM tile servers are not an unlimited free production tile service.

## 4. Backend configuration
Copy `.env.example` to `.env` in `backend/`. Update the database URL and JWT secret.
For local Docker Compose, the default database URL is:
`postgresql+psycopg://kdt:kdt_dev_only@localhost:5432/kdt`

Run:
```bash
cd backend
python -m pip install -r requirements.txt
uvicorn app.main:app --reload
```

## 5. Seed governorates
```bash
cd backend
python -m app.seed_governorates
```

## 6. Current API endpoints
- `GET /health`
- `GET /api/v1/governorates`
- `POST /api/v1/destinations`
- `GET /api/v1/destinations?user_id=<uuid>`
- `POST /api/v1/trips`
- `GET /api/v1/trips/{trip_id}`
- `WS /api/v1/ws/drivers/{driver_id}`

The initial trip endpoint records a requested trip. Driver matching, fare calculation,
payment processing, and trip state transitions are the next implementation milestones.

## Important zero-cost and scaling notes
- PostgreSQL, PostGIS, Redis, FastAPI, Flutter, Angular, MapLibre, OSRM and Nominatim are
  open-source software; software licensing does not make hosting, electricity, bandwidth,
  map tiles, SMS, payment processing, or app-store accounts free.
- A single free-tier VM is a development/early-pilot deployment, not a high-availability
  service. Free cloud capacity can be limited, reclaimed, or changed by providers.
- For 10,000 registered users, capacity planning depends on concurrent active users,
  GPS update frequency, trip volume, and map/routing traffic. Load-test before launch.
- Use independent encrypted backups and test restores. Never expose database credentials
  or privileged API keys in Flutter apps.
- Use a payment provider available in Jordan and complete its onboarding/compliance process
  before accepting real payments.
