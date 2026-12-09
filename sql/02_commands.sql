-- Customers table (parent table)
CREATE TABLE customers (
    customer_id VARCHAR(100) PRIMARY KEY,
    customer_unique_id VARCHAR(100) NOT NULL,
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(50),
    customer_state VARCHAR(2)
);

-- Orders table (child table reference customer table[parent table])
CREATE TABLE orders(
    order_id VARCHAR(100) PRIMARY KEY,
    customer_id VARCHAR(100) NOT NULL,
    order_status VARCHAR(50),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,

    CONSTRAINT fk_customer_id
    FOREIGN KEY(customer_id)
    REFERENCES customers(customer_id)
);


-- order items table (contains 3 foreign key)
CREATE TABLE order_items(
    order_id VARCHAR(100),
    order_item_id INTEGER,
    product_id VARCHAR(100) NOT NULL,
    seller_id VARCHAR(100) NOT NULL,
    shipping_limit_date TIMESTAMP,
    price NUMERIC(10,2) NOT NULL,
    freight_value NUMERIC(10,2) NOT NULL,

    PRIMARY KEY(order_id, order_item_id),

    CONSTRAINT fk_product_id
    FOREIGN KEY(product_id)
    REFERENCES products(product_id),

    CONSTRAINT fk_seller_id
    FOREIGN KEY(seller_id)
    REFERENCES sellers(seller_id),

    CONSTRAINT fk_order_id
    FOREIGN KEY(order_id)
    REFERENCES orders(order_id)
);

-- order payments table
CREATE TABLE order_payments(
	order_id VARCHAR(100),
	payment_sequential INTEGER NOT NULL,
	payment_type VARCHAR(50) NOT NULL,
	payment_installments INTEGER,
	payment_value NUMERIC(10, 2) NOT NULL,

	PRIMARY KEY(order_id, payment_sequential),

	CONSTRAINT fk_order_payment FOREIGN KEY(order_id) 
	REFERENCES orders(order_id)
);

-- order review table
CREATE TABLE order_reviews(
    review_row_id SERIAL PRIMARY KEY,
    review_id VARCHAR(100),
    order_id VARCHAR(100),
    review_score INTEGER CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    CONSTRAINT fk_order_review
    FOREIGN KEY(order_id)
    REFERENCES orders(order_id)
);

-- Product table
CREATE TABLE products(
    product_id VARCHAR(100) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER,

	CONSTRAINT fk_product_category FOREIGN KEY (product_category_name)
	REFERENCES category_translation(product_category_name)
);

-- Seller table
CREATE TABLE sellers(
    seller_id VARCHAR(100) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(50),
    seller_state VARCHAR(2)
);

-- Geolocation table
CREATE TABLE geolocation(
	geolocation_zip_code_prefix INTEGER,
	geolocation_lat DOUBLE PRECISION,
	geolocation_lng DOUBLE PRECISION,
	geolocation_city VARCHAR(50),
	geolocation_state VARCHAR(2)
);

-- Category name in english table
CREATE TABLE category_translation(
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

