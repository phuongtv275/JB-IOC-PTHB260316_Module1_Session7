-- Tao database
create database module1_session7;

-- Tao schema
create schema exercise4;
set search_path to exercise4;

-- Tao bang
create table customer
(
    customer_id serial primary key,
    full_name   varchar(100),
    region      varchar(50)
);
create table orders
(
    order_id     serial primary key,
    customer_id  int references customer (customer_id),
    total_amount decimal(10, 2),
    order_date   date,
    status       varchar(20)
);
create table product
(
    product_id serial primary key,
    name       varchar(100),
    price      decimal(10, 2),
    category   varchar(50)
);
create table order_detail
(
    order_id   int references orders (order_id),
    product_id int references product (product_id),
    quantity   int
);

-- Them du lieu mau
insert into customer (full_name, region)
values ('Alice Smith', 'North America'),
       ('Bob Johnson', 'Europe'),
       ('Charlie Brown', 'Asia'),
       ('David Wilson', 'North America'),
       ('Eve Davis', 'Europe'),
       ('Fiona Green', 'South America'),
       ('George White', 'Africa');

insert into product (name, price, category)
values ('Laptop Pro', 1500.00, 'Electronics'),
       ('Smartphone X', 800.00, 'Electronics'),
       ('Ergonomic Chair', 250.00, 'Furniture'),
       ('4k Monitor', 400.00, 'Electronics'),
       ('Wireless Headphones', 150.00, 'Accessories');

insert into orders (customer_id, total_amount, order_date, status)
values (1, 1500.00, '2023-10-01', 'Completed'),
       (2, 1600.00, '2023-10-03', 'Pending'),
       (3, 1000.00, '2023-10-05', 'Shipped'),
       (4, 550.00, '2023-10-08', 'Completed'),
       (1, 400.00, '2023-10-10', 'Processing'),
       (6, 400.00, '2023-10-12', 'Pending'),
       (7, 150.00, '2023-10-14', 'Completed');

insert into order_detail (order_id, product_id, quantity)
values (1, 1, 1),
       (2, 2, 2),
       (3, 3, 4),
       (4, 4, 1),
       (4, 5, 1),
       (5, 5, 2),
       (6, 4, 1),
       (7, 5, 1);

-- 1. Tạo View tổng hợp doanh thu theo khu vực:
create view vw_revenue_by_region as
select c.region, sum(o.total_amount) as total_revenue
from customer c
         join orders o on c.customer_id = o.customer_id
group by c.region;

-- a. Viết truy vấn xem top 3 khu vực có doanh thu cao nhất
select *
from vw_revenue_by_region rbr
order by rbr.total_revenue desc
limit 3;


-- 2. Tạo View phức hợp (Nested View):

-- a. Từ v_revenue_by_region, tạo View mới v_revenue_above_avg chỉ hiển thị khu vực có doanh thu > trung bình toàn quốc
create view vw_revenue_above_avg
as
select *
from vw_revenue_by_region rbr
where rbr.total_revenue > (select avg(total_revenue)
                           from vw_revenue_by_region);