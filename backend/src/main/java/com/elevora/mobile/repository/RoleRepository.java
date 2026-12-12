package com.elevora.mobile.repository;

import com.elevora.mobile.entity.Role;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;

public interface RoleRepository extends JpaRepository<Role, Long> {
    Optional<Role> findByCode(String code);
}
