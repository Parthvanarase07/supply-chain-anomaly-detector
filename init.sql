CREATE TABLE IF NOT EXISTS risk_events (
    id SERIAL PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    raw_message TEXT NOT NULL,
    tracking_id VARCHAR(50),
    location VARCHAR(100),
    issue_type VARCHAR(50),
    risk_level VARCHAR(20),
    estimated_delay_days INT,
    summary TEXT
);