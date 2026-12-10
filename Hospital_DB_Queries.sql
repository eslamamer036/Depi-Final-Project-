use [hospital db]

/* ============================================================================
   PATIENTS QUERIES
============================================================================ */

-- 1 - Preview Patients Sample
SELECT TOP 15
    patient_id, first_name, last_name,
    TRY_CAST(dob AS DATE) AS DateOfBirth,
    TRY_CAST(age AS INT) AS Age,
    gender, ethnicity, insurance_type, marital_status,
    city, state,
    TRY_CAST(registration_date AS DATE) AS RegistrationDate
FROM dbo.patients;

-- 2 - Overall Patients KPIs
SELECT
    COUNT(*) AS TotalPatients,
    COUNT(DISTINCT gender) AS GenderCategories,
    COUNT(DISTINCT insurance_type) AS InsuranceTypes,
    CAST(AVG(TRY_CAST(age AS FLOAT)) AS DECIMAL(10,2)) AS AverageAge,
    MIN(TRY_CAST(age AS INT)) AS MinimumAge,
    MAX(TRY_CAST(age AS INT)) AS MaximumAge
FROM dbo.patients;

-- 3 - Patients by Gender
SELECT
    gender,
    COUNT(*) AS TotalPatients,
    CAST(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM dbo.patients), 0)
        AS DECIMAL(5,2)) AS PatientPercent
FROM dbo.patients
GROUP BY gender
ORDER BY TotalPatients DESC;

-- 4 - Patients by Insurance Type
SELECT
    insurance_type,
    COUNT(*) AS TotalPatients,
    CAST(AVG(TRY_CAST(age AS FLOAT)) AS DECIMAL(10,2)) AS AverageAge
FROM dbo.patients
GROUP BY insurance_type
ORDER BY TotalPatients DESC;

-- 5 - Patients by State and City
SELECT
    state, city,
    COUNT(*) AS TotalPatients
FROM dbo.patients
GROUP BY state, city
ORDER BY TotalPatients DESC;

-- 6 - CASE - Patient Age Group
SELECT
    patient_id,
    first_name + ' ' + last_name AS PatientName,
    TRY_CAST(age AS INT) AS Age,
    CASE
        WHEN TRY_CAST(age AS INT) < 18 THEN 'Under 18'
        WHEN TRY_CAST(age AS INT) BETWEEN 18 AND 35 THEN '18-35'
        WHEN TRY_CAST(age AS INT) BETWEEN 36 AND 55 THEN '36-55'
        WHEN TRY_CAST(age AS INT) BETWEEN 56 AND 75 THEN '56-75'
        WHEN TRY_CAST(age AS INT) > 75 THEN 'Over 75'
        ELSE 'Unknown'
    END AS AgeGroup
FROM dbo.patients
ORDER BY Age;

-- 7 - Subquery - Patients Older Than Average Age
SELECT
    patient_id,
    first_name,
    last_name,
    TRY_CAST(age AS INT) AS Age,
    insurance_type
FROM dbo.patients
WHERE TRY_CAST(age AS FLOAT) >
    (SELECT AVG(TRY_CAST(age AS FLOAT))
     FROM dbo.patients
     WHERE TRY_CAST(age AS FLOAT) IS NOT NULL)
ORDER BY Age DESC;

-- 8 - CTE - Patient Encounter Activity
WITH PatientEncounterCounts AS
(
    SELECT patient_id, COUNT(*) AS TotalEncounters
    FROM dbo.encounters
    GROUP BY patient_id
)
SELECT
    p.patient_id,
    p.first_name + ' ' + p.last_name AS PatientName,
    p.gender,
    TRY_CAST(p.age AS INT) AS Age,
    COALESCE(pec.TotalEncounters, 0) AS TotalEncounters
FROM dbo.patients p
LEFT JOIN PatientEncounterCounts pec
    ON p.patient_id = pec.patient_id
ORDER BY TotalEncounters DESC;

-- 9 - View - Patient Analytics
CREATE OR ALTER VIEW dbo.vw_PatientAnalytics AS
SELECT
    patient_id AS PatientID,
    first_name + ' ' + last_name AS PatientName,
    TRY_CAST(dob AS DATE) AS DateOfBirth,
    TRY_CAST(age AS INT) AS Age,
    gender AS Gender,
    ethnicity AS Ethnicity,
    insurance_type AS InsuranceType,
    marital_status AS MaritalStatus,
    city AS City,
    state AS State,
    TRY_CAST(registration_date AS DATE) AS RegistrationDate
FROM dbo.patients;
GO

SELECT TOP 15 * FROM dbo.vw_PatientAnalytics;
GO

-- 10 - Stored Procedure - Patients by Insurance Type
CREATE OR ALTER PROCEDURE dbo.usp_PatientsByInsurance
    @InsuranceType NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        patient_id,
        first_name + ' ' + last_name AS PatientName,
        TRY_CAST(age AS INT) AS Age,
        gender,
        city,
        state
    FROM dbo.patients
    WHERE insurance_type = @InsuranceType
    ORDER BY Age DESC;
END;
GO

EXEC dbo.usp_PatientsByInsurance @InsuranceType = 'Medicare';
GO


/* ============================================================================
   PROVIDERS QUERIES
============================================================================ */

-- 1 - Preview Providers Sample
SELECT TOP 15
    provider_id, name, department, specialty,
    npi, inhouse, location,
    TRY_CAST(years_experience AS INT) AS YearsExperience
FROM dbo.providers;

-- 2 - Overall Providers KPIs
SELECT
    COUNT(*) AS TotalProviders,
    COUNT(DISTINCT department) AS TotalDepartments,
    COUNT(DISTINCT specialty) AS TotalSpecialties,
    CAST(AVG(TRY_CAST(years_experience AS FLOAT)) AS DECIMAL(10,2)) AS AvgYearsExperience
FROM dbo.providers;

-- 3 - Providers by Department
SELECT
    department,
    COUNT(*) AS TotalProviders,
    COUNT(DISTINCT specialty) AS TotalSpecialties,
    CAST(AVG(TRY_CAST(years_experience AS FLOAT)) AS DECIMAL(10,2)) AS AvgExperience
FROM dbo.providers
GROUP BY department
ORDER BY TotalProviders DESC;

-- 4 - Providers by Specialty
SELECT
    specialty,
    COUNT(*) AS TotalProviders,
    CAST(AVG(TRY_CAST(years_experience AS FLOAT)) AS DECIMAL(10,2)) AS AvgExperience
FROM dbo.providers
GROUP BY specialty
ORDER BY TotalProviders DESC;

-- 5 - Providers by In-house Status
SELECT
    inhouse,
    COUNT(*) AS TotalProviders
FROM dbo.providers
GROUP BY inhouse
ORDER BY TotalProviders DESC;

-- 6 - CASE - Provider Experience Level
SELECT
    provider_id,
    name,
    department,
    specialty,
    TRY_CAST(years_experience AS INT) AS YearsExperience,
    CASE
        WHEN TRY_CAST(years_experience AS INT) >= 15 THEN 'Senior'
        WHEN TRY_CAST(years_experience AS INT) >= 7 THEN 'Mid-Level'
        WHEN TRY_CAST(years_experience AS INT) >= 0 THEN 'Junior'
        ELSE 'Unknown'
    END AS ExperienceLevel
