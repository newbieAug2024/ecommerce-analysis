# Brazilian E-Commerce Data Cleaning & Analysis Project

## 📋 Project Overview

This project demonstrates **professional data cleaning on a multi-table e-commerce dataset** with real business complexity. The dataset contains 5 interconnected tables representing customer orders, products, payments, and reviews from a major Brazilian e-commerce platform.

**Dataset Source:** Kaggle - Brazilian E-Commerce Public Dataset by Olist  
**Download:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

**Difficulty Level:** Advanced (Multiple tables, complex relationships)  
**Data Period:** 2016-2018  
**Total Records:** 100K+ orders, 30K+ products, 600K+ reviews

---

## 🎯 Project Goals

1. **Clean and integrate 5 messy tables** — orders, customers, products, payments, reviews
2. **Handle complex duplicates** — same order in multiple rows with different statuses
3. **Parse messy text** — product names, categories with special characters
4. **Fix date inconsistencies** — multiple date formats across tables
5. **Remove outliers** — negative prices, impossible dates, invalid values
6. **Answer business questions** — sales trends, customer behavior, payment analysis
7. **Create actionable insights** — via executive summary

---

## 📊 Expected Key Findings (After Cleaning)

| Metric | Expected Value |
|---|---|
| **Total Valid Orders** | ~97K (after removing duplicates/invalid) |
| **Total Unique Customers** | ~96K |
| **Total Reviews** | ~98K |
| **Average Order Value** | ~R$159 |
| **Most Popular Product Category** | bed_bath_table or health_beauty |
| **Top Payment Method** | credit_card |
| **Average Delivery Days** | ~12 days |
| **Orders Missing Reviews** | ~10K+ |
| **Duplicate Order Records** | ~3-5K |
| **Data Quality Issues Found** | 15+ types |

---

## 📁 Dataset Tables Included

### 1. **olist_orders_dataset.csv**
- `order_id`, `customer_id`, `order_status`, `order_purchase_timestamp`
- `order_approved_at`, `order_delivered_carrier_date`, `order_delivered_customer_date`
- `order_estimated_delivery_date`
- **Issues:** Multiple rows per order, date format inconsistencies, NULL delivered dates

### 2. **olist_customers_dataset.csv**
- `customer_id`, `customer_unique_id`, `customer_zip_code_prefix`
- `customer_city`, `customer_state`
- **Issues:** Duplicate customer_ids with different unique_ids, missing cities

### 3. **olist_order_items_dataset.csv**
- `order_id`, `order_item_id`, `product_id`, `seller_id`
- `shipping_limit_date`, `price`, `freight_value`
- **Issues:** Multiple items per order (creates duplicates), negative prices possible

### 4. **olist_products_dataset.csv**
- `product_id`, `product_category_name`, `product_name_lenght`
- `product_description_lenght`, `product_photos_qty`, `product_weight_kg`
- **Issues:** Trailing spaces in categories, missing descriptions, misspelled categories

### 5. **olist_order_reviews_dataset.csv**
- `review_id`, `order_id`, `review_score`, `review_comment_title`
- `review_comment_message`, `review_creation_date`, `review_answer_timestamp`
- **Issues:** Missing review text, multiple reviews per order, date parsing

### 6. **olist_order_payments_dataset.csv**
- `order_id`, `payment_sequential`, `payment_type`, `payment_installments`
- `payment_value`
- **Issues:** Multiple payment records per order, installments with NULL, amount mismatches

---

## 🧹 Data Quality Issues You'll Find

### Critical Issues (Must Fix)
1. ❌ **Duplicate rows** — Same order_id appearing 2-5 times (different item counts)
2. ❌ **Negative prices** — Some product prices are negative (data entry error)
3. ❌ **Future dates** — Order dates in the future (impossible data)
4. ❌ **Payment > Order value** — Payments exceed order total

### Major Issues (Should Fix)
5. ⚠️ **Date format inconsistencies** — Mixed timestamp formats
6. ⚠️ **Trailing spaces in categories** — "bed_bath_table" vs "bed_bath_table "
7. ⚠️ **NULL delivery dates** — Orders with no delivery_customer_date (cancelled?)
8. ⚠️ **Missing product descriptions** — 600+ products with NULL names

### Minor Issues (Clean if Time)
9. 📝 **Inconsistent city names** — "sao paulo" vs "SAO PAULO"
10. 📝 **Category standardization** — Misspelled categories ("ferragens_jardim" vs "ferragens jardim")
11. 📝 **Missing review text** — Many reviews with NULL comments
12. 📝 **Duplicate customer IDs** — Same person with multiple unique_ids

---

## 🎯 Business Questions to Answer

After cleaning, you should be able to answer:

