package com.taskrunner.repository;

import com.taskrunner.model.TaskDefinition;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface TaskDefinitionRepository extends JpaRepository<TaskDefinition, Long> {
    Optional<TaskDefinition> findByTaskType(String taskType);
    List<TaskDefinition> findByRiskLevel(String riskLevel);
    Optional<TaskDefinition> findByAwxTemplateName(String awxTemplateName);
}
