const express = require("express");
const { Pool } = require("pg");
const mysql = require("mysql2/promise");
const { createClient } = require("redis");
const { MongoClient } = require("mongodb");
const cors = require("cors");
require("dotenv").config();

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.static("public"));

const port = process.env.PORT || 5000;

// DB Configurations
const pgConfig = {
  host: process.env.PG_HOST || "postgres-db",
  user: process.env.PG_USER || "db-user",
  password: process.env.PG_PASSWORD || "db-password",
  database: process.env.PG_DB || "app_db",
  port: 5432,
  connectionTimeoutMillis: 5000,
};

const mysqlConfig = {
  host: process.env.MYSQL_HOST || "mariadb-db",
  user: process.env.MYSQL_USER || "db-user",
  password: process.env.MYSQL_PASSWORD || "db-password",
  database: process.env.MYSQL_DB || "app_db",
};

const redisClientOptions = {
  url: `redis://${process.env.REDIS_HOST || "redis-db"}:6379`,
  password: process.env.REDIS_PASSWORD || "db-password",
  socket: {
    family: 4, // Force IPv4 to prevent EAI_AGAIN if IPv6 fails
  },
};
const mongoUrl = `mongodb://${process.env.MONGO_USER || "db-user"}:${process.env.MONGO_PASSWORD || "db-password"}@${process.env.MONGO_HOST || "mongodb-db"}:27017/?authSource=admin`;

// Health check endpoint
app.get("/api/health", async (req, res) => {
  const status = {
    postgres: "down",
    mariadb: "down",
    redis: "down",
    mongodb: "down",
  };

  try {
    const pgPool = new Pool(pgConfig);
    const res = await pgPool.query("SELECT 1");
    if (res) status.postgres = "up";
    await pgPool.end();
  } catch (e) {
    console.error("PG Error", e.message);
    status.postgres = "down (error: " + e.message + ")";
  }

  try {
    const connection = await mysql.createConnection(mysqlConfig);
    await connection.query("SELECT 1");
    status.mariadb = "up";
    await connection.end();
  } catch (e) {
    console.error("MariaDB Error", e.message);
  }

  try {
    const client = createClient(redisClientOptions);
    await client.connect();
    status.redis = "up";
    await client.disconnect();
  } catch (e) {
    console.error("Redis Error", e.message);
  }

  try {
    const client = new MongoClient(mongoUrl);
    await client.connect();
    status.mongodb = "up";
    await client.close();
  } catch (e) {
    console.error("Mongo Error", e.message);
  }

  res.json(status);
});

// Write test endpoint
app.post("/api/test-write", async (req, res) => {
  const timestamp = new Date().toISOString();
  const results = {};

  // Postgres
  try {
    const pool = new Pool(pgConfig);
    await pool.query(
      "CREATE TABLE IF NOT EXISTS test_replication (id SERIAL PRIMARY KEY, val TEXT, ts TIMESTAMP)",
    );
    await pool.query("INSERT INTO test_replication (val, ts) VALUES ($1, $2)", [
      "Replication Test",
      timestamp,
    ]);
    results.postgres = "success";
    await pool.end();
  } catch (e) {
    results.postgres = e.message;
  }

  // MariaDB
  try {
    const connection = await mysql.createConnection(mysqlConfig);
    await connection.query(
      "CREATE TABLE IF NOT EXISTS test_replication (id INT AUTO_INCREMENT PRIMARY KEY, val VARCHAR(255), ts DATETIME)",
    );
    await connection.query(
      "INSERT INTO test_replication (val, ts) VALUES (?, ?)",
      ["Replication Test", timestamp.replace("T", " ").split(".")[0]],
    );
    results.mariadb = "success";
    await connection.end();
  } catch (e) {
    results.mariadb = e.message;
  }

  // Redis
  try {
    const client = createClient(redisClientOptions);
    await client.connect();
    await client.set("last_replication_test", timestamp);
    results.redis = "success";
    await client.disconnect();
  } catch (e) {
    console.error("Redis Write Error", e.message);
    results.redis = e.message;
  }

  // MongoDB
  try {
    const client = new MongoClient(mongoUrl);
    await client.connect();
    const db = client.db("app_db");
    await db
      .collection("test_replication")
      .insertOne({ val: "Replication Test", ts: timestamp });
    results.mongodb = "success";
    await client.close();
  } catch (e) {
    results.mongodb = e.message;
  }

  res.json({ timestamp, results });
});

app.listen(port, () => {
  console.log(`Test app listening at http://localhost:${port}`);
});
