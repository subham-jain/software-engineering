# ⚙️ Data Engineering

## 🎯 Learning Objectives

Master data engineering concepts and technologies:
- **ETL Pipelines**: Extract, transform, and load processes
- **Data Warehousing**: Star schema, snowflake schema, and dimensional modeling
- **Streaming**: Real-time data processing and event streaming
- **Big Data**: Hadoop, Spark, and distributed processing

## 🔄 ETL (Extract, Transform, Load)

### **1. ETL Process Overview**

#### **Extract Phase**
```python
# Extract data from multiple sources
import pandas as pd
import pymongo
import psycopg2

def extract_from_mongodb(collection_name):
    """Extract data from MongoDB"""
    client = pymongo.MongoClient("mongodb://localhost:27017/")
    db = client["ecommerce"]
    collection = db[collection_name]
    
    # Extract all documents
    data = list(collection.find({}, {'_id': 0}))
    return pd.DataFrame(data)

def extract_from_postgresql(query):
    """Extract data from PostgreSQL"""
    conn = psycopg2.connect(
        host="localhost",
        database="ecommerce",
        user="username",
        password="password"
    )
    
    df = pd.read_sql_query(query, conn)
    conn.close()
    return df

def extract_from_api(api_url, params=None):
    """Extract data from REST API"""
    import requests
    
    response = requests.get(api_url, params=params)
    if response.status_code == 200:
        return pd.DataFrame(response.json())
    else:
        raise Exception(f"API request failed: {response.status_code}")
```

#### **Transform Phase**
```python
def transform_user_data(df):
    """Transform user data for analysis"""
    # Clean and standardize data
    df['email'] = df['email'].str.lower().str.strip()
    df['name'] = df['name'].str.title()
    
    # Handle missing values
    df['age'].fillna(df['age'].median(), inplace=True)
    df['country'].fillna('Unknown', inplace=True)
    
    # Create derived fields
    df['age_group'] = pd.cut(df['age'], 
                            bins=[0, 18, 25, 35, 50, 100], 
                            labels=['Teen', 'Young Adult', 'Adult', 'Middle Age', 'Senior'])
    
    # Convert data types
    df['created_at'] = pd.to_datetime(df['created_at'])
    df['is_active'] = df['is_active'].astype(bool)
    
    return df

def transform_order_data(df):
    """Transform order data for analysis"""
    # Calculate order metrics
    df['order_value'] = df['quantity'] * df['unit_price']
    df['order_date'] = pd.to_datetime(df['order_date'])
    df['order_month'] = df['order_date'].dt.to_period('M')
    df['order_year'] = df['order_date'].dt.year
    
    # Add business logic
    df['is_high_value'] = df['order_value'] > 1000
    df['order_status_category'] = df['status'].map({
        'pending': 'Processing',
        'processing': 'Processing',
        'shipped': 'Shipped',
        'delivered': 'Delivered',
        'cancelled': 'Cancelled'
    })
    
    return df
```

#### **Load Phase**
```python
def load_to_data_warehouse(df, table_name, engine):
    """Load transformed data to data warehouse"""
    try:
        # Load data in chunks to handle large datasets
        chunk_size = 10000
        
        for i in range(0, len(df), chunk_size):
            chunk = df.iloc[i:i + chunk_size]
            
            # Use replace mode for full refresh, append for incremental
            if_exists = 'replace' if i == 0 else 'append'
            
            chunk.to_sql(
                table_name,
                engine,
                if_exists=if_exists,
                index=False,
                method='multi'
            )
            
        print(f"Successfully loaded {len(df)} rows to {table_name}")
        
    except Exception as e:
        print(f"Error loading data to {table_name}: {str(e)}")
        raise

def load_to_cloud_storage(df, bucket_name, file_path):
    """Load data to cloud storage (S3, GCS, Azure)"""
    import boto3
    
    s3_client = boto3.client('s3')
    
    # Convert to parquet for efficient storage
    parquet_buffer = df.to_parquet()
    
    s3_client.put_object(
        Bucket=bucket_name,
        Key=file_path,
        Body=parquet_buffer
    )
    
    print(f"Data loaded to s3://{bucket_name}/{file_path}")
```

