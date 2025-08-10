CREATE TABLE olist_customers (
    customer_id VARCHAR PRIMARY KEY,
    customer_unique_id VARCHAR,
    customer_zip_code_prefix VARCHAR,  -- changé INT en VARCHAR
    customer_city VARCHAR,
    customer_state VARCHAR(2)
);
select * from olist_customers;

CREATE TABLE olist_geolocation_dataset (
    geolocation_zip_code_prefix VARCHAR(5),
    geolocation_lat DECIMAL(15,12),
    geolocation_lng DECIMAL(15,12),
    geolocation_city VARCHAR(100),
    geolocation_state CHAR(2)
);
SELECT * FROM olist_geolocation_dataset;

CREATE TABLE olist_order_items_dataset (
    order_id VARCHAR,
    order_item_id INT,
    product_id VARCHAR,
    seller_id VARCHAR,
    price NUMERIC(10,2),
    freight_value NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);
SELECT * FROM olist_order_items_dataset;

CREATE TABLE olist_order_payments_dataset (
    order_id TEXT,
    payment_sequential INTEGER,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value DECIMAL(10,2)
);
SELECT * FROM olist_order_payments_dataset;

CREATE TABLE olist_order_reviews_dataset (
    review_id VARCHAR,
    order_id VARCHAR,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);
SELECT * FROM olist_order_reviews_dataset;


CREATE TABLE olist_orders_dataset (
    order_id VARCHAR PRIMARY KEY,
    customer_id VARCHAR,
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);
SELECT * FROM olist_orders_dataset;


CREATE TABLE olist_products_dataset (
    product_id VARCHAR PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);
SELECT * FROM olist_products_dataset;


CREATE TABLE olist_sellers_dataset (
    seller_id VARCHAR PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);
SELECT * FROM olist_sellers_dataset;


CREATE TABLE product_category_name_translation (
    product_category_name VARCHAR PRIMARY KEY,
    product_category_name_english VARCHAR
);
SELECT * FROM product_category_name_translation;

-- Quantité vendue par produit et catégorie
SELECT  
    oi.product_id,
    p.product_category_name,
    COUNT(*) AS quantity_sold
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
GROUP BY oi.product_id, p.product_category_name
ORDER BY quantity_sold DESC
LIMIT 10;

-- Chiffre d'affaire total par produit 
SELECT 
    oi.product_id,
    p.product_category_name,
    SUM(oi.price) AS total_revenue
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
GROUP BY oi.product_id, p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;

-- Chiffre d'affaire total par catégorie de  produit
SELECT 
    p.product_category_name,
    SUM(oi.price) AS total_revenue
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC;

-- Volume Total des ventes par vendeur
SELECT 
    oi.seller_id,
    COUNT(*) AS total_items_sold
FROM olist_order_items_dataset oi
GROUP BY oi.seller_id
ORDER BY total_items_sold DESC
LIMIT 10;

--Chiffre d’affaires total par vendeur
SELECT 
    oi.seller_id,
    SUM(oi.price) AS total_revenue
FROM olist_order_items_dataset oi
GROUP BY oi.seller_id
ORDER BY total_revenue DESC
LIMIT 10;

--Chiffre d’affaires total par vendeur avec les infos des vendeurs 
SELECT 
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_revenue
FROM olist_order_items_dataset oi
JOIN olist_sellers_dataset s ON oi.seller_id = s.seller_id
GROUP BY oi.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;
--Suivre l’évolution mensuelle des ventes et du chiffre d’affaires
--l’évolution mensuelle du volume (nombre d’articles vendus) et du CA :
SELECT 
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_revenue
FROM olist_order_items_dataset oi
JOIN olist_orders_dataset o ON oi.order_id = o.order_id
GROUP BY month
ORDER BY month;

--Mesurer la satisfaction client
--Note moyenne par produit*
SELECT 
    oi.product_id,
    p.product_category_name,
    AVG(r.review_score) AS avg_review_score,
    COUNT(r.review_score) AS nb_reviews
FROM olist_order_reviews_dataset r
JOIN olist_order_items_dataset oi ON r.order_id = oi.order_id
JOIN olist_products_dataset p ON oi.product_id = p.product_id
GROUP BY oi.product_id, p.product_category_name
ORDER BY avg_review_score DESC
LIMIT 10;

--Note moyenne par vendeur
SELECT 
    oi.seller_id,
    AVG(r.review_score) AS avg_review_score,
    COUNT(r.review_score) AS nb_reviews
FROM olist_order_reviews_dataset r
JOIN olist_order_items_dataset oi ON r.order_id = oi.order_id
GROUP BY oi.seller_id
ORDER BY avg_review_score DESC
LIMIT 10;

--Produits ou vendeurs avec notes faibles (< 3)
-- Produits avec note moyenne inférieure à 3
SELECT 
    oi.product_id,
    p.product_category_name,
    AVG(r.review_score) AS avg_review_score
FROM olist_order_reviews_dataset r
JOIN olist_order_items_dataset oi ON r.order_id = oi.order_id
JOIN olist_products_dataset p ON oi.product_id = p.product_id
GROUP BY oi.product_id, p.product_category_name
HAVING AVG(r.review_score) < 3
ORDER BY avg_review_score ASC;

-- Vendeurs avec note moyenne inférieure à 3
SELECT 
    oi.seller_id,
    AVG(r.review_score) AS avg_review_score
FROM olist_order_reviews_dataset r
JOIN olist_order_items_dataset oi ON r.order_id = oi.order_id
GROUP BY oi.seller_id
HAVING AVG(r.review_score) < 3
ORDER BY avg_review_score ASC;


--Analyser les commentaires négatifs
SELECT review_comment_message
FROM olist_order_reviews_dataset
WHERE review_score < 3
AND review_comment_message IS NOT NULL;

--Évaluer la performance logistique
--Calculer le délai moyen de livraison (du paiement à la livraison client)
SELECT 
    AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_approved_at))/3600/24) AS avg_delivery_time_days
FROM olist_orders_dataset
WHERE order_delivered_customer_date IS NOT NULL
AND order_approved_at IS NOT NULL;

--Calculer le taux de respect des délais estimés
SELECT 
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date <= order_estimated_delivery_date
    )::FLOAT / COUNT(*) AS on_time_delivery_rate
FROM olist_orders_dataset
WHERE order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL;

--Identifier les zones géographiques où les retards sont fréquents
SELECT 
    c.customer_state,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_deliveries,
    (COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    )::FLOAT / COUNT(*)) AS late_delivery_rate
FROM olist_orders_dataset o
JOIN olist_customers c ON o.customer_id = c.customer_id
WHERE order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_rate DESC;


--Segmenter les clients selon leur fréquence d’achat et montant dépensé
SELECT 
    o.customer_id,
    COUNT(DISTINCT o.order_id) AS nb_orders,
    SUM(oi.price) AS total_spent
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
GROUP BY o.customer_id
ORDER BY total_spent DESC;

-- Identifier les clients fidèles (plus de 3 commandes)
SELECT 
    customer_id,
    COUNT(DISTINCT order_id) AS nb_orders
FROM olist_orders_dataset
GROUP BY customer_id
HAVING COUNT(DISTINCT order_id) > 3
ORDER BY nb_orders DESC;

--Étudier les modes de paiement les plus utilisés
SELECT 
    payment_type,
    COUNT(*) AS nb_payments,
    AVG(payment_installments) AS avg_installments,
    SUM(payment_value) AS total_amount
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY nb_payments DESC;
*










