package com.elevora.mobile.unit;

import java.math.BigDecimal;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;
import static org.junit.jupiter.api.Assertions.*;
import static com.elevora.mobile.service.impl.MaterialServiceImpl.validateQuantity;

class MaterialQuantityTests {
    @Test void exactBoundaries() {
        for(String q:new String[]{"0","-1","0.0001","1000000000"})
            assertThrows(ResponseStatusException.class,()->validateQuantity(new BigDecimal(q),true));
        assertThrows(ResponseStatusException.class,()->validateQuantity(new BigDecimal("1.001"),false));
        validateQuantity(new BigDecimal("1.000"),false);
        validateQuantity(new BigDecimal("999999999.999"),true);
    }
}
