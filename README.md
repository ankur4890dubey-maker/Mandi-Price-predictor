# 🌾 Mandi Price Intelligence & Prediction System

### An End-to-End Data Engineering, Data Analytics & Machine Learning Project

A data-driven agricultural intelligence project designed to analyze historical Indian Mandi prices, understand crop price fluctuations, identify market trends, and predict future commodity prices using Machine Learning.

---

## 📌 About The Project

Agricultural commodity prices fluctuate due to several factors, including seasonal demand, weather conditions, market supply, and regional variations.

This project aims to transform raw agricultural market data into meaningful insights using Data Engineering, Data Analytics, and Machine Learning techniques.

The system follows a structured data pipeline, starting from raw data collection to data transformation, exploratory analysis, and predictive modeling.

## 🎯 Project Objectives

- Analyze historical agricultural commodity prices.
- Identify seasonal and regional price patterns.
- Understand price fluctuations across different Mandis.
- Integrate weather information with agricultural market data.
- Build a Bronze, Silver, and Gold Data Warehouse architecture.
- Perform Exploratory Data Analysis (EDA).
- Develop Machine Learning models for crop price prediction.

## 🏗️ Project Architecture

```text
Raw Data Collection
        |
        v
   Bronze Layer
  (Raw Data Storage)
        |
        v
   Silver Layer
(Data Cleaning & Transformation)
        |
        v
    Gold Layer
 (Analytical Data)
        |
        v
 Exploratory Data Analysis
        |
        v
 Machine Learning Models
        |
        v
  Price Prediction & Insights
```

## 📊 Data Sources

The project aims to integrate:

- Historical Mandi price data.
- Agricultural commodity information.
- Market arrival quantities.
- Weather and rainfall information.

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python |
| Database | MySQL |
| Data Processing | Pandas, NumPy |
| Visualization | Matplotlib, Seaborn |
| Data Engineering | ETL Pipeline |
| Data Warehousing | Bronze, Silver, Gold |
| Machine Learning | Scikit-learn |
| Development | Jupyter Notebook, MySQL Workbench |

## 🤖 Machine Learning

Machine Learning models will be explored for agricultural commodity price prediction.

Planned models:

- Linear Regression
- Decision Tree Regressor
- Random Forest Regressor
- XGBoost Regressor

Model performance will be evaluated using appropriate regression metrics such as MAE, RMSE, and R².

## 📁 Project Structure

```text
Mandi-Price-Intelligence/
│
├── data/
│   ├── raw/
│   ├── processed/
│   └── gold/
│
├── notebooks/
│   ├── 01_data_exploration.ipynb
│   ├── 02_data_cleaning.ipynb
│   ├── 03_eda.ipynb
│   └── 04_machine_learning.ipynb
│
├── sql/
│   ├── bronze_layer.sql
│   ├── silver_layer.sql
│   └── gold_layer.sql
│
├── src/
│   ├── data_collection.py
│   ├── data_cleaning.py
│   └── preprocessing.py
│
├── models/
│
├── README.md
└── requirements.txt
```

## 📈 Expected Outcomes

- Better understanding of agricultural market trends.
- Identification of seasonal price fluctuations.
- Insights into the relationship between weather and crop prices.
- Machine Learning-based commodity price predictions.
- A structured agricultural Data Warehouse.

## 🚧 Project Status

Currently under development.

The project is being developed step by step, starting with data collection and warehouse architecture, followed by EDA and Machine Learning.

## 👨‍💻 Author

**Ankur Kumar Dubey**

B.Tech CSE (Artificial Intelligence & Machine Learning)

Interested in Data Analytics, Data Engineering, SQL, and Machine Learning.

---

⭐ If you find this project interesting, consider giving it a star!
