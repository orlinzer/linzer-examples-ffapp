CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ffapp_app') THEN
    CREATE ROLE ffapp_app LOGIN PASSWORD 'ffapp_app_dev_secret';
  END IF;
  ALTER ROLE ffapp_app SET statement_timeout = '10s';
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ffapp_retention') THEN
    CREATE ROLE ffapp_retention LOGIN PASSWORD 'ffapp_retention_dev_secret';
  END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO ffapp_app, ffapp_retention;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ffapp_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO ffapp_retention;
