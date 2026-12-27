# Healthcare-data-cleaning-and-analysis-mysql
Healthcare Data Cleaning and Analysis project using MySQL. Includes data cleaning, data standardization, SQL queries, JOINs, subqueries, CTEs, window functions, and insights from healthcare data.
# Healthcare Data Cleaning and Analysis using MySQL

## Project Overview

This project focuses on cleaning, transforming, and analyzing healthcare data using **MySQL**. The main objective is to improve data quality and extract meaningful insights related to patient admissions, hospital departments, diagnoses, and billing.

## Dataset

The project uses the Healthcare Data Cleaning – Hard dataset from Kaggle.

The database contains four related tables:

- **Patients:** Patient details, gender, date of birth, contact information, and insurance provider.
- **Admissions:** Patient admission dates, discharge dates, departments, and doctor IDs.
- **Diagnoses:** Diagnosis codes, descriptions, and severity levels.
- **Billing:** Billing amounts, charge types, payment status, and payment dates.

## Data Cleaning

The following data cleaning activities were performed using MySQL:

- Identified and removed duplicate records.
- Handled missing and inconsistent values.
- Standardized gender, insurance providers, payment statuses, and other categorical values.
- Cleaned phone numbers and email addresses.
- Converted date columns into appropriate DATE data types.
- Converted billing amounts into DECIMAL data types.
- Checked primary keys, foreign key relationships, and data consistency.
- Preserved original raw columns for comparison with cleaned data.

## SQL Analysis

A total of **16 SQL analysis queries** were developed to explore the healthcare data.

SQL concepts used:

- SELECT, WHERE and ORDER BY
- Aggregate functions (COUNT, SUM, AVG, MIN, MAX)
- GROUP BY and HAVING
- INNER JOIN and multiple-table JOINs
- Subqueries
- Common Table Expressions (CTEs)
- Window functions and RANK()
- Date functions and DATEDIFF()

## Key Insights

- General Surgery recorded the highest number of admissions (255).
- Male patients had slightly more admissions (873) than female patients (855).
- Cardiology had the highest average hospital stay (22.07 days).
- General Surgery recorded the highest total billing amount.
- Paid records accounted for the highest recorded billing amount.
- A total of 513 patients had multiple hospital admissions.
- July recorded the highest number of monthly admissions (199).

## Recommendations

- Allocate hospital resources based on department workload and admission trends.
- Monitor pending and overdue payments to improve billing management.
- Review repeated patient admissions to understand follow-up care needs.

## Tools Used

- MySQL
- MySQL Workbench
- Kaggle Dataset

## Learning Outcomes

Through this project, I gained practical experience in SQL-based data cleaning, data transformation, relational database operations, and data analysis. I also improved my understanding of how SQL can be used to identify patterns and generate meaningful insights from real-world-style datasets.

## Conclusion

This project provided hands-on experience in working with relational healthcare data using MySQL. It helped strengthen my SQL skills and develop a better understanding of the data cleaning and analysis process.
