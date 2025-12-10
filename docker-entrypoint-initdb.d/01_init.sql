CREATE EXTENSION IF NOT EXISTS jvm_http;
CREATE TABLE IF NOT EXISTS demo_users (
  id serial primary key,
  name text
);
INSERT INTO demo_users (name) VALUES ('Alice'), ('Bob') ON CONFLICT DO NOTHING;
