USE Assignment02;


-- Unoptimized Ai generated query 
EXPLAIN
-- EXPLAIN ANALYZE
SELECT 
    p.patient_id,
    CONCAT(p.name, ' ', p.surname) AS patient_full_name,
    p.age,
    p.illness,
    d.name AS doctor_name,
    d.surname AS doctor_surname,
    d.specialisation,
    h.hospital_name,
    h.budget,
    agg.avg_age_same_illness,
    doc_counts.patients_per_doctor
FROM patients p
JOIN doctors d ON p.doctor_id = d.doctor_id
JOIN hospitals h ON d.hospital_id = h.hospital_id
-- Precompute AVG(age) per illness once
JOIN (
    SELECT illness, AVG(age) AS avg_age_same_illness
    FROM patients
    GROUP BY illness
) agg ON p.illness = agg.illness
-- Precompute COUNT(*) per doctor once
JOIN (
    SELECT doctor_id, COUNT(*) AS patients_per_doctor
    FROM patients
    GROUP BY doctor_id
) doc_counts ON d.doctor_id = doc_counts.doctor_id
WHERE LOWER(d.specialisation) LIKE '%ology%'   -- still inefficient
  AND h.budget > (SELECT AVG(budget) FROM hospitals)
  AND YEAR(p.date_of_registration) > 2015
ORDER BY p.patient_id
LIMIT 300;








-- My optimization 

-- SET GLOBAL innodb_buffer_pool_size = 2147483648;  -- 2 GB
-- SET GLOBAL net_read_timeout = 600;
-- SET GLOBAL net_write_timeout = 600;
CREATE INDEX idx_patients_doctor_id ON patients(doctor_id);

DROP INDEX idx_patients_doctor_id ON patients;

-- 2. Index on the foreign key for the doctors -> hospitals join. CRITICAL.
CREATE INDEX idx_doctors_hospital_id ON doctors(hospital_id);

-- 3. A composite covering index for the doctors table.
-- This helps the WHERE clause and can cover the columns needed from the doctors table.
CREATE INDEX idx_doctors_spec_cover ON doctors(specialisation, hospital_id, name, surname);

-- 4. An index for the date filter on the patients table.
-- You already had this one, and it's good to keep.
CREATE INDEX idx_patients_date ON patients(date_of_registration);
WITH 
avg_age_same_illness AS (
	SELECT illness, AVG(age) AS avg_age
    FROM patients
    GROUP BY illness
),
patients_per_doctor AS(
	SELECT doctor_id, COUNT(*) AS patient_count
    FROM patients
    GROUP BY doctor_id
),
avr_hospital_budget AS (
	SELECT AVG(budget) AS avg_budget
    FROM hospitals
)
SELECT 
    p.patient_id,
    CONCAT(p.name, ' ', p.surname) AS patient_full_name,
    p.age,
    p.illness,
    d.name AS doctor_name,
    d.surname AS doctor_surname,
    d.specialisation,
    h.hospital_name,
    h.budget,
    a.avg_age,
    doc_counts.patient_count
FROM patients p
-- USE INDEX (idx__patients_doctor_id, idx_patients_illness, idx_patients_date)
JOIN doctors d ON p.doctor_id = d.doctor_id
JOIN hospitals h ON d.hospital_id = h.hospital_id
JOIN avg_age_same_illness a ON p.illness = a.illness
JOIN patients_per_doctor doc_counts ON d.doctor_id = doc_counts.doctor_id
JOIN avr_hospital_budget hb ON h.budget > hb.avg_budget
WHERE d.specialisation LIKE 'Ology%'  
  AND p.date_of_registration > '2015-01-01'
ORDER BY p.patient_id
LIMIT 300;



TRUNCATE TABLE patients;
