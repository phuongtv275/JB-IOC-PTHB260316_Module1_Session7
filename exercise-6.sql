-- Tao database
create database module1_session7;

-- Tao schema
create schema exercise6;
set search_path to exercise6;

-- Tao bang
create table patients
(
    patient_id serial primary key,
    full_name  varchar(100),
    phone      varchar(20),
    city       varchar(50),
    symptoms   text[]
);
create table doctors
(
    doctor_id  serial primary key,
    full_name  varchar(100),
    department varchar(50)
);
create table appointments
(
    appointment_id   serial primary key,
    patient_id       int references patients (patient_id),
    doctor_id        int references doctors (doctor_id),
    appointment_date date,
    diagnosis        varchar(200),
    fee              numeric(10, 2)
);

-- 1. Chèn ít nhất 5 bệnh nhân, 5 bác sĩ và 10 cuộc hẹn
insert into patients (full_name, phone, city, symptoms)
values ('nguyen van e', '0901111111', 'ha noi', array ['ho', 'sot']),
       ('tran thi b', '0902222222', 'ho chi minh', array ['dau dau', 'chong mat']),
       ('le van d', '0903333333', 'da nang', array ['dau bung']),
       ('pham thi c', '0904444444', 'hai phong', array ['kho tho', 'dau nguc']),
       ('hoang van a', '0905555555', 'can tho', array ['mat ngu']);

insert into doctors (full_name, department)
values ('bs. tran van x', 'noi khoa'),
       ('bs. nguyen thi y', 'than kinh'),
       ('bs. le van z', 'tieu hoa'),
       ('bs. pham thi w', 'tim mach'),
       ('bs. hoang van v', 'tam ly');

insert into appointments (patient_id, doctor_id, appointment_date, diagnosis, fee)
values (1, 1, '2024-06-01', 'cam cum', 150000.00),
       (2, 2, '2024-06-02', 'roi loan tien dinh', 200000.00),
       (3, 3, '2024-06-03', 'viem loet da day', 250000.00),
       (4, 4, '2024-06-05', 'thieu mau co tim', 500000.00),
       (5, 5, '2024-06-06', 'cang thang', 300000.00),
       (1, 1, '2024-06-10', 'tai kham cam cum', 100000.00),
       (2, 2, '2024-06-15', 'tai kham than kinh', 150000.00),
       (3, 3, '2024-06-20', 'tai kham tieu hoa', 150000.00),
       (4, 1, '2024-06-25', 'kham tong quat', 200000.00),
       (5, 2, '2024-06-30', 'kham than kinh', 200000.00);

-- 2. Tạo Index để tăng tốc truy vấn:
-- a. B-tree: tìm bệnh nhân theo số điện thoại (phone)
create index idx_phone on patients (phone);

-- b. Hash: tìm bệnh nhân theo city
create index idx_city on patients using hash (city);

-- c. GIN: tìm bệnh nhân theo từ khóa trong mảng symptoms
create index idx_symptons on patients using gin (symptoms);

-- d. GiST: tìm cuộc hẹn theo khoảng phí (fee)
create extension if not exists btree_gist;
create index idx_fee on appointments using gist (fee);

-- 3. Tạo Clustered Index trên bảng appointments theo ngày khám
create index idx_appointment_date on appointments (appointment_date);
cluster appointments using idx_appointment_date;

-- 4. Thực hiện các truy vấn trên View:
-- a. Tìm top 3 bệnh nhân có tổng phí khám cao nhất
create view vw_top3_patients
as
select p.patient_id, p.full_name, p.phone, p.city, p.symptoms, sum(a.fee) total_fee
from patients p
         left join appointments a on p.patient_id = a.patient_id
group by p.patient_id
order by total_fee desc
limit 3;

-- b. Tính tổng số lượt khám theo bác sĩ
create view vw_doctor_appointments
as
select d.doctor_id, d.full_name, d.department, count(a.appointment_id) total_number_of_visit
from doctors d
         left join appointments a on d.doctor_id = a.doctor_id
group by d.doctor_id;

-- 5. Tạo View có thể cập nhật để thay đổi city của bệnh nhân:
-- a. Thử cập nhật thành phố của 1 bệnh nhân qua View và kiểm tra lại bảng patients
create view vw_patient_city as
select patient_id, full_name, city
from patients
with check option;

select *
from vw_patient_city;

select * from patients;

update vw_patient_city
set city = 'quang tri'
where patient_id = 4;
-- --> Dữ liệu ở bảng gốc bị thay đổi theo View