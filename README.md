PG-JVM-HTTP - Example POC
========================

This repo builds a PostgreSQL extension that embeds a JVM and starts a Java HTTP server.
Docker-compose builds the Java app (Maven) and the extension, then starts Postgres which
will load the extension on init (the extension starts the JVM and Server.main()).

Run:
    docker compose up --build

Then open http://localhost:8080 to see tablespaces and tables in plain text.

NOTE: This is a proof-of-concept. Embedding JVM inside Postgres can crash the DB if Java fails.
