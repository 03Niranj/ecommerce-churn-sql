🛒 E-Commerce Customer Churn Analysis — SQL
End-to-end SQL project analyzing e-commerce customer churn behavior —
covering data cleaning, transformation, feature engineering, and
18 business insight queries.

📌 Project Overview
This project uses MySQL to analyze an e-commerce customer dataset and
identify key factors driving customer churn. The workflow covers the
complete analytics pipeline — from raw data ingestion and cleaning to
advanced business queries involving joins, subqueries, aggregations,
and CASE statements.

🗂️ Project Workflow
🛠️ Tools & Technologies

| Category       | Details                                      |
|----------------|----------------------------------------------|
| Database       | MySQL                                        |
| Techniques     | DDL, DML, Joins, Subqueries, Aggregations    |
| Concepts       | Data Cleaning, Feature Engineering, Churn Analysis |

🔍 Key Steps Performed
1. 🧹 Data Cleaning
- Created a working copy of the raw table to preserve original data
- Imputed NULL values in Tenure, WarehouseToHome, HourSpendOnApp,
  OrderAmountHikeFromlastYear, DaySinceLastOrder using column averages
- Standardized inconsistent categorical values:
  - `PreferredLoginDevice`: Phone/Mobile Phone → Mobile Phone
  - `PreferredPaymentMode`: COD/Cash on Delivery → Cash on Delivery,
    CC → Credit Card
  - `PreferedOrderCat`: Mobile/Mobile Phone → Mobile Phone

2. ⚙️ Feature Engineering
- `ChurnStatus`: Converted BIT(0/1) → readable VARCHAR (Churned/Stayed)
- `ComplaintReceived`: Converted BIT → Yes/No
- `TenureCategory`: Bucketed Tenure into New/Regular/Senior/Veteran Customer
- `EngagementLevel`: Classified HoursSpentOnApp as Low/Medium/High Engagement
- `TransactionFrequency`: Bucketed OrderCount as Low/Medium/High/Very High

3. 📊 Business Analysis (18 Queries)

| Q#  | Business Question |
|-----|-------------------|
| Q1  | Overall churn rate |
| Q2  | Average tenure by city tier |
| Q3  | Customers who never logged in on mobile |
| Q4  | Customers who complained and churned |
| Q5  | State-wise satisfaction scores ranked |
| Q6  | Customers who shopped from all categories |
| Q7  | Churned customers by marital status and active address |
| Q8  | Customers with above-average cashback |
| Q9  | Customers inactive for 30+ days who complained |
| Q10 | Max hours spent on app per order category |
| Q11 | Total orders by Credit Card users with max satisfaction |
| Q12 | Avg satisfaction of customers who complained |
| Q13 | Order categories preferred by high coupon users |
| Q14 | Top 3 categories by average cashback |
| Q15 | Payment modes of customers with ~10 month tenure & 500+ orders |
| Q16 | Churn breakdown by warehouse-to-home distance category |
| Q17 | Orders of married Tier-1 customers with above-average order count |
| Q18 | Return details joined with churned & complaining customers |

📊 Key Insights
- Customers with shorter tenure (New customers) show significantly
  higher churn rates
- Complaints are strongly correlated with churn behavior
- Customers preferring Mobile Phone login are more likely to churn
- Far distance from warehouse is associated with higher churn
- High cashback amounts are linked to lower churn rates
- Single customers churn more compared to married customers

👩‍💻 Author
Niranjani
BE Computer Science Engineering — Anna University (2025)
📧 niranjani1303@gmail.com
🔗 [LinkedIn](https://linkedin.com/in/niranjani)
🐙 [GitHub](https://github.com/03Niranj)
