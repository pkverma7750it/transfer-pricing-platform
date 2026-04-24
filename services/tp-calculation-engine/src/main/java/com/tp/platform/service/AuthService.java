package com.tp.platform.service;

import com.tp.platform.security.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;

@Service
public class AuthService {
    
    @Autowired
    private JwtUtil jwtUtil;
    
    // In-memory user store (replace with database in production)
    private Map<String, String> users = new HashMap<>();
    
    public AuthService() {
        // Demo users - In production, store hashed passwords in database
        users.put("admin", "$2a$10$demopasswordhashadmin"); // password: admin123
        users.put("analyst", "$2a$10$demopasswordhashanalyst"); // password: analyst123
        users.put("auditor", "$2a$10$demopasswordhashauditor"); // password: auditor123
    }
    
    public String authenticate(String username, String password) {
        // Simple validation - In production, use BCryptPasswordEncoder
        if (users.containsKey(username) && isValidPassword(username, password)) {
            String role = getRoleForUser(username);
            return jwtUtil.generateToken(username, role);
        }
        return null;
    }
    
    private boolean isValidPassword(String username, String password) {
        // Demo validation - replace with proper password encoding
        switch(username) {
            case "admin": return "admin123".equals(password);
            case "analyst": return "analyst123".equals(password);
            case "auditor": return "auditor123".equals(password);
            default: return false;
        }
    }
    
    private String getRoleForUser(String username) {
        switch(username) {
            case "admin": return "ADMIN";
            case "analyst": return "ANALYST";
            case "auditor": return "AUDITOR";
            default: return "USER";
        }
    }
    
    public boolean validateToken(String token) {
        String username = jwtUtil.extractUsername(token);
        return jwtUtil.validateToken(token, username);
    }
}
