package com.tp.platform.controller;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/auth")
public class SimpleAuthController {
    
    // Simple in-memory token store
    private Map<String, String> validTokens = new HashMap<>();
    
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> credentials) {
        String username = credentials.get("username");
        String password = credentials.get("password");
        
        // Simple validation
        if ("admin".equals(username) && "admin123".equals(password)) {
            String token = UUID.randomUUID().toString() + "-" + System.currentTimeMillis();
            validTokens.put(token, username);
            
            Map<String, Object> response = new HashMap<>();
            response.put("token", token);
            response.put("username", username);
            response.put("role", "ADMIN");
            response.put("expiresIn", 86400000);
            
            return ResponseEntity.ok(response);
        } else if ("analyst".equals(username) && "analyst123".equals(password)) {
            String token = UUID.randomUUID().toString() + "-" + System.currentTimeMillis();
            validTokens.put(token, username);
            
            Map<String, Object> response = new HashMap<>();
            response.put("token", token);
            response.put("username", username);
            response.put("role", "ANALYST");
            response.put("expiresIn", 86400000);
            
            return ResponseEntity.ok(response);
        } else {
            return ResponseEntity.status(401).body(Map.of("error", "Invalid credentials"));
        }
    }
    
    @PostMapping("/validate")
    public ResponseEntity<?> validate(@RequestHeader("Authorization") String authHeader) {
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            String token = authHeader.substring(7);
            if (validTokens.containsKey(token)) {
                return ResponseEntity.ok(Map.of("valid", true, "username", validTokens.get(token)));
            }
        }
        return ResponseEntity.status(401).body(Map.of("valid", false));
    }
}
