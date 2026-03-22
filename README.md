# 🎓 ITI Examination System  
### SQL Server Database Project

![SQL Server](https://img.shields.io/badge/Database-SQL%20Server-red)
![T-SQL](https://img.shields.io/badge/Language-T--SQL-blue)
![Project Type](https://img.shields.io/badge/Project-Database%20System-green)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)

---

## 📌 Overview
The **ITI Examination System** is a relational database project built using **Microsoft SQL Server** and **T-SQL**.

The system is designed to manage the complete examination workflow including:

- Student management
- Instructor management
- Question bank
- Exam creation and assignment
- Student answers
- Automatic grading
- Audit tracking
- Secure permissions

This project demonstrates strong database design, performance optimization, and business logic implementation using SQL Server.

---

## 🏗 Database Name
```
ITI_Examination_System
```

---

## 🚀 Key Features

### 👨‍🎓 Student Management
- Register students
- Track exam participation
- Store results and grades

### 👨‍🏫 Instructor Management
- Manage instructors
- Assign instructors to courses and exams

### 📚 Question Bank
- Store and manage exam questions
- Support different question types

### 📝 Exam Management
- Create exams
- Assign exams to students
- Manage exam questions

### ⚡ Auto Grading
- Automatic grading for objective questions
- Fast result generation

### 🔐 Security & Permissions
- Role-based permissions
- Controlled access to database operations

### 📊 Reporting
- Views and advanced views for reports
- Query optimization using indexes

### 🛡 Auditing
- Triggers to log important changes
- Audit tables to track system activity

---

## 🛠 Technologies Used

| Technology | Purpose |
|-----------|--------|
| SQL Server | Database engine |
| T-SQL | Database logic |
| SSMS | Database development environment |

---

## 🧱 Database Objects Implemented

The project includes implementation of:

- Tables
- Constraints
- Indexes
- Views
- Advanced Views
- Stored Procedures
- Triggers
- Audit Tables
- Permissions

---

## 📊 Database ERD

![Database ERD](assets/ERD.jpeg)

---

## 📂 Project Structure

```
ITI-Examination-System
│
├── Database
│   ├── 01_create_database.sql
│   ├── 02_filegroups.sql
│   ├── 03_constraints.sql
│   ├── 04_indexes.sql
│   ├── 05_views.sql
│   ├── 06_advanced_views.sql
│   ├── 07_triggers.sql
│   ├── 08_audit_tables.sql
│   ├── 09_stored_procedures.sql
│   ├── 10_permissions.sql
│   ├── 11_sample_data.sql
│   └── 12_test_queries.sql
│
├── assets
│   └── ERD.jpeg
│
└── RUN_ORDER.txt
```

---

## ▶ How to Run the Project

### 1️⃣ Create the Database
Run the script:

```
01_create_database.sql
```

### 2️⃣ Execute the Database Scripts
Follow the order listed in:

```
RUN_ORDER.txt
```

### 3️⃣ Insert Sample Data
Execute:

```
11_sample_data.sql
```

### 4️⃣ Test the System
Run:

```
12_test_queries.sql
```

---

## 💡 What This Project Demonstrates

- Relational Database Design
- Data Integrity using Constraints
- Business Logic using Stored Procedures
- Automation using Triggers
- Query Optimization using Indexes
- Data Security using Permissions
- Database Auditing

---

## 👨‍💻 Author

**Mohamed Ashraf**

**Hazem Osama**

**Amira Yasser**  

Data Engineering Trainee – ITI

---

⭐ If you find this project useful, feel free to **star the repository**.
