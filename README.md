# ELT Pipeline with Airflow and dbt

A dockerized ELT (Extract, Load, Transform) pipeline that extracts data from a source PostgreSQL database, loads it into a destination database, and transforms it using dbt.

## Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Source         │     │  Destination    │     │  dbt            │
│  PostgreSQL     │────▶│  PostgreSQL     │────▶│  Transformations│
│  (port 5433)    │     │  (port 5434)    │     │                 │
└─────────────────┘     └─────────────────┘     └─────────────────┘
        │                       │                       │
        └───────────────────────┴───────────────────────┘
                                │
                    ┌───────────▼───────────┐
                    │   Apache Airflow      │
                    │   (Orchestration)     │
                    │   http://localhost:8080│
                    └───────────────────────┘
```

## Components

| Service | Description | Port |
|---------|-------------|------|
| `source_postgres` | Source database with sample data | 5433 |
| `destination_postgres` | Target database for transformed data | 5434 |
| `webserver` | Airflow web UI | 8080 |
| `scheduler` | Airflow scheduler | - |
| `postgres` | Airflow metadata database | - |

## Sample Data

The source database includes:
- **users** - User profiles with names, emails, and dates of birth
- **films** - Movie catalog with titles, release dates, prices, and ratings
- **film_category** - Film genre mappings
- **actors** - Actor information
- **film_actors** - Film-actor relationships

## Prerequisites

- Docker and Docker Compose
- dbt profile configured at `~/.dbt/profiles.yml`

### dbt Profile Setup

Create `~/.dbt/profiles.yml`:

```yaml
custom_postgres:
  outputs:
    dev:
      type: postgres
      host: destination_postgres
      user: postgres
      password: secret
      port: 5432
      dbname: destination_db
      schema: public
  target: dev
```

## Quick Start

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd elt
   ```

2. **Initialize Airflow database**
   ```bash
   docker compose up init-airflow
   ```
   Wait for "User airflow created" message.

3. **Start all services**
   ```bash
   docker compose up -d
   ```

4. **Access Airflow UI**
   - URL: http://localhost:8080
   - Username: `airflow`
   - Password: `password`

5. **Trigger the DAG**
   - Enable the `elt_and_dbt` DAG in the Airflow UI
   - Click "Trigger DAG" to run manually

## Project Structure

```
elt/
├── airflow/
│   └── dags/
│       └── elt_dag.py          # Airflow DAG definition
├── custom_postgres/            # dbt project
│   ├── models/
│   │   └── example/
│   │       ├── actors.sql
│   │       ├── films.sql
│   │       ├── film_actors.sql
│   │       ├── film_ratings.sql
│   │       └── sources.yml
│   └── dbt_project.yml
├── elt_script/
│   └── elt_script.py           # ELT extraction script
├── source_db_init/
│   └── init.sql                # Source database schema and seed data
├── docker-compose.yaml
├── Dockerfile
└── README.md
```

## DAG Workflow

The `elt_and_dbt` DAG runs daily and consists of two tasks:

1. **run_elt_script** - Extracts data from source PostgreSQL and loads into destination
2. **dbt_run** - Executes dbt models to transform the data

## Useful Commands

```bash
# View logs
docker compose logs -f webserver
docker compose logs -f scheduler

# Stop all services
docker compose down

# Rebuild containers
docker compose build --no-cache

# Access destination database
docker compose exec destination_postgres psql -U postgres -d destination_db

# Run dbt manually
docker compose run --rm dbt run --profiles-dir /root --project-dir /dbt
```

## Troubleshooting

### Airflow not starting
Ensure the init-airflow service completed successfully:
```bash
docker compose logs init-airflow
```

### dbt_run task failing
Check that:
1. The `~/.dbt/profiles.yml` file exists and is correctly configured
2. The destination database is accessible
3. Network mode in the DAG is set to `elt_elt_network`

### Database connection issues
```bash
# Test source database
docker compose exec source_postgres pg_isready

# Test destination database
docker compose exec destination_postgres pg_isready
```

## License

MIT