### **2. ETL Pipeline Orchestration**

#### **Apache Airflow DAG**
```python
from airflow import DAG
from airflow.operators.python_operator import PythonOperator
from datetime import datetime, timedelta

default_args = {
    'owner': 'data_team',
    'depends_on_past': False,
    'start_date': datetime(2023, 1, 1),
    'email_on_failure': True,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5)
}

dag = DAG(
    'ecommerce_etl_pipeline',
    default_args=default_args,
    description='ETL pipeline for e-commerce data',
    schedule_interval='0 2 * * *',  # Daily at 2 AM
    catchup=False
)

def extract_data():
    """Extract data from source systems"""
    # Extract logic here
    pass

def transform_data():
    """Transform extracted data"""
    # Transform logic here
    pass

def load_data():
    """Load transformed data to warehouse"""
    # Load logic here
    pass

# Define task dependencies
extract_task = PythonOperator(
    task_id='extract_data',
    python_callable=extract_data,
    dag=dag
)

transform_task = PythonOperator(
    task_id='transform_data',
    python_callable=transform_data,
    dag=dag
)

load_task = PythonOperator(
    task_id='load_data',
    python_callable=load_data,
    dag=dag
)

# Set task dependencies
extract_task >> transform_task >> load_task
```

## 🏗️ Data Warehousing

### **1. Dimensional Modeling**

#### **Star Schema**
```sql
-- Fact table (center of the star)
CREATE TABLE fact_orders (
    order_id SERIAL PRIMARY KEY,
    user_id INTEGER,
    product_id INTEGER,
    order_date_id INTEGER,
    quantity INTEGER,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Dimension tables (points of the star)
CREATE TABLE dim_users (
    user_id INTEGER PRIMARY KEY,
    username VARCHAR(100),
    email VARCHAR(255),
    age INTEGER,
    country VARCHAR(100),
    registration_date DATE,
    is_active BOOLEAN
);

CREATE TABLE dim_products (
    product_id INTEGER PRIMARY KEY,
    name VARCHAR(200),
    category VARCHAR(100),
    brand VARCHAR(100),
    price DECIMAL(10,2),
    supplier VARCHAR(100)
);

CREATE TABLE dim_dates (
    date_id INTEGER PRIMARY KEY,
    full_date DATE,
    year INTEGER,
    quarter INTEGER,
    month INTEGER,
    month_name VARCHAR(20),
    day_of_week INTEGER,
    day_name VARCHAR(20),
    is_weekend BOOLEAN
);
```

#### **Snowflake Schema**
```sql
-- Normalized dimension tables
CREATE TABLE dim_categories (
    category_id INTEGER PRIMARY KEY,
    name VARCHAR(100),
    description TEXT
);

CREATE TABLE dim_subcategories (
    subcategory_id INTEGER PRIMARY KEY,
    category_id INTEGER REFERENCES dim_categories(category_id),
    name VARCHAR(100),
    description TEXT
);

CREATE TABLE dim_products (
    product_id INTEGER PRIMARY KEY,
    subcategory_id INTEGER REFERENCES dim_subcategories(subcategory_id),
    name VARCHAR(200),
    brand_id INTEGER REFERENCES dim_brands(brand_id),
    price DECIMAL(10,2)
);

CREATE TABLE dim_brands (
    brand_id INTEGER PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(100)
);
```

### **2. Data Warehouse Queries**

