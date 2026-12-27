CREATE DATABASE healthcare_analysis;
USE healthcare_analysis;
CREATE TABLE patients (
    patient_id VARCHAR(50) PRIMARY KEY,
    full_name VARCHAR(150),
    gender VARCHAR(30),
    date_of_birth VARCHAR(50),
    phone VARCHAR(30),
    email VARCHAR(150),
    address VARCHAR(255),
    insurance_provider VARCHAR(100)
);
DESCRIBE patients;
CREATE TABLE admissions (
    admission_id VARCHAR(50) PRIMARY KEY,
    patient_id VARCHAR(50),
    admission_date VARCHAR(50),
    discharge_date VARCHAR(50),
    department VARCHAR(100),
    attending_doctor_id VARCHAR(50),

    FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
);
DESCRIBE admissions;
CREATE TABLE diagnoses (
    diagnosis_id VARCHAR(50) PRIMARY KEY,
    admission_id VARCHAR(50),
    icd_code VARCHAR(50),
    diagnosis_description VARCHAR(255),
    severity VARCHAR(50),

    FOREIGN KEY (admission_id)
    REFERENCES admissions(admission_id)
);
DESCRIBE diagnoses;
CREATE TABLE billing (
    billing_id VARCHAR(50) PRIMARY KEY,
    admission_id VARCHAR(50),
    charge_type VARCHAR(100),
    amount VARCHAR(50),
    payment_status VARCHAR(50),
    payment_date VARCHAR(50),

    FOREIGN KEY (admission_id)
    REFERENCES admissions(admission_id)
);
DESCRIBE billing;
SELECT COUNT(*) FROM patients;
SELECT COUNT(*) FROM admissions;
SELECT COUNT(*) FROM diagnoses;
SELECT COUNT(*) FROM billing;

SHOW TABLES;
DESCRIBE patients;
SELECT * FROM patients;
SELECT *FROM patients ORDER BY CAST(patient_id AS UNSIGNED);
 SELECT *FROM admissions ORDER BY CAST(admission_id AS UNSIGNED);
 SELECT *FROM diagnoses ORDER BY CAST(diagnosis_id AS UNSIGNED);
SELECT *FROM billing ORDER BY CAST(billing_id AS UNSIGNED);

SELECT
    COUNT(*) AS total_records,
    SUM(patient_id IS NULL) AS missing_patient_id,
    SUM(full_name IS NULL) AS missing_name,
    SUM(gender IS NULL) AS missing_gender,
    SUM(date_of_birth IS NULL) AS missing_dob,
    SUM(phone IS NULL) AS missing_phone,
    SUM(email IS NULL) AS missing_email,
    SUM(address IS NULL) AS missing_address,
    SUM(insurance_provider IS NULL) AS missing_insurance
FROM patients;
SELECT patient_id, COUNT(*) AS duplicate_count FROM patients GROUP BY patient_id HAVING COUNT(*) > 1;
SELECT DISTINCT gender FROM patients;
SELECT gender,COUNT(*) AS total FROM patients GROUP BY gender;
SET SQL_SAFE_UPDATES = 0;
UPDATE patients SET gender = 'Male' WHERE gender = 'M';
UPDATE patients SET gender = 'Female' WHERE gender = 'F';
SELECT gender, COUNT(*) AS total FROM patients GROUP BY gender;
SELECT DISTINCT date_of_birth
FROM patients;
ALTER TABLE patients ADD COLUMN dob_clean DATE;
SELECT
    CASE
        WHEN TRIM(date_of_birth) REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$'
            THEN 'Month DD, YYYY'

        WHEN TRIM(date_of_birth) REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$'
            THEN 'DD-MMM-YY'

        WHEN TRIM(date_of_birth) REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
            THEN 'Numeric DD/MM or MM/DD - YYYY'

        WHEN TRIM(date_of_birth) REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{2}$'
            THEN 'Numeric DD/MM or MM/DD - YY'

        WHEN TRIM(date_of_birth) REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
            THEN 'Slash separated date'

        ELSE 'Other formats'
    END AS date_format,
    COUNT(*) AS total_records
FROM patients
GROUP BY date_format;
SELECT DISTINCT TRIM(date_of_birth)
FROM patients
WHERE TRIM(date_of_birth) NOT REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$'
AND TRIM(date_of_birth) NOT REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$'
AND TRIM(date_of_birth) NOT REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
AND TRIM(date_of_birth) NOT REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{2}$'
AND TRIM(date_of_birth) NOT REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';
UPDATE patients
SET dob_clean =
    CASE
        WHEN TRIM(date_of_birth) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN STR_TO_DATE(TRIM(date_of_birth), '%Y-%m-%d')

        WHEN TRIM(date_of_birth) REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{4}$'
            THEN STR_TO_DATE(TRIM(date_of_birth), '%d-%b-%Y')

        ELSE NULL
    END;
    SELECT
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE dob_clean IS NOT NULL;
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%M %d, %Y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$';
SELECT
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE TRIM(date_of_birth)
REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$';
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%d-%b-%y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$';
SELECT
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$';
SELECT DISTINCT date_of_birth
FROM patients
WHERE date_of_birth LIKE '%-%'
AND date_of_birth REGEXP '[A-Za-z]';
SELECT
    date_of_birth,
    TRIM(date_of_birth) REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$' AS pattern_match
