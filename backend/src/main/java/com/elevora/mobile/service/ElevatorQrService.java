package com.elevora.mobile.service;

public interface ElevatorQrService {
    record Target(long customerId, long elevatorId) {}
    Target resolve(String code);
}
