package com.elevora.mobile.controller;

import com.elevora.mobile.dto.response.CustomerSummary;
import com.elevora.mobile.dto.response.CustomerDetail;
import com.elevora.mobile.service.TaskService;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@RestController
@Profile("!bootstrap")
public class CustomerController {
    private final TaskService tasks;

    public CustomerController(TaskService tasks) {
        this.tasks = tasks;
    }

    @GetMapping("/api/customers/{customerId}")
    public ResponseEntity<CustomerDetail> detail(@PathVariable("customerId") long customerId) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.customerDetail(customerId));
    }

    @GetMapping("/api/customers")
    public ResponseEntity<List<CustomerSummary>> customers() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.customerSummaries());
    }
}
