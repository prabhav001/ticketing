package io.github.prabhav001.ticketing;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;
import org.springframework.modulith.docs.Documenter;

/** Fails the build if one module reaches into another module's internals. */
class ModularityTests {

    private final ApplicationModules modules = ApplicationModules.of(TicketingApplication.class);

    @Test
    void verifiesModuleBoundaries() {
        modules.verify();
    }

    @Test
    void writesModuleDocumentation() {
        // Generates PlantUML component diagrams under build/spring-modulith-docs
        new Documenter(modules).writeDocumentation();
    }
}
