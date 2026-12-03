# Student Management System (SQL)

A relational database project built in MySQL for managing student records, emergency contacts, daily attendance, and field-level update auditing.

## Features

- **Relational Schema & Cascading Deletes:** `students`, `emergency_contacts`, and `attendance` tables linked via `stud_id` with `ON DELETE CASCADE` so removing a student cleans up dependent records.
- **Profile View (`stud_profile_view`):** Joins `students` with `emergency_contacts` using a `LEFT JOIN` to display complete student and guardian details in one place.
- **Stored Procedure (`MarkAttendance`):** Inserts daily attendance records (`Present`, `Absent`, `Late`) by student ID, date, and status.
- **Audit Logging (`operational_updates_audit`):** `AFTER UPDATE` triggers on `students` and `emergency_contacts` track individual column changes (`old_value` to `new_value`) along with timestamps.
- **Sample Queries:** Includes examples for searching by ID or name (`LIKE`), updating marks or phone numbers, deleting records, and inspecting audit logs.

## Entity-Relationship Diagram

```mermaid
erDiagram
    students ||--o{ emergency_contacts : "has"
    students ||--o{ attendance : "records"

    students {
        varchar(20) stud_id PK
        varchar(100) name
        varchar(50) class
        decimal(5,2) marks
        varchar(15) phone
    }

    emergency_contacts {
        int contact_id PK
        varchar(20) stud_id FK
        varchar(100) guardian_name
        varchar(50) relationship
        varchar(15) emergency_phone
    }

    attendance {
        int attend_id PK
        varchar(20) stud_id FK
        date attend_date
        enum status
    }

    operational_updates_audit {
        int audit_id PK
        varchar(50) table_name
        varchar(20) record_id
        varchar(50) field_changed
        text old_value
        text new_value
        timestamp changed_at
    }
```

*(Note: `operational_updates_audit` logs update events from `students` and `emergency_contacts` via `record_id` without a foreign key constraint so audit history remains intact even if a record is deleted.)*

## Database Schema

- **`students`**: Stores `stud_id` (primary key), `name`, `class`, `marks`, and `phone`.
- **`emergency_contacts`**: Stores `contact_id` (auto-increment primary key), `stud_id` (foreign key), `guardian_name`, `relationship`, and `emergency_phone`.
- **`attendance`**: Stores `attend_id` (auto-increment primary key), `stud_id` (foreign key), `attend_date`, and `status` (`ENUM`).
- **`operational_updates_audit`**: Records `audit_id`, `table_name`, `record_id`, `field_changed`, `old_value`, `new_value`, and `changed_at`.
- **`stud_profile_view`**: View combining student details with guardian contact info via a `LEFT JOIN`.

## Getting Started

1. Clone this repository:
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/student-management-system-sql.git
   cd student-management-system-sql
   ```
2. Open MySQL and run the SQL script:
   ```bash
   mysql -u <your-username> -p < student.sql
   ```
   *(Or open `student.sql` in MySQL Workbench / your SQL client and execute the script.)*

## Project Structure

- `student.sql` — Complete DDL, sample `INSERT` data, view, stored procedure, triggers, and example queries.
- `README.md` — Project documentation and ER diagram.

## Future Improvements

- Add normalization for classes/subjects and separate exam/grade tables.
- Add `INSERT` and `DELETE` audit triggers alongside the existing `UPDATE` triggers.
- Add indexes on frequently queried columns (such as `class` and `attend_date`).
