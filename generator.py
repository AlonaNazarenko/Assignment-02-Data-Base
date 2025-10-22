import random
import mysql.connector
from faker import Faker

# ---------- CONFIG ---------- #
HOST = "127.0.0.1"
USER = "root"
PASSWORD = "MySQL_Student123"
DATABASE = "Assignment02"

# ---------- DATA GENERATION ---------- #
fake = Faker()

def generate_hospital():
    """Generate a hospital record."""
    name = f"{fake.city()} General Hospital"
    budget = random.randint(500_000, 5_000_000)
    return (name, budget)

def generate_doctor(hospital_ids):
    """Generate a doctor record linked to a hospital."""
    name = fake.first_name()
    surname = fake.last_name()
    specialisation = random.choice([
        "Cardiology", "Neurology", "Pediatrics", "Oncology", "Surgery",
        "Dermatology", "Orthopedics", "Psychiatry", "Radiology"
    ])
    hospital_id = random.choice(hospital_ids)
    return (name, surname, specialisation, hospital_id)

def generate_patient(doctor_ids):
    """Generate a patient record linked to a doctor."""
    name = fake.first_name()
    surname = fake.last_name()
    date_of_registration = fake.date_between(start_date='-2y', end_date='today')
    age = random.randint(1, 95)
    illness = random.choice([
        "Flu", "Pneumonia", "Heart disease", "Migraine", "Covid-19",
        "Fracture", "Allergy", "Hypertension", "Diabetes", "Depression"
    ])
    doctor_id = random.choice(doctor_ids)
    return (name, surname, date_of_registration, age, illness, doctor_id)

# ---------- INSERT FUNCTION ---------- #
def insert_fake_data(total_hospitals=1_000_000, total_doctors=1_000_000, total_patients=1_000_000, batch_size=100_000):
    connection = mysql.connector.connect(
        host=HOST,
        user=USER,
        password=PASSWORD,
        database=DATABASE
    )
    cursor = connection.cursor()
    connection.autocommit = False  # manage commits manually for performance

    # # --- Insert Hospitals ---
    # print("🏥 Inserting hospitals...")
    # hospital_query = "INSERT INTO hospitals (hospital_name, budget) VALUES (%s, %s)"
    # for i in range(0, total_hospitals, batch_size):
    #     batch = [generate_hospital() for _ in range(batch_size)]
    #     cursor.executemany(hospital_query, batch)
    #     connection.commit()
    #     print(f"Inserted {min(i + batch_size, total_hospitals)} / {total_hospitals} hospitals")
    #
    # cursor.execute("SELECT hospital_id FROM hospitals")
    # hospital_ids = [row[0] for row in cursor.fetchall()]
    #
    # # --- Insert Doctors ---
    # print("👨‍⚕️ Inserting doctors...")
    # doctor_query = """
    #     INSERT INTO doctors (name, surname, specialisation, hospital_id)
    #     VALUES (%s, %s, %s, %s)
    # """
    # for i in range(0, total_doctors, batch_size):
    #     batch = [generate_doctor(hospital_ids) for _ in range(batch_size)]
    #     cursor.executemany(doctor_query, batch)
    #     connection.commit()
    #     print(f"Inserted {min(i + batch_size, total_doctors)} / {total_doctors} doctors")

    cursor.execute("SELECT doctor_id FROM doctors")
    doctor_ids = [row[0] for row in cursor.fetchall()]

    # --- Insert Patients ---
    print("🧑‍⚕️ Inserting patients...")
    patient_query = """
        INSERT INTO patients (name, surname, date_of_registration, age, illness, doctor_id)
        VALUES (%s, %s, %s, %s, %s, %s)
    """
    for i in range(0, total_patients, batch_size):
        batch = [generate_patient(doctor_ids) for _ in range(batch_size)]
        cursor.executemany(patient_query, batch)
        connection.commit()
        print(f"Inserted {min(i + batch_size, total_patients)} / {total_patients} patients")

    cursor.close()
    connection.close()
    print("🎉 Data generation complete!")

# ---------- MAIN ---------- #
if __name__ == "__main__":
    insert_fake_data(
        total_hospitals=1_000_000,
        total_doctors=1_000_000,
        total_patients=1_000_000,
        batch_size=100_000
    )
