package com.example.ucs067.studentmanagement.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.web.SecurityFilterChain;

import static org.springframework.security.config.Customizer.withDefaults;

/**
 * Spring Security configuration (Experiment 9).
 *
 * - GET /hello is public.
 * - Every other request must be authenticated with HTTP Basic.
 * - Credentials come from application.properties
 *   (spring.security.user.name / spring.security.user.password).
 *
 * CSRF is disabled because this is a stateless REST API tested with cURL
 * using HTTP Basic (no browser session cookies). Do not disable CSRF in a
 * browser application that uses cookie-based sessions.
 */
@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(HttpMethod.GET, "/hello").permitAll()
                        .anyRequest().authenticated()
                )
                .httpBasic(withDefaults());

        return http.build();
    }
}