FROM patients
WHERE date_of_birth LIKE '%-%'
AND date_of_birth REGEXP '[A-Za-z]';
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%d-%b-%Y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{4}$';
SELECT
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{4}$';
SELECT
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{4}$';
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%d-%b-%y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$';
SELECT
    date_of_birth,
    dob_clean
FROM patients
WHERE TRIM(date_of_birth) <> ''
AND dob_clean IS NULL;
SELECT
    date_of_birth,
    TRIM(date_of_birth) AS trimmed_dob,
    STR_TO_DATE(TRIM(date_of_birth), '%d-%b-%Y') AS test_conversion
FROM patients
WHERE date_of_birth IS NOT NULL;
SELECT date_of_birth, dob_clean
FROM patients
WHERE date_of_birth = '15-Mar-1975';
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%M %d, %Y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$';

SELECT
    patient_id,
    date_of_birth AS original_dob,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED);
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%m/%d/%Y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%Y-%m-%d'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';
SELECT DISTINCT date_of_birth
FROM patients
WHERE dob_clean IS NULL
AND TRIM(date_of_birth) <> '';
UPDATE patients
SET dob_clean = STR_TO_DATE(
    TRIM(date_of_birth),
    '%m-%d-%y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{2}$';
SELECT COUNT(*) AS remaining_null_dob
FROM patients
WHERE dob_clean IS NULL
AND TRIM(date_of_birth) <> '';
SELECT
    patient_id,
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE dob_clean > CURDATE();
SELECT
    patient_id,
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE dob_clean > CURDATE()
ORDER BY dob_clean;
UPDATE patients
SET dob_clean = STR_TO_DATE(
    CONCAT(
        SUBSTRING(date_of_birth, 1, 6),
        '19',
        SUBSTRING(date_of_birth, 7, 2)
    ),
    '%m-%d-%Y'
)
WHERE TRIM(date_of_birth)
REGEXP '^[0-9]{2}-[0-9]{2}-(2[7-9]|[3-6][0-9])$';
SELECT
    patient_id,
    date_of_birth,
    DATE_FORMAT(dob_clean, '%d-%m-%Y') AS cleaned_dob
FROM patients
WHERE dob_clean > CURDATE();
SELECT *
FROM patients
WHERE patient_id IN ('383', '583', '829', '923');
UPDATE patients
SET dob_clean = NULL
WHERE patient_id IN ('383', '583', '829', '923');
SELECT COUNT(*) AS future_dob_count
FROM patients
WHERE dob_clean > CURDATE();
SELECT DISTINCT phone
FROM patients
ORDER BY phone;
ALTER TABLE patients
ADD COLUMN phone_clean VARCHAR(30);
UPDATE patients
SET phone_clean = REGEXP_REPLACE(
    TRIM(phone),
    '[^0-9+]',
    ''
)
WHERE phone IS NOT NULL
AND TRIM(phone) <> '';
SELECT
    patient_id,
    phone AS original_phone,
    phone_clean AS cleaned_phone
FROM patients;
UPDATE patients
SET phone_clean = NULL
WHERE phone IS NULL
   OR TRIM(phone) = ''
   OR LOWER(TRIM(phone)) IN ('n/a', 'unknown');
   SELECT
    COUNT(*) AS missing_phone_count
FROM patients
WHERE phone_clean IS NULL;
SELECT
    phone,
    COUNT(*) AS patient_count
FROM patients
WHERE phone_clean IS NULL
GROUP BY phone;
SELECT
    patient_id,
    phone,
    phone_clean,
    LENGTH(REPLACE(phone_clean, '+', '')) AS digit_count
FROM patients
WHERE phone_clean IS NOT NULL
  AND LENGTH(REPLACE(phone_clean, '+', '')) NOT IN (10, 11);
  SELECT
    patient_id,
    phone AS original_phone,
    phone_clean AS cleaned_phone
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED);
SELECT DISTINCT email
FROM patients
ORDER BY email;
ALTER TABLE patients
ADD COLUMN email_clean VARCHAR(150);
SET SQL_SAFE_UPDATES = 0;
UPDATE patients
SET email_clean = LOWER(
    REPLACE(
        REPLACE(TRIM(email), ' at ', '@'),
        ',', '.'
    )
)
WHERE email IS NOT NULL
  AND TRIM(email) <> '';
  SELECT
    patient_id,
    email AS original_email,
    email_clean AS cleaned_email
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED)
LIMIT 50;
UPDATE patients
SET email_clean = NULL
WHERE email IS NULL
   OR TRIM(email) = '';
   SELECT COUNT(*) AS missing_email_count
FROM patients
WHERE email_clean IS NULL;
SELECT
    patient_id,
    email AS original_email,
    email_clean
FROM patients
WHERE email_clean LIKE '%gmial.com%';
UPDATE patients
SET email_clean = REPLACE(
    email_clean,
    '@gmial.com',
    '@gmail.com'
)
WHERE email_clean LIKE '%@gmial.com';
SELECT COUNT(*) AS remaining_gmial_emails
FROM patients
WHERE email_clean LIKE '%@gmial.com';
SELECT
    patient_id,
    email,
    email_clean
FROM patients
WHERE email_clean IS NOT NULL
AND email_clean NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$';
SELECT
    email_clean,
    COUNT(*) AS occurrences
FROM patients
WHERE email_clean IS NOT NULL
GROUP BY email_clean
HAVING COUNT(*) > 1;
SELECT
    patient_id,
    full_name,
    email_clean
