/*
 Question 1:
What is the overall profile and purchasing performance
of the customer base?
*/

SELECT
    COUNT(*) AS total_customers,

    ROUND(AVG(age),1) AS average_age,
    MIN(age) AS youngest_customer,
    MAX(age) AS oldest_customer,

    ROUND(AVG(annual_income),2) AS average_income,
    MIN(annual_income) AS minimum_income,
    MAX(annual_income) AS maximum_income,

    ROUND(SUM(purchase_amount),2) AS total_revenue,
    ROUND(AVG(purchase_amount),2) AS average_purchase,
    MIN(purchase_amount) AS minimum_purchase,
    MAX(purchase_amount) AS maximum_purchase,

    ROUND(AVG(purchase_frequency),2) AS average_purchase_frequency,

    ROUND(AVG(loyalty_score),2) AS average_loyalty_score,

    ROUND(
        SUM(purchase_amount)/COUNT(*),
        2
    ) AS revenue_per_customer
FROM customer_behaviours;

/*
 Question 2:
Which regions contribute the most to revenue, and how
do they compare in customer value and engagement?
*/

WITH regional_summary AS (
    SELECT
        region,
        COUNT(*) AS total_customers,
        ROUND(SUM(purchase_amount),2) AS total_revenue,
        ROUND(AVG(purchase_amount),2) AS average_purchase,
        ROUND(AVG(annual_income),2) AS average_income,
        ROUND(AVG(loyalty_score),2) AS average_loyalty,
        ROUND(AVG(purchase_frequency),2) AS average_frequency
    FROM customer_behaviours
    GROUP BY region
)

SELECT
    region,
    total_customers,
    total_revenue,
    average_purchase,
    average_income,
    average_loyalty,
    average_frequency,

    ROUND(
        (total_revenue /
        SUM(total_revenue) OVER()) * 100,
        2
    ) AS revenue_percentage,

    RANK() OVER(
        ORDER BY total_revenue DESC
    ) AS revenue_rank

FROM regional_summary
ORDER BY revenue_rank;

/*
 Question 3:
Which age segment contributes the most revenue and
demonstrates the strongest purchasing behaviour?
*/

WITH age_segment AS (
    SELECT
        CASE
            WHEN age BETWEEN 22 AND 30 THEN '22-30 (Young Adults)'
            WHEN age BETWEEN 31 AND 40 THEN '31-40 (Adults)'
            WHEN age BETWEEN 41 AND 50 THEN '41-50 (Middle-Aged Adults)'
            ELSE '51-55 (Older Adults)'
        END AS age_group,

        purchase_amount,
        annual_income,
        loyalty_score,
        purchase_frequency
    FROM customer_behaviours
),

age_summary AS (
    SELECT
        age_group,
        COUNT(*) AS total_customers,
        ROUND(SUM(purchase_amount),2) AS total_revenue,
        ROUND(AVG(purchase_amount),2) AS average_purchase,
        ROUND(AVG(annual_income),2) AS average_income,
        ROUND(AVG(loyalty_score),2) AS average_loyalty,
        ROUND(AVG(purchase_frequency),2) AS average_frequency
    FROM age_segment
    GROUP BY age_group
)

SELECT
    age_group,
    total_customers,
    total_revenue,
    average_purchase,
    average_income,
    average_loyalty,
    average_frequency,

    ROUND(
        (total_revenue / SUM(total_revenue) OVER()) * 100,
        2
    ) AS revenue_percentage,

    RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS revenue_rank

FROM age_summary
ORDER BY revenue_rank;

/*
 Question 4:
Business Question:
Does annual income influence customer purchasing
behaviour and loyalty?
*/

WITH income_tiers AS (
    SELECT
        user_id,
        annual_income,
        purchase_amount,
        purchase_frequency,
        loyalty_score,

        NTILE(3) OVER (ORDER BY annual_income) AS income_tier
    FROM customer_behaviours
),