#### **Business Intelligence Queries**
```sql
-- Monthly sales by category
SELECT 
    d.year,
    d.month_name,
    c.name as category,
    SUM(f.total_amount) as total_sales,
    COUNT(f.order_id) as order_count,
    AVG(f.total_amount) as avg_order_value
FROM fact_orders f
JOIN dim_dates d ON f.order_date_id = d.date_id
JOIN dim_products p ON f.product_id = p.product_id
JOIN dim_categories c ON p.category_id = c.category_id
WHERE d.year = 2023
GROUP BY d.year, d.month_name, c.name
ORDER BY d.year, d.month, total_sales DESC;

-- Customer lifetime value
SELECT 
    u.user_id,
    u.username,
    COUNT(DISTINCT f.order_id) as total_orders,
    SUM(f.total_amount) as total_spent,
    AVG(f.total_amount) as avg_order_value,
    MAX(f.created_at) as last_order_date
FROM fact_orders f
JOIN dim_users u ON f.user_id = u.user_id
GROUP BY u.user_id, u.username
HAVING COUNT(DISTINCT f.order_id) > 1
ORDER BY total_spent DESC;
```

## 🌊 Data Streaming

### **1. Apache Kafka**

#### **Producer Example**
```python
from kafka import KafkaProducer
import json
import time

def create_kafka_producer():
    """Create Kafka producer"""
    return KafkaProducer(
        bootstrap_servers=['localhost:9092'],
        value_serializer=lambda x: json.dumps(x).encode('utf-8')
    )

def produce_user_events(producer, topic_name):
    """Produce user events to Kafka"""
    user_events = [
        {'user_id': 1, 'event_type': 'login', 'timestamp': time.time()},
        {'user_id': 2, 'event_type': 'purchase', 'amount': 99.99, 'timestamp': time.time()},
        {'user_id': 1, 'event_type': 'logout', 'timestamp': time.time()}
    ]
    
    for event in user_events:
        producer.send(topic_name, event)
        print(f"Sent event: {event}")
    
    producer.flush()

# Usage
producer = create_kafka_producer()
produce_user_events(producer, 'user_events')
producer.close()
```

#### **Consumer Example**
```python
from kafka import KafkaConsumer
import json

def create_kafka_consumer(topic_name):
    """Create Kafka consumer"""
    return KafkaConsumer(
        topic_name,
        bootstrap_servers=['localhost:9092'],
        auto_offset_reset='earliest',
        enable_auto_commit=True,
        group_id='user_events_group',
        value_deserializer=lambda x: json.loads(x.decode('utf-8'))
    )

def consume_user_events(consumer):
    """Consume user events from Kafka"""
    for message in consumer:
        event = message.value
        print(f"Received event: {event}")
        
        # Process event based on type
        if event['event_type'] == 'login':
            process_login_event(event)
        elif event['event_type'] == 'purchase':
            process_purchase_event(event)
        elif event['event_type'] == 'logout':
            process_logout_event(event)

def process_login_event(event):
    """Process user login event"""
    print(f"User {event['user_id']} logged in at {event['timestamp']}")
    # Add your business logic here

def process_purchase_event(event):
    """Process purchase event"""
    print(f"User {event['user_id']} made purchase: ${event['amount']}")
    # Add your business logic here

# Usage
consumer = create_kafka_consumer('user_events')
consume_user_events(consumer)
```

### **2. Real-time Processing with Apache Spark**

