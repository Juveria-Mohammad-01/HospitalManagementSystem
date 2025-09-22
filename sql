/*
==================================================================================
Hospital Management System (HMS) Project
==================================================================================

Project Overview: Hospital Management System
--------------------------------------------
A. Database Design
    -- Database Name: HospitalDB

B. Tables:
    -- Patients: Stores patient details.
    -- Doctors: Stores doctor details.
    -- Appointments: Stores appointment details.
    -- Treatments: Stores treatment records.
    -- Departments: Stores hospital departments.

C. Insert Sample Data:
    -- Populate each table with sample data.

D. Write Queries:
    -- Retrieve data (patients, appointments, treatments, doctors).
    -- Aggregations (total patients, revenue per doctor, appointment counts).
    -- Join tables for comprehensive reports.
    -- Use subqueries and CTEs for analysis.
*/

/* LET'S GET STARTED */

-- Create the database
CREATE DATABASE HospitalDB;
GO

-- Use the database
USE HospitalDB;
GO

-- Create the Patients table
CREATE TABLE Patients (
    PatientID INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Age INT,
    Gender NVARCHAR(10),
    ContactNumber NVARCHAR(15),
    Address NVARCHAR(255),
    City NVARCHAR(50),
    State NVARCHAR(50),
    Country NVARCHAR(50),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Create the Doctors table
CREATE TABLE Doctors (
    DoctorID INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Specialization NVARCHAR(50),
    ContactNumber NVARCHAR(15),
    DepartmentID INT,
    Availability NVARCHAR(50),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Create the Departments table
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY IDENTITY(1,1),
    DepartmentName NVARCHAR(100),
    HeadDoctorID INT NULL
);

-- Create the Appointments table
CREATE TABLE Appointments (
    AppointmentID INT PRIMARY KEY IDENTITY(1,1),
    PatientID INT,
    DoctorID INT,
    AppointmentDate DATE,
    AppointmentTime TIME,
    Status NVARCHAR(20) DEFAULT 'Scheduled',
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID)
);

-- Create the Treatments table
CREATE TABLE Treatments (
    TreatmentID INT PRIMARY KEY IDENTITY(1,1),
    PatientID INT,
    DoctorID INT,
    Diagnosis NVARCHAR(255),
    Prescription NVARCHAR(255),
    TreatmentDate DATE,
    Fee DECIMAL(10,2),
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID)
);

-- Insert sample data into Departments
INSERT INTO Departments(DepartmentName)
VALUES 
('Cardiology'),
('Dermatology'),
('Neurology'),
('Orthopedics'),
('Pediatrics');

-- Insert sample data into Doctors
INSERT INTO Doctors(FirstName, LastName, Specialization, ContactNumber, DepartmentID, Availability)
VALUES
('Alice', 'Smith', 'Cardiologist', '9876543210', 1, 'Mon-Fri 10AM-4PM'),
('Bob', 'Johnson', 'Dermatologist', '9876512345', 2, 'Tue-Sat 11AM-5PM'),
('Carol', 'Davis', 'Neurologist', '9876598765', 3, 'Mon-Thu 9AM-3PM'),
('David', 'Brown', 'Orthopedic', '9876567890', 4, 'Wed-Sun 10AM-5PM'),
('Eva', 'Wilson', 'Pediatrician', '9876549876', 5, 'Mon-Fri 8AM-2PM');

-- Insert sample data into Patients
INSERT INTO Patients(FirstName, LastName, Age, Gender, ContactNumber, Address, City, State, Country)
VALUES
('John', 'Doe', 35, 'Male', '9876543211', '123 Elm St', 'Springfield', 'IL', 'USA'),
('Jane', 'Smith', 28, 'Female', '9876543212', '456 Oak St', 'Madison', 'WI', 'USA'),
('Michael', 'Johnson', 42, 'Male', '9876543213', '789 Pine St', 'Houston', 'TX', 'USA'),
('Emily', 'Davis', 31, 'Female', '9876543214', '321 Maple St', 'Chicago', 'IL', 'USA'),
('William', 'Brown', 50, 'Male', '9876543215', '654 Cedar St', 'Phoenix', 'AZ', 'USA');

