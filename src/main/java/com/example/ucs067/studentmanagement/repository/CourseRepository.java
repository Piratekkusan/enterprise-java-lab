package com.example.ucs067.studentmanagement.repository;

import com.example.ucs067.studentmanagement.Course;
import org.springframework.data.jpa.repository.JpaRepository;

/**
 * Spring Data JPA repository for Course (Experiment 6).
 */
public interface CourseRepository extends JpaRepository<Course, Integer> {
}
