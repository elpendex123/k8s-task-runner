package com.taskrunner;

import com.taskrunner.model.User;
import com.taskrunner.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

@Configuration
public class InitializeUsers {

    @Bean
    public CommandLineRunner initUsers(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        return args -> {
            if (userRepository.findByUsername("admin").isEmpty()) {
                String hashedPassword = passwordEncoder.encode("changeme");
                System.out.println("Generated BCrypt hash for 'changeme': " + hashedPassword);

                User admin = new User("admin", hashedPassword, "admin@taskrunner.local", "Administrator");
                userRepository.save(admin);
                System.out.println("Admin user created successfully");
            }
        };
    }
}