FROM dbo.providers
ORDER BY YearsExperience DESC;

-- 7 - Subquery - Providers with Above Average Experience
SELECT
    provider_id, name, department, specialty,
    TRY_CAST(years_experience AS INT) AS YearsExperience
FROM dbo.providers
WHERE TRY_CAST(years_experience AS FLOAT) >
    (SELECT AVG(TRY_CAST(years_experience AS FLOAT))
     FROM dbo.providers
     WHERE TRY_CAST(years_experience AS FLOAT) IS NOT NULL)
ORDER BY YearsExperience DESC;

-- 8 - CTE - Provider Encounter Workload
WITH ProviderWorkload AS
(
    SELECT provider_id, COUNT(*) AS TotalEncounters
    FROM dbo.encounters
    GROUP BY provider_id
)
SELECT
    pr.provider_id,
    pr.name,
    pr.department,
    pr.specialty,
    COALESCE(pw.TotalEncounters, 0) AS TotalEncounters
FROM dbo.providers pr
LEFT JOIN ProviderWorkload pw ON pr.provider_id = pw.provider_id
ORDER BY TotalEncounters DESC;

-- 9 - View - Provider Analytics
CREATE OR ALTER VIEW dbo.vw_ProviderAnalytics AS
SELECT
    pr.provider_id AS ProviderID,
    pr.name AS ProviderName,
    pr.department AS Department,
    pr.specialty AS Specialty,
    pr.npi AS NPI,
    pr.inhouse AS InHouse,
    pr.location AS Location,
    TRY_CAST(pr.years_experience AS INT) AS YearsExperience,
    COUNT(e.encounter_id) AS TotalEncounters
FROM dbo.providers pr
LEFT JOIN dbo.encounters e ON pr.provider_id = e.provider_id
GROUP BY
    pr.provider_id, pr.name, pr.department, pr.specialty,
    pr.npi, pr.inhouse, pr.location, pr.years_experience;
GO

SELECT TOP 15 * FROM dbo.vw_ProviderAnalytics ORDER BY TotalEncounters DESC;
GO

-- 10 - Stored Procedure - Providers by Specialty
CREATE OR ALTER PROCEDURE dbo.usp_ProvidersBySpecialty
    @Specialty NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        provider_id, name, department, specialty,
        TRY_CAST(years_experience AS INT) AS YearsExperience,
        inhouse, location
    FROM dbo.providers
    WHERE specialty = @Specialty
    ORDER BY YearsExperience DESC;
END;
GO

EXEC dbo.usp_ProvidersBySpecialty @Specialty = 'General Practitioner';
GO


/* ============================================================================
   ENCOUNTERS QUERIES
============================================================================ */

-- 1 - Preview Encounters Sample
SELECT TOP 15
    encounter_id, patient_id, provider_id,
    TRY_CONVERT(DATE, visit_date, 105) AS VisitDate,
    visit_type, department, reason_for_visit, diagnosis_code,
    admission_type,
    TRY_CONVERT(DATE, discharge_date, 105) AS DischargeDate,
    TRY_CAST(length_of_stay AS INT) AS LengthOfStay,
    status, readmitted_flag
FROM dbo.encounters;

-- 2 - Overall Encounters KPIs
SELECT
    COUNT(*) AS TotalEncounters,
    COUNT(DISTINCT patient_id) AS TotalPatients,
    COUNT(DISTINCT provider_id) AS TotalProviders,
    COUNT(DISTINCT department) AS TotalDepartments,
    COUNT(DISTINCT visit_type) AS VisitTypes,
    CAST(AVG(TRY_CAST(length_of_stay AS FLOAT)) AS DECIMAL(10,2)) AS AvgLengthOfStay
FROM dbo.encounters;

-- 3 - Encounters by Visit Type
SELECT
    visit_type,
    COUNT(*) AS TotalEncounters,
    COUNT(DISTINCT patient_id) AS TotalPatients
FROM dbo.encounters
GROUP BY visit_type
ORDER BY TotalEncounters DESC;

-- 4 - Encounters by Department
SELECT
    department,
    COUNT(*) AS TotalEncounters,
    COUNT(DISTINCT patient_id) AS TotalPatients,
    COUNT(DISTINCT provider_id) AS TotalProviders
FROM dbo.encounters
GROUP BY department
ORDER BY TotalEncounters DESC;

-- 5 - Readmission Status
SELECT
    readmitted_flag,
    COUNT(*) AS TotalEncounters,
    CAST(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM dbo.encounters), 0)
        AS DECIMAL(5,2)) AS EncounterPercent
FROM dbo.encounters
GROUP BY readmitted_flag
ORDER BY TotalEncounters DESC;

-- 6 - CASE - Length of Stay Classification
SELECT
    encounter_id,
    patient_id,
    visit_type,
    TRY_CAST(length_of_stay AS INT) AS LengthOfStay,
    CASE
        WHEN length_of_stay IS NULL THEN 'Outpatient'
        WHEN TRY_CAST(length_of_stay AS INT) = 2 THEN 'Inpatient - 2 Days'
        WHEN TRY_CAST(length_of_stay AS INT) = 3 THEN 'Inpatient - 3 Days'
        WHEN TRY_CAST(length_of_stay AS INT) > 3 THEN 'Inpatient - More Than 3 Days'
        WHEN TRY_CAST(length_of_stay AS INT) >= 0 THEN 'Inpatient - Other'
        ELSE 'Unknown'
    END AS StayCategory
FROM dbo.encounters;

-- 7 - Encounters Above Average Length of Stay
SELECT
    encounter_id,
    patient_id,
    department,
    visit_type,
    TRY_CAST(length_of_stay AS INT) AS LengthOfStay
FROM dbo.encounters
WHERE TRY_CAST(length_of_stay AS FLOAT) >
    (SELECT AVG(TRY_CAST(length_of_stay AS FLOAT))
     FROM dbo.encounters
     WHERE TRY_CAST(length_of_stay AS FLOAT) IS NOT NULL)
ORDER BY LengthOfStay DESC;

-- 8 - JOIN - Encounters with Patient and Provider Details
SELECT
    e.encounter_id,
    e.patient_id,
    p.first_name + ' ' + p.last_name AS PatientName,
    TRY_CAST(p.age AS INT) AS PatientAge,
    p.gender,
    e.provider_id,
    pr.name AS ProviderName,
    e.department,
    e.visit_type,
    e.reason_for_visit
FROM dbo.encounters e
LEFT JOIN dbo.patients p ON e.patient_id = p.patient_id
LEFT JOIN dbo.providers pr ON e.provider_id = pr.provider_id
ORDER BY e.visit_date DESC;

-- 9 - CTE - Top 3 Departments by Encounters
WITH DepartmentCounts AS
(
    SELECT department, COUNT(*) AS TotalEncounters
    FROM dbo.encounters
    GROUP BY department
),
RankedDepartments AS
(
    SELECT department, TotalEncounters,
           DENSE_RANK() OVER (ORDER BY TotalEncounters DESC) AS DepartmentRank
    FROM DepartmentCounts
)
SELECT department, TotalEncounters, DepartmentRank
FROM RankedDepartments
WHERE DepartmentRank <= 3
ORDER BY DepartmentRank;