FROM patients
WHERE email_clean IN (
    SELECT email_clean
    FROM patients
    WHERE email_clean IS NOT NULL
    GROUP BY email_clean
    HAVING COUNT(*) > 1
)
ORDER BY email_clean, patient_id;
SELECT *
FROM patients
WHERE patient_id IN (
    '1012', '374',
    '1004', '117',
    '1003', '697',
    '1007', '845',
    '1011', '454',
    '1013', '808',
    '1015', '713',
    '1005', '681',
    '1006', '219',
    '474', '521',
    '1001', '375',
    '1002', '14'
)
ORDER BY full_name, patient_id;
SELECT
    p.patient_id,
    p.full_name,
    COUNT(a.admission_id) AS total_admissions
FROM patients p
LEFT JOIN admissions a
    ON p.patient_id = a.patient_id
WHERE p.patient_id IN (
    '1012', '374',
    '1004', '117',
    '1003', '697',
    '1007', '845',
    '1011', '454',
    '1013', '808',
    '1015', '713',
    '1005', '681',
    '1006', '219',
    '1001', '375',
    '1002', '14'
)
GROUP BY p.patient_id, p.full_name
ORDER BY p.full_name, p.patient_id;
CREATE TABLE patients_backup AS
SELECT * FROM patients;
SELECT COUNT(*) AS backup_patient_count
FROM patients_backup;
DELETE FROM patients
WHERE patient_id IN (
    '1012',
    '1004',
    '1003',
    '1007',
    '1011',
    '1013',
    '1015',
    '1005',
    '1006',
    '1001',
    '1002'
);
SELECT COUNT(*) AS total_patients
FROM patients;
SELECT
    COUNT(*) AS total_records,
    SUM(address IS NULL OR TRIM(address) = '') AS missing_addresses,
    SUM(address <> TRIM(address)) AS addresses_with_extra_spaces
FROM patients;
SELECT
    insurance_provider,
    COUNT(*) AS total_patients
FROM patients
GROUP BY insurance_provider
ORDER BY insurance_provider;
UPDATE patients
SET insurance_provider = NULL
WHERE insurance_provider IS NULL
   OR TRIM(insurance_provider) = ''
   OR LOWER(TRIM(insurance_provider)) IN ('n/a', 'none');
   UPDATE patients
SET insurance_provider = 'Aetna'
WHERE LOWER(TRIM(insurance_provider))
IN ('aetna', 'aetna inc.', 'aetnaa');
UPDATE patients
SET insurance_provider = 'Blue Cross'
WHERE LOWER(TRIM(insurance_provider))
IN ('blue cross', 'blue-cross', 'bluecross');
UPDATE patients
SET insurance_provider = 'Cigna'
WHERE LOWER(TRIM(insurance_provider))
IN ('cigna', 'cigna health');
UPDATE patients
SET insurance_provider = 'Medicare'
WHERE LOWER(TRIM(insurance_provider))
IN ('medicare', 'medi-care');
UPDATE patients
SET insurance_provider = 'Medicaid'
WHERE LOWER(TRIM(insurance_provider)) = 'medicaid';
UPDATE patients
SET insurance_provider = 'Self-Pay'
WHERE LOWER(TRIM(insurance_provider))
IN ('self pay', 'self-pay');
UPDATE patients
SET insurance_provider = 'UnitedHealth'
WHERE LOWER(TRIM(insurance_provider))
IN ('uhc', 'united health', 'unitedhealth');
SELECT
    insurance_provider,
    COUNT(*) AS total_patients
FROM patients
GROUP BY insurance_provider
ORDER BY insurance_provider;
SELECT
    COUNT(*) AS total_patients,
    SUM(full_name IS NULL OR TRIM(full_name) = '') AS missing_names,
    SUM(gender IS NULL) AS missing_gender,
    SUM(dob_clean IS NULL) AS missing_dob,
    SUM(phone_clean IS NULL) AS missing_phone,
    SUM(email_clean IS NULL) AS missing_email,
    SUM(address IS NULL OR TRIM(address) = '') AS missing_address,
    SUM(insurance_provider IS NULL) AS missing_insurance
FROM patients;
SELECT
    COUNT(*) AS total_patients,
    SUM(full_name IS NULL OR TRIM(full_name) = '') AS missing_names,
    SUM(full_name <> TRIM(full_name)) AS names_with_extra_spaces
FROM patients;
SELECT patient_id, full_name
FROM patients
WHERE full_name <> CONCAT(
    UPPER(LEFT(full_name, 1)),
    LOWER(SUBSTRING(full_name, 2))
);
SELECT
    patient_id,
    date_of_birth,
    dob_clean
FROM patients
WHERE dob_clean IS NULL;
SELECT *
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED);
SELECT
    gender,
    COUNT(*) AS total
FROM patients
GROUP BY gender;
SELECT
    MIN(CONCAT('[', gender, ']')) AS gender_value,
    HEX(gender) AS actual_value,
    COUNT(*) AS total
FROM patients
GROUP BY HEX(gender);
UPDATE patients
SET gender = CASE
    WHEN LOWER(TRIM(gender)) = 'male' THEN 'Male'
    WHEN LOWER(TRIM(gender)) = 'female' THEN 'Female'
