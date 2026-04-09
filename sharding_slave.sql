-- Create the orders table (identical schema on both shards)
CREATE TABLE IF NOT EXISTS orders
(
    id           BIGSERIAL PRIMARY KEY,
    user_name    VARCHAR(100)   NOT NULL,
    user_age     INTEGER        NOT NULL CHECK (user_age >= 0 AND user_age <= 150),
    product_name VARCHAR(200)   NOT NULL,
    amount       NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    status       VARCHAR(20)    NOT NULL DEFAULT 'PENDING'
                     CHECK (status IN ('PENDING', 'CONFIRMED', 'SHIPPED', 'DELIVERED', 'CANCELLED')),
    created_at   TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMP
);

-- Index on the sharding key for fast range scans within each shard
CREATE INDEX IF NOT EXISTS idx_orders_user_age ON orders (user_age);

-- Index for user name lookups (fan-out queries)
CREATE INDEX IF NOT EXISTS idx_orders_user_name ON orders (user_name);

-- Index for status-based queries
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders (status);

-- Index for time-based queries
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders (created_at DESC);


select * from orders;
truncate table orders;