-- 10 - View - Encounter Analytics
CREATE OR ALTER VIEW dbo.vw_EncounterAnalytics AS
SELECT
    e.encounter_id AS EncounterID,
    e.patient_id AS PatientID,
    p.first_name + ' ' + p.last_name AS PatientName,
    TRY_CAST(p.age AS INT) AS PatientAge,
    p.gender AS Gender,
    e.provider_id AS ProviderID,
    pr.name AS ProviderName,
    e.visit_date AS VisitDate,
    e.visit_type AS VisitType,
    e.department AS Department,
    e.reason_for_visit AS ReasonForVisit,
    e.diagnosis_code AS DiagnosisCode,
    e.admission_type AS AdmissionType,
    TRY_CAST(e.length_of_stay AS INT) AS LengthOfStay,
    e.status AS EncounterStatus,
    e.readmitted_flag AS ReadmittedFlag
FROM dbo.encounters e
LEFT JOIN dbo.patients p ON e.patient_id = p.patient_id
LEFT JOIN dbo.providers pr ON e.provider_id = pr.provider_id;
GO

SELECT TOP 15 * FROM dbo.vw_EncounterAnalytics;
GO

-- 11 - Stored Procedure - Encounters by Department
CREATE OR ALTER PROCEDURE dbo.usp_EncountersByDepartment
    @Department NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        visit_type,
        status,
        COUNT(*) AS TotalEncounters,
        COUNT(DISTINCT patient_id) AS TotalPatients
    FROM dbo.encounters
    WHERE department = @Department
    GROUP BY visit_type, status
    ORDER BY TotalEncounters DESC;
END;
GO

EXEC dbo.usp_EncountersByDepartment @Department = 'Emergency Department';
GO




-- ============================================================================
-- DIAGNOSES QUERIES
-- ============================================================================

-- 1 - Preview Diagnoses Sample
SELECT TOP 15
    diagnosis_id,
    encounter_id,
    diagnosis_code,
    diagnosis_description,
    primary_flag,
    chronic_flag
FROM dbo.diagnoses;

-- 2 - Chronic vs Non-Chronic Diagnoses Count
SELECT
    TRY_CAST(chronic_flag AS INT) AS ChronicFlag,
    COUNT(*) AS TotalDiagnoses
FROM dbo.diagnoses
GROUP BY TRY_CAST(chronic_flag AS INT)
ORDER BY TotalDiagnoses DESC;

-- 3 - Primary Diagnoses Only
SELECT
    diagnosis_id,
    encounter_id,
    diagnosis_code,
    diagnosis_description,
    TRY_CAST(chronic_flag AS INT) AS ChronicFlag
FROM dbo.diagnoses
WHERE TRY_CAST(primary_flag AS INT) = 1
ORDER BY diagnosis_code ASC;

-- 4 - Top 10 Most Frequent Diagnoses
SELECT TOP 10
    diagnosis_code,
    diagnosis_description,
    COUNT(*) AS TotalCases,
    SUM(TRY_CAST(chronic_flag AS INT)) AS ChronicCases
FROM dbo.diagnoses
GROUP BY diagnosis_code, diagnosis_description
ORDER BY TotalCases DESC;

-- 5 - Diagnoses by Department (JOIN encounters)
SELECT
    e.department,
    COUNT(*) AS TotalDiagnoses,
    COUNT(DISTINCT d.encounter_id) AS TotalEncounters,
    SUM(TRY_CAST(d.chronic_flag AS INT)) AS ChronicDiagnoses
FROM dbo.diagnoses d
    JOIN dbo.encounters e
        ON d.encounter_id = e.encounter_id
GROUP BY e.department
ORDER BY TotalDiagnoses DESC;

-- 6 - Diagnoses by Insurance Type (JOIN encounters & patients)
SELECT
    p.insurance_type,
    COUNT(*) AS TotalDiagnoses,
    COUNT(DISTINCT e.patient_id) AS TotalPatients,
    SUM(TRY_CAST(d.chronic_flag AS INT)) AS ChronicDiagnoses
FROM dbo.diagnoses d
    JOIN dbo.encounters e
        ON d.encounter_id = e.encounter_id
    JOIN dbo.patients p
        ON e.patient_id = p.patient_id
GROUP BY p.insurance_type
ORDER BY TotalDiagnoses DESC;

-- 7 - CASE - Chronic & Primary Classification
SELECT
    diagnosis_id,
    encounter_id,
    diagnosis_code,
    diagnosis_description,
    CASE
        WHEN TRY_CAST(primary_flag AS INT) = 1 AND TRY_CAST(chronic_flag AS INT) = 1
            THEN 'Primary & Chronic'
        WHEN TRY_CAST(primary_flag AS INT) = 1
            THEN 'Primary Acute/Non-Chronic'
        WHEN TRY_CAST(chronic_flag AS INT) = 1
            THEN 'Secondary Chronic'
        ELSE 'Secondary Non-Chronic'
    END AS DiagnosisProfile
FROM dbo.diagnoses;

-- 8 - Subquery - Encounters With Above Average Diagnosis Count
SELECT
    d.encounter_id,
    COUNT(*) AS EncounterDiagnosisCount
FROM dbo.diagnoses d
GROUP BY d.encounter_id
HAVING COUNT(*) >
    (SELECT AVG(CAST(DiagPerEnc AS FLOAT))
     FROM (SELECT COUNT(*) AS DiagPerEnc
           FROM dbo.diagnoses
           GROUP BY encounter_id) SubAvg)
ORDER BY EncounterDiagnosisCount DESC;

-- 9 - Subquery  - Diagnoses Without Medications in Same Encounter
SELECT
    d.diagnosis_id,
    d.encounter_id,
    d.diagnosis_code,
    d.diagnosis_description
FROM dbo.diagnoses d
WHERE NOT EXISTS
    (SELECT 1
     FROM dbo.medications m
     WHERE m.encounter_id = d.encounter_id)
ORDER BY d.encounter_id, d.diagnosis_id;

-- 10 - CTE 1 - Top Diagnoses Ranking per Department 
WITH DeptDiagCounts AS
    (SELECT
        e.department AS Department,
        d.diagnosis_code AS DiagnosisCode,
        d.diagnosis_description AS DiagnosisDescription,
        COUNT(*) AS TotalCases
    FROM dbo.diagnoses d
        JOIN dbo.encounters e
            ON d.encounter_id = e.encounter_id
    GROUP BY
        e.department,
        d.diagnosis_code,
        d.diagnosis_description),
RankedDeptDiag AS
    (SELECT
        Department,
        DiagnosisCode,
        DiagnosisDescription,
        TotalCases,
        DENSE_RANK() OVER (PARTITION BY Department ORDER BY TotalCases DESC) AS DeptRank
    FROM DeptDiagCounts)
SELECT
    Department,
    DiagnosisCode,
    DiagnosisDescription,
    TotalCases,
    DeptRank
FROM RankedDeptDiag
WHERE DeptRank <= 3
ORDER BY Department, DeptRank;

