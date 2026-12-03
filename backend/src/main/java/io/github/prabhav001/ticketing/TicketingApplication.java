package io.github.prabhav001.ticketing;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Flash-sale event booking: a modular monolith. Each direct sub-package is an
 * application module whose boundaries are verified by Spring Modulith.
 */
@SpringBootApplication
public class TicketingApplication {

    public static void main(String[] args) {
        SpringApplication.run(TicketingApplication.class, args);
    }
}