#### **Structured Streaming**
```python
from pyspark.sql import SparkSession
from pyspark.sql.functions import *
from pyspark.sql.types import *

def create_spark_session():
    """Create Spark session with streaming support"""
    return SparkSession.builder \
        .appName("UserEventsStreaming") \
        .config("spark.sql.streaming.checkpointLocation", "/tmp/checkpoint") \
        .getOrCreate()

def process_user_events_stream(spark):
    """Process user events stream in real-time"""
    
    # Define schema for user events
    schema = StructType([
        StructField("user_id", IntegerType(), False),
        StructField("event_type", StringType(), False),
        StructField("timestamp", LongType(), False),
        StructField("amount", DoubleType(), True)
    ])
    
    # Read stream from Kafka
    stream_df = spark \
        .readStream \
        .format("kafka") \
        .option("kafka.bootstrap.servers", "localhost:9092") \
        .option("subscribe", "user_events") \
        .load()
    
    # Parse JSON data
    parsed_df = stream_df \
        .select(from_json(col("value").cast("string"), schema).alias("data")) \
        .select("data.*")
    
    # Add timestamp column
    events_df = parsed_df \
        .withColumn("event_time", from_unixtime(col("timestamp")))
    
    # Process events by type
    login_events = events_df.filter(col("event_type") == "login")
    purchase_events = events_df.filter(col("event_type") == "purchase")
    
    # Aggregate login events by minute
    login_counts = login_events \
        .withWatermark("event_time", "1 minute") \
        .groupBy(window("event_time", "1 minute")) \
        .count()
    
    # Aggregate purchase amounts by minute
    purchase_totals = purchase_events \
        .withWatermark("event_time", "1 minute") \
        .groupBy(window("event_time", "1 minute")) \
        .agg(sum("amount").alias("total_amount"))
    
    # Write results to console (for demo)
    query1 = login_counts \
        .writeStream \
        .outputMode("append") \
        .format("console") \
        .start()
    
    query2 = purchase_totals \
        .writeStream \
        .outputMode("append") \
        .format("console") \
        .start()
    
    # Wait for termination
    query1.awaitTermination()
    query2.awaitTermination()

# Usage
spark = create_spark_session()
process_user_events_stream(spark)
```

## 📊 Big Data Processing

### **1. Apache Spark DataFrames**

#### **Batch Processing**
```python
from pyspark.sql import SparkSession
from pyspark.sql.functions import *

def create_spark_session():
    """Create Spark session"""
    return SparkSession.builder \
        .appName("EcommerceAnalytics") \
        .config("spark.sql.adaptive.enabled", "true") \
        .getOrCreate()

def analyze_ecommerce_data(spark):
    """Analyze e-commerce data using Spark"""
    
    # Read data from various sources
    users_df = spark.read.parquet("s3://bucket/users/")
    orders_df = spark.read.parquet("s3://bucket/orders/")
    products_df = spark.read.parquet("s3://bucket/products/")
    
    # Join data for analysis
    analysis_df = orders_df \
        .join(users_df, "user_id") \
        .join(products_df, "product_id")
    
    # Calculate metrics
    user_metrics = analysis_df \
        .groupBy("user_id", "country") \
        .agg(
            count("order_id").alias("total_orders"),
            sum("total_amount").alias("total_spent"),
            avg("total_amount").alias("avg_order_value"),
            max("order_date").alias("last_order_date")
        )
    
    # Filter active users
    active_users = user_metrics.filter(col("total_orders") >= 3)
    
    # Write results
    active_users.write.mode("overwrite").parquet("s3://bucket/analytics/active_users/")
    
    return active_users

# Usage
spark = create_spark_session()
results = analyze_ecommerce_data(spark)
results.show()
```

## 🚀 Getting Started

### **Week 1: ETL Fundamentals**
- Learn basic ETL concepts
- Build simple data pipelines
- Practice data transformation

### **Week 2: Data Warehousing**
- Design star and snowflake schemas
- Build dimensional models
- Write analytical queries

### **Week 3: Data Streaming**
- Set up Kafka cluster
- Build real-time producers and consumers
- Process streaming data

### **Week 4: Big Data Processing**
- Learn Apache Spark
- Process large datasets
- Build batch and streaming applications

---

## 🎉 Ready to Engineer Data?

Start building data pipelines and unlock insights from your data! Remember:

- **Start Simple**: Build basic ETL before complex streaming
- **Plan Architecture**: Design for scale from the beginning
- **Test Thoroughly**: Validate data quality at every step
- **Monitor Performance**: Track pipeline health and efficiency

**Happy data engineering! ⚙️✨**

---

*Last updated: [Current Date] | [Your Name]*
