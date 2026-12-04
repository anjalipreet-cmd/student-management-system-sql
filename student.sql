-- Create the database
create database student;
use student;

-- Create the main students table 
CREATE TABLE students (
stud_id VARCHAR(20) PRIMARY KEY,
name varchar(100) NOT NULL,
class varchar(50) NOT NULL,
marks decimal(5,2), 
phone varchar(15) NOT NULL
);
SELECT * FROM students;

-- Insert student record
INSERT INTO students (stud_id, name, class, marks, phone) VALUES
('STU001', 'Aarav Sharma', 'Class 10-A', 92.50, '+1234567890'),
('STU002', 'Vivaan Patel', 'Class 10-B', 88.75, '+1234567891'),
('STU003', 'Diya Iyer', 'Class 10-A', 95.00, '+1234567892'),
('STU004', 'Ananya Verma', 'Class 10-C', 76.25, '+1234567893'),
('STU005', 'Kabir Singh', 'Class 10-B', 81.40, '+1234567894'),
('STU006', 'Ishaan Gupta', 'Class 10-A', 68.90, '+1234567895'),
('STU007', 'Meera Reddy', 'Class 10-C', 99.50, '+1234567896'),
('STU008', 'Sai Rao', 'Class 10-B', 55.00, '+1234567897'),
('STU009', 'Riya Joshi', 'Class 10-A', 84.15, '+1234567898'),
('STU010', 'Arjun Nair', 'Class 10-C', 91.80, '+1234567899'),
('STU011','Arjun Sharma','Class 10-A',88.50,'+918925289420'),
('STU012','Priya Patel', 'Class 10-B', 94.00,'+919825235324');

-- Create Emergency contacts Table
CREATE TABLE emergency_contacts (
contact_id int AUTO_INCREMENT PRIMARY KEY,
stud_id varchar(20) NOT NULL,
guardian_name varchar(100) NOT NULL,
relationship varchar(50) NOT NULL,
emergency_phone varchar(15) NOT NULL,
FOREIGN KEY (stud_id) REFERENCES students(stud_id) ON DELETE CASCADE  -- automatically deletes all rows in a child table when corresponding referenced row in parent table is deleted
);
SELECT * FROM emergency_contacts;

-- Insert contact information
INSERT INTO emergency_contacts (stud_id, guardian_name, relationship, emergency_phone) 
VALUES 
('STU001', 'John Doe', 'Father', '555-0101'),
('STU002', 'Jane Smith', 'Mother', '555-0102'),
('STU003', 'Robert Johnson', 'Father', '555-0103'),
('STU004', 'Emily Davis', 'Mother', '555-0104'),
('STU005', 'Michael Brown', 'Guardian', '555-0105'),
('STU006', 'Amanda Wilson', 'Mother', '555-0106'),
('STU007', 'David Jones', 'Father', '555-0107'),
('STU008', 'Sarah Miller', 'Aunt', '555-0108'),
('STU009', 'James Taylor', 'Uncle', '555-0109'),
('STU010', 'Elena Martinez', 'Mother', '555-0110');

-- Create Attendance Tracking Table
CREATE TABLE attendance (
attend_id int AUTO_INCREMENT PRIMARY KEY,
stud_id varchar(20) NOT NULL,
attend_date DATE NOT NULL,
status ENUM('Present','Absent','Late') NOT NULL,
FOREIGN KEY (stud_id) REFERENCES students(stud_id) ON DELETE CASCADE
);
SELECT * FROM attendance;

-- Insert attendance records
INSERT INTO attendance (stud_id, attend_date, status)
VALUES 
    ('STU001', '2026-09-29', 'Present'),
    ('STU002', '2026-09-29', 'Absent'),
    ('STU003', '2026-09-29', 'Present'),
    ('STU004', '2026-09-29', 'Late'),
    ('STU005', '2026-09-30', 'Present'),
    ('STU006', '2026-09-30', 'Present'),
    ('STU007', '2026-09-30', 'Late'),
    ('STU008', '2026-09-30', 'Absent');

