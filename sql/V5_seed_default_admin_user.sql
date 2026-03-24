-- Admin user will be created automatically on first startup by InitializeUsers CommandLineRunner
-- The bcrypt hash below is for password 'changeme'
INSERT INTO users (username, password, email, full_name, enabled) VALUES
(
    'admin',
    '$2a$10$HP4uAp89CSGjUFxUwyUI2uyHSKD2LDiNu/k6IaH02oCM6bI8wsvwe',
    'admin@taskrunner.local',
    'Administrator',
    true
);