END
WHERE LOWER(TRIM(gender)) IN ('male', 'female');
SELECT gender, COUNT(*) AS total
FROM patients
GROUP BY gender;
SELECT *
FROM admissions
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT COUNT(*) AS total_admissions
FROM admissions;
SELECT
    COUNT(*) AS total_records,
    SUM(admission_id IS NULL OR TRIM(admission_id) = '') AS missing_admission_id,
    SUM(patient_id IS NULL OR TRIM(patient_id) = '') AS missing_patient_id,
    SUM(admission_date IS NULL OR TRIM(admission_date) = '') AS missing_admission_date,
    SUM(discharge_date IS NULL OR TRIM(discharge_date) = '') AS missing_discharge_date,
    SUM(department IS NULL OR TRIM(department) = '') AS missing_department,
    SUM(attending_doctor_id IS NULL OR TRIM(attending_doctor_id) = '') AS missing_doctor_id
FROM admissions;
SELECT
    admission_id,
    patient_id,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_date IS NULL
   OR TRIM(admission_date) = ''
   OR discharge_date IS NULL
   OR TRIM(discharge_date) = ''
ORDER BY CAST(admission_id AS UNSIGNED);
ALTER TABLE admissions
ADD COLUMN admission_date_clean DATE,
ADD COLUMN discharge_date_clean DATE;
SELECT
    admission_date,
    COUNT(*) AS total
FROM admissions
WHERE admission_date IS NOT NULL
  AND TRIM(admission_date) <> ''
GROUP BY admission_date
ORDER BY admission_date;
SELECT
    admission_id,
    admission_date
FROM admissions
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
AND CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) BETWEEN 1 AND 12
AND CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
ORDER BY admission_id;
SELECT
    CASE
        WHEN CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) > 12
            THEN 'DD-MM-YYYY'
        WHEN CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) > 12
            THEN 'MM-DD-YYYY'
    END AS date_format,
    COUNT(*) AS total
FROM admissions
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
AND (
    CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) > 12
    OR CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) > 12
)
GROUP BY date_format;
SELECT
    admission_id,
    admission_date
FROM admissions
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
AND CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) > 12
ORDER BY admission_id;
UPDATE admissions
SET admission_date_clean =
    STR_TO_DATE(TRIM(admission_date), '%d-%m-%Y')
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
AND CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) > 12;
SELECT
    admission_id,
    admission_date,
    admission_date_clean
FROM admissions
WHERE admission_date_clean IS NOT NULL
ORDER BY admission_id;
SELECT
    admission_id,
    admission_date
FROM admissions
WHERE admission_date IS NOT NULL
  AND TRIM(admission_date) <> ''
  AND admission_date_clean IS NULL
ORDER BY CAST(admission_id AS UNSIGNED);
UPDATE admissions
SET admission_date_clean =
    STR_TO_DATE(TRIM(admission_date), '%d-%b-%y')
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$';
UPDATE admissions
SET admission_date_clean =
    STR_TO_DATE(TRIM(admission_date), '%M %d, %Y')
WHERE TRIM(admission_date)
REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$';
UPDATE admissions
SET admission_date_clean =
    STR_TO_DATE(TRIM(admission_date), '%m/%d/%Y')
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';
UPDATE admissions
SET admission_date_clean =
    STR_TO_DATE(TRIM(admission_date), '%m-%d-%y')
WHERE TRIM(admission_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{2}$';
SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_date_clean IS NOT NULL
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT
    admission_id,
    admission_date,
    admission_date_clean,
    discharge_date
FROM admissions
WHERE admission_date_clean IS NOT NULL
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_date_clean IS NULL
  AND admission_date IS NOT NULL
  AND TRIM(admission_date) REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
  AND CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) BETWEEN 1 AND 12
  AND CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
ORDER BY CAST(admission_id AS UNSIGNED);
UPDATE admissions
SET admission_date_clean = CASE
    WHEN admission_id = '4' THEN '2025-02-05'
    WHEN admission_id = '10' THEN '2023-01-09'
    WHEN admission_id = '11' THEN '2023-01-09'
    WHEN admission_id = '19' THEN '2023-04-04'
    WHEN admission_id = '28' THEN '2025-08-12'
END
WHERE admission_id IN ('4', '10', '11', '19', '28');
SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_date_clean IS NULL
  AND admission_date IS NOT NULL
  AND TRIM(admission_date) REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
  AND CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) BETWEEN 1 AND 12
  AND CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
ORDER BY CAST(admission_id AS UNSIGNED);
UPDATE admissions
SET admission_date_clean = CASE
    WHEN admission_id = '22' THEN '2025-11-02'
    WHEN admission_id = '27' THEN '2025-02-02'
    WHEN admission_id = '40' THEN '2026-03-06'
    WHEN admission_id = '43' THEN '2026-05-01'
    WHEN admission_id = '49' THEN '2025-06-09'
    WHEN admission_id = '55' THEN '2023-11-07'
    WHEN admission_id = '59' THEN '2024-01-05'
