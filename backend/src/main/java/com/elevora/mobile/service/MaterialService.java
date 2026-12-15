package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.MaterialCommand;
import java.util.Map;

public interface MaterialService {
    Map<String,Object> list(long task);
    Map<String,Object> save(long task, MaterialCommand command);
}
