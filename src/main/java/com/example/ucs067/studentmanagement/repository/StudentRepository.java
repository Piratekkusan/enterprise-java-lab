package com.example.ucs067.studentmanagement.repository;

import com.example.ucs067.studentmanagement.Student;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

/**
 * Spring Data JPA repository for Student (Experiments 4 and 5).
 *
 * JpaRepository<Student, Integer> already provides findAll(), findById(),
 * save(), deleteById(), existsById(), findAll(Pageable) and findAll(Sort).
 *
 * The methods below are DERIVED QUERY METHODS: Spring reads the method name
 * and generates the SQL, e.g.
 *   findByName("Rahul")         -> SELECT * FROM students WHERE name = 'Rahul'
 *   findByNameContaining("Rah") -> SELECT * FROM students WHERE name LIKE '%Rah%'
 */
public interface StudentRepository extends JpaRepository<Student, Integer> {

    List<Student> findByName(String name);

    List<Student> findByNameContaining(String keyword);

    List<Student> findByEmail(String email);
}
