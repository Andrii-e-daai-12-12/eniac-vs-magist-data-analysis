USE magist;


/* =============================================================================
   1. PRODUCT CATEGORIES AND SALES
   ============================================================================= */

/*
BUSINESS QUESTION 1.1
What categories of tech products does Magist have?

Output:
- product_category
- number_of_products
*/

SELECT
    pcnt.product_category_name_english AS product_category,
    COUNT(DISTINCT p.product_id) AS number_of_products
FROM products AS p
LEFT JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
GROUP BY pcnt.product_category_name_english
ORDER BY number_of_products DESC
;


/*
BUSINESS QUESTION 1.2
How many items from these tech categories have been sold (within the time window of the database snapshot)?

Output:
- total_tech_items_sold
*/
SELECT
    COUNT(*) AS total_tech_items_sold
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
  AND o.order_status = 'delivered'
  ;


/*
BUSINESS QUESTION 1.3
What percentage does that represent from the overall number of products sold?

Output:
- tech_item_percentage
*/
SELECT
    (
        SELECT COUNT(*) 
        FROM orders AS o
        INNER JOIN order_items AS oi
            ON oi.order_id = o.order_id
        INNER JOIN products AS p
            ON p.product_id = oi.product_id
        INNER JOIN product_category_name_translation AS pcnt
            ON pcnt.product_category_name = p.product_category_name
        WHERE pcnt.product_category_name_english IN (
            'computers',
            'computers_accessories',
            'telephony'
        )
        AND o.order_status = 'delivered'
    )
    /
    (
        SELECT COUNT(*)
        FROM orders AS o
        INNER JOIN order_items AS oi
            ON oi.order_id = o.order_id
        WHERE o.order_status = 'delivered'
    ) * 100 AS tech_item_percentage
    ;


/*
BUSINESS QUESTION 1.4
What’s the average price of the products being sold?

Output:
- average_item_price
*/
SELECT
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
;


/*
BUSINESS QUESTION 1.5
What’s the average price of the tech products being sold

Output:
- average_tech_item_price
*/
SELECT
    ROUND(AVG(oi.price), 2) AS average_technology_product_price
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
AND o.order_status = 'delivered'
;


/*
BUSINESS QUESTION 1.6
Are expensive tech products popular (items cost more than 1,000)?

Output:
- expensive_tech_items_sold
*/
SELECT
    COUNT(*) AS expensive_tech_items_sold
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
  AND o.order_status = 'delivered'
  AND oi.price > 1000
  ;


