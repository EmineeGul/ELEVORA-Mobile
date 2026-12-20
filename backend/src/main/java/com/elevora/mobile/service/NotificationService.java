package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.NotificationQuery;
import com.elevora.mobile.dto.response.NotificationPage;

public interface NotificationService {
    NotificationPage list(NotificationQuery query);
    NotificationPage markAllRead(NotificationQuery query);
    NotificationPage.ReadStatus setRead(long id, boolean read);
}
