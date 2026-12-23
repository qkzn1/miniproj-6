package com.aivle.bookapp;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.fail;

class IntentionalBuildFailureTest {

    @Test
    void shouldFailForBuildFailureVerification() {
        fail("Day 4: Intentional build failure verification");
    }
}