-- View for complete student profiles with emergency contacts
CREATE VIEW stud_profile_view AS
SELECT s.stud_id, s.name, s.class, s.marks, s.phone,
       e.guardian_name, e.relationship, e.emergency_phone
FROM students s
LEFT JOIN emergency_contacts e ON s.stud_id = e.stud_id;

SELECT * FROM stud_profile_view;

-- Procedure to mark attendance quickly
DELIMITER //

CREATE PROCEDURE MarkAttendance(
IN p_stud_id varchar(20),
IN p_date DATE,
IN p_status varchar(10)
)
BEGIN
     INSERT INTO attendance (stud_id, attend_date, status)
     VALUES (p_stud_id, p_date, p_status);
END // 

DELIMITER ;

-- Call the stored prodecure
CALL MarkAttendance('STU010', '2026-09-24', 'Present');

SELECT * FROM attendance;
SELECT * FROM stud_profile_view;

-- Create Audit table
CREATE TABLE operational_updates_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    record_id VARCHAR(20) NOT NULL, -- Holds student_id
    field_changed VARCHAR(50) NOT NULL,
    old_value TEXT,
    new_value TEXT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger to update Students table 
DELIMITER //

CREATE TRIGGER audit_students_update
AFTER UPDATE ON students
FOR EACH ROW
BEGIN
    IF OLD.name <> NEW.name THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('students', OLD.stud_id, 'name', OLD.name, NEW.name);
    END IF;

    IF OLD.class <> NEW.class THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('students', OLD.stud_id, 'class', OLD.class, NEW.class);
    END IF;

    IF OLD.marks <> NEW.marks OR (OLD.marks IS NULL AND NEW.marks IS NOT NULL) THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('students', OLD.stud_id, 'marks', CAST(OLD.marks AS CHAR), CAST(NEW.marks AS CHAR));
    END IF;

    IF OLD.phone <> NEW.phone THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('students', OLD.stud_id, 'phone', OLD.phone, NEW.phone);
    END IF;
END //

DELIMITER ;

-- Trigger to update emergency_contact information
DELIMITER //

CREATE TRIGGER audit_emergency_contacts_update
AFTER UPDATE ON emergency_contacts
FOR EACH ROW
BEGIN
    IF OLD.guardian_name <> NEW.guardian_name THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('emergency_contacts', OLD.stud_id, 'guardian_name', OLD.guardian_name, NEW.guardian_name);
    END IF;

    IF OLD.relationship <> NEW.relationship THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('emergency_contacts', OLD.stud_id, 'relationship', OLD.relationship, NEW.relationship);
    END IF;

    IF OLD.emergency_phone <> NEW.emergency_phone THEN
        INSERT INTO operational_updates_audit (table_name, record_id, field_changed, old_value, new_value)
        VALUES ('emergency_contacts', OLD.stud_id, 'emergency_phone', OLD.emergency_phone, NEW.emergency_phone);
    END IF;
END //

DELIMITER ;

-- Search by unique Student ID
SELECT * FROM students
WHERE stud_id ='STU005';

-- Search by Name (using LIKE for partial matching)
SELECT * FROM students 
WHERE name LIKE '%Priya%';

-- Delete a dropped student's record from database
DELETE FROM students
WHERE stud_id = 'STU007';

-- Update academic marks or contact phone by ID
UPDATE students
SET marks = 91.00, phone = '+916231567893'
WHERE stud_id = 'STU003';

-- Update student marks
UPDATE students 
SET marks = 95.50 
WHERE stud_id = 'STU008';

-- Update guardian emergency phone number
UPDATE emergency_contacts 
SET emergency_phone = '+919111122222' 
WHERE stud_id = 'STU006';

SELECT * FROM operational_updates_audit;

SELECT * FROM attendance;
SELECT * FROM stud_profile_view;





