-- Tao database
create database module1_session7;

-- Tao schema
create schema exercise1;
set search_path to exercise1;

-- Tao bang
create table book
(
    book_id     serial primary key,
    title       varchar(255),
    author      varchar(100),
    genre       varchar(50),
    price       decimal(10, 2),
    description text,
    created_at  timestamp default current_timestamp
);

-- Them du lieu mau
insert into book (title, author, genre, price, description)
values ('the great gatsby', 'f. scott fitzgerald', 'classic', 15.99,
        'a story of the wealthy jay gatsby and his love for daisy buchanan.'),
       ('1984', 'george orwell', 'dystopian', 12.50, 'a chilling tale of a totalitarian society ruled by big brother.'),
       ('to kill a mockingbird', 'harper lee', 'fiction', 14.00,
        'a gripping novel about racial injustice in the deep south.'),
       ('sapiens: a brief history of humankind', 'yuval noah harari', 'history', 22.99,
        'an exploration of how biology and history have defined us.'),
       ('atomic habits', 'james clear', 'self-help', 16.95,
        'an easy and proven way to build good habits and break bad ones.'),
       ('dune', 'frank herbert', 'sci-fi', 19.99, 'an epic science fiction novel set on the desert planet arrakis.'),
       ('the hobbit', 'j.r.r. tolkien', 'fantasy', 18.50, 'a fantasy adventure about bilbo baggins and his quest.'),
       ('thinking, fast and slow', 'daniel kahneman', 'psychology', 20.00,
        'an analysis of the two systems that drive the way we think.');

-- 1. Tạo các chỉ mục phù hợp để tối ưu truy vấn sau:
-- SELECT * FROM book WHERE author ILIKE '%Rowling%';
create index idx_book_author on book (lower(author));

-- SELECT * FROM book WHERE genre = 'Fantasy';
create index idx_book_genre on book using hash (genre);

-- 2. So sánh thời gian truy vấn trước và sau khi tạo Index (dùng EXPLAIN ANALYZE)
explain analyze
select *
from book
where author ilike '%Rowling%';

explain analyze
select *
from book
where genre = 'Fantasy';

-- 3. Thử nghiệm các loại chỉ mục khác nhau:
-- a. B-tree cho genre
create index idx_genre_btree on book (genre);

-- b. GIN cho title hoặc description (phục vụ tìm kiếm full-text)
create extension if not exists pg_trgm;
create index idx_description_gin on book using gin (description gin_trgm_ops);

-- 4. Tạo một Clustered Index (sử dụng lệnh CLUSTER) trên bảng book theo cột genre và kiểm tra sự khác biệt trong hiệu suất
create index idx_genre on book (genre);
cluster book USING idx_genre;