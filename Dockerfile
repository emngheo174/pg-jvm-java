# Stage 1: build Java fat jar using Maven
FROM maven:3.8.8-eclipse-temurin-17 AS builder
WORKDIR /build
COPY java/pom.xml ./pom.xml
COPY java/src ./src
RUN mvn -B -q clean package

# Stage 2: final image (Postgres + JDK + extension)
FROM postgres:16
ENV DEBIAN_FRONTEND=noninteractive

# Install build-essential, pg dev headers, and curl
RUN apt-get update && apt-get install -y --no-install-recommends \
    wget curl build-essential ca-certificates gnupg \
    postgresql-server-dev-16 \
    && rm -rf /var/lib/apt/lists/*

# Install JDK 17 via Adoptium API (detect architecture)
WORKDIR /usr/lib/jvm
RUN ARCH=$(uname -m) && \
    if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then JDK_ARCH="aarch64"; else JDK_ARCH="x64"; fi && \
    curl -L -o /tmp/jdk17.tar.gz "https://api.adoptium.net/v3/binary/latest/17/ga/linux/${JDK_ARCH}/jdk/hotspot/normal/eclipse" \
    && tar -xzf /tmp/jdk17.tar.gz -C /usr/lib/jvm \
    && rm /tmp/jdk17.tar.gz \
    && mv jdk-17* temurin-17-jdk

# Set JAVA_HOME and add JNI include paths
ENV JAVA_HOME=/usr/lib/jvm/temurin-17-jdk
ENV PATH="$JAVA_HOME/bin:$PATH"

# Create directories
WORKDIR /app
RUN mkdir -p /app/java

# Copy extension and init scripts
COPY extension /app/extension
COPY docker-entrypoint-initdb.d /docker-entrypoint-initdb.d

# Copy DBA-style config
COPY config/jvm_http.conf /etc/postgresql/jvm_http.conf

# Copy built jar from builder
COPY --from=builder /build/target/server-app-1.0-SNAPSHOT-shaded.jar /app/java/app.jar
RUN chmod 755 /app/java/app.jar

# Build & install Postgres extension with JNI headers
WORKDIR /app/extension
RUN sed -i '/^include.*PGXS/d' Makefile \
    && echo 'include $(PGXS)' >> Makefile \
    && make && make install

EXPOSE 8080 5432

# Create startup script to run both Postgres and Java app
RUN echo '#!/bin/bash\n\
# Start PostgreSQL in background\n\
docker-entrypoint.sh postgres &\n\
# Wait for PostgreSQL to be ready\n\
until pg_isready -U postgres; do sleep 1; done\n\
# Run init SQL\n\
psql -U postgres -f /docker-entrypoint-initdb.d/01_init.sql\n\
# Start Java application\n\
java -jar /app/java/app.jar\n\
' > /start.sh && chmod +x /start.sh

CMD ["/start.sh"]