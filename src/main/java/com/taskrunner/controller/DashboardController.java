package com.taskrunner.controller;

import com.taskrunner.repository.TaskExecutionRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class DashboardController {

    private final TaskExecutionRepository taskExecutionRepository;

    public DashboardController(TaskExecutionRepository taskExecutionRepository) {
        this.taskExecutionRepository = taskExecutionRepository;
    }

    @GetMapping("/")
    public String dashboard(Model model) {
        var recentExecutions = taskExecutionRepository.findTop10ByOrderByCreatedAtDesc();
        model.addAttribute("recentExecutions", recentExecutions);
        return "dashboard";
    }

}