income_summary AS (
    SELECT
        CASE
            WHEN income_tier = 1 THEN 'Low Income'
            WHEN income_tier = 2 THEN 'Middle Income'
            WHEN income_tier = 3 THEN 'High Income'
        END AS income_group,

        COUNT(*) AS total_customers,
        ROUND(AVG(annual_income),2) AS average_income,
        ROUND(SUM(purchase_amount),2) AS total_revenue,
        ROUND(AVG(purchase_amount),2) AS average_purchase,
        ROUND(AVG(purchase_frequency),2) AS average_frequency,
        ROUND(AVG(loyalty_score),2) AS average_loyalty
    FROM income_tiers
    GROUP BY income_tier
)

SELECT
    income_group,
    total_customers,
    average_income,
    total_revenue,
    average_purchase,
    average_frequency,
    average_loyalty,

    ROUND(
        (total_revenue / SUM(total_revenue) OVER()) * 100,
        2
    ) AS revenue_percentage,

    RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS revenue_rank

FROM income_summary
ORDER BY revenue_rank;
            

/*
 Question 5:
How does customer loyalty influence purchasing behaviour
and revenue?
*/

WITH loyalty_summary AS (
    SELECT
        CASE
            WHEN loyalty_score BETWEEN 3.0 AND 4.9 THEN 'Low Loyalty'
            WHEN loyalty_score BETWEEN 5.0 AND 7.4 THEN 'Medium Loyalty'
            WHEN loyalty_score BETWEEN 7.5 AND 9.5 THEN 'High Loyalty'
        END AS loyalty_level,

        COUNT(*) AS total_customers,
        ROUND(SUM(purchase_amount),2) AS total_revenue,
        ROUND(AVG(purchase_amount),2) AS average_purchase,
        ROUND(AVG(annual_income),2) AS average_income,
        ROUND(AVG(purchase_frequency),2) AS average_frequency,
        ROUND(AVG(loyalty_score),2) AS average_loyalty

    FROM customer_behaviours
    GROUP BY loyalty_level
)

SELECT
    loyalty_level,
    total_customers,
    total_revenue,
    average_purchase,
    average_income,
    average_frequency,
    average_loyalty,

    ROUND(
        (total_revenue / SUM(total_revenue) OVER()) * 100,
        2
    ) AS revenue_percentage

FROM loyalty_summary
ORDER BY total_revenue DESC;

/*
 Question 6:
Who are the company's top-performing customers based on
their purchasing behaviour?
*/

WITH customer_value AS (
    SELECT
        user_id,
        region,
        age,
        annual_income,
        purchase_amount,
        purchase_frequency,
        loyalty_score,

        (purchase_amount * purchase_frequency * loyalty_score) AS customer_value_score
    FROM customer_behaviours
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY customer_value_score DESC
    ) AS customer_rank,

    user_id,
    region,
    age,
    annual_income,
    purchase_amount,
    purchase_frequency,
    loyalty_score,

    ROUND(customer_value_score,2) AS customer_value_score

FROM customer_value
ORDER BY customer_rank
LIMIT 10;

/*
Question 7:
Which customer segments should the business prioritize
for marketing and retention strategies?
*/

WITH customer_segments AS (
    SELECT
        region,

        CASE
            WHEN loyalty_score BETWEEN 3.0 AND 4.9 THEN 'Low Loyalty'
            WHEN loyalty_score BETWEEN 5.0 AND 7.4 THEN 'Medium Loyalty'
            WHEN loyalty_score BETWEEN 7.5 AND 9.5 THEN 'High Loyalty'
        END AS loyalty_level,

        purchase_amount,
        purchase_frequency,
        annual_income
    FROM customer_behaviours
),

segment_summary AS (
    SELECT
        region,
        loyalty_level,
        COUNT(*) AS total_customers,
        ROUND(SUM(purchase_amount),2) AS total_revenue,
        ROUND(AVG(purchase_amount),2) AS average_purchase,
        ROUND(AVG(purchase_frequency),2) AS average_frequency,
        ROUND(AVG(annual_income),2) AS average_income
    FROM customer_segments
    GROUP BY
        region,
        loyalty_level
)

SELECT
    region,
    loyalty_level,
    total_customers,
    total_revenue,
    average_purchase,
    average_frequency,
    average_income,

    ROUND(
        (total_revenue / SUM(total_revenue) OVER()) * 100,
        2
    ) AS revenue_percentage

FROM segment_summary
ORDER BY
    total_revenue DESC,
    average_purchase DESC;