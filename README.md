# 🛒 Ecommerce Sales Data Analysis

## 📂 Dataset Overview

The dataset represents transactional-level data from a chain of retail stores. Each record corresponds to a sales invoice and includes details such as product category, unit price, quantity sold, total amount, city, branch, payment method, date and time of sale, customer rating, and derived columns such as profit margin, day of week, and hour of purchase. The data is suitable for both exploratory and business-level analytical tasks.

---

## 🧹 Data Preprocessing and Cleaning (Pandas)

Data preprocessing was performed using **Pandas** in a Jupyter Notebook. The steps included:

- **Loading and inspection**: Initial overview using `.head()`, `.info()`, `.describe()`
- **Data type conversions**: Converted `date` and `time` columns to appropriate datetime formats.
- **Feature engineering**: Extracted new columns such as `day`, `month`, `weekday`, `hour` from datetime.
- **Profit margin**: Calculated as a derived feature based on pricing logic.
- **Rating level categorization**: Classified ratings into bins like "High", "Medium", etc.
- **Handling nulls and duplicates**: Verified there were no missing values or duplicates.
- **Exported cleaned dataset**: Final version saved as `Walmart_Cleaned.csv` for SQL import.

---

## 📊 Exploratory Data Analysis (EDA)

EDA was carried out using **Seaborn** and **Matplotlib** to visualize sales trends and customer behavior:

- Distribution plots for numerical features like `profit_margin` and `rating`
- Boxplots comparing sales amount and rating across categories and cities
- Time-based analysis: sales by hour, day of week, and month
- Correlation heatmaps between numerical variables
- Pivot tables and heatmaps for multivariate analysis
- Identified top cities and branches by revenue and quantity sold

---

## 🧠 Business-Level SQL Analysis

The cleaned CSV was imported into **MySQL Workbench**, and a new table `walmart_cleaned` was created with appropriate constraints and indexing. SQL queries were written to uncover deep insights such as:

- Payment methods and their usage frequency and quantity sold
- Highest-rated categories per branch
- Busiest day of the week for each branch
- City-wise rating statistics
- Most common payment method per branch
- Time-based sales trends (morning, afternoon, evening shifts)
- Year-over-year revenue comparisons for branches
- Total revenue by product category and city
- Profitability analysis: most and least profitable branches
- Monthly trends, average transaction values, and top-performing categories

These queries helped identify customer preferences, profitable segments, and operational trends across geography and time.

---

## 🧰 Tech Stack Used

- **Python** (Pandas, NumPy, Seaborn, Matplotlib)
- **Jupyter Notebook**
- **MySQL Workbench** (Structured Query Language for analytics)
- **Git & GitHub** (Version control and repository hosting)
- **CSV** (Data format for storage and transfer between tools)


