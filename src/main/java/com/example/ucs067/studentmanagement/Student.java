package com.example.ucs067.studentmanagement;

import com.fasterxml.jackson.annotation.JsonManagedReference;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

import java.util.ArrayList;
import java.util.List;

/**
 * Student model.
 *
 * Exp 2  - plain Java object returned as JSON.
 * Exp 3  - default constructor + setters so Spring can build it from request JSON.
 * Exp 4  - JPA entity mapped to the "students" table.
 * Exp 6  - one Student has many Courses (@OneToMany, inverse side).
 * Exp 7  - validation rules on name and email.
 * Exp 8  - database-generated ID (AUTO_INCREMENT / IDENTITY).
 */
@Entity
@Table(name = "students")
public class Student {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @NotBlank(message = "Student name is required")
    private String name;

    @NotBlank(message = "Student email is required")
    @Email(message = "Please provide a valid email address")
    private String email;

    // mappedBy = "student" -> the Course.student field owns the foreign key (student_id)
    // @JsonManagedReference -> serialise courses inside the student, but not the student inside each course
    @OneToMany(mappedBy = "student", cascade = CascadeType.ALL, orphanRemoval = true)
    @JsonManagedReference
    private List<Course> courses = new ArrayList<>();

    // Default constructor (required by JPA and by Jackson for JSON -> object)
    public Student() {
    }

    public Student(String name, String email) {
        this.name = name;
        this.email = email;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public List<Course> getCourses() {
        return courses;
    }

    public void setCourses(List<Course> courses) {
        this.courses = courses;
    }
}
