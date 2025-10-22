CREATE DATABASE Assignment02;
USE Assignment02;

CREATE TABLE hospitals(
	hospital_id INT AUTO_INCREMENT PRIMARY KEY,
    hospital_name VARCHAR(500),
    budget INT
);

CREATE TABLE doctors(
	doctor_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
	name VARCHAR(100) NOT NULL,
	surname VARCHAR(100) NOT NULL, 
	specialisation VARCHAR(300) NOT NULL,
    hospital_id INT,
    FOREIGN KEY (hospital_id) REFERENCES hospitals(hospital_id)
);
DROP TABLE patients;
CREATE TABLE patients (
	patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
	surname VARCHAR(100) NOT NULL,
    date_of_registration DATE NOT NULL,
    age INT UNSIGNED NOT NULL,
    illness VARCHAR(1000) NOT NULL,
    doctor_id INT UNSIGNED NOT NULL,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);