-- 11 - CTE 2 - Patient Chronic Burden Classification
WITH PatientChronicStats AS
    (SELECT
        e.patient_id AS PatientID,
        COUNT(*) AS TotalDiagnoses,
        SUM(TRY_CAST(d.chronic_flag AS INT)) AS ChronicDiagnoses
    FROM dbo.diagnoses d
        JOIN dbo.encounters e
            ON d.encounter_id = e.encounter_id
    GROUP BY e.patient_id)
SELECT
    p.patient_id AS PatientID,
    p.first_name + ' ' + p.last_name AS PatientName,
    pcs.TotalDiagnoses,
    pcs.ChronicDiagnoses,
    CASE
        WHEN pcs.ChronicDiagnoses >= 3 THEN 'High Chronic Burden'
        WHEN pcs.ChronicDiagnoses >= 1 THEN 'Moderate Chronic Burden'
        ELSE 'No Chronic Diagnosis'
    END AS ChronicBurdenStatus
FROM PatientChronicStats pcs
    JOIN dbo.patients p
        ON pcs.PatientID = p.patient_id
ORDER BY pcs.ChronicDiagnoses DESC, pcs.TotalDiagnoses DESC;


-- 12 - View - Diagnosis Analytics
CREATE OR ALTER VIEW dbo.vw_DiagnosisAnalytics AS
SELECT
    d.diagnosis_id AS DiagnosisID,
    d.encounter_id AS EncounterID,
    e.patient_id AS PatientID,
    p.gender AS Gender,
    TRY_CAST(p.age AS INT) AS Age,
    p.insurance_type AS InsuranceType,
    e.department AS Department,
    TRY_CAST(e.visit_date AS DATE) AS VisitDate,
    d.diagnosis_code AS DiagnosisCode,
    d.diagnosis_description AS DiagnosisDescription,
    TRY_CAST(d.primary_flag AS INT) AS PrimaryFlag,
    TRY_CAST(d.chronic_flag AS INT) AS ChronicFlag
FROM dbo.diagnoses d
    LEFT JOIN dbo.encounters e
        ON d.encounter_id = e.encounter_id
    LEFT JOIN dbo.patients p
        ON e.patient_id = p.patient_id;
Go

SELECT TOP 15 *
FROM dbo.vw_DiagnosisAnalytics;
Go 


-- 13 - Stored Procedure - Diagnoses by Department
CREATE OR ALTER PROCEDURE dbo.usp_DiagnosesByDepartment
    @Department NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.diagnosis_code AS DiagnosisCode,
        d.diagnosis_description AS DiagnosisDescription,
        COUNT(*) AS TotalCases,
        SUM(TRY_CAST(d.chronic_flag AS INT)) AS ChronicCases
    FROM dbo.diagnoses d
        JOIN dbo.encounters e
            ON d.encounter_id = e.encounter_id
    WHERE e.department = @Department
    GROUP BY
        d.diagnosis_code,
        d.diagnosis_description
    ORDER BY TotalCases DESC;
END;
Go
EXEC dbo.usp_DiagnosesByDepartment @Department = 'Emergency Department';
Go


-- ============================================================================
-- MEDICATIONS QUERIES
-- ============================================================================

