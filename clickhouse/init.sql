-- Create database
CREATE DATABASE IF NOT EXISTS logs_db;

-- Use the database
USE logs_db;

-- Create the main application logs table
CREATE TABLE IF NOT EXISTS application_logs (
    timestamp DateTime64(3) CODEC(Delta, ZSTD),
    service String CODEC(ZSTD),
    environment String CODEC(ZSTD),
    version String CODEC(ZSTD),
    log_level String CODEC(ZSTD),
    logger String CODEC(ZSTD),
    message String CODEC(ZSTD),
    source_host String CODEC(ZSTD),

    -- Request related fields
    request_id Nullable(String) CODEC(ZSTD),
    request_method Nullable(String) CODEC(ZSTD),
    request_url Nullable(String) CODEC(ZSTD),
    request_client_ip Nullable(String) CODEC(ZSTD),
    request_status_code Nullable(UInt16) CODEC(ZSTD),
    request_process_time Nullable(Float64) CODEC(ZSTD),

    -- User related fields
    user_id Nullable(String) CODEC(ZSTD),
    username Nullable(String) CODEC(ZSTD),
    user_email Nullable(String) CODEC(ZSTD),

    -- Error related fields
    error_message Nullable(String) CODEC(ZSTD),
    error_type Nullable(String) CODEC(ZSTD),

    -- Additional context (JSON)
    extra String DEFAULT '{}' CODEC(ZSTD)
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (service, log_level, timestamp)
TTL timestamp + INTERVAL 30 DAY
SETTINGS index_granularity = 8192;

-- Create materialized view for error logs
CREATE MATERIALIZED VIEW IF NOT EXISTS error_logs_mv TO error_logs AS
SELECT
    timestamp,
    service,
    environment,
    version,
    logger,
    message,
    source_host,
    request_id,
    request_method,
    request_url,
    request_client_ip,
    request_status_code,
    user_id,
    username,
    error_message,
    error_type,
    extra
FROM application_logs
WHERE log_level IN ('ERROR', 'CRITICAL');

-- Create error logs table
CREATE TABLE IF NOT EXISTS error_logs (
    timestamp DateTime64(3) CODEC(Delta, ZSTD),
    service String CODEC(ZSTD),
    environment String CODEC(ZSTD),
    version String CODEC(ZSTD),
    logger String CODEC(ZSTD),
    message String CODEC(ZSTD),
    source_host String CODEC(ZSTD),
    request_id Nullable(String) CODEC(ZSTD),
    request_method Nullable(String) CODEC(ZSTD),
    request_url Nullable(String) CODEC(ZSTD),
    request_client_ip Nullable(String) CODEC(ZSTD),
    request_status_code Nullable(UInt16) CODEC(ZSTD),
    user_id Nullable(String) CODEC(ZSTD),
    username Nullable(String) CODEC(ZSTD),
    error_message Nullable(String) CODEC(ZSTD),
    error_type Nullable(String) CODEC(ZSTD),
    extra String DEFAULT '{}' CODEC(ZSTD)
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (service, timestamp)
TTL timestamp + INTERVAL 90 DAY
SETTINGS index_granularity = 8192;

-- Create materialized view for request metrics
CREATE MATERIALIZED VIEW IF NOT EXISTS request_metrics_mv TO request_metrics AS
SELECT
    timestamp,
    service,
    environment,
    request_method,
    request_url,
    request_status_code,
    request_process_time,
    request_client_ip
FROM application_logs
WHERE request_id IS NOT NULL AND request_process_time IS NOT NULL;

-- Create request metrics table
CREATE TABLE IF NOT EXISTS request_metrics (
    timestamp DateTime64(3) CODEC(Delta, ZSTD),
    service String CODEC(ZSTD),
    environment String CODEC(ZSTD),
    request_method String CODEC(ZSTD),
    request_url String CODEC(ZSTD),
    request_status_code UInt16 CODEC(ZSTD),
    request_process_time Float64 CODEC(ZSTD),
    request_client_ip String CODEC(ZSTD)
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (service, request_method, timestamp)
TTL timestamp + INTERVAL 30 DAY
SETTINGS index_granularity = 8192;

-- Create user activity table
CREATE TABLE IF NOT EXISTS user_activity (
    timestamp DateTime64(3) CODEC(Delta, ZSTD),
    service String CODEC(ZSTD),
    environment String CODEC(ZSTD),
    user_id String CODEC(ZSTD),
    username Nullable(String) CODEC(ZSTD),
    action String CODEC(ZSTD),
    request_id Nullable(String) CODEC(ZSTD),
    request_method Nullable(String) CODEC(ZSTD),
    request_url Nullable(String) CODEC(ZSTD),
    request_status_code Nullable(UInt16) CODEC(ZSTD),
    extra String DEFAULT '{}' CODEC(ZSTD)
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (user_id, timestamp)
TTL timestamp + INTERVAL 180 DAY
SETTINGS index_granularity = 8192;

-- Create materialized view for user activity
CREATE MATERIALIZED VIEW IF NOT EXISTS user_activity_mv TO user_activity AS
SELECT
    timestamp,
    service,
    environment,
    user_id,
    username,
    message as action,
    request_id,
    request_method,
    request_url,
    request_status_code,
    extra
FROM application_logs
WHERE user_id IS NOT NULL;