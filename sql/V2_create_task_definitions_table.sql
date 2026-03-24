CREATE TABLE task_definitions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    task_name VARCHAR(100) NOT NULL,
    task_type VARCHAR(50) NOT NULL COMMENT 'SCALE, RESTART, CONFIGMAP, CORDON_DRAIN, SECRET, HEALTH_CHECK',
    description TEXT,
    risk_level VARCHAR(10) NOT NULL COMMENT 'LOW, MEDIUM, HIGH',
    awx_template_name VARCHAR(100) NOT NULL,
    parameter_schema JSON NOT NULL COMMENT 'JSON schema defining form fields',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_task_type ON task_definitions(task_type);
CREATE INDEX idx_awx_template_name ON task_definitions(awx_template_name);
