package com.taskrunner.util;

import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

public class BcryptHashGeneratorTest {
    @Test
    public void generateBcryptHash() {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String password = "changeme";
        String hash = encoder.encode(password);
        System.out.println("BCrypt hash for 'changeme': " + hash);
    }
}
