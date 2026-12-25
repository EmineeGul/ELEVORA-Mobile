package com.elevora.mobile.dto.response;

import java.time.LocalDateTime;

public record CalendarTask(long id, String number, String type, String status, String priority,
                           LocalDateTime scheduled, LocalDateTime scheduledEnd, LocalDateTime deadline,
                           Long customerId, Long elevatorId, String location, String title, com.elevora.mobile.service.CrmTaskAssetService.Names names) {}
