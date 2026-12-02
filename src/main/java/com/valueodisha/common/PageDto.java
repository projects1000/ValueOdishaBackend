package com.valueodisha.common;

import java.util.List;
import org.springframework.data.domain.Page;

/** Same JSON shape as Spring Data's Page, without exposing framework internals. */
public record PageDto<T>(List<T> content, long totalElements, int totalPages, int number, int size) {
    public static <T> PageDto<T> of(Page<T> page) {
        return new PageDto<>(page.getContent(), page.getTotalElements(), page.getTotalPages(), page.getNumber(), page.getSize());
    }
}
