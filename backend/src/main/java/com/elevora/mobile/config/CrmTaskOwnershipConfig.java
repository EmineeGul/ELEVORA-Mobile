package com.elevora.mobile.config;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.CrmAssignmentService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.Map;
import java.util.Set;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.HandlerMapping;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration(proxyBeanMethods = false)
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmTaskOwnershipConfig implements WebMvcConfigurer {
    private final TenantContext tenant;
    private final CrmAssignmentService assignments;

    public CrmTaskOwnershipConfig(TenantContext tenant, CrmAssignmentService assignments) {
        this.tenant = tenant;
        this.assignments = assignments;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // A lost reassignment delivery must not leave the previous worker with write access.
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
                if (Set.of("GET", "HEAD", "OPTIONS").contains(request.getMethod())
                        || tenant.identity().role() != MobileRole.FIELD_PERSONNEL) return true;
                var variables = (Map<?, ?>) request.getAttribute(HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE);
                for (String key : new String[]{"taskId", "task", "id"}) {
                    if (variables != null && variables.get(key) instanceof String id) {
                        assignments.verifyOwner(Long.parseLong(id));
                        return true;
                    }
                }
                throw com.elevora.mobile.exception.AuthFailure.forbidden();
            }
        }).addPathPatterns("/api/tasks/{number:[0-9]+}/**")
          .excludePathPatterns("/api/tasks/*/accept");
    }
}
