-- HR EMPLOYEE ANALYSIS – SQL PROJECT
-- Database : hr_db
-- Table    : employee_attrition

-- 0) DATABASE & TABLE DEFINITION
CREATE DATABASE IF NOT EXISTS hr_db;
USE hr_db;

CREATE TABLE employee_attrition (
    emp_id                INT,
    satisfaction_level    DECIMAL(4,2),
    last_evaluation       DECIMAL(4,2),
    number_project        INT,
    average_montly_hours  INT,
    time_spend_company    INT,
    work_accident         TINYINT,
    promotion_last_5years TINYINT,
    dept                  VARCHAR(50),
    salary                VARCHAR(10)
);

-- 1) BASIC SANITY CHECKS
USE hr_db;

-- How many rows do we have?
SELECT COUNT(*) FROM employee_attrition;

-- Quick sample of the data
SELECT * FROM employee_attrition LIMIT 5;


-- 2) DEPARTMENT-LEVEL SUMMARY
-- KPIs by department (headcount, satisfaction, performance, workload, tenure)
SELECT
    dept                                   AS department,
    COUNT(*)                               AS employee_count,
    ROUND(AVG(satisfaction_level), 3)      AS avg_satisfaction_score,
    ROUND(AVG(last_evaluation), 3)         AS avg_performance_score,
    ROUND(AVG(number_project), 2)          AS avg_project_count,
    ROUND(AVG(average_montly_hours), 1)    AS avg_monthly_work_hours,
    ROUND(AVG(time_spend_company), 2)      AS avg_tenure_years
FROM employee_attrition
GROUP BY dept
ORDER BY avg_satisfaction_score ASC;


-- 3) SALARY-LEVEL SUMMARY
-- KPIs by salary band (low / medium / high)
USE hr_db;

SELECT
    salary                             AS salary_level,
    COUNT(*)                           AS employee_count,
    ROUND(AVG(satisfaction_level), 3)  AS avg_satisfaction_score,
    ROUND(AVG(last_evaluation), 3)     AS avg_performance_score,
    ROUND(AVG(average_montly_hours),1) AS avg_monthly_work_hours,
    ROUND(AVG(time_spend_company),2)   AS avg_tenure_years,
    ROUND(AVG(work_accident) * 100,2)  AS accident_rate_percent,
    ROUND(AVG(promotion_last_5years)*100,2) AS promotion_rate_percent
FROM employee_attrition
GROUP BY salary
ORDER BY 
    CASE salary
        WHEN 'low' THEN 1
        WHEN 'medium' THEN 2
        WHEN 'high' THEN 3
        ELSE 4
    END;


-- 4) TENURE BUCKET ANALYSIS
-- KPIs by time spent in the company (0–2, 3–5, 6+ years)
USE hr_db;

SELECT
    CASE
        WHEN time_spend_company <= 2 THEN '0-2 years'
        WHEN time_spend_company BETWEEN 3 AND 5 THEN '3-5 years'
        ELSE '6+ years'
    END AS tenure_bucket,
    COUNT(*)                              AS employee_count,
    ROUND(AVG(satisfaction_level), 3)     AS avg_satisfaction_score,
    ROUND(AVG(average_montly_hours), 1)   AS avg_monthly_work_hours,
    ROUND(AVG(promotion_last_5years)*100,2) AS promotion_rate_percent
FROM employee_attrition
GROUP BY tenure_bucket
ORDER BY 
    CASE tenure_bucket
        WHEN '0-2 years' THEN 1
        WHEN '3-5 years' THEN 2
        ELSE 3
    END;
    
    -- 5) WORKLOAD BUCKET ANALYSIS
-- KPIs grouped by monthly working hours (low / normal / high workload).
USE hr_db;

SELECT
    CASE
        WHEN average_montly_hours < 160 THEN 'Low workload (<160)'
        WHEN average_montly_hours BETWEEN 160 AND 220 THEN 'Normal workload (160-220)'
        ELSE 'High workload (>220)'
    END AS workload_bucket,
    COUNT(*)                           AS employee_count,
    ROUND(AVG(satisfaction_level), 3)  AS avg_satisfaction_score,
    ROUND(AVG(last_evaluation), 3)     AS avg_performance_score,
    ROUND(AVG(average_montly_hours),1) AS avg_monthly_work_hours
FROM employee_attrition
GROUP BY workload_bucket
ORDER BY 
    CASE workload_bucket
        WHEN 'Low workload (<160)' THEN 1
        WHEN 'Normal workload (160-220)' THEN 2
        ELSE 3
    END;


-- 6) DEPARTMENT x SALARY MATRIX
-- Headcount by department and salary level (low / medium / high).
USE hr_db;

SELECT
    dept        AS department,
    salary      AS salary_level,
    COUNT(*)    AS employee_count
FROM employee_attrition
GROUP BY dept, salary
ORDER BY 
    dept,
    CASE salary
        WHEN 'low' THEN 1
        WHEN 'medium' THEN 2
        WHEN 'high' THEN 3
        ELSE 4
    END;


-- 7) SIMPLE RISK FLAGS (ENGAGEMENT / OVERWORK / NO PROGRESSION)
-- Define simple binary flags for each employee:
--   - low_satisfaction_flag : satisfaction_level < 0.50
--   - long_hours_flag       : average_montly_hours > 220
--   - no_promo_flag         : time_spend_company >= 4 AND no promotion in last 5 years
USE hr_db;

SELECT
    emp_id,
    dept,
    salary,
    satisfaction_level,
    last_evaluation,
    average_montly_hours,
    time_spend_company,
    promotion_last_5years,
    CASE WHEN satisfaction_level < 0.50 THEN 1 ELSE 0 END AS low_satisfaction_flag,
    CASE WHEN average_montly_hours > 220 THEN 1 ELSE 0 END AS long_hours_flag,
    CASE WHEN time_spend_company >= 4 AND promotion_last_5years = 0 THEN 1 ELSE 0 END AS no_promo_flag
FROM employee_attrition
LIMIT 50;  -- preview of how the flags look


-- 8) SIMPLE RISK SCORE & TOP 50 HIGH-RISK EMPLOYEES
-- Risk score (rule-based):
--   total_risk_score =
--       2 * low_satisfaction_flag
--     + 2 * long_hours_flag
--     + 1 * no_promo_flag
-- Higher score = more at-risk profile from an HR perspective.
USE hr_db;

SELECT
    emp_id,
    dept,
    salary,
    satisfaction_level,
    last_evaluation,
    average_montly_hours,
    time_spend_company,
    promotion_last_5years,

    CASE WHEN satisfaction_level < 0.50 THEN 1 ELSE 0 END AS low_satisfaction_flag,
    CASE WHEN average_montly_hours > 220 THEN 1 ELSE 0 END AS long_hours_flag,
    CASE WHEN time_spend_company >= 4 AND promotion_last_5years = 0 THEN 1 ELSE 0 END AS no_promo_flag,

    (CASE WHEN satisfaction_level < 0.50 THEN 1 ELSE 0 END) * 2
  + (CASE WHEN average_montly_hours > 220 THEN 1 ELSE 0 END) * 2
  + (CASE WHEN time_spend_company >= 4 AND promotion_last_5years = 0 THEN 1 ELSE 0 END) * 1
    AS total_risk_score
FROM employee_attrition
ORDER BY total_risk_score DESC,
         satisfaction_level ASC,
         average_montly_hours DESC
LIMIT 50;