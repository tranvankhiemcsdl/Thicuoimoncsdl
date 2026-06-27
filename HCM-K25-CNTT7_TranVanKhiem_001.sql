-- tạo database 
CREATE DATABASE Logistics_management;
USE Logistics_management;
-- tạo bảng 
-- bảng Shippers 
CREATE TABLE shippers (
    driver_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE,
    license_type VARCHAR(10),
    rating DECIMAL(2,1) DEFAULT 5.0,
    CHECK(rating BETWEEN 0 AND 5)
);
-- bảng vehicle_details
CREATE TABLE vehicle_details (
    vehicle_id INT PRIMARY KEY,
    driver_id INT,
    license_plate VARCHAR(20) UNIQUE,
    vehicle_type VARCHAR(20),
    max_payload DECIMAL(10,2),
    FOREIGN KEY(driver_id) REFERENCES shippers(driver_id),
    CHECK(max_payload > 0),
    CHECK(vehicle_type IN
    ('Truck','Motorbike','Container'))
);
-- bảng shipments
CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    actual_weight DECIMAL(10,2),
    shipment_value DECIMAL(15,2),
    shipment_status VARCHAR(20),
    CHECK(actual_weight > 0),
    CHECK(shipment_status IN
    ('In Transit','Delivered','Returned'))
);
-- bảng delivery_orders
CREATE TABLE delivery_orders (
    order_id INT PRIMARY KEY,
    shipment_id INT,
    driver_id INT,
    vehicle_id INT,
    assigned_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    shipping_fee DECIMAL(15,2),
    order_status VARCHAR(20),
    FOREIGN KEY(shipment_id) REFERENCES shipments(shipment_id),
    FOREIGN KEY(driver_id) REFERENCES shippers(driver_id),
    FOREIGN KEY(vehicle_id) REFERENCES vehicle_details(vehicle_id),
    CHECK(order_status IN
    ('Pending','Processing','Finished','Cancelled'))
);
-- bảng delivery_log
CREATE TABLE delivery_log (
    log_id INT PRIMARY KEY,
    order_id INT,
    current_location VARCHAR(200),
    log_time DATETIME NOT NULL,
    note TEXT,
    FOREIGN KEY(order_id) REFERENCES delivery_orders(order_id)
);
-- thao tác dữ liệu insert into
INSERT INTO shippers VALUES 
(1,'Nguyen Van An','0901234567','C','4.8'),
(2,'Tran Thi Binh','0912345678','A2','5.0'),
(3,'Le Hoang Nam','0983456789','FC','4.2'),
(4,'Pham Minh Duc','0354567890','B2','4.9'),
(5,'Hoang Quoc Viet','0775678901','C','4.7');
INSERT INTO vehicle_details VALUES 
(101,1,'29C-123.45','Truck',3500),
(102,2,'59A-888.88','Motorbike',500),
(103,3,'15C-999.99','Container',32000),
(104,4,'30F-111.22','Truck',1500),
(105,5,'43C-444.55','Truck',5000);
INSERT INTO shipments VALUES
(5001,'Smart TV Samsung 55 inch','25.5',15000000,'In Transit'), 
(5002,'Laptop Dell XPS','2.0',35000000,'Delivered'),
(5003,'Máy nén khí công nghiệp','450.0',120000000,'In Transit'), 
(5004,'Thùng trái cây nhập khẩu','115.0',2500000,'Returned'),
(5005,'Máy giặt LG Inverter','70.0',9500000,'In Transit');
INSERT INTO delivery_orders VALUES 
(9001,5001,1,101,'2024-05-20 08:00:00',2000000,'Processing'),
(9002,5002,2,102,'2024-05-20 09:30:00',3500000,'Finished'),
(9003,5003,3,103,'2024-05-20 10:15:00',2500000,'Processing'),
(9004,5004,5,105,'2024-05-21 07:00:00',1500000,'Finished'),
(9005,5005,4,104,'2024-05-21 08:45:00',2500000,'Pending');
INSERT INTO delivery_log VALUES
(1,9001,'Kho tổng (Hà Nội)','2024-05-20 08:15:00','Rời kho'),
(2,9001,'Trạm thu phí Phủ Lý','2024-05-20 10:00:00','Đang giao'),
(3,9002,'Quận 1 TP.HCM','2024-05-20 10:30:00','Đã đến điểm đích'),
(4,9003,'Cảng Hải Phòng','2024-05-21 11:00:00','Rời kho'),
(5,9004,'Kho hoàn hàng (Đã Nẵng)','2024-05-21 14:00:00','Đã nhập kho thành công');
-- Tăng phí vận chuyển 10%
UPDATE delivery_orders d
JOIN shipments s
ON d.shipment_id = s.shipment_id