END
WHERE admission_id IN ('22', '27', '40', '43', '49', '55', '59');
SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_date_clean IS NULL
  AND admission_date IS NOT NULL
  AND TRIM(admission_date) REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
  AND CAST(SUBSTRING(admission_date, 1, 2) AS UNSIGNED) BETWEEN 1 AND 12
  AND CAST(SUBSTRING(admission_date, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
ORDER BY CAST(admission_id AS UNSIGNED);
UPDATE admissions
SET admission_date_clean = CASE
    WHEN admission_id = '30' THEN '2025-02-03'
    WHEN admission_id = '39' THEN '2023-02-05'
    WHEN admission_id = '61' THEN '2026-02-02'
    WHEN admission_id = '62' THEN '2024-01-04'
    WHEN admission_id = '63' THEN '2025-01-02'
    WHEN admission_id = '70' THEN '2024-12-01'
    WHEN admission_id = '79' THEN '2023-02-12'
    WHEN admission_id = '83' THEN '2026-03-06'
    WHEN admission_id = '85' THEN '2025-08-11'
    WHEN admission_id = '89' THEN '2026-04-01'
    WHEN admission_id = '103' THEN '2023-11-08'
END
WHERE admission_id IN (
    '30','39','61','62','63','70',
    '79','83','85','89','103'
);
SELECT *
FROM admissions
WHERE admission_id IN ('45', '88');
SELECT
    COUNT(*) AS total_records,
    SUM(admission_date_clean IS NOT NULL) AS converted_dates,
    SUM(admission_date_clean IS NULL) AS unconverted_dates
FROM admissions;
SELECT
    admission_id,
    admission_date
FROM admissions
WHERE admission_date_clean IS NULL
  AND admission_date IS NOT NULL
  AND TRIM(admission_date) <> ''
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_id IN (
    '45', '88', '118', '126',
    '130', '133', '134', '136'
)
ORDER BY CAST(admission_id AS UNSIGNED);
UPDATE admissions
SET admission_date_clean = CASE
    WHEN admission_id = '88' THEN '2025-07-08'
    WHEN admission_id = '126' THEN '2026-02-12'
    WHEN admission_id = '133' THEN '2026-01-08'
END
WHERE admission_id IN ('88', '126', '133');
SELECT
    admission_id,
    admission_date,
    admission_date_clean
FROM admissions
WHERE admission_date_clean IS NULL
  AND admission_date IS NOT NULL
  AND TRIM(admission_date) <> ''
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT
    COUNT(*) AS total_records,
    COUNT(admission_date) AS original_admission_dates,
    COUNT(admission_date_clean) AS cleaned_admission_dates,
    COUNT(discharge_date) AS original_discharge_dates,
    COUNT(discharge_date_clean) AS cleaned_discharge_dates
FROM admissions;
SELECT
    discharge_date,
    COUNT(*) AS occurrences
FROM admissions
WHERE discharge_date IS NOT NULL
  AND TRIM(discharge_date) <> ''
GROUP BY discharge_date
ORDER BY discharge_date
LIMIT 30;
UPDATE admissions
SET discharge_date_clean =
    STR_TO_DATE(TRIM(discharge_date), '%d-%m-%Y')
WHERE TRIM(discharge_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
AND CAST(SUBSTRING(discharge_date, 1, 2) AS UNSIGNED) <= 31
AND CAST(SUBSTRING(discharge_date, 4, 2) AS UNSIGNED) <= 12
AND CAST(SUBSTRING(discharge_date, 1, 2) AS UNSIGNED) > 0
AND CAST(SUBSTRING(discharge_date, 4, 2) AS UNSIGNED) > 0;
UPDATE admissions
SET discharge_date_clean =
    STR_TO_DATE(TRIM(discharge_date), '%m-%d-%y')
WHERE TRIM(discharge_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{2}$';
UPDATE admissions
SET discharge_date_clean =
    STR_TO_DATE(TRIM(discharge_date), '%d-%b-%y')
WHERE TRIM(discharge_date)
REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$';
UPDATE admissions
SET discharge_date_clean =
    STR_TO_DATE(TRIM(discharge_date), '%M %d, %Y')
WHERE TRIM(discharge_date)
REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$';
UPDATE admissions
SET discharge_date_clean =
    STR_TO_DATE(TRIM(discharge_date), '%m/%d/%Y')
WHERE TRIM(discharge_date)
REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';
SELECT
    admission_id,
    discharge_date,
    discharge_date_clean
FROM admissions
WHERE discharge_date_clean IS NULL
  AND discharge_date IS NOT NULL
  AND TRIM(discharge_date) <> ''
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT
    COUNT(*) AS total_records,
    COUNT(discharge_date_clean) AS converted_discharge_dates,
    SUM(discharge_date_clean IS NULL) AS missing_discharge_dates
FROM admissions;
SELECT
    department,
    COUNT(*) AS total
FROM admissions
GROUP BY department
ORDER BY department;
UPDATE admissions
SET department = CASE
    WHEN LOWER(TRIM(department)) IN
        ('cardio', 'cardiolgy', 'cardiology')
        THEN 'Cardiology'

    WHEN LOWER(TRIM(department)) IN
        ('emergancy', 'emergency', 'er')
        THEN 'Emergency'

    WHEN LOWER(TRIM(department)) IN
        ('gen surg', 'general surgery', 'generalsurgery')
        THEN 'General Surgery'

    WHEN LOWER(TRIM(department)) IN
        ('neuro', 'neurology', 'nuerology')
        THEN 'Neurology'

    WHEN LOWER(TRIM(department)) IN
        ('onco', 'oncology', 'oncologyy')
        THEN 'Oncology'

    WHEN LOWER(TRIM(department)) IN
        ('ortho', 'orthopaedics', 'orthopedics')
        THEN 'Orthopedics'

    WHEN LOWER(TRIM(department)) IN
        ('paediatrics', 'pediatrics', 'peds')
        THEN 'Pediatrics'

    ELSE department
END;
SELECT
    department,
    COUNT(*) AS total
FROM admissions
GROUP BY department
ORDER BY department;
SELECT
    COUNT(*) AS total_records,
    SUM(attending_doctor_id IS NULL OR TRIM(attending_doctor_id) = '') AS missing_doctor_ids,
    COUNT(DISTINCT attending_doctor_id) AS unique_doctors
FROM admissions;
SELECT
    COUNT(*) AS unmatched_admissions
FROM admissions a
LEFT JOIN patients p
    ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL;
SELECT
    admission_id,
    COUNT(*) AS occurrences
FROM admissions
GROUP BY admission_id
HAVING COUNT(*) > 1;
SELECT
    COUNT(*) AS total_records,
    SUM(diagnosis_id IS NULL OR TRIM(diagnosis_id) = '') AS missing_diagnosis_id,
    SUM(admission_id IS NULL OR TRIM(admission_id) = '') AS missing_admission_id,
    SUM(icd_code IS NULL OR TRIM(icd_code) = '') AS missing_icd_code,
    SUM(diagnosis_description IS NULL OR TRIM(diagnosis_description) = '') AS missing_description,
    SUM(severity IS NULL OR TRIM(severity) = '') AS missing_severity
FROM diagnoses;
SELECT
    severity,
    COUNT(*) AS total
FROM diagnoses
GROUP BY severity
ORDER BY severity;
UPDATE diagnoses
SET severity = CASE
    WHEN LOWER(TRIM(severity)) = 'mild' THEN 'Mild'
    WHEN LOWER(TRIM(severity)) = 'moderate' THEN 'Moderate'
    WHEN LOWER(TRIM(severity)) = 'severe' THEN 'Severe'
    WHEN LOWER(TRIM(severity)) = 'critical' THEN 'Critical'
    ELSE NULL
END
WHERE severity IS NOT NULL
  AND TRIM(severity) <> '';
  SELECT
    icd_code,
    COUNT(*) AS total
FROM diagnoses
GROUP BY icd_code
ORDER BY icd_code
LIMIT 30;
UPDATE diagnoses
SET icd_code = UPPER(
    TRIM(
        REPLACE(
            REGEXP_REPLACE(
                REPLACE(
                    icd_code,
                    CONVERT(0xC2A0 USING utf8mb4),
                    ' '
                ),
                '[[:space:]]*,[[:space:]]*',
                ', '
            ),
            'E11-9',
            'E11.9'
        )
    )
);
SELECT
    icd_code,
    COUNT(*) AS total
FROM diagnoses
GROUP BY icd_code
ORDER BY icd_code
LIMIT 30;
CREATE TABLE diagnoses_backup AS
SELECT * FROM diagnoses;
UPDATE diagnoses
SET icd_code =
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(icd_code,
        'C50-911', 'C50.911'),
        'C50911', 'C50.911'),
        'F329', 'F32.9'),
        'N390', 'N39.0'),
        'K21-9', 'K21.9'),
        'M54-5', 'M54.5'),
        'S72001A', 'S72.001A');
        SELECT
    icd_code,
    COUNT(*) AS total
