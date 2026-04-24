package com.tp.platform.service;

import com.tp.platform.model.TPAnalysis;
import com.tp.platform.repository.TPRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.util.UUID;

@Service
public class TPService {
    
    @Autowired
    private TPRepository tpRepository;
    
    public TPAnalysis performAnalysis(UUID entityId, Integer fiscalYear) {
        TPAnalysis analysis = new TPAnalysis();
        analysis.setEntityId(entityId);
        analysis.setFiscalYear(fiscalYear);
        analysis.setTpMethod("TNMM");
        analysis.setMedian(new BigDecimal("8.5"));
        analysis.setRiskScore(450);
        analysis.setRiskLevel("MEDIUM");
        
        return tpRepository.save(analysis);
    }
    
    public TPAnalysis getAnalysis(UUID analysisId) {
        return tpRepository.findById(analysisId).orElse(null);
    }
}
