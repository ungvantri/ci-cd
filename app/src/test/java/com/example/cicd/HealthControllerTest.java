package com.example.cicd;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.Map;

import org.junit.jupiter.api.Test;

class HealthControllerTest {

    @Test
    void healthReturnsOk() {
        HealthController controller = new HealthController();

        Map<String, String> result = controller.health();

        assertEquals("ok", result.get("status"));
    }
}