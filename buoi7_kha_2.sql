
CREATE DATABASE buoi7_kha_2;


CREATE TABLE customer
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    email       VARCHAR(100),
    phone       VARCHAR(15)
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date   DATE
);


INSERT INTO customer(full_name, email, phone)
SELECT
    'Customer ' || gs,
    'customer' || gs || '@example.com',
    '09' || LPAD((FLOOR(random()*90000000)+10000000)::TEXT,8,'0')
FROM generate_series(1,10000) gs;

-- 50.000 đơn hàng
INSERT INTO orders(customer_id, total_amount, order_date)
SELECT
    FLOOR(random()*10000 + 1)::INT,
    (random()*5000000 + 100000)::NUMERIC(10,2),
    CURRENT_DATE - (random()*365)::INT
FROM generate_series(1,50000);


-- 1. Tạo một View tên v_order_summary hiển thị:
-- full_name, total_amount, order_date
-- (ẩn thông tin email và phone)
CREATE VIEW v_order_summary AS
SELECT
    c.full_name,
    o.total_amount,
    o.order_date
FROM customer c
         JOIN orders o
              ON c.customer_id = o.customer_id;

-- 2. Viết truy vấn để xem tất cả dữ liệu từ View
SELECT *
FROM v_order_summary;

-- 3.Tạo 1 view lấy về thông tin của tất cả các đơn hàng với điều kiện total_amount ≥ 1 triệu .
--  Sau đó bạn hãy cập nhật lại thông tin 1 bản ghi trong view đó nhé .
CREATE VIEW v_order_over_1m AS
SELECT *
FROM orders
WHERE total_amount > 1000000;

-- Xem dữ liệu
SELECT *
FROM v_order_over_1m;
--  CẬP NHẬT DỮ LIỆU QUA VIEW
UPDATE v_order_over_1m
SET total_amount = 2000000
WHERE order_id = 1;
-- Kiểm tra lại
SELECT *
FROM v_order_over_1m
WHERE order_id = 1;
-- VIEW WITH CHECK OPTION
CREATE VIEW v_order_over_1m_check AS
SELECT *
FROM orders
WHERE total_amount > 1000000
        WITH CHECK OPTION;

-- UPDATE HỢP LỆ
UPDATE v_order_over_1m_check
SET total_amount = 3000000
WHERE order_id = 2;

-- UPDATE KHÔNG HỢP LỆ
-- Sẽ báo lỗi vì không còn thỏa điều kiện > 1 triệu

UPDATE v_order_over_1m_check
SET total_amount = 500000
WHERE order_id = 2;

-- 4. Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng

CREATE VIEW v_monthly_sales AS
SELECT
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY EXTRACT(MONTH FROM order_date)
ORDER BY month;

-- Xem doanh thu theo tháng
SELECT *
FROM v_monthly_sales;

-- 5. Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL


DROP VIEW v_order_summary;

-- Kiểm tra
-- SELECT * FROM v_order_summary;
-- ERROR: relation "v_order_summary" does not exist

-- =====================================================
-- 10. MATERIALIZED VIEW
-- =====================================================

CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY EXTRACT(MONTH FROM order_date);

-- Xem dữ liệu
SELECT *
FROM mv_monthly_sales;

-- Làm mới dữ liệu
REFRESH MATERIALIZED VIEW mv_monthly_sales;

-- Xóa Materialized View
DROP MATERIALIZED VIEW mv_monthly_sales;

-- VIEW:
-- + Không lưu dữ liệu vật lý
-- + Luôn lấy dữ liệu mới nhất từ bảng gốc
-- + Xóa bằng DROP VIEW

-- MATERIALIZED VIEW:
-- + Lưu dữ liệu vật lý trên đĩa
-- + Truy vấn nhanh hơn
-- + Phải REFRESH để cập nhật dữ liệu
-- + Xóa bằng DROP MATERIALIZED VIEW