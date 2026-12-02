package com.valueodisha.contact;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record ContactSubmissionRequest(
        @NotBlank @Size(min = 2, max = 100) String name,
        @NotBlank @Pattern(regexp = "[0-9]{10}") String mobile,
        @Email @Size(max = 254) String email,
        @NotBlank @Size(min = 5, max = 2000) String message) {}
