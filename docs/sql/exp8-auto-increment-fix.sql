-- =====================================================================
-- Experiment 8: one-time database correction
--
-- Only needed if your `students` table was created in Experiment 4
-- (when Student.id had no @GeneratedValue) and its id column is therefore
-- NOT AUTO_INCREMENT. A fresh database created by this project already
-- has AUTO_INCREMENT, so you can skip this file.
--
-- Run in the MySQL client:  mysql -u root -p  <  docs/sql/exp8-auto-increment-fix.sql
-- =====================================================================

USE studentdb;

-- 1. Inspect the current structure
SHOW TABLES;
DESCRIBE students;

-- 2. Find your foreign-key name (it differs per machine):
SHOW CREATE TABLE course;
--    Look for: CONSTRAINT `FK...` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`)
--    and replace FKk8cjbc26apsiim9kt00ryasi1 below with that name.

-- 3. Drop the foreign key temporarily
ALTER TABLE course DROP FOREIGN KEY FKk8cjbc26apsiim9kt00ryasi1;

-- 4. Make students.id AUTO_INCREMENT
ALTER TABLE students MODIFY COLUMN id INT NOT NULL AUTO_INCREMENT;

-- 5. Restore the foreign key
ALTER TABLE course
    ADD CONSTRAINT FKk8cjbc26apsiim9kt00ryasi1
    FOREIGN KEY (student_id) REFERENCES students(id);

-- 6. Verify: `id` should show auto_increment under Extra
DESCRIBE students;
DESCRIBE course;
