create database btth;
use btth;
create table patients (
    patient_id char(5) primary key,
    full_name varchar(100) not null,
    admission_time datetime default current_timestamp
);
create table vitals_logs (
    log_id int auto_increment primary key,
    patient_id char(5),
    heart_rate int check (heart_rate > 0),
    blood_pressure varchar(10),
    record_time datetime default current_timestamp,
    foreign key (patient_id) references patients(patient_id)
);
insert into patients (patient_id, full_name) values 
('bn001', 'nguyen van a'),
('bn002', 'tran thi b'),
('bn003', 'le van c');
insert into vitals_logs (patient_id, heart_rate, blood_pressure) values
('bn001', 72, '120/80'),
('bn001', 75, '118/79'),
('bn002', 80, '130/85'),
('bn003', 65, '110/70');
create database er_system_db;
use er_system_db;

create table patients (
    patient_id char(5) primary key,
    full_name varchar(100) not null,
    admission_time datetime default current_timestamp
);

create table vitals_logs (
    log_id int auto_increment primary key,
    patient_id char(5),
    heart_rate int check (heart_rate > 0),
    blood_pressure varchar(20),
    record_time datetime default current_timestamp,
    foreign key (patient_id) references patients(patient_id)
);

-- tạo composite index trên patient_id và record_time để tăng tốc truy vấn lấy dữ liệu mới nhất theo từng bệnh nhân
create index idx_patient_time
on vitals_logs (patient_id, record_time);
-- tạo view dashboard câu này dùng left join để vẫn hiển thị bệnh nhân chưa có dữ liệu và dùng subquery để lấy bản ghi mới nhất theo record_time
-- coalesce dùng để thay null bằng 'pending'
-- case when dùng để phân loại mức độ nguy hiểm dựa trên nhịp tim
create view er_dashboard_view as
select 
    p.patient_id,
    p.full_name,
    coalesce(cast(v.heart_rate as char), 'pending') as heart_rate,
    v.record_time,
    case 
when v.heart_rate > 120 or v.heart_rate < 50 then 'critical'
else 'stable'
end  urgency_level
from patients p
left join vitals_logs v 
on p.patient_id = v.patient_id
and v.record_time = (
select max(v2.record_time)
from vitals_logs v2
where v2.patient_id = p.patient_id
    );
-- kiểm tra view hiển thị dashboard câu này select để xem dữ liệu tổng hợp mới nhất của từng bệnh nhân
select * from er_dashboard_view;
-- thử insert vào view sẽ bị mysql từ chối vì view có join và subquery nên không thể update trực tiếp
insert into er_dashboard_view (patient_id, full_name)
values ('bn999','test');
-- thử update view câu này cũng sẽ bị từ chối vì view không updatable
update er_dashboard_view
set heart_rate = '100'
where patient_id = 'bn001';