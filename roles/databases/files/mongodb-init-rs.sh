#!/bin/bash
# Auto-initialize MongoDB replica set on first boot.
# This script is run as a Docker init process alongside mongod.
set -e

echo "[mongo-init] Starting MongoDB replica set auto-initializer..."

MONGO_USER="${MONGO_INITDB_ROOT_USERNAME:-db-user}"
MONGO_PASS="${MONGO_INITDB_ROOT_PASSWORD:-db-password}"
HOST=$(hostname)

# Wait for local mongo to be up
until mongo --eval "db.adminCommand('ping')" --quiet; do
  echo "[mongo-init] Waiting for local MongoDB instance..."
  sleep 2
done

echo "[mongo-init] mongod is running. Checking replica set status..."

// Initialize RS if not already
mongo -u "$MONGO_USER" -p "$MONGO_PASS" --authenticationDatabase admin --eval "
  var status = rs.status();
  if (status.code === 94 || !status.ok) {
    print('[mongo-init] Initializing replica set...');
    var result = rs.initiate({ _id: 'rs0', members: [{ _id: 0, host: '$HOST:27017' }] });
    print('[mongo-init] rs.initiate result: ' + JSON.stringify(result));
  } else {
    print('[mongo-init] Replica set already initialized, skipping.');
  }
"

echo "[mongo-init] Done."
