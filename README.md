# HR Employee Analysis – SQL Project

## 1. Project Overview

This project performs exploratory HR analytics using pure SQL on an employee attrition-style dataset.  
The goal is to understand how employee satisfaction, performance, workload, tenure, department and salary level relate to each other, and to identify potential high-risk employee segments from an HR perspective.

The analysis is implemented entirely in SQL (MySQL), without using Python or BI tools.

---

## 2. Dataset

- **Database:** `hr_db`  
- **Table:** `employee_attrition`  
- **Source:** CSV file imported via MySQL Workbench “Table Data Import Wizard”.

**Main columns used in the analysis:**

- `emp_id` – Employee identifier  
- `satisfaction_level` – Employee satisfaction score (0–1)  
- `last_evaluation` – Last performance evaluation score (0–1)  
- `number_project` – Number of projects handled by the employee  
- `average_montly_hours` – Average monthly working hours  
- `time_spend_company` – Tenure in years  
- `work_accident` – Work accident history (0 = no, 1 = yes)  
- `promotion_last_5years` – Promotion in the last 5 years (0/1)  
- `dept` – Department  
- `salary` – Salary band (`low`, `medium`, `high`)

---

## 3. Tech Stack

- **Database:** MySQL  
- **Language:** SQL  
- **Tooling:** MySQL Workbench (for importing the CSV file and running queries)

---

## 4. SQL Analyses Implemented

The project is organized into several SQL blocks:

1. **Database & table definition**  
   - Create `hr_db` database and `employee_attrition` table structure.

2. **Basic sanity checks**  
   - Row count and preview of the first records to validate the import.

3. **Department-level summary**  
   - KPIs by department: headcount, average satisfaction, performance, workload and tenure.

4. **Salary-level summary**  
   - KPIs by salary band (`low`, `medium`, `high`): satisfaction, performance, working hours, tenure, accident rate and promotion rate.

5. **Tenure bucket analysis**  
   - Group employees into `0–2 years`, `3–5 years`, `6+ years` and compare satisfaction, workload and promotion rate across tenure buckets.

6. **Workload bucket analysis**  
   - Segment employees by monthly working hours:  
     `Low workload (<160)`, `Normal (160–220)`, `High workload (>220)`  
     and compare satisfaction and performance.

7. **Department × salary matrix**  
   - Headcount by department and salary band to see where low / high salaries are concentrated.

8. **Simple risk flags**  
   - Create binary flags for:
     - Low satisfaction (`satisfaction_level < 0.50`)
     - Long working hours (`average_montly_hours > 220`)
     - No promotion despite long tenure (`time_spend_company >= 4` and no promotion)

9. **Simple risk score & Top 50 high-risk employees**  
   - Build a simple rule-based risk score:
     - `2 * low_satisfaction_flag`
     - `+ 2 * long_hours_flag`
     - `+ 1 * no_promo_flag`  
   - Rank employees by this score to highlight potentially at-risk profiles.

---

## 5. How to Run

1. Create the database and table structure by running the SQL script section **0**.  
2. Import the CSV file into `hr_db.employee_attrition` using MySQL Workbench “Table Data Import Wizard”.  
3. Run the rest of the script (sections 1–8) in MySQL Workbench.  
4. Review the result sets of each query to interpret the HR insights.

---

## 6. Example Insights (to be adapted to your results)

> Note: The exact numbers depend on the dataset.  
> Replace the placeholders below with your real numbers from the queries.

- **Department differences:** Some departments show lower average satisfaction and higher workload compared to others, indicating potential burnout risk and need for targeted HR actions.  
- **Salary vs satisfaction:** Employees in the `low` salary band tend to have lower satisfaction scores and slightly higher working hours than `medium` and `high` salary bands, suggesting that pay may be a driver for engagement.  
- **Tenure & promotion:** Long-tenure employees (e.g., `6+ years`) with no promotion in the last 5 years tend to have lower satisfaction, which may indicate stagnation and potential turnover risk.  
- **High-risk profiles:** The risk-scoring query highlights a small group of employees with low satisfaction, high working hours and no promotion over several years. These employees may require proactive follow-up from HR (e.g., check-ins, workload review, career development discussions).

---

## 7. Possible Extensions

- Add attrition / churn label (if available) and compare these patterns between leavers vs stayers.  
- Add visualizations in a BI tool (Tableau, Power BI, etc.) using the same aggregations defined in SQL.  
- Refine the risk score weighting based on feedback from HR professionals.
