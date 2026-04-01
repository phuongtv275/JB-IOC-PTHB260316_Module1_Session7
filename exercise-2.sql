-- Tao database
create database module1_session7;

-- Tao schema
create schema exercise2;
set search_path to exercise2;

-- Tao bang
create table customer
(
    customer_id serial primary key,
    full_name   varchar(100),
    email       varchar(100),
    phone       varchar(15)
);
create table orders
(
    order_id     serial primary key,
    customer_id  int references customer (customer_id),
    total_amount decimal(10, 2),
    order_date   date
);

insert into customer (full_name, email, phone)
values ('Alice Johnson', 'alice.j@example.com', '555-0101'),
       ('Bob Smith', 'bob.smith@example.com', '555-0102'),
       ('Charlie Davis', 'charlie.d@example.com', '555-0103'),
       ('Diana Prince', 'diana.p@example.com', '555-0104'),
       ('Ethan Hunt', 'ethan.h@example.com', '555-0105');

insert into orders (customer_id, total_amount, order_date)
values (1, 2500000.00, '2023-12-01'),
       (2, 1200000.50, '2024-12-03'),
       (1, 450000.99, '2023-07-05'),
       (3, 8900000.00, '2022-11-08'),
       (4, 1500000.75, '2023-12-10'),
       (5, 3400000.20, '2024-08-11'),
       (2, 650000.00, '2024-01-15'),
       (3, 2100000.00, '2022-12-18'),
       (1, 5000000.00, '2023-06-20'),
       (5, 990000.99, '2023-05-22');

-- 1. Tạo một View tên v_order_summary hiển thị:
-- a. full_name, total_amount, order_date
-- b. (ẩn thông tin email và phone)
create view vw_order_summary
as
select full_name, total_amount, order_date
from orders o
         left join customer c on o.customer_id = c.customer_id;

-- 2. Viết truy vấn để xem tất cả dữ liệu từ View
select *
from vw_order_summary;

-- 3. Tạo 1 view lấy về thông tin của tất cả các đơn hàng với điều kiện total_amount ≥ 1 triệu .
--  Sau đó bạn hãy cập nhật lại thông tin 1 bản ghi trong view đó nhé .
create view vw_order_upper_1m
as
select full_name, total_amount, order_date
from orders o
         left join customer c on o.customer_id = c.customer_id
where total_amount > 1000000;

update vw_order_upper_1m
set total_amount = total_amount * 1.1
where full_name = 'Bob Smith';
-- Sảy ra lỗi vì view được tạo ra từ nhiều

-- 4. Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng
create view vw_monthly_sales
as
    select extract(month from order_date) as month,
           extract(year from order_date) as year,
           sum(total_amount) as sale
    from orders
    group by month, year;

-- 5. Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL
drop view vw_mountly_sales;
-- drop materialized view vw_order_upper_1m;