FROM diagnoses
GROUP BY icd_code
ORDER BY icd_code
LIMIT 30;
SELECT DISTINCT icd_code
FROM diagnoses
WHERE icd_code LIKE '%-%'
ORDER BY icd_code;
UPDATE diagnoses
SET icd_code =
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(
    REPLACE(icd_code,
        'N39-0', 'N39.0'),
        'F32-9', 'F32.9'),
        'J45-909', 'J45.909'),
        'S72-001A', 'S72.001A'),
        'E119', 'E11.9'),
        'M545', 'M54.5'),
        'E11-9', 'E11.9');
        SELECT DISTINCT icd_code
FROM diagnoses
WHERE icd_code LIKE '%-%'
   OR icd_code REGEXP '(^|, )[A-Z][0-9]{3,}'
ORDER BY icd_code;
UPDATE diagnoses
SET icd_code =
    REPLACE(
        REPLACE(icd_code, 'J45909', 'J45.909'),
        'K219', 'K21.9'
    );
    SELECT
    diagnosis_description,
    COUNT(*) AS total
FROM diagnoses
GROUP BY diagnosis_description
ORDER BY diagnosis_description
LIMIT 30;
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT diagnosis_description) AS unique_descriptions
FROM diagnoses;
SELECT
    COUNT(*) AS descriptions_with_extra_spaces
FROM diagnoses
WHERE diagnosis_description <> TRIM(diagnosis_description);
SELECT
    charge_type,
    COUNT(*) AS total
FROM billing
GROUP BY charge_type
ORDER BY charge_type;
UPDATE billing
SET charge_type = CASE
    WHEN LOWER(TRIM(charge_type)) = 'consultation' THEN 'Consultation'
    WHEN LOWER(TRIM(charge_type)) = 'imaging' THEN 'Imaging'
    WHEN LOWER(TRIM(charge_type)) = 'lab test' THEN 'Lab Test'
    WHEN LOWER(TRIM(charge_type)) = 'medication' THEN 'Medication'
    WHEN LOWER(TRIM(charge_type)) = 'room' THEN 'Room'
    WHEN LOWER(TRIM(charge_type)) = 'surgery' THEN 'Surgery'
    ELSE NULL
END;
SELECT
    payment_status,
    COUNT(*) AS total
FROM billing
GROUP BY payment_status
ORDER BY payment_status;
UPDATE billing
SET payment_status = CASE
    WHEN LOWER(TRIM(payment_status)) = 'paid' THEN 'Paid'
    WHEN LOWER(TRIM(payment_status)) = 'pending' THEN 'Pending'
    WHEN LOWER(TRIM(payment_status)) = 'unpaid' THEN 'Unpaid'
    WHEN LOWER(TRIM(payment_status)) = 'overdue' THEN 'Overdue'