-- 1 - Preview Medications Sample
SELECT TOP 15
    medication_id,
    encounter_id,
    drug_name,
    dosage,
    route,
    frequency,
    duration,
    TRY_CAST(prescribed_date AS DATE) AS prescribed_date,
    prescriber_id,
    CAST(TRY_CAST(cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS cost
FROM dbo.medications;

-- 2 - Overall Medications KPIs
SELECT
    COUNT(*) AS TotalPrescriptions,
    COUNT(DISTINCT encounter_id) AS TotalEncounters,
    COUNT(DISTINCT drug_name) AS TotalDrugs,
    COUNT(DISTINCT prescriber_id) AS TotalPrescribers,
    CAST(SUM(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalMedicationCost,
    CAST(AVG(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS AvgPrescriptionCost
FROM dbo.medications;

-- 3 - Medications by Route
SELECT
    route,
    COUNT(*) AS TotalPrescriptions,
    COUNT(DISTINCT drug_name) AS TotalDrugs,
    CAST(SUM(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost,
    CAST(AVG(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS AvgCost
FROM dbo.medications
GROUP BY route
ORDER BY TotalCost DESC;

-- 4 - Top 10 Drugs by Total Cost
SELECT TOP 10
    drug_name,
    route,
    COUNT(*) AS TotalPrescriptions,
    CAST(SUM(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost,
    CAST(AVG(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS AvgCost
FROM dbo.medications
GROUP BY drug_name, route
ORDER BY TotalCost DESC;

-- 5 - Medications by Prescriber (JOIN providers)
SELECT
    m.prescriber_id AS PrescriberID,
    pr.name AS PrescriberName,
    pr.department AS Department,
    pr.specialty AS Specialty,
    COUNT(m.medication_id) AS TotalPrescriptions,
    CAST(SUM(TRY_CAST(m.cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost
FROM dbo.medications m
    LEFT JOIN dbo.providers pr
        ON m.prescriber_id = pr.provider_id
GROUP BY
    m.prescriber_id,
    pr.name,
    pr.department,
    pr.specialty
ORDER BY TotalCost DESC;

-- 6 - Medications by Insurance Type 
SELECT
    p.insurance_type AS InsuranceType,
    COUNT(m.medication_id) AS TotalPrescriptions,
    COUNT(DISTINCT e.patient_id) AS TotalPatients,
    CAST(SUM(TRY_CAST(m.cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost
FROM dbo.medications m
    JOIN dbo.encounters e
        ON m.encounter_id = e.encounter_id
    JOIN dbo.patients p
        ON e.patient_id = p.patient_id
GROUP BY p.insurance_type
ORDER BY TotalCost DESC;

-- 7 - CASE - Prescription Cost Tier
SELECT
    medication_id,
    encounter_id,
    drug_name,
    CAST(TRY_CAST(cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS Cost,
    CASE
        WHEN TRY_CAST(cost AS DECIMAL(18,2)) >= 500 THEN 'High Cost'
        WHEN TRY_CAST(cost AS DECIMAL(18,2)) >= 100 THEN 'Medium Cost'
        ELSE 'Low Cost'
    END AS CostTier
FROM dbo.medications
ORDER BY Cost DESC;

-- 8 - Subquery - Prescriptions Above Average Cost
SELECT
    medication_id,
    encounter_id,
    drug_name,
    dosage,
    CAST(TRY_CAST(cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS Cost
FROM dbo.medications
WHERE TRY_CAST(cost AS DECIMAL(18,2)) >
    (SELECT AVG(TRY_CAST(cost AS DECIMAL(18,2)))
     FROM dbo.medications
     WHERE TRY_CAST(cost AS DECIMAL(18,2)) IS NOT NULL)
ORDER BY Cost DESC;

-- 9 - Subquery - Medications in Chronic Diagnosis Encounters
SELECT
    m.medication_id,
    m.encounter_id,
    m.drug_name,
    m.dosage,
    CAST(TRY_CAST(m.cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS Cost
FROM dbo.medications m
WHERE EXISTS
    (SELECT 1
     FROM dbo.diagnoses d
     WHERE d.encounter_id = m.encounter_id
       AND TRY_CAST(d.chronic_flag AS INT) = 1)
ORDER BY Cost DESC;

-- 10 - CTE  - Top Drugs by Cost per Route 
WITH RouteDrugSpend AS
    (SELECT
        route AS Route,
        drug_name AS DrugName,
        COUNT(*) AS TotalPrescriptions,
        SUM(TRY_CAST(cost AS DECIMAL(18,2))) AS TotalCost
    FROM dbo.medications
    GROUP BY route, drug_name),
RankedRouteDrugs AS
    (SELECT
        Route,
        DrugName,
        TotalPrescriptions,
        CAST(TotalCost AS DECIMAL(18,2)) AS TotalCost,
        DENSE_RANK() OVER (PARTITION BY Route ORDER BY TotalCost DESC) AS RouteCostRank
    FROM RouteDrugSpend)
SELECT
    Route,
    DrugName,
    TotalPrescriptions,
    TotalCost,
    RouteCostRank
FROM RankedRouteDrugs
WHERE RouteCostRank <= 3
ORDER BY Route, RouteCostRank;

-- 11 - View - Medication Analytics
CREATE OR ALTER VIEW dbo.vw_MedicationAnalytics AS
SELECT
    m.medication_id AS MedicationID,
    m.encounter_id AS EncounterID,
    e.patient_id AS PatientID,
    e.department AS Department,
    m.drug_name AS DrugName,
    m.dosage AS Dosage,
    m.route AS Route,
    m.frequency AS Frequency,
    m.duration AS Duration,
    TRY_CAST(m.prescribed_date AS DATE) AS PrescribedDate,
    m.prescriber_id AS PrescriberID,
    pr.name AS PrescriberName,
    pr.specialty AS PrescriberSpecialty,
    CAST(TRY_CAST(m.cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS Cost
FROM dbo.medications m
    LEFT JOIN dbo.encounters e
        ON m.encounter_id = e.encounter_id
    LEFT JOIN dbo.providers pr
        ON m.prescriber_id = pr.provider_id;
Go

SELECT TOP 15 *
FROM dbo.vw_MedicationAnalytics;
Go
-- 12 - Stored Procedure - Top N Drugs by Cost
CREATE OR ALTER PROCEDURE dbo.usp_TopDrugsByCost
    @TopN INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN)
        drug_name AS DrugName,
        route AS Route,
        COUNT(*) AS TotalPrescriptions,
        CAST(SUM(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost,
        CAST(AVG(TRY_CAST(cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS AvgCost
    FROM dbo.medications
    GROUP BY
        drug_name,
        route
    ORDER BY TotalCost DESC;
END;
Go

EXEC dbo.usp_TopDrugsByCost @TopN = 10;
GO


/* ============================================================================
   PROCEDURES QUERIES
============================================================================ */

-- 1 - Preview Procedures Sample
SELECT TOP 15
    procedure_id, encounter_id, procedure_code,
    procedure_description,
    TRY_CONVERT(DATE, procedure_date, 23) AS ProcedureDate,
    provider_id,
    CAST(TRY_CAST(procedure_cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS ProcedureCost,
    cost_outlier, procedure_month, procedure_month_name
FROM dbo.procedures;

-- 2 - Overall Procedures KPIs
SELECT
    COUNT(*) AS TotalProcedures,
    COUNT(DISTINCT encounter_id) AS TotalEncounters,
    COUNT(DISTINCT procedure_code) AS DistinctProcedureCodes,
    COUNT(DISTINCT provider_id) AS TotalProviders,
    CAST(SUM(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalProcedureCost,
    CAST(AVG(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS AvgProcedureCost
FROM dbo.procedures;

-- 3 - Procedures by Month
SELECT
    procedure_month,
    procedure_month_name,
    COUNT(*) AS TotalProcedures,
    CAST(SUM(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost
FROM dbo.procedures
GROUP BY procedure_month, procedure_month_name
ORDER BY procedure_month;

-- 4 - Top 10 Procedures by Cost
SELECT TOP 10
    procedure_code,
    procedure_description,
    COUNT(*) AS TotalPerformed,
    CAST(SUM(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost,
    CAST(AVG(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS AvgCost
FROM dbo.procedures
GROUP BY procedure_code, procedure_description
ORDER BY TotalCost DESC;

-- 5 - Procedures by Provider
SELECT
    pr.provider_id,
    pr.name AS ProviderName,
    pr.department,
    pr.specialty,
    COUNT(p.procedure_id) AS TotalProcedures,
    CAST(SUM(TRY_CAST(p.procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost
FROM dbo.procedures p
LEFT JOIN dbo.providers pr ON p.provider_id = pr.provider_id
GROUP BY pr.provider_id, pr.name, pr.department, pr.specialty
ORDER BY TotalCost DESC;

-- 6 - CASE - Procedure Cost Classification
SELECT
    procedure_id, procedure_code, procedure_description,
    TRY_CAST(procedure_cost AS DECIMAL(18,2)) AS ProcedureCost,
    CASE
        WHEN TRY_CAST(procedure_cost AS DECIMAL(18,2)) >= 1000 THEN 'High Cost'
        WHEN TRY_CAST(procedure_cost AS DECIMAL(18,2)) >= 500 THEN 'Medium Cost'
        WHEN TRY_CAST(procedure_cost AS DECIMAL(18,2)) >= 0 THEN 'Low Cost'
        ELSE 'Unknown'
    END AS CostCategory,
    cost_outlier
FROM dbo.procedures
ORDER BY ProcedureCost DESC;

-- 7 - Subquery - Procedures Above Average Cost
SELECT
    procedure_id, encounter_id, procedure_code,
    procedure_description,
    TRY_CAST(procedure_cost AS DECIMAL(18,2)) AS ProcedureCost
FROM dbo.procedures
WHERE TRY_CAST(procedure_cost AS FLOAT) >
    (SELECT AVG(TRY_CAST(procedure_cost AS FLOAT))
     FROM dbo.procedures
     WHERE TRY_CAST(procedure_cost AS FLOAT) IS NOT NULL)
ORDER BY ProcedureCost DESC;

-- 8 - CTE - Top 3 Procedures per Month
WITH MonthlyProcedureCounts AS
(
    SELECT
        procedure_month,
        procedure_month_name,
        procedure_description,
        COUNT(*) AS TotalPerformed,
        SUM(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS TotalCost
    FROM dbo.procedures
    GROUP BY procedure_month, procedure_month_name, procedure_description
),
RankedProcedures AS
(
    SELECT *,
        DENSE_RANK() OVER
            (PARTITION BY procedure_month ORDER BY TotalPerformed DESC) AS ProcedureRank
    FROM MonthlyProcedureCounts
)
SELECT
    procedure_month, procedure_month_name,
    procedure_description, TotalPerformed,
    CAST(TotalCost AS DECIMAL(18,2)) AS TotalCost,
    ProcedureRank
FROM RankedProcedures
WHERE ProcedureRank <= 3
ORDER BY procedure_month, ProcedureRank;

-- 9 - View - Procedure Analytics
CREATE OR ALTER VIEW dbo.vw_ProcedureAnalytics AS
SELECT
    p.procedure_id AS ProcedureID,
    p.encounter_id AS EncounterID,
    e.patient_id AS PatientID,
    p.procedure_code AS ProcedureCode,
    p.procedure_description AS ProcedureDescription,
    TRY_CONVERT(DATE, p.procedure_date, 23) AS ProcedureDate,
    p.provider_id AS ProviderID,
    pr.name AS ProviderName,
    pr.department AS Department,
    CAST(TRY_CAST(p.procedure_cost AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS ProcedureCost,
    p.cost_outlier AS CostOutlier,
    p.procedure_month AS ProcedureMonth,
    p.procedure_month_name AS ProcedureMonthName
FROM dbo.procedures p
LEFT JOIN dbo.encounters e ON p.encounter_id = e.encounter_id
LEFT JOIN dbo.providers pr ON p.provider_id = pr.provider_id;
GO

SELECT TOP 15 * FROM dbo.vw_ProcedureAnalytics;
GO

-- 10 - Stored Procedure - Procedures by Provider
CREATE OR ALTER PROCEDURE dbo.usp_ProceduresByProvider
    @ProviderID NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        procedure_code,
        procedure_description,
        COUNT(*) AS TotalPerformed,
        CAST(SUM(TRY_CAST(procedure_cost AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalCost
    FROM dbo.procedures
    WHERE provider_id = @ProviderID
    GROUP BY procedure_code, procedure_description
    ORDER BY TotalCost DESC;
END;
GO

EXEC dbo.usp_ProceduresByProvider @ProviderID = 'PRO00345';
GO


/* ============================================================================
   LAB_TESTS QUERIES
============================================================================ */

-- 1 - Preview Lab Tests Sample
SELECT TOP 15
    lab_id, encounter_id, test_name, test_code,
    specimen_type, test_result, units, normal_range,
    TRY_CONVERT(DATE, test_date, 23) AS TestDate,
    status, result_not_reported, test_month, test_month_name
FROM dbo.lab_tests;

-- 2 - Overall Lab Tests KPIs
SELECT
    COUNT(*) AS TotalLabTests,
    COUNT(DISTINCT encounter_id) AS TotalEncounters,
    COUNT(DISTINCT test_name) AS DistinctTests,
    COUNT(DISTINCT specimen_type) AS SpecimenTypes,
    SUM(TRY_CAST(result_not_reported AS INT)) AS ResultsNotReported
FROM dbo.lab_tests;

-- 3 - Lab Tests by Specimen Type
SELECT
    specimen_type,
    COUNT(*) AS TotalTests,
    COUNT(DISTINCT test_name) AS DistinctTests
FROM dbo.lab_tests
GROUP BY specimen_type
ORDER BY TotalTests DESC;

-- 4 - Lab Tests by Result
SELECT
    test_result,
    COUNT(*) AS TotalTests,
    CAST(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM dbo.lab_tests), 0)
        AS DECIMAL(5,2)) AS ResultPercent
FROM dbo.lab_tests
GROUP BY test_result
ORDER BY TotalTests DESC;

-- 5 - Lab Tests by Status
SELECT
    status,
    COUNT(*) AS TotalTests,
    SUM(TRY_CAST(result_not_reported AS INT)) AS NotReportedCount
FROM dbo.lab_tests
GROUP BY status
ORDER BY TotalTests DESC;

-- 6 - CASE - Lab Result Classification
SELECT
    lab_id, encounter_id, test_name, test_code, test_result,
    CASE
        WHEN LOWER(CAST(test_result AS NVARCHAR(100))) = 'abnormal' THEN 'Abnormal'
        WHEN LOWER(CAST(test_result AS NVARCHAR(100))) = 'normal' THEN 'Normal'
        WHEN test_result IS NULL THEN 'Missing Result'
        ELSE 'Other Result'
    END AS ResultCategory,
    result_not_reported
FROM dbo.lab_tests;

-- 7 - Subquery - Tests with Above Average Encounter Test Volume
SELECT
    encounter_id,
    COUNT(*) AS TotalTests
FROM dbo.lab_tests
GROUP BY encounter_id
HAVING COUNT(*) >
    (SELECT AVG(CAST(TestCount AS FLOAT))
     FROM
        (SELECT COUNT(*) AS TestCount
         FROM dbo.lab_tests
         GROUP BY encounter_id) AS AverageTests)
ORDER BY TotalTests DESC;

-- 8 - JOIN - Lab Tests with Encounter and Patient Details
SELECT
    l.lab_id,
    l.encounter_id,
    e.patient_id,
    p.first_name + ' ' + p.last_name AS PatientName,
    e.department,
    e.visit_type,
    l.test_name,
    l.test_result,
    l.status,
    l.test_date
FROM dbo.lab_tests l
LEFT JOIN dbo.encounters e ON l.encounter_id = e.encounter_id
LEFT JOIN dbo.patients p ON e.patient_id = p.patient_id
ORDER BY l.test_date DESC;

-- 9 - CTE - Top 3 Tests by Month
WITH MonthlyTestCounts AS
(
    SELECT
        test_month, test_month_name, test_name,
        COUNT(*) AS TotalTests
    FROM dbo.lab_tests
    GROUP BY test_month, test_month_name, test_name
),
RankedTests AS
(
    SELECT *,
        DENSE_RANK() OVER
            (PARTITION BY test_month ORDER BY TotalTests DESC) AS TestRank
    FROM MonthlyTestCounts
)
SELECT test_month, test_month_name, test_name, TotalTests, TestRank
FROM RankedTests
WHERE TestRank <= 3
ORDER BY test_month, TestRank;

-- 10 - View - Lab Test Analytics
CREATE OR ALTER VIEW dbo.vw_LabTestAnalytics AS
SELECT
    l.lab_id AS LabID,
    l.encounter_id AS EncounterID,
    e.patient_id AS PatientID,
    e.department AS Department,
    e.visit_type AS VisitType,
    l.test_name AS TestName,
    l.test_code AS TestCode,
    l.specimen_type AS SpecimenType,
    l.test_result AS TestResult,
    l.units AS Units,
    l.normal_range AS NormalRange,
    TRY_CONVERT(DATE, l.test_date, 23) AS TestDate,
    l.status AS TestStatus,
    TRY_CAST(l.result_not_reported AS INT) AS ResultNotReported,
    l.test_month AS TestMonth,
    l.test_month_name AS TestMonthName
FROM dbo.lab_tests l
LEFT JOIN dbo.encounters e ON l.encounter_id = e.encounter_id;
GO

SELECT TOP 15 * FROM dbo.vw_LabTestAnalytics;
GO

-- 11 - Stored Procedure - Lab Tests by Department
CREATE OR ALTER PROCEDURE dbo.usp_LabTestsByDepartment
    @Department NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        l.test_name,
        l.test_result,
        l.status,
        COUNT(*) AS TotalTests
    FROM dbo.lab_tests l
    JOIN dbo.encounters e ON l.encounter_id = e.encounter_id
    WHERE e.department = @Department
    GROUP BY l.test_name, l.test_result, l.status
    ORDER BY TotalTests DESC;
END;
GO

EXEC dbo.usp_LabTestsByDepartment @Department = 'Emergency Department';
GO


/* ============================================================================
   CLAIMS QUERIES
============================================================================ */

-- 1 - Preview Claims Sample
SELECT TOP 15
    billing_id, patient_id, encounter_id,
    insurance_provider, payment_method, claim_id,
    TRY_CONVERT(DATE, claim_billing_date, 23) AS ClaimBillingDate,
    TRY_CAST(billed_amount AS DECIMAL(18,2)) AS BilledAmount,
    TRY_CAST(paid_amount AS DECIMAL(18,2)) AS PaidAmount,
    claim_status, denial_reason,
    TRY_CONVERT(DATE, visit_date, 23) AS VisitDate,
    TRY_CAST(billing_lag_days AS INT) AS BillingLagDays
FROM dbo.claims;

-- 2 - Overall Claims KPIs
SELECT
    COUNT(*) AS TotalClaims,
    COUNT(DISTINCT patient_id) AS TotalPatients,
    COUNT(DISTINCT insurance_provider) AS InsuranceProviders,
    CAST(SUM(TRY_CAST(billed_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalBilledAmount,
    CAST(SUM(TRY_CAST(paid_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalPaidAmount,
    CAST(AVG(TRY_CAST(billing_lag_days AS FLOAT)) AS DECIMAL(10,2)) AS AvgBillingLagDays
FROM dbo.claims;

-- 3 - Claims by Status
SELECT
    claim_status,
    COUNT(*) AS TotalClaims,
    CAST(SUM(TRY_CAST(billed_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalBilled,
    CAST(SUM(TRY_CAST(paid_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalPaid
FROM dbo.claims
GROUP BY claim_status
ORDER BY TotalClaims DESC;

-- 4 - Claims by Insurance Provider
SELECT
    insurance_provider,
    COUNT(*) AS TotalClaims,
    CAST(SUM(TRY_CAST(billed_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalBilled,
    CAST(SUM(TRY_CAST(paid_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalPaid
FROM dbo.claims
GROUP BY insurance_provider
ORDER BY TotalBilled DESC;

-- 5 - Claims by Payment Method
SELECT
    payment_method,
    COUNT(*) AS TotalClaims,
    CAST(SUM(TRY_CAST(paid_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalPaid
FROM dbo.claims
GROUP BY payment_method
ORDER BY TotalPaid DESC;

-- 6 - CASE - Claim Payment Classification
SELECT
    claim_id, patient_id, insurance_provider,
    TRY_CAST(billed_amount AS DECIMAL(18,2)) AS BilledAmount,
    TRY_CAST(paid_amount AS DECIMAL(18,2)) AS PaidAmount,
    claim_status,
    CASE
        WHEN TRY_CAST(paid_amount AS DECIMAL(18,2)) = 0 THEN 'No Payment'
        WHEN TRY_CAST(paid_amount AS DECIMAL(18,2)) < TRY_CAST(billed_amount AS DECIMAL(18,2))
            THEN 'Partially Paid'
        WHEN TRY_CAST(paid_amount AS DECIMAL(18,2)) >= TRY_CAST(billed_amount AS DECIMAL(18,2))
            THEN 'Fully Paid'
        ELSE 'Unknown'
    END AS PaymentCategory
FROM dbo.claims;

-- 7 - Subquery - Claims with Above Average Billed Amount
SELECT
    claim_id, patient_id, insurance_provider,
    TRY_CAST(billed_amount AS DECIMAL(18,2)) AS BilledAmount,
    claim_status
FROM dbo.claims
WHERE TRY_CAST(billed_amount AS FLOAT) >
    (SELECT AVG(TRY_CAST(billed_amount AS FLOAT))
     FROM dbo.claims
     WHERE TRY_CAST(billed_amount AS FLOAT) IS NOT NULL)
ORDER BY BilledAmount DESC;

-- 8 - JOIN - Claims with Patient and Encounter Details
SELECT
    c.claim_id,
    c.patient_id,
    p.first_name + ' ' + p.last_name AS PatientName,
    p.insurance_type AS PatientInsuranceType,
    c.insurance_provider,
    c.encounter_id,
    e.department,
    e.visit_type,
    c.claim_status,
    TRY_CAST(c.billed_amount AS DECIMAL(18,2)) AS BilledAmount,
    TRY_CAST(c.paid_amount AS DECIMAL(18,2)) AS PaidAmount
FROM dbo.claims c
LEFT JOIN dbo.patients p ON c.patient_id = p.patient_id
LEFT JOIN dbo.encounters e ON c.encounter_id = e.encounter_id
ORDER BY BilledAmount DESC;

-- 9 - CTE - Insurance Provider Payment Summary
WITH InsuranceSummary AS
(
    SELECT
        insurance_provider,
        COUNT(*) AS TotalClaims,
        SUM(TRY_CAST(billed_amount AS DECIMAL(18,2))) AS TotalBilled,
        SUM(TRY_CAST(paid_amount AS DECIMAL(18,2))) AS TotalPaid
    FROM dbo.claims
    GROUP BY insurance_provider
)
SELECT
    insurance_provider,
    TotalClaims,
    CAST(TotalBilled AS DECIMAL(18,2)) AS TotalBilled,
    CAST(TotalPaid AS DECIMAL(18,2)) AS TotalPaid,
    CAST((TotalPaid * 100.0) / NULLIF(TotalBilled, 0) AS DECIMAL(5,2)) AS CollectionPercent
FROM InsuranceSummary
ORDER BY TotalBilled DESC;

-- 10 - View - Claim Analytics
CREATE OR ALTER VIEW dbo.vw_ClaimAnalytics AS
SELECT
    c.billing_id AS BillingID,
    c.claim_id AS ClaimID,
    c.patient_id AS PatientID,
    p.first_name + ' ' + p.last_name AS PatientName,
    c.encounter_id AS EncounterID,
    e.department AS Department,
    e.visit_type AS VisitType,
    c.insurance_provider AS InsuranceProvider,
    c.payment_method AS PaymentMethod,
    TRY_CONVERT(DATE, c.claim_billing_date, 23) AS ClaimBillingDate,
    CAST(TRY_CAST(c.billed_amount AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS BilledAmount,
    CAST(TRY_CAST(c.paid_amount AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS PaidAmount,
    c.claim_status AS ClaimStatus,
    c.denial_reason AS DenialReason,
    TRY_CAST(c.billing_lag_days AS INT) AS BillingLagDays
FROM dbo.claims c
LEFT JOIN dbo.patients p ON c.patient_id = p.patient_id
LEFT JOIN dbo.encounters e ON c.encounter_id = e.encounter_id;
GO

SELECT TOP 15 * FROM dbo.vw_ClaimAnalytics;
GO

-- 11 - Stored Procedure - Claims by Status
CREATE OR ALTER PROCEDURE dbo.usp_ClaimsByStatus
    @ClaimStatus NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        claim_id, patient_id, insurance_provider,
        TRY_CAST(billed_amount AS DECIMAL(18,2)) AS BilledAmount,
        TRY_CAST(paid_amount AS DECIMAL(18,2)) AS PaidAmount,
        denial_reason
    FROM dbo.claims
    WHERE claim_status = @ClaimStatus
    ORDER BY BilledAmount DESC;
END;
GO

EXEC dbo.usp_ClaimsByStatus @ClaimStatus = 'Denied';
GO


/* ============================================================================
   DENIALS QUERIES
============================================================================ */

-- 1 - Preview Denials Sample
SELECT TOP 15
    claim_id, denial_id, denial_reason_code,
    denial_reason_description,
    TRY_CAST(denied_amount AS DECIMAL(18,2)) AS DeniedAmount,
    TRY_CONVERT(DATE, denial_date, 23) AS DenialDate,
    appeal_filed, appeal_status,
    TRY_CONVERT(DATE, appeal_resolution_date, 23) AS AppealResolutionDate,
    final_outcome,
    TRY_CAST(appeal_resolution_days AS INT) AS AppealResolutionDays,
    responsibility_type
FROM dbo.denials;

-- 2 - Overall Denials KPIs
SELECT
    COUNT(*) AS TotalDenials,
    COUNT(DISTINCT claim_id) AS TotalDeniedClaims,
    COUNT(DISTINCT denial_reason_code) AS DistinctDenialReasons,
    CAST(SUM(TRY_CAST(denied_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalDeniedAmount,
    CAST(AVG(TRY_CAST(appeal_resolution_days AS FLOAT)) AS DECIMAL(10,2)) AS AvgAppealResolutionDays
FROM dbo.denials;

-- 3 - Denials by Reason
SELECT
    denial_reason_code,
    denial_reason_description,
    COUNT(*) AS TotalDenials,
    CAST(SUM(TRY_CAST(denied_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalDeniedAmount
FROM dbo.denials
GROUP BY denial_reason_code, denial_reason_description
ORDER BY TotalDenials DESC;

-- 4 - Denials by Appeal Status
SELECT
    appeal_status,
    COUNT(*) AS TotalDenials,
    CAST(SUM(TRY_CAST(denied_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalDeniedAmount
FROM dbo.denials
GROUP BY appeal_status
ORDER BY TotalDenials DESC;

-- 5 - Denials by Final Outcome
SELECT
    final_outcome,
    COUNT(*) AS TotalCases,
    CAST(SUM(TRY_CAST(denied_amount AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS TotalAmount
FROM dbo.denials
GROUP BY final_outcome
ORDER BY TotalCases DESC;

-- 6 - CASE - Appeal Resolution Classification
SELECT
    denial_id, claim_id, appeal_filed, appeal_status,
    final_outcome,
    TRY_CAST(appeal_resolution_days AS INT) AS AppealResolutionDays,
    CASE
        WHEN appeal_filed = 'No' THEN 'Not Appealed'
        WHEN appeal_status = 'Approved' THEN 'Appeal Approved'
        WHEN appeal_status = 'Denied' THEN 'Appeal Rejected'
        WHEN appeal_status IS NULL THEN 'Pending / Unknown'
        ELSE 'Other Appeal Status'
    END AS AppealCategory
FROM dbo.denials;

-- 7 - Subquery - Denials Above Average Amount
SELECT
    denial_id, claim_id, denial_reason_code,
    denial_reason_description,
    TRY_CAST(denied_amount AS DECIMAL(18,2)) AS DeniedAmount
FROM dbo.denials
WHERE TRY_CAST(denied_amount AS FLOAT) >
    (SELECT AVG(TRY_CAST(denied_amount AS FLOAT))
     FROM dbo.denials
     WHERE TRY_CAST(denied_amount AS FLOAT) IS NOT NULL)
ORDER BY DeniedAmount DESC;

-- 8 - JOIN - Denials with Claim and Patient Details
SELECT
    d.denial_id,
    d.claim_id,
    c.patient_id,
    p.first_name + ' ' + p.last_name AS PatientName,
    c.insurance_provider,
    d.denial_reason_code,
    d.denial_reason_description,
    TRY_CAST(d.denied_amount AS DECIMAL(18,2)) AS DeniedAmount,
    d.appeal_status,
    d.final_outcome
FROM dbo.denials d
LEFT JOIN dbo.claims c ON d.claim_id = c.claim_id
LEFT JOIN dbo.patients p ON c.patient_id = p.patient_id
ORDER BY DeniedAmount DESC;

-- 9 - CTE - Top Denial Reasons by Total Amount
WITH DenialReasonSummary AS
(
    SELECT
        denial_reason_code,
        denial_reason_description,
        COUNT(*) AS TotalDenials,
        SUM(TRY_CAST(denied_amount AS DECIMAL(18,2))) AS TotalDeniedAmount
    FROM dbo.denials
    GROUP BY denial_reason_code, denial_reason_description
),
RankedReasons AS
(
    SELECT *,
        DENSE_RANK() OVER (ORDER BY TotalDeniedAmount DESC) AS ReasonRank
    FROM DenialReasonSummary
)
SELECT
    denial_reason_code,
    denial_reason_description,
    TotalDenials,
    CAST(TotalDeniedAmount AS DECIMAL(18,2)) AS TotalDeniedAmount,
    ReasonRank
FROM RankedReasons
WHERE ReasonRank <= 10
ORDER BY ReasonRank;

-- 10 - View - Denial Analytics
CREATE OR ALTER VIEW dbo.vw_DenialAnalytics AS
SELECT
    d.denial_id AS DenialID,
    d.claim_id AS ClaimID,
    c.patient_id AS PatientID,
    p.first_name + ' ' + p.last_name AS PatientName,
    c.insurance_provider AS InsuranceProvider,
    d.denial_reason_code AS DenialReasonCode,
    d.denial_reason_description AS DenialReasonDescription,
    CAST(TRY_CAST(d.denied_amount AS DECIMAL(18,2)) AS DECIMAL(18,2)) AS DeniedAmount,
    TRY_CONVERT(DATE, d.denial_date, 23) AS DenialDate,
    d.appeal_filed AS AppealFiled,
    d.appeal_status AS AppealStatus,
    TRY_CONVERT(DATE, d.appeal_resolution_date, 23) AS AppealResolutionDate,
    d.final_outcome AS FinalOutcome,
    TRY_CAST(d.appeal_resolution_days AS INT) AS AppealResolutionDays,
    d.responsibility_type AS ResponsibilityType
FROM dbo.denials d
LEFT JOIN dbo.claims c ON d.claim_id = c.claim_id
LEFT JOIN dbo.patients p ON c.patient_id = p.patient_id;
GO

SELECT TOP 15 * FROM dbo.vw_DenialAnalytics;
GO

-- 11 - Stored Procedure - Denials by Reason Code
CREATE OR ALTER PROCEDURE dbo.usp_DenialsByReasonCode
    @ReasonCode NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        denial_id, claim_id, denial_reason_description,
        TRY_CAST(denied_amount AS DECIMAL(18,2)) AS DeniedAmount,
        denial_date, appeal_filed, appeal_status, final_outcome
    FROM dbo.denials
    WHERE denial_reason_code = @ReasonCode
    ORDER BY DeniedAmount DESC;
END;
GO

EXEC dbo.usp_DenialsByReasonCode @ReasonCode = 'CO119';
GO
