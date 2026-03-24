package com.taskrunner.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import java.time.LocalDateTime;

@Entity
@Table(name = "task_definitions")
public class TaskDefinition {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank
    @Column(nullable = false, length = 100)
    private String taskName;

    @NotBlank
    @Column(name = "task_type", nullable = false, length = 50)
    private String taskType;

    @Column(columnDefinition = "TEXT")
    private String description;

    @NotBlank
    @Column(name = "risk_level", nullable = false, length = 10)
    private String riskLevel;

    @NotBlank
    @Column(name = "awx_template_name", nullable = false, length = 100)
    private String awxTemplateName;

    @Column(name = "parameter_schema", nullable = false, columnDefinition = "JSON")
    private String parameterSchema;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    // Constructors
    public TaskDefinition() {
    }

    public TaskDefinition(String taskName, String taskType, String description,
                         String riskLevel, String awxTemplateName, String parameterSchema) {
        this.taskName = taskName;
        this.taskType = taskType;
        this.description = description;
        this.riskLevel = riskLevel;
        this.awxTemplateName = awxTemplateName;
        this.parameterSchema = parameterSchema;
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getTaskName() {
        return taskName;
    }

    public void setTaskName(String taskName) {
        this.taskName = taskName;
    }

    public String getTaskType() {
        return taskType;
    }

    public void setTaskType(String taskType) {
        this.taskType = taskType;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getRiskLevel() {
        return riskLevel;
    }

    public void setRiskLevel(String riskLevel) {
        this.riskLevel = riskLevel;
    }

    public String getAwxTemplateName() {
        return awxTemplateName;
    }

    public void setAwxTemplateName(String awxTemplateName) {
        this.awxTemplateName = awxTemplateName;
    }

    public String getParameterSchema() {
        return parameterSchema;
    }

    public void setParameterSchema(String parameterSchema) {
        this.parameterSchema = parameterSchema;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
}
