#!/bin/bash

set -e

echo "Initializing microservice databases..."

psql -v ON_ERROR_STOP=1 \
    --username "$POSTGRES_USER" \
    --dbname "$POSTGRES_DB" \
    -v user_password="$USER_DB_PASSWORD" \
    -v event_password="$EVENT_DB_PASSWORD" \
    -v booking_password="$BOOKING_DB_PASSWORD" \
    -v payment_password="$PAYMENT_DB_PASSWORD" \
    -v notification_password="$NOTIFICATION_DB_PASSWORD" <<'EOSQL'

-- Create service-specific roles

CREATE ROLE user_service_user
WITH LOGIN PASSWORD :'user_password';

CREATE ROLE event_service_user
WITH LOGIN PASSWORD :'event_password';

CREATE ROLE booking_service_user
WITH LOGIN PASSWORD :'booking_password';

CREATE ROLE payment_service_user
WITH LOGIN PASSWORD :'payment_password';

CREATE ROLE notification_service_user
WITH LOGIN PASSWORD :'notification_password';


-- Create service-specific databases

CREATE DATABASE user_db OWNER user_service_user;

CREATE DATABASE event_db OWNER event_service_user;

CREATE DATABASE booking_db OWNER booking_service_user;

CREATE DATABASE payment_db OWNER payment_service_user;

CREATE DATABASE notification_db OWNER notification_service_user;


-- Restrict public access

REVOKE ALL ON DATABASE user_db FROM PUBLIC;
REVOKE ALL ON DATABASE event_db FROM PUBLIC;
REVOKE ALL ON DATABASE booking_db FROM PUBLIC;
REVOKE ALL ON DATABASE payment_db FROM PUBLIC;
REVOKE ALL ON DATABASE notification_db FROM PUBLIC;


-- Grant service-specific access

GRANT CONNECT ON DATABASE user_db TO user_service_user;
GRANT CONNECT ON DATABASE event_db TO event_service_user;
GRANT CONNECT ON DATABASE booking_db TO booking_service_user;
GRANT CONNECT ON DATABASE payment_db TO payment_service_user;
GRANT CONNECT ON DATABASE notification_db TO notification_service_user;

EOSQL

echo "All microservice databases initialized successfully."