END;
ALTER TABLE billing
ADD COLUMN amount_clean DECIMAL(12,2);
SELECT
    amount,
    COUNT(*) AS total
FROM billing
GROUP BY amount
ORDER BY amount
LIMIT 30;
SELECT amount
FROM billing
WHERE amount IS NOT NULL
  AND TRIM(amount) <> ''
  AND TRIM(amount) NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
LIMIT 30;
UPDATE billing
SET amount_clean = CAST(
    REPLACE(
        REPLACE(
            REPLACE(
                UPPER(TRIM(amount)),
                'USD', ''
            ),
            '$', ''
        ),
        ',', ''
    ) AS DECIMAL(12,2)
)
WHERE amount IS NOT NULL
  AND TRIM(amount) <> '';
  SELECT
    COUNT(*) AS total_records,
    COUNT(amount_clean) AS converted_amounts,
    SUM(amount_clean IS NULL AND amount IS NOT NULL AND TRIM(amount) <> '') AS not_converted
FROM billing;
SHOW COLUMNS FROM billing;
ALTER TABLE billing
ADD COLUMN amount_clean DECIMAL(12,2);
UPDATE billing
SET amount_clean = CAST(
    REPLACE(
        REPLACE(
            REPLACE(UPPER(TRIM(amount)), 'USD', ''),
            '$', ''
        ),
        ',', ''
    ) AS DECIMAL(12,2)
)
WHERE amount IS NOT NULL
  AND TRIM(amount) <> '';
  SELECT
    COUNT(*) AS total_records,
    COUNT(amount_clean) AS converted_amounts,
    SUM(amount_clean IS NULL AND amount IS NOT NULL AND TRIM(amount) <> '') AS not_converted
FROM billing;
SELECT
    COUNT(*) AS negative_amounts
FROM billing
WHERE amount_clean < 0;
SELECT
    billing_id,
    admission_id,
    amount,
    amount_clean,
    payment_status
FROM billing
WHERE amount_clean < 0
LIMIT 20;
ALTER TABLE billing
ADD COLUMN payment_date_clean DATE;
SELECT
    payment_date,
    COUNT(*) AS total
FROM billing
GROUP BY payment_date
ORDER BY payment_date
LIMIT 30;
UPDATE billing
SET payment_date_clean = STR_TO_DATE(
    TRIM(payment_date), '%m-%d-%y'
)
WHERE TRIM(payment_date)
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{2}$';
SELECT DISTINCT payment_date
FROM billing
WHERE payment_date IS NOT NULL
  AND TRIM(payment_date) <> ''
  AND payment_date_clean IS NULL
LIMIT 30;
UPDATE billing
SET payment_date_clean = CASE
    WHEN payment_date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(TRIM(payment_date), '%Y-%m-%d')

    WHEN payment_date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        THEN STR_TO_DATE(TRIM(payment_date), '%m/%d/%Y')

    WHEN payment_date REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{4}$'
        THEN STR_TO_DATE(TRIM(payment_date), '%d-%b-%Y')

    WHEN payment_date REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$'
        THEN STR_TO_DATE(TRIM(payment_date), '%M %d, %Y')
END
WHERE payment_date_clean IS NULL
  AND payment_date IS NOT NULL
  AND TRIM(payment_date) <> '';
  SELECT
    COUNT(*) AS total_records,
    COUNT(payment_date_clean) AS converted_dates,
    SUM(
        payment_date_clean IS NULL
        AND payment_date IS NOT NULL
        AND TRIM(payment_date) <> ''
    ) AS not_converted
FROM billing;
SELECT COUNT(*) AS unmatched_billing_records
FROM billing b
LEFT JOIN admissions a
    ON b.admission_id = a.admission_id
WHERE a.admission_id IS NULL;
SELECT
    billing_id,
    COUNT(*) AS total
FROM billing
GROUP BY billing_id
HAVING COUNT(*) > 1;
SELECT COUNT(*) AS missing_billing_ids
FROM billing
WHERE billing_id IS NULL
   OR TRIM(billing_id) = '';
   SELECT 'patients' AS table_name, COUNT(*) AS total_rows FROM patients
UNION ALL
SELECT 'admissions', COUNT(*) FROM admissions
UNION ALL
SELECT 'diagnoses', COUNT(*) FROM diagnoses
UNION ALL
SELECT 'billing', COUNT(*) FROM billing;
SELECT *
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED);
SELECT
    patient_id,
    full_name,
    gender,
    dob_clean,
    phone_clean,
    email_clean,
    address,
    insurance_provider
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED);
SELECT
    admission_id,
    patient_id,
    admission_date,
    admission_date_clean,
    discharge_date,
    discharge_date_clean,
    department,
    attending_doctor_id
FROM admissions
ORDER BY CAST(admission_id AS UNSIGNED);
SELECT *
FROM diagnoses
ORDER BY CAST(diagnosis_id AS UNSIGNED);
UPDATE diagnoses
SET severity = NULL
WHERE TRIM(severity) = '';
SELECT *
FROM billing
ORDER BY CAST(billing_id AS UNSIGNED);
SELECT COUNT(*) AS missing_charge_types
FROM billing
WHERE charge_type IS NULL
   OR TRIM(charge_type) = '';
   UPDATE billing
SET charge_type = NULL
WHERE TRIM(charge_type) = '';

-- Checking the current data types of all columns

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'healthcare_analysis'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Finalizing cleaned columns in Patients table

