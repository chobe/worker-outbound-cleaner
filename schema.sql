-- Schema for outbound_calls database

-- Drop table if exists to ensure clean state
DROP TABLE IF EXISTS calls;

-- Create calls table
CREATE TABLE calls (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    trunk TEXT NOT NULL,
    data BLOB NOT NULL,
    create_at TEXT NOT NULL,
    allowed_start_at TEXT,
    allowed_end_at TEXT,
    status TEXT NOT NULL DEFAULT 'pending',
    retry_count INTEGER NOT NULL DEFAULT 0,
    dispatch_id TEXT,
    dispatched_at TEXT
);



-- Composite index for efficient queue processing (sorting by create_at with trunk/status filter)
CREATE INDEX IF NOT EXISTS idx_calls_dispatch
    ON calls(trunk, status, create_at);


-- Drop table if exists
DROP TABLE IF EXISTS batches;

CREATE TABLE batches (
    id TEXT PRIMARY KEY,
    app_id TEXT NOT NULL,
    status TEXT NOT NULL, -- 'pending', 'processing', 'completed', 'failed'
    total_records INTEGER DEFAULT 0,
    processed_records INTEGER DEFAULT 0,
    failed_records INTEGER DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    request_id TEXT NOT NULL,
    error_details TEXT -- JSON string for global errors
);

-- Index for batches by app_id
CREATE INDEX IF NOT EXISTS idx_batches_app_id ON batches(app_id);

-- Index for polling pending batches
CREATE INDEX IF NOT EXISTS idx_batches_status_created ON batches(status, created_at);

-- Drop table if exists
DROP TABLE IF EXISTS apps_config;

-- Create apps_config table
CREATE TABLE apps_config (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    trunk TEXT NOT NULL,
    max_channels INTEGER NOT NULL DEFAULT 1,
    api_keys TEXT NOT NULL, -- JSON literal: ["key1", "key2"]
    time_zone TEXT NOT NULL,
    currency TEXT NOT NULL,
    locale TEXT NOT NULL,
    schedule TEXT NOT NULL, -- JSON literal: { "monday": ... }
    status TEXT NOT NULL DEFAULT 'draft', -- 'active', 'paused', 'draft', 'archived'
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- Index for querying active applications
CREATE INDEX IF NOT EXISTS idx_apps_config_status ON apps_config(status);