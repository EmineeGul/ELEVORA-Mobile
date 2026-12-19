package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.*;
import com.elevora.mobile.dto.response.Delivery;

public interface DeliveryService {
    enum Action { DRAFT, SIGNED, UNSIGNED }
    Delivery read(long id);
    Delivery save(long id, DeliveryRequest request, Action action);
    byte[] image(long id, long signatureId);
    String bind(long id, Submission request, String snapshot);
}
