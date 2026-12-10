# Olist Delivery Delays and Customer Satisfaction (SQL)

SQL analysis of the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) to answer one question: **where and when are deliveries late, and how does that relate to customer reviews?**

**Tools:** MySQL 8.0 (data modeling, joins, subqueries, CTEs, window functions, views)

## Data model

Seven related tables, linked with primary and foreign keys (`olist_schema.sql`).

![Entity relationship diagram](olist_erd.png)

## Data quality checks

| Check | Rows |
|---|---|
| Delivered orders without a delivery date (excluded) | 8 |
| Orders delivered before the purchase date | 0 |
| Orders without items | 775 |
| Orders without a review | 768 |
| Orders with more than one review | 547 |
| Products without a category (not in category analysis) | 610 |

The view `v_delivery` has one row per delivered order (96,470 orders, 6,534 late), with one average review score per order. It is ready for reporting tools such as Power BI.

## Key findings

### 1. Late orders get much lower reviews

| Delivery | Orders | Average review score |
|---|---|---|
| On time | 89,443 | 4.29 |
| Late | 6,381 (6.7%) | 2.27 |

### 2. Delays differ by state

| State | Orders | Late % |
|---|---|---|
| AL | 397 | 21.4 |
| MA | 717 | 17.4 |
| SE | 335 | 15.2 |
| PI | 476 | 13.9 |
| CE | 1,279 | 13.8 |

Rio de Janeiro (RJ) matters most for the business: 12,350 orders with 12.1% late.

### 3. Delays spike in certain months

- November 2017: 12.4% late, with 7,288 orders (possibly Black Friday demand)
- February 2018: 14.1% late
- March 2018: 19.0% late (the worst month)

Order volume alone does not explain this: January 2018 had 7,069 orders with only 5.7% late.

### 4. Product category makes little difference

The 10 categories with the highest late rates are all between 7.1% and 8.1%. Location and time show much larger gaps.

## Recommendations

1. Investigate carriers and routes for RJ first, then the high-rate states such as AL and MA.
2. Find out what happened in February and March 2018, and plan capacity before busy periods.
3. Warn customers early when an order is likely to miss its estimated date, then measure whether reviews improve.

## Notes

- Only delivered orders with a delivery date are included.
- "Late" means delivered on a later date than the estimated date.
- Review figures include only orders that have a review.
- Finding 1 averages all review rows, including orders with more than one review.
- The results show an association, not proof that delay alone causes low scores.

## How to run

1. Download the dataset and extract the CSV files to `C:\olist\`.
2. Create the database: `CREATE DATABASE olist;`
3. Enable local file loading in MySQL Workbench (`OPT_LOCAL_INFILE=1` in the connection's Advanced settings).
4. Run `olist_load.sql`, then `olist_schema.sql`, then `olist_analysis.sql`.
