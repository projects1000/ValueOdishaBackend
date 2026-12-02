package com.valueodisha;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class ValueOdishaApplication {
    public static void main(String[] args) {
        SpringApplication.run(ValueOdishaApplication.class, args);
    }
}
