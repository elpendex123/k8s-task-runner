CREATE TABLE task_executions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    task_definition_id BIGINT NOT NULL,
    executed_by VARCHAR(50) NOT NULL COMMENT 'username',
    parameters JSON NOT NULL COMMENT 'submitted form values',
    awx_job_id BIGINT COMMENT 'AWX job ID',
    status VARCHAR(20) NOT NULL COMMENT 'PENDING, RUNNING, SUCCESS, FAILED, ERROR',
    started_at TIMESTAMP NULL,
    completed_at TIMESTAMP NULL,
    result_summary TEXT,
    s3_log_key VARCHAR(255) COMMENT 'S3 key for AWX job log',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_definition_id) REFERENCES task_definitions(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_task_definition_id ON task_executions(task_definition_id);
CREATE INDEX idx_executed_by ON task_executions(executed_by);
CREATE INDEX idx_awx_job_id ON task_executions(awx_job_id);
CREATE INDEX idx_status ON task_executions(status);
CREATE INDEX idx_created_at ON task_executions(created_at);
