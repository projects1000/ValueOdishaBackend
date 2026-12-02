package com.valueodisha.contact;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/public/contact")
public class ContactController {
    private final ContactSubmissionRepository submissions;

    public ContactController(ContactSubmissionRepository submissions) {
        this.submissions = submissions;
    }

    @PostMapping
    public ResponseEntity<ContactSubmissionResponse> submit(@Valid @RequestBody ContactSubmissionRequest request) {
        ContactSubmission saved = submissions.save(new ContactSubmission(
                request.name().trim(),
                request.mobile(),
                request.email() == null || request.email().isBlank() ? null : request.email().trim(),
                request.message().trim()));
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(new ContactSubmissionResponse(saved.getId(), "Your message has been received."));
    }

    public record ContactSubmissionResponse(Long id, String message) {}
}
