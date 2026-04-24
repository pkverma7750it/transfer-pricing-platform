package com.tp.platform.model;

import jakarta.persistence.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "tp_analysis")
@Data
public class TPAnalysis {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    
    @Column(name = "entity_id")
    private UUID entityId;
    
    @Column(name = "fiscal_year")
    private Integer fiscalYear;
    
    @Column(name = "tp_method")
    private String tpMethod;
    
    @Column(name = "median")
    private BigDecimal median;
    
    @Column(name = "risk_score")
    private Integer riskScore;
    
    @Column(name = "risk_level")
    private String riskLevel;
    
    @Column(name = "created_at")
    private LocalDateTime createdAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
