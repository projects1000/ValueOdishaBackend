package com.valueodisha.config;

import java.time.Duration;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app")
public record AppProperties(
        String publicBaseUrl,
        Security security,
        Cors cors,
        Storage storage,
        Bootstrap bootstrap,
        Whatsapp whatsapp) {

    public record Security(
            String jwtSecret,
            String issuer,
            Duration accessTtl,
            Duration refreshTtl,
            boolean cookieSecure,
            int maxFailedAttempts,
            Duration lockDuration) {}

    public record Cors(List<String> allowedOrigins) {}

    public record Storage(String dir) {}

    public record Bootstrap(String adminUsername, String adminPassword, String adminName) {}

    public record Whatsapp(
            boolean enabled,
            String phoneNumberId,
            String accessToken,
            String apiVersion,
            String alertTemplate,
            String languageCode) {}
}
