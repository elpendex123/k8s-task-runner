INSERT INTO task_definitions (task_name, task_type, description, risk_level, awx_template_name, parameter_schema) VALUES
(
    'Scale Deployment',
    'SCALE',
    'Set the replica count for a Kubernetes deployment',
    'MEDIUM',
    'scale-deployment',
    JSON_OBJECT(
        'fields', JSON_ARRAY(
            JSON_OBJECT('name', 'deployment_name', 'label', 'Deployment Name', 'type', 'text', 'required', true),
            JSON_OBJECT('name', 'replica_count', 'label', 'Replica Count', 'type', 'number', 'required', true)
        )
    )
),
(
    'Restart Pods',
    'RESTART',
    'Trigger a rolling restart of pods in a deployment',
    'MEDIUM',
    'restart-pods',
    JSON_OBJECT(
        'fields', JSON_ARRAY(
            JSON_OBJECT('name', 'deployment_name', 'label', 'Deployment Name', 'type', 'text', 'required', true)
        )
    )
),
(
    'Update ConfigMap',
    'CONFIGMAP',
    'Update a key-value pair in a ConfigMap',
    'LOW',
    'update-configmap',
    JSON_OBJECT(
        'fields', JSON_ARRAY(
            JSON_OBJECT('name', 'configmap_name', 'label', 'ConfigMap Name', 'type', 'text', 'required', true),
            JSON_OBJECT('name', 'key', 'label', 'Key', 'type', 'text', 'required', true),
            JSON_OBJECT('name', 'value', 'label', 'Value', 'type', 'textarea', 'required', true)
        )
    )
),
(
    'Cordon/Drain Node',
    'CORDON_DRAIN',
    'Cordon, uncordon, or drain a node for maintenance',
    'HIGH',
    'cordon-drain-node',
    JSON_OBJECT(
        'fields', JSON_ARRAY(
            JSON_OBJECT('name', 'node_name', 'label', 'Node Name', 'type', 'text', 'required', true),
            JSON_OBJECT('name', 'action', 'label', 'Action', 'type', 'select', 'required', true, 'options', JSON_ARRAY('cordon', 'uncordon', 'drain'))
        )
    )
),
(
    'Manage Secrets',
    'SECRET',
    'Create, read, update, or delete Kubernetes secrets',
    'HIGH',
    'manage-secret',
    JSON_OBJECT(
        'fields', JSON_ARRAY(
            JSON_OBJECT('name', 'action', 'label', 'Action', 'type', 'select', 'required', true, 'options', JSON_ARRAY('create', 'read', 'update', 'delete')),
            JSON_OBJECT('name', 'secret_name', 'label', 'Secret Name', 'type', 'text', 'required', true),
            JSON_OBJECT('name', 'key', 'label', 'Key', 'type', 'text', 'required', false),
            JSON_OBJECT('name', 'value', 'label', 'Value', 'type', 'password', 'required', false)
        )
    )
),
(
    'Health Check URL',
    'HEALTH_CHECK',
    'Check the health endpoint of a deployment',
    'LOW',
    'health-check',
    JSON_OBJECT(
        'fields', JSON_ARRAY(
            JSON_OBJECT('name', 'deployment_name', 'label', 'Deployment Name', 'type', 'text', 'required', true)
        )
    )
);
