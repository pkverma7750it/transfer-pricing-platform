package com.tp.platform.repository;

import com.tp.platform.model.TPAnalysis;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.UUID;

@Repository
public interface TPRepository extends JpaRepository<TPAnalysis, UUID> {
}