1. **What are the top 10 product categories** by number of orders?
2. **What's the average order value** and how does it vary by category?
3. **Which payment method is most popular** (credit card, debit, etc.)?
4. **What's the average delivery time** (days from order to delivery)?
5. **How many orders are still pending/cancelled** (not delivered)?
6. **What's the review score distribution** (1-5 stars)?
7. **Which states have the most orders?**
8. **What's the average number of installments** for credit card payments?
9. **Customer lifetime value** — How many orders per customer on average?
10. **Are there seasonal trends?** (busier months?)
11. **Revenue by payment type** — Which payment method generates most revenue?
12. **Delivery performance** — Orders delivered on-time vs late?

---

## 🔧 Data Cleaning Strategy

### Phase 1: Explore & Assess (SQL)
- Import all 5 CSV files into separate tables
- Count rows, identify NULLs, find duplicates
- Document all data quality issues

### Phase 2: Clean Individual Tables
- **Orders table:** Remove duplicate rows, fix date formats, validate dates
- **Customers table:** Handle duplicate customer IDs, standardize city names
- **Products table:** Trim trailing spaces, standardize categories
- **Payments table:** Fix negative values, validate payment amounts
- **Reviews table:** Handle NULLs, parse dates

### Phase 3: Integrate Tables
- Create clean junction tables joining orders ↔ customers ↔ products
- Validate foreign key relationships
- Handle many-to-many relationships (order_items)

### Phase 4: Analyze & Summarize
- Answer 12 business questions
- Create executive summary with key metrics
- Identify outliers or anomalies

---

## 📈 Learning Outcomes

**SQL Skills You'll Practice:**
- ✅ Multi-table joins (INNER, LEFT, OUTER)
- ✅ Handling duplicates with ROW_NUMBER()
- ✅ Window functions for ranking
- ✅ Date parsing and arithmetic
- ✅ Aggregate functions with GROUP BY
- ✅ Text manipulation (TRIM, SUBSTRING, REPLACE)
- ✅ Conditional logic (CASE WHEN)
- ✅ Data validation queries
- ✅ Subqueries and CTEs

**Business Analytics:**
- ✅ Customer segmentation
- ✅ Revenue analysis
- ✅ Operational metrics (delivery time)
- ✅ Payment method analysis
- ✅ Product performance
- ✅ Seasonal trends

**Data Quality Thinking:**
- ✅ How to spot data issues
- ✅ When to delete vs. fix data
- ✅ Validation strategies
- ✅ Documentation of decisions

---

## 🎓 Why This Dataset?

This is **the real world** of data work:
- 🏢 Companies never have 1 clean table
- 🔗 Multiple systems create multiple files
- 🤦 Data entry errors are everywhere
- 💰 Cleaning takes 70% of the work, analysis takes 30%
- 📊 Multi-table analysis is what employers need

After this project, you can confidently work with **any messy dataset**! 💪

---

## 📋 Project Completion Checklist

- [ ] Downloaded dataset from Kaggle
- [ ] Created database and imported all 5 CSV files
- [ ] Explored each table (row counts, column types, NULLs)
- [ ] Created staging tables for cleaning
- [ ] Identified and documented all data quality issues
- [ ] Cleaned orders table (duplicates, dates, NULL deliveries)
- [ ] Cleaned products table (trailing spaces, categories)
- [ ] Cleaned customers table (duplicates, city standardization)
- [ ] Cleaned payments table (negative values, amount validation)
- [ ] Cleaned reviews table (date parsing, NULL handling)
- [ ] Created final analysis tables with proper joins
- [ ] Answered all 12 business questions
- [ ] Created executive summary query
- [ ] Documented cleaning decisions
- [ ] Ready for Tableau visualization

---

## 🚀 Next Steps (Tableau)

Once data is clean:
1. **Geographic map** — Orders by state
2. **Category performance** — Orders and revenue by product category
3. **Delivery analysis** — On-time vs late deliveries
4. **Payment trends** — Revenue by payment method
5. **Seasonal trends** — Orders by month
6. **Customer analysis** — Orders per customer distribution

---

## 📞 Important Notes

- This dataset is **100x messier** than the Airbnb data
- You **will** find unexpected issues — that's normal!
- Document every decision (delete vs. fill, standardize to what, etc.)
- Test your cleaning with validation queries
- Don't rush — understanding the data is 80% of the work

**This is professional-grade data work. You've got this!** 🚀

---

**Project Difficulty:** ⭐⭐⭐⭐ (Advanced)  
**Estimated Time:** 20-30 hours  
**Skill Gain:** High — Multi-table, complex cleaning  
**Portfolio Value:** Excellent — Shows real-world capability  
