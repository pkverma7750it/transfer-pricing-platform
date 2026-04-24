package com.tp.platform.controller;

import com.tp.platform.model.TPAnalysis;
import com.tp.platform.service.TPService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/tp")
public class TPController {
    
    @Autowired
    private TPService tpService;
    
    @PostMapping("/analyze/{entityId}/{year}")
    public ResponseEntity<TPAnalysis> analyzeEntity(
            @PathVariable UUID entityId,
            @PathVariable Integer year) {
        TPAnalysis analysis = tpService.performAnalysis(entityId, year);
        return ResponseEntity.ok(analysis);
    }
    
    @GetMapping("/result/{analysisId}")
    public ResponseEntity<TPAnalysis> getAnalysis(@PathVariable UUID analysisId) {
        return ResponseEntity.ok(tpService.getAnalysis(analysisId));
    }
    
    @GetMapping("/info")
    public ResponseEntity<Map<String, String>> getInfo() {
        Map<String, String> info = new HashMap<>();
        info.put("service", "Transfer Pricing Calculation Engine");
        info.put("version", "1.0.0");
        info.put("status", "operational");
        info.put("methods", "TNMM, CUP, RPM, CPM, PSM");
        return ResponseEntity.ok(info);
    }
}
