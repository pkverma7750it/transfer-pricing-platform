package com.tp.platform.controller;

import com.tp.platform.model.AuthRequest;
import com.tp.platform.model.AuthResponse;
import com.tp.platform.service.AuthService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    
    @Autowired
    private AuthService authService;
    
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody AuthRequest authRequest) {
        String token = authService.authenticate(authRequest.getUsername(), authRequest.getPassword());
        
        if (token != null) {
            return ResponseEntity.ok(new AuthResponse(
                token,
                authRequest.getUsername(),
                authService.getRoleForUser(authRequest.getUsername()),
                86400000L
            ));
        } else {
            return ResponseEntity.status(401).body("Invalid credentials");
        }
    }
    
    @PostMapping("/validate")
    public ResponseEntity<?> validateToken(@RequestHeader("Authorization") String authHeader) {
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            String token = authHeader.substring(7);
            boolean isValid = authService.validateToken(token);
            if (isValid) {
                return ResponseEntity.ok().body("Token is valid");
            }
        }
        return ResponseEntity.status(401).body("Invalid token");
    }
}