-- Insert sample data into Appointments
INSERT INTO Appointments(PatientID, DoctorID, AppointmentDate, AppointmentTime)
VALUES
(1, 1, '2025-09-25', '10:00'),
(2, 2, '2025-09-26', '11:30'),
(3, 3, '2025-09-27', '09:30'),
(4, 4, '2025-09-28', '14:00'),
(5, 5, '2025-09-29', '08:30');

-- Insert sample data into Treatments
INSERT INTO Treatments(PatientID, DoctorID, Diagnosis, Prescription, TreatmentDate, Fee)
VALUES
(1, 1, 'Heart Disease', 'Medication A', '2025-09-25', 5000),
(2, 2, 'Skin Rash', 'Cream B', '2025-09-26', 1200),
(3, 3, 'Migraine', 'Medication C', '2025-09-27', 2000),
(4, 4, 'Fracture', 'Cast & Painkillers', '2025-09-28', 3500),
(5, 5, 'Flu', 'Medication D', '2025-09-29', 800);

-- Example Queries
-- Query 1: List all patients
SELECT * FROM Patients;

-- Query 2: List all appointments with patient and doctor details
SELECT a.AppointmentID, p.FirstName + ' ' + p.LastName AS PatientName, 
       d.FirstName + ' ' + d.LastName AS DoctorName,
       a.AppointmentDate, a.AppointmentTime, a.Status
FROM Appointments a
JOIN Patients p ON a.PatientID = p.PatientID
JOIN Doctors d ON a.DoctorID = d.DoctorID;

-- Query 3: Total revenue generated by each doctor
SELECT d.DoctorID, d.FirstName + ' ' + d.LastName AS DoctorName, SUM(t.Fee) AS TotalRevenue
FROM Treatments t
JOIN Doctors d ON t.DoctorID = d.DoctorID
GROUP BY d.DoctorID, d.FirstName, d.LastName;

-- Query 4: Upcoming appointments in the next 7 days
SELECT * FROM Appointments
WHERE AppointmentDate BETWEEN GETDATE() AND DATEADD(DAY, 7, GETDATE());

-- Query 5: Patients with more than one treatment
SELECT p.PatientID, p.FirstName + ' ' + p.LastName AS PatientName, COUNT(t.TreatmentID) AS TreatmentCount
FROM Treatments t
JOIN Patients p ON t.PatientID = p.PatientID
GROUP BY p.PatientID, p.FirstName, p.LastName
HAVING COUNT(t.TreatmentID) > 1;

-- Stored Procedure Example: Add Appointment
CREATE PROCEDURE AddAppointment
    @PatientID INT,
    @DoctorID INT,
    @AppDate DATE,
    @AppTime TIME
AS
BEGIN
    INSERT INTO Appointments(PatientID, DoctorID, AppointmentDate, AppointmentTime)
    VALUES(@PatientID, @DoctorID, @AppDate, @AppTime);
END;

-- Trigger Example: Automatically mark appointment as 'Completed' after treatment
CREATE TRIGGER trg_UpdateAppointmentStatus
ON Treatments
AFTER INSERT
AS
BEGIN
    UPDATE a
    SET a.Status = 'Completed'
    FROM Appointments a
    JOIN inserted i ON a.PatientID = i.PatientID AND a.DoctorID = i.DoctorID AND a.AppointmentDate = i.TreatmentDate;
END;

-- View Example: Patients and their treatment details
CREATE VIEW vw_PatientTreatments AS
SELECT p.PatientID, p.FirstName, p.LastName, d.FirstName + ' ' + d.LastName AS DoctorName,
       t.Diagnosis, t.Prescription, t.TreatmentDate, t.Fee
FROM Treatments t
JOIN Patients p ON t.PatientID = p.PatientID
JOIN Doctors d ON t.DoctorID = d.DoctorID;

-- Index Example: Speed up queries on DoctorID in Treatments
CREATE NONCLUSTERED INDEX IDX_Treatments_DoctorID ON Treatments(DoctorID);

-- Security / RBAC Example
-- Create login
CREATE LOGIN HospitalUser WITH PASSWORD = 'StrongPassword123';
USE HospitalDB;
GO
-- Create user
CREATE USER HospitalUser FOR LOGIN HospitalUser;
-- Create role
CREATE ROLE ReceptionistRole;
-- Grant permissions
GRANT SELECT, INSERT ON Patients TO ReceptionistRole;
GRANT SELECT, INSERT ON Appointments TO ReceptionistRole;
-- Add user to role
EXEC sp_addrolemember 'ReceptionistRole', 'HospitalUser';
