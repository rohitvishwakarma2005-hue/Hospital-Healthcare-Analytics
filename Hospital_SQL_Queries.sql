-- =========================================================
-- Hospital Management & Healthcare Analytics
-- SQL Views Script
-- Database: hospital_analytics
-- MySQL 8.0
-- =========================================================

USE hospital_analytics;

-- 1. Appointment Analysis
CREATE OR REPLACE VIEW vw_appointment_analysis AS
SELECT
    a.Appointment_ID,
    a.Appointment_Date,
    a.Appointment_Time,
    p.Patient_Name,
    p.Gender,
    p.Age,
    p.City,
    d.Doctor_Name,
    dep.Department_Name,
    a.Waiting_Time_Minutes,
    a.Consultation_Duration_Minutes,
    a.Appointment_Status,
    a.Visit_Type
FROM Appointments a
JOIN Patients p
    ON a.Patient_ID = p.Patient_ID
JOIN Doctors d
    ON a.Doctor_ID = d.Doctor_ID
JOIN Departments dep
    ON a.Department_ID = dep.Department_ID;

-- 2. Bed Occupancy
CREATE OR REPLACE VIEW vw_bed_occupancy AS
SELECT
    Ward,
    COUNT(*) AS Total_Beds,
    SUM(CASE WHEN Bed_Status = 'Occupied' THEN 1 ELSE 0 END) AS Occupied_Beds,
    SUM(CASE WHEN Bed_Status = 'Available' THEN 1 ELSE 0 END) AS Available_Beds,
    SUM(CASE WHEN Bed_Status = 'Maintenance' THEN 1 ELSE 0 END) AS Maintenance_Beds,
    ROUND(
        SUM(CASE WHEN Bed_Status = 'Occupied' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS Occupancy_Percentage
FROM Beds
GROUP BY Ward;

-- 3. Department Revenue
CREATE OR REPLACE VIEW vw_department_revenue AS
SELECT
    d.Department_Name,
    COUNT(b.Bill_ID) AS Total_Bills,
    SUM(b.Total_Bill_Amount_INR) AS Total_Revenue,
    SUM(b.Amount_Paid_INR) AS Total_Collected,
    SUM(b.Outstanding_Amount_INR) AS Total_Outstanding,
    ROUND(AVG(b.Total_Bill_Amount_INR), 2) AS Average_Bill_Amount
FROM Billing b
JOIN Admissions a
    ON b.Admission_ID = a.Admission_ID
JOIN Departments d
    ON a.Department_ID = d.Department_ID
GROUP BY d.Department_Name;

-- 4. Doctor Performance
CREATE OR REPLACE VIEW vw_doctor_performance AS
SELECT
    d.Doctor_Name,
    dep.Department_Name,
    COUNT(a.Appointment_ID) AS Total_Appointments,
    ROUND(AVG(a.Waiting_Time_Minutes), 2) AS Avg_Waiting_Time,
    ROUND(AVG(a.Consultation_Duration_Minutes), 2) AS Avg_Consultation_Time,
    SUM(
        CASE WHEN a.Appointment_Status = 'Completed' THEN 1 ELSE 0 END
    ) AS Completed_Appointments
FROM Doctors d
JOIN Departments dep
    ON d.Department_ID = dep.Department_ID
LEFT JOIN Appointments a
    ON d.Doctor_ID = a.Doctor_ID
GROUP BY
    d.Doctor_ID,
    d.Doctor_Name,
    dep.Department_Name;

-- 5. Hospital Financial KPIs
CREATE OR REPLACE VIEW vw_hospital_financial_kpis AS
SELECT
    COUNT(*) AS Total_Bills,
    SUM(Total_Bill_Amount_INR) AS Total_Revenue,
    SUM(Amount_Paid_INR) AS Total_Collected,
    SUM(Outstanding_Amount_INR) AS Total_Outstanding,
    ROUND(AVG(Total_Bill_Amount_INR), 2) AS Average_Bill_Amount,
    ROUND(
        SUM(Amount_Paid_INR) * 100.0
        / NULLIF(SUM(Total_Bill_Amount_INR), 0), 2
    ) AS Collection_Percentage,
    ROUND(
        SUM(Outstanding_Amount_INR) * 100.0
        / NULLIF(SUM(Total_Bill_Amount_INR), 0), 2
    ) AS Outstanding_Percentage
FROM Billing;

-- 6. Monthly Revenue
CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT
    DATE_FORMAT(Bill_Date, '%Y-%m') AS Revenue_Month,
    SUM(Total_Bill_Amount_INR) AS Monthly_Revenue,
    SUM(Amount_Paid_INR) AS Monthly_Collected
FROM Billing
GROUP BY DATE_FORMAT(Bill_Date, '%Y-%m')
ORDER BY Revenue_Month;

-- =========================================================
-- Validation: run these SELECT statements to check the views
-- =========================================================
SELECT * FROM vw_appointment_analysis LIMIT 10;
SELECT * FROM vw_bed_occupancy;
SELECT * FROM vw_department_revenue;
SELECT * FROM vw_doctor_performance;
SELECT * FROM vw_hospital_financial_kpis;
SELECT * FROM vw_monthly_revenue;
