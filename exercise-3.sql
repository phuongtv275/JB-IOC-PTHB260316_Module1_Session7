-- Tao database
create database module1_session7;

-- Tao schema
create schema exercise3;
set search_path to exercise3;

-- Tao bang
create table post
(
    post_id    serial primary key,
    user_id    int not null,
    content    text,
    tags       text[],
    created_at timestamp default current_timestamp,
    is_public  boolean   default true
);
create table post_like
(
    user_id  int not null,
    post_id  int not null,
    liked_at timestamp default current_timestamp,
    primary key (user_id, post_id)
);

-- Them du lieu mau
insert into post (user_id, content, tags, is_public)
values (1, 'hello world! this is my first post.', array ['tech', 'intro'], true),
       (2, 'learning postgresql arrays and timestamps.', array ['database', 'sql', 'learning'], true),
       (1, 'this is a private note to myself.', array ['personal'], false),
       (3, 'beautiful sunset at the beach today.', array ['photography', 'nature', 'travel'], true),
       (4, 'just finished a great book on history.', array ['reading', 'history'], true);

insert into post_like (user_id, post_id)
values (2, 1),
       (3, 1),
       (4, 1),
       (1, 2),
       (5, 2),
       (2, 4),
       (1, 4),
       (3, 5);

-- 1. Tối ưu hóa truy vấn tìm kiếm bài đăng công khai theo từ khóa:
-- a. Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
-- b. So sánh hiệu suất trước và sau khi tạo chỉ mục

explain analyze
select *
from post
where is_public = true
  and content ilike '%learning%';

create index idx_post_content on post (lower(content));

-- 2. Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags):
-- a. Tạo GIN Index cho cột tags
create index idx_post_tags on post using  gin (tags);

-- b. Phân tích hiệu suất bằng EXPLAIN ANALYZE
explain analyze
select *
from post
where  tags @> array['travel'];

-- 3. Tối ưu hóa truy vấn tìm bài đăng mới trong 7 ngày gần nhất:
-- a. Tạo Partial Index cho bài viết công khai gần đây:
create index idx_post_recent_public
on post(created_at desc)
where is_public = true;

-- b. Kiểm tra hiệu suất với truy vấn:
explain analyze
select *
from post
where is_public = true and created_at >= now() - interval '7 days';

-- 4. Phân tích chỉ mục tổng hợp (Composite Index):
-- a. Tạo chỉ mục (user_id, created_at DESC)
create index idx_friend_post_recent
on post (user_id, created_at desc );

-- b. Kiểm tra hiệu suất khi người dùng xem “bài đăng gần đây của bạn bè”
explain analyze
select * from post
where user_id = 2;