package com.taskrunner.repository;

import com.taskrunner.model.TaskExecution;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface TaskExecutionRepository extends JpaRepository<TaskExecution, Long> {
    List<TaskExecution> findByExecutedByOrderByCreatedAtDesc(String executedBy);
    List<TaskExecution> findByStatusOrderByCreatedAtDesc(String status);
    List<TaskExecution> findTop10ByOrderByCreatedAtDesc();
    Optional<TaskExecution> findByAwxJobId(Long awxJobId);
}
