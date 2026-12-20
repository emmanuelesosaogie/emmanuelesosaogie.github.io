-- Emmanuel Esosa Ogie
-- 10Alytics Capstone 2: Dermalife Oncology & Research Institute (DORI)
-- PostgreSQL. table1 = patients, table2 = lesions.
-- I treated BCC, SCC and MEL as malignant diagnoses.

-- TASK 1: PATIENT DEMOGRAPHIC RISK ANALYSIS
-- 1. Age group with highest diagnoses
SELECT CASE WHEN age <= 17 THEN '0-17' WHEN age <= 30 THEN '18-30'
 WHEN age <= 45 THEN '31-45' WHEN age <= 60 THEN '46-60'
 WHEN age <= 75 THEN '61-75' ELSE '76+' END AS age_group,
 COUNT(*) AS diagnoses
FROM table1 p JOIN table2 l ON p.patient_id = l.patient_id
GROUP BY age_group ORDER BY diagnoses DESC;

-- 2. Diagnoses by gender
SELECT gender, diagnostic, COUNT(*) AS diagnoses
FROM table1 p JOIN table2 l ON p.patient_id = l.patient_id
GROUP BY gender, diagnostic ORDER BY gender, diagnoses DESC;

-- 3. Body regions with malignant diagnoses
SELECT region, COUNT(*) AS malignant_cases
FROM table2 WHERE diagnostic IN ('BCC','SCC','MEL')
GROUP BY region ORDER BY malignant_cases DESC;

-- 4. Previous skin cancer history
SELECT COUNT(*) AS patients_with_skin_cancer_history
FROM table1 WHERE skin_cancer_history = TRUE;

-- TASK 2: LESION GROWTH AND DIAGNOSIS
-- 1. Most frequent diagnosis
SELECT diagnostic, COUNT(*) AS lesions FROM table2
GROUP BY diagnostic ORDER BY lesions DESC;

-- 2. Growing lesions
SELECT COUNT(*) AS growing_lesions FROM table2 WHERE grew = TRUE;

-- 3. Symptoms
SELECT SUM(CASE WHEN itch THEN 1 ELSE 0 END) AS itch,
 SUM(CASE WHEN elevation THEN 1 ELSE 0 END) AS elevation,
 SUM(CASE WHEN grew THEN 1 ELSE 0 END) AS grew,
 SUM(CASE WHEN bleed THEN 1 ELSE 0 END) AS bleed,
 SUM(CASE WHEN hurt THEN 1 ELSE 0 END) AS hurt,
 SUM(CASE WHEN changed THEN 1 ELSE 0 END) AS changed
FROM table2;

-- 4. Biopsied lesions
SELECT COUNT(*) AS biopsied_lesions FROM table2 WHERE biopsed = TRUE;

-- 5. Average lesion diameter by diagnosis
SELECT diagnostic, ROUND(AVG(diameter_1)::numeric,2) AS avg_diameter_1,
 ROUND(AVG(diameter_2)::numeric,2) AS avg_diameter_2
FROM table2 GROUP BY diagnostic ORDER BY avg_diameter_1 DESC;

-- TASK 3: ENVIRONMENTAL HEALTHCARE ANALYSIS
-- 1. Body region with highest diagnosed cases
SELECT region, COUNT(*) AS cases FROM table2
GROUP BY region ORDER BY cases DESC;

-- 2. No piped water
SELECT COUNT(*) AS no_piped_water FROM table1 WHERE has_piped_water = FALSE;

-- 3. No sewage system
SELECT COUNT(*) AS no_sewage_system FROM table1 WHERE has_sewage_system = FALSE;

-- 4. Biopsied lesions by body region
SELECT region, COUNT(*) AS biopsied_lesions FROM table2
WHERE biopsed = TRUE GROUP BY region ORDER BY biopsied_lesions DESC;

-- 5. Sanitation and malignant share
SELECT has_piped_water, has_sewage_system, COUNT(*) AS lesions,
 ROUND(100.0 * AVG(CASE WHEN diagnostic IN ('BCC','SCC','MEL') THEN 1 ELSE 0 END),1) AS malignant_percentage
FROM table1 p JOIN table2 l ON p.patient_id = l.patient_id
GROUP BY has_piped_water, has_sewage_system;

-- TASK 4: LIFESTYLE AND BEHAVIOURAL RISK
-- 1. Smokers
SELECT COUNT(*) AS smokers FROM table1 WHERE smoke = TRUE;
-- 2. Alcohol drinkers
SELECT COUNT(*) AS drinkers FROM table1 WHERE drink = TRUE;
-- 3. Diagnosis among smokers
SELECT diagnostic, COUNT(*) AS cases
FROM table1 p JOIN table2 l ON p.patient_id = l.patient_id
WHERE smoke = TRUE GROUP BY diagnostic ORDER BY cases DESC;
-- 4. Percentage of smokers who drink
SELECT ROUND(100.0 * SUM(CASE WHEN smoke AND drink THEN 1 ELSE 0 END)
 / NULLIF(SUM(CASE WHEN smoke THEN 1 ELSE 0 END),0),2) AS percentage
FROM table1;
-- 5. Smoke and drink compared with neither
SELECT CASE WHEN smoke AND drink THEN 'Both smoke and drink'
 WHEN smoke THEN 'Smoke only' WHEN drink THEN 'Drink only' ELSE 'Neither' END AS lifestyle_group,
 COUNT(*) AS lesions,
 ROUND(100.0 * AVG(CASE WHEN diagnostic IN ('BCC','SCC','MEL') THEN 1 ELSE 0 END),1) AS malignant_percentage
FROM table1 p JOIN table2 l ON p.patient_id = l.patient_id
GROUP BY lifestyle_group ORDER BY malignant_percentage DESC;
-- 6. Other risk factors
SELECT 'Pesticide exposure' AS factor, COUNT(*) AS lesions,
 ROUND(100.0 * AVG(CASE WHEN diagnostic IN ('BCC','SCC','MEL') THEN 1 ELSE 0 END),1) AS malignant_percentage
FROM table1 p JOIN table2 l ON p.patient_id=l.patient_id WHERE pesticide=TRUE
UNION ALL
SELECT 'Previous skin cancer', COUNT(*),
 ROUND(100.0 * AVG(CASE WHEN diagnostic IN ('BCC','SCC','MEL') THEN 1 ELSE 0 END),1)
FROM table1 p JOIN table2 l ON p.patient_id=l.patient_id WHERE skin_cancer_history=TRUE;