ALTER TABLE patients
    CHANGE COLUMN date_of_birth date_of_birth_raw VARCHAR(50),
    CHANGE COLUMN dob_clean date_of_birth DATE,
    CHANGE COLUMN phone phone_raw VARCHAR(30),
    CHANGE COLUMN phone_clean phone VARCHAR(30),
    CHANGE COLUMN email email_raw VARCHAR(150),
    CHANGE COLUMN email_clean email VARCHAR(150);
SELECT *
FROM patients
ORDER BY CAST(patient_id AS UNSIGNED);

-- Finalizing cleaned date columns in Admissions

ALTER TABLE admissions
    CHANGE COLUMN admission_date admission_date_raw VARCHAR(50),
    CHANGE COLUMN admission_date_clean admission_date DATE,
    CHANGE COLUMN discharge_date discharge_date_raw VARCHAR(50),
    CHANGE COLUMN discharge_date_clean discharge_date DATE;
    SELECT *FROM admissions;
SELECT
    admission_id,
    admission_date_raw,
    admission_date
FROM admissions
WHERE admission_date_raw IS NOT NULL
  AND TRIM(admission_date_raw) <> ''
  AND admission_date IS NULL
ORDER BY CAST(admission_id AS UNSIGNED);

SELECT COUNT(*) AS identifiable_dates
FROM admissions
WHERE admission_date IS NULL
  AND admission_date_raw REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
  AND CAST(SUBSTRING(admission_date_raw, 1, 2) AS UNSIGNED) > 12;
  select* from admissions;

UPDATE admissions
SET admission_date = STR_TO_DATE(
    TRIM(admission_date_raw),
    '%m-%d-%Y'
)
WHERE admission_date IS NULL
  AND TRIM(admission_date_raw)
      REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$';
      SELECT
    COUNT(*) AS total_records,
    COUNT(admission_date) AS converted_dates,
    SUM(admission_date IS NULL) AS remaining_null_dates
FROM admissions;

SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE discharge_date < admission_date;
SELECT
    admission_id,
    admission_date_raw,
    discharge_date_raw,
    admission_date,
    discharge_date
FROM admissions
WHERE admission_id IN (
    '1001','1016','1020','1024','1026','1035',
    '1040','1048','1054','1064','1067','1071','1073'
)
ORDER BY CAST(admission_id AS UNSIGNED);

UPDATE admissions
SET discharge_date = STR_TO_DATE(discharge_date_raw, '%m-%d-%Y')
WHERE admission_id IN ('1024', '1026', '1040', '1054', '1064', '1067', '1071');
SELECT
    admission_id,
    admission_date,
    discharge_date
FROM admissions
WHERE discharge_date < admission_date;

SELECT
    CASE
        WHEN discharge_date_raw REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
            THEN 'MM-DD-YYYY / DD-MM-YYYY'
        WHEN discharge_date_raw REGEXP '^[0-9]{2}-[A-Za-z]{3}-[0-9]{2}$'
            THEN 'DD-MMM-YY'
        WHEN discharge_date_raw REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
            THEN 'MM/DD/YYYY'
        WHEN discharge_date_raw REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$'
            THEN 'Month DD, YYYY'
        ELSE 'Other format'
    END AS date_format,
    COUNT(*) AS total_records
FROM admissions
WHERE discharge_date < admission_date
GROUP BY date_format;

SELECT
    admission_id,
    admission_date,
    discharge_date_raw,
    discharge_date AS current_date,
    STR_TO_DATE(
        TRIM(discharge_date_raw),
        '%m-%d-%Y'
    ) AS possible_correct_date
FROM admissions
WHERE discharge_date < admission_date
  AND discharge_date_raw REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$';
  
SELECT
    COUNT(*) AS total_records
FROM admissions
WHERE discharge_date_raw
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$';
SELECT
    admission_id,
    admission_date,
    discharge_date_raw,
    discharge_date AS existing_discharge_date,
    STR_TO_DATE(
        TRIM(discharge_date_raw),
        '%m-%d-%Y'
    ) AS possible_correct_date
FROM admissions
WHERE discharge_date_raw
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
LIMIT 15;
-- Identifying date order using the first two numbers

SELECT
    CASE
        WHEN CAST(LEFT(discharge_date_raw, 2) AS UNSIGNED) > 12
            THEN 'DD-MM-YYYY'
        WHEN CAST(LEFT(discharge_date_raw, 2) AS UNSIGNED) <= 12
             AND CAST(SUBSTRING(discharge_date_raw, 4, 2) AS UNSIGNED) > 12
            THEN 'MM-DD-YYYY'
        ELSE 'Ambiguous - both possible'
    END AS date_type,
    COUNT(*) AS total_records
FROM admissions
WHERE discharge_date_raw
REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
GROUP BY date_type;
-- Finalizing Billing column names and data types

ALTER TABLE billing
    CHANGE COLUMN amount amount_raw VARCHAR(50),
    CHANGE COLUMN amount_clean amount DECIMAL(12,2),
    CHANGE COLUMN payment_date payment_date_raw VARCHAR(50),
    CHANGE COLUMN payment_date_clean payment_date DATE;
    -- Checking final data types of all main tables

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'healthcare_analysis'
  AND TABLE_NAME IN ('patients', 'admissions', 'diagnoses', 'billing')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Query 1: Count the number of admissions in each department

SELECT department,COUNT(*) AS total_admissions
FROM admissions GROUP BY department ORDER BY total_admissions DESC;