/*
BUSINESS QUESTION 1.7
What percentage of delivered tech items cost more than 1,000?

Output:
- expensive_tech_item_percentage
*/
SELECT
    ROUND(
        100.0 * SUM(CASE WHEN oi.price > 1000 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS expensive_tech_item_percentage
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
  AND o.order_status = 'delivered'
  ;


/* =============================================================================
   2. SELLER ANALYSIS
   ============================================================================= */

/*
BUSINESS QUESTION 2.1
How many months of data are included in the Magist orders table?

Output:
- months_of_data

Note: This counts distinct calendar months containing an order.
*/
SELECT
    COUNT(
        DISTINCT DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
    ) AS months_of_data
FROM orders
WHERE order_purchase_timestamp IS NOT NULL
;


/*
BUSINESS QUESTION 2.2
How many sellers are there in total?

Output:
- total_sellers
*/
SELECT
    COUNT(DISTINCT seller_id) AS total_sellers
FROM sellers
;


/*
BUSINESS QUESTION 2.3
How many sellers have sold products in the selected tech categories?

Output:
- tech_sellers
*/
SELECT
    COUNT(DISTINCT oi.seller_id) AS tech_sellers
FROM order_items AS oi
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
     -- Optional: 'electronics', 'tablets_printing_image', 'audio'
)
;


/*
BUSINESS QUESTION 2.4
What percentage of all registered sellers have sold tech products?

Output:
- tech_seller_percentage
*/
SELECT
(SELECT 
count(DISTINCT oi.seller_id) as tech_sellers
FROM sellers as s
INNER JOIN order_items as oi
  ON s.seller_id = oi.seller_id
INNER JOIN products as p
  ON p.product_id = oi.product_id
INNER JOIN  product_category_name_translation as pcnt
  ON  pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english in ( 'computers',
                                            'computers_accessories',
                                            'telephony'))
/
(SELECT 
count(DISTINCT seller_id) as total_sellers
FROM sellers as s)
* 100 as tech_seller_percentage
;


/*
BUSINESS QUESTION 2.5
What is the total amount earned by all sellers?

Output:
- total_seller_revenue

Revenue uses order_items.price and excludes freight.
*/
SELECT
    ROUND(SUM(oi.price), 2) AS total_seller_revenue -- freight may not belong to seller revenue, because shipping fees can be used to cover logistics costs.
FROM order_items AS oi
INNER JOIN orders AS o
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
;


/*
BUSINESS QUESTION 2.6
What is the total amount earned by all Tech sellers?

Output:
- total_tech_revenue
*/
SELECT
    ROUND(SUM(oi.price), 2) AS total_tech_revenue -- freight may not belong to seller revenue, because shipping fees can be used to cover logistics costs.
FROM order_items AS oi
INNER JOIN orders AS o
    ON o.order_id = oi.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
  AND o.order_status = 'delivered'
  ;


/*
BUSINESS QUESTION 2.7
Can you work out the average monthly income of all sellers?

Output:
- average_monthly_revenue_all_sellers

The average is calculated from monthly revenue totals grouped by the month
of customer delivery. Only months with delivered orders are represented.
*/
SELECT
    ROUND(AVG(monthly_revenue), 2) AS average_monthly_revenue_all_sellers
FROM (
    SELECT
        DATE_FORMAT(o.order_delivered_customer_date, '%Y-%m') AS delivery_month,
        SUM(oi.price) AS monthly_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY DATE_FORMAT(o.order_delivered_customer_date, '%Y-%m')
) AS monthly_revenue_by_month
;


/*
BUSINESS QUESTION 2.8
Can you work out the average monthly income of Tech sellers?

Output:
- average_monthly_tech_revenue

The average is calculated from monthly revenue totals grouped by the month
of customer delivery. Only months with delivered tech orders are represented.
*/
SELECT
    ROUND(AVG(monthly_revenue), 2) AS average_monthly_tech_revenue
FROM (
    SELECT
        DATE_FORMAT(o.order_delivered_customer_date, '%Y-%m') AS delivery_month,
        SUM(oi.price) AS monthly_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON o.order_id = oi.order_id
    INNER JOIN products AS p
        ON p.product_id = oi.product_id
    INNER JOIN product_category_name_translation AS pcnt
        ON pcnt.product_category_name = p.product_category_name
    WHERE pcnt.product_category_name_english IN (
        'computers',
        'computers_accessories',
        'telephony'
    )
      AND o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY DATE_FORMAT(o.order_delivered_customer_date, '%Y-%m')
) AS monthly_tech_revenue_by_month
;


/* =============================================================================
   3. DELIVERY PERFORMANCE
   ============================================================================= */

/*
BUSINESS QUESTION 3.1
What’s the average time between the order being placed and the product being delivered?

Output:
- average_delivery_days
*/
SELECT
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                DAY,
                order_purchase_timestamp,
                order_delivered_customer_date
            )
        ),
        2
    ) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  ;
   
  
/*
BUSINESS QUESTION 3.2
How many orders are delivered on time vs orders delivered with a delay?

Output:
- delivery_status
- number_of_orders

An order is on time when the actual delivery date is on or before the
estimated delivery date.
*/   
SELECT
    CASE
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 'delivered_on_time'
        ELSE 'delayed_delivery'
    END AS delivery_status,
    COUNT(*) AS number_of_orders
FROM orders AS o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY
    CASE
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 'delivered_on_time'
        ELSE 'delayed_delivery'
    END
ORDER BY number_of_orders DESC
;


/*
BUSINESS QUESTION 3.3
Is there any pattern for delayed orders, e.g. big products being delayed more often?

Output:
- product_size_category
- delivered_items
- delayed_items
- delayed_item_percentage

The size categories are based on product volume divided by 4,000. The
percentage uses all delivered items in each size category as its denominator.
*/
SELECT
    size_groups.product_size_category,
    COUNT(*) AS delivered_items,
    SUM(size_groups.is_delayed) AS delayed_items,
    ROUND(
        100.0 * SUM(size_groups.is_delayed) / COUNT(*),
        2
    ) AS delayed_item_percentage
FROM (
    SELECT
        CASE
            WHEN (
                p.product_length_cm
                * p.product_width_cm
                * p.product_height_cm
            ) / 4000 <= 1 THEN 'small'
            WHEN (
                p.product_length_cm
                * p.product_width_cm
                * p.product_height_cm
            ) / 4000 <= 5 THEN 'medium'
            WHEN (
                p.product_length_cm
                * p.product_width_cm
                * p.product_height_cm
            ) / 4000 <= 15 THEN 'large'
            ELSE 'extra_large'
        END AS product_size_category,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
                THEN 1
            ELSE 0
        END AS is_delayed
    FROM products AS p
    INNER JOIN order_items AS oi
        ON oi.product_id = p.product_id
    INNER JOIN orders AS o
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
      AND p.product_length_cm IS NOT NULL
      AND p.product_width_cm IS NOT NULL
      AND p.product_height_cm IS NOT NULL
) AS size_groups
GROUP BY size_groups.product_size_category
ORDER BY delayed_item_percentage DESC
;


/* =============================================================================
   4. TECH SELLER PERFORMANCE
   ============================================================================= */

/*
REPORTING PERIOD
2017-04-01 inclusive to 2018-04-01 exclusive (12 months).
The date filter uses customer delivery date, matching the original analysis.
*/


/*
BUSINESS QUESTION 4.1
Which 10 tech sellers generated the highest total revenue during the
reporting period?

Output:
- seller_id
- total_tech_revenue
*/
SELECT
    oi.seller_id,
    ROUND(SUM(oi.price), 2) AS total_tech_revenue
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
  AND o.order_status = 'delivered'
  AND o.order_delivered_customer_date >= '2017-04-01'
  AND o.order_delivered_customer_date < '2018-04-01'
GROUP BY oi.seller_id
ORDER BY total_tech_revenue DESC
LIMIT 10
;


/*
BUSINESS QUESTION 4.2
Which 10 tech sellers had the highest average monthly revenue during the
12-month reporting period?

Output:
- seller_id
- average_monthly_tech_revenue

Revenue is divided by 12 because the reporting window is exactly 12 months.
This metric treats months without sales as zero for the selected 12-month
period.
*/
SELECT
    oi.seller_id,
    ROUND(SUM(oi.price) / 12, 2) AS average_monthly_tech_revenue
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
    ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
    'computers',
    'computers_accessories',
    'telephony'
)
  AND o.order_status = 'delivered'
  AND o.order_delivered_customer_date >= '2017-04-01'
  AND o.order_delivered_customer_date < '2018-04-01'
GROUP BY oi.seller_id
ORDER BY average_monthly_tech_revenue DESC
LIMIT 10
;


/*
BUSINESS QUESTION 4.3
What is the average order value for each tech seller during the reporting
period?

Output:
- seller_id
- average_tech_order_value

First, item prices are summed per seller and order. Then the average of those
order totals is calculated for each seller.
*/
SELECT
    seller_orders.seller_id,
    ROUND(AVG(seller_orders.order_tech_value), 2) AS average_tech_order_value
FROM (
    SELECT
        oi.seller_id,
        oi.order_id,
        SUM(oi.price) AS order_tech_value
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON oi.order_id = o.order_id
    INNER JOIN products AS p
        ON p.product_id = oi.product_id
    INNER JOIN product_category_name_translation AS pcnt
        ON pcnt.product_category_name = p.product_category_name
    WHERE pcnt.product_category_name_english IN (
        'computers',
        'computers_accessories',
        'telephony'
    )
      AND o.order_status = 'delivered'
      AND o.order_delivered_customer_date >= '2017-04-01'
      AND o.order_delivered_customer_date < '2018-04-01'
    GROUP BY
        oi.seller_id,
        oi.order_id
) AS seller_orders
GROUP BY seller_orders.seller_id
ORDER BY average_tech_order_value DESC
LIMIT 10
;

