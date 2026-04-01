-- Tao database
create database module1_session7;

-- Tao schema
create schema exercise5;
set search_path to exercise5;

-- Tao bang
create table customers
(
    customer_id serial primary key,
    full_name   varchar(100),
    email       varchar(100) unique,
    city        varchar(50)
);
create table products
(
    product_id   serial primary key,
    product_name varchar(100),
    category     text[],
    price        numeric(10, 2)
);
create table orders
(
    order_id    serial primary key,
    customer_id int references customers (customer_id),
    product_id  int references products (product_id),
    order_date  date,
    quantity    int
);

-- 1. Thêm dữ liệu mẫu (ít nhất 5 khách hàng, 5 sản phẩm, 10 đơn hàng)
insert into customers (full_name, email, city)
values ('John Doe', 'john.doe@example.com', 'New York'),
       ('Jane Smith', 'jane.smith@example.com', 'Los Angeles'),
       ('Michael Johnson', 'michael.j@example.com', 'Chicago'),
       ('Emily Davis', 'emily.davis@example.com', 'Houston'),
       ('William Brown', 'william.b@example.com', 'Seattle');

insert into products (product_name, category, price)
values ('Pro Wireless Mouse', array ['Electronics', 'Accessories'], 525.00),
       ('Mechanical Keyboard', array ['Electronics', 'Gaming', 'Accessories'], 680.00),
       ('Ergonomic Office Chair', array ['Furniture', 'Office'], 450.00),
       ('Noise Cancelling Headphones', array ['Electronics', 'Audio'], 320.00),
       ('Gaming Laptop', array ['Electronics', 'Computers'], 1850.00);

insert into orders (customer_id, product_id, order_date, quantity)
values (1, 1, '2024-05-01', 2),
       (2, 3, '2024-05-02', 1),
       (3, 2, '2024-05-03', 1),
       (1, 4, '2024-05-05', 1),
       (4, 5, '2024-05-06', 4),
       (5, 1, '2024-05-08', 1),
       (2, 4, '2024-05-10', 2),
       (3, 5, '2024-05-12', 2),
       (4, 2, '2024-05-15', 1),
       (5, 3, '2024-05-20', 1);

-- 2. Tối ưu truy vấn tìm kiếm khách hàng và sản phẩm:
-- a. Tạo chỉ mục B-tree trên cột email để tối ưu tìm khách hàng theo email
create index idx_email on customers (email);

-- b. Tạo chỉ mục Hash trên cột city để lọc theo thành phố
create index idx_city_hash on customers using hash (city);

-- c. Tạo chỉ mục GIN trên cột category của products để hỗ trợ tìm theo danh mục (mảng)
create index idx_product_category on products using gin (category);

-- d. Tạo chỉ mục GiST trên cột price để hỗ trợ tìm sản phẩm trong khoảng giá
create extension if not exists btree_gist;
create index idx_product_price on products using gist (price);

-- 3. Thực hiện một số truy vấn trước và sau khi có Index:
-- a. Tìm khách hàng có email cụ thể
-- b. Tìm sản phẩm có category chứa 'Electronics'
-- c. Tìm sản phẩm trong khoảng giá từ 500 đến 1000
-- d. Dùng EXPLAIN ANALYZE để so sánh hiệu suất truy vấn trước và sau khi tạo Index
explain analyze
select *
from customers
where email = 'emily.davis@example.com';

explain analyze
select *
from products
where 'Electronics' = any (category);

explain analyze
select *
from products
where price between 500 and 1000;

-- 4. Thực hiện Clustered Index trên bảng orders theo cột order_date
create index idx_orders_date on orders (order_date);
cluster orders using idx_orders_date;

-- 5. Sử dụng View để:
-- a. Xem top 3 khách hàng mua nhiều nhất
create view vw_top3_customers
as
    select c.customer_id, c.full_name, c.email, c.city, sum(o.quantity*p.price) total_spending
    from customers c
    left join orders o on c.customer_id = o.customer_id
    left join products p on o.product_id = p.product_id
    group by c.customer_id
    order by total_spending desc
    limit 3;

-- b. Xem tổng doanh thu theo từng sản phẩm
create view vw_product_revenue
as
    select p.product_id, p.product_name,sum(p.price*o.quantity) revenue
    from products p
    left join orders o on p.product_id = o.product_id
    group by p.product_id;

-- 6. Thực hành cập nhật dữ liệu qua View có thể ghi:
-- a. Tạo View cho phép chỉnh sửa city của khách hàng:
-- b. Thử cập nhật thành phố của 1 khách hàng qua View và kiểm tra lại bảng gốc
create view vw_customer_city as
select customer_id, full_name, city
from customers
with check option;

select * from customers;

select * from vw_customer_city;

update vw_customer_city
set city = 'New York'
where vw_customer_city.customer_id = 4;

-- --> Dữ liệu ở bảng gốc bị thay đổi theo View