SET d.shipping_fee = d.shipping_fee * 1.1
WHERE d.order_status = 'Finished'
AND s.actual_weight > 100;
-- Xóa log trước ngày 21/05/2024
DELETE FROM delivery_log
WHERE log_time < '2024-05-21';

-- Phần 2 : Truy vấn dữ liệu cơ bản
-- Câu 1 : Liệt kê biển số xe,loại xe,tải trọng tối đa
SELECT license_plate,vehicle_type,max_payload FROM vehicle_details
WHERE max_payload >= 5000 OR vehicle_type = 'Container';
-- Câu 2 : Lấy Họ và tên đầy đủ và số điện thoại của tài xế
SELECT full_name,phone_number FROM shippers
WHERE rating BETWEEN 4.5 AND 5.0
AND phone_number LIKE '090%';
-- Câu 3: Hiển thị danh sách vận đơn ở trang thứ 2.
SELECT shipment_id,product_name,shipment_value FROM shipments
ORDER BY shipment_value DESC
LIMIT 2 OFFSET 2;
-- Phần 3 : Truy vấn dữ liệu nâng cao
-- Câu 1: Hiển thị
SELECT
    s.full_name,
    sh.shipment_id,
    sh.product_name,
    d.shipping_fee,
    d.assigned_time
FROM delivery_orders d
JOIN shippers s ON d.driver_id = s.driver_id
JOIN shipments sh ON d.shipment_id = sh.shipment_id;

-- Tính tổng phí vận chuyển của mỗi tài xế.
-- Chỉ hiển thị:
-- các tài xế có tổng phí vận chuyển > 3.000.000 VNĐ
SELECT
    s.driver_id,
    s.full_name,
    SUM(d.shipping_fee) AS total_fee

FROM shippers s

JOIN delivery_orders d
ON s.driver_id = d.driver_id

GROUP BY s.driver_id, s.full_name

HAVING SUM(d.shipping_fee) > 3000000;
-- Tìm thông tin tài xế có điểm đánh giá cao nhất. 
SELECT
    driver_id,
    full_name,
    rating

FROM shippers

WHERE rating =
(
    SELECT MAX(rating)
    FROM shippers
);
-- tạo một Composite Index tên: idx_shipment_status_value 
-- trên bảng Shipments gồm:
-- Shipment Status
-- Shipment Value
CREATE INDEX idx_shipment_status_value
ON shipments(
    shipment_status,
    shipment_value
);
-- Tạo một View tên:  vw_driver_performance 
--  Hiển thị: 
-- Họ tên tài xế
-- Tổng số đơn đã nhận
-- Tổng doanh thu phí vận chuyển
-- Không tính các đơn có trạng thái: Cancelled 
CREATE VIEW vw_driver_performance AS

SELECT
    s.full_name,

    COUNT(d.order_id)
    AS total_orders,

    SUM(d.shipping_fee)
    AS total_revenue

FROM shippers s

JOIN delivery_orders d
ON s.driver_id = d.driver_id

WHERE d.order_status <> 'Cancelled'

GROUP BY s.driver_id,
         s.full_name;






SELECT * FROM shippers;
SELECT * FROM vehicle_details;
SELECT * FROM shipments;
SELECT * FROM delivery_orders;
SELECT * FROM delivery_log;



    


