CREATE TABLE patients (
    patient_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    symptoms TEXT[]
);

CREATE TABLE doctors (
    doctor_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    department VARCHAR(50)
);

CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    doctor_id INT REFERENCES doctors(doctor_id),
    appointment_date DATE,
    diagnosis VARCHAR(200),
    fee NUMERIC(10,2)
);

-- 2. Insert dữ liệu đơn giản (10 bản ghi mỗi bảng)

-- 10 bệnh nhân
INSERT INTO patients (full_name, phone, city, symptoms) VALUES
('Nguyễn Văn An', '0901234567', 'Hà Nội', ARRAY['Sốt', 'Ho']),
('Trần Thị Bình', '0912345678', 'TP.HCM', ARRAY['Đau bụng']),
('Lê Văn Cường', '0923456789', 'Hà Nội', ARRAY['Sốt', 'Mệt']),
('Phạm Thị Dung', '0934567890', 'Đà Nẵng', ARRAY['Đau đầu']),
('Hoàng Văn Em', '0945678901', 'TP.HCM', ARRAY['Ho', 'Khó thở']),
('Võ Thị Lan', '0956789012', 'Hà Nội', ARRAY['Đau lưng']),
('Đỗ Văn Nam', '0967890123', 'Cần Thơ', ARRAY['Sốt']),
('Bùi Thị Oanh', '0978901234', 'Hải Phòng', ARRAY['Đau họng']),
('Trịnh Văn Phong', '0989012345', 'Hà Nội', ARRAY['Ho']),
('Lý Thị Quỳnh', '0990123456', 'TP.HCM', ARRAY['Sốt', 'Ho']);

-- 6 bác sĩ
INSERT INTO doctors (full_name, department) VALUES
('BS. Nguyễn Thị Mai', 'Nội Khoa'),
('BS. Trần Văn Hùng', 'Ngoại Khoa'),
('BS. Lê Thị Hoa', 'Nhi Khoa'),
('BS. Phạm Văn Nam', 'Tim Mạch'),
('BS. Hoàng Thị Linh', 'Nội Khoa'),
('BS. Đỗ Văn Quang', 'Tai Mũi Họng');

-- 12 cuộc hẹn
INSERT INTO appointments (patient_id, doctor_id, appointment_date, diagnosis, fee) VALUES
(1, 1, '2025-01-15', 'Cảm cúm', 200000),
(1, 1, '2025-01-22', 'Viêm họng', 250000),
(2, 2, '2025-01-18', 'Viêm dạ dày', 350000),
(3, 5, '2025-02-05', 'Nhiễm trùng', 300000),
(4, 4, '2025-02-10', 'Huyết áp cao', 400000),
(5, 1, '2025-02-15', 'Viêm phế quản', 320000),
(6, 2, '2025-03-01', 'Đau lưng', 280000),
(7, 6, '2025-03-05', 'Viêm xoang', 250000),
(8, 3, '2025-03-10', 'Cảm lạnh', 180000),
(9, 1, '2025-03-15', 'Viêm họng', 220000),
(10, 5, '2025-03-20', 'Khám định kỳ', 500000),
(1, 4, '2025-04-01', 'Kiểm tra tim', 450000);
-- a. B-tree trên phone
CREATE INDEX idx_patients_phone ON patients(phone);

-- b. Hash trên city (hoặc B-tree - khuyên dùng)
CREATE INDEX idx_patients_city ON patients(city);

-- c. GIN trên symptoms
CREATE INDEX idx_patients_symptoms_gin ON patients USING gin(symptoms);

-- d. B-tree trên fee (thay vì GiST)
CREATE INDEX idx_appointments_fee ON appointments(fee);

-- ANALYZE
ANALYZE patients;
ANALYZE appointments;
-- a. Top 3 bệnh nhân
CREATE VIEW v_top_patients AS
SELECT 
    p.patient_id,
    p.full_name,
    p.phone,
    COUNT(a.appointment_id) AS total_appointments,
    SUM(a.fee) AS total_fee
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.full_name, p.phone
ORDER BY total_fee DESC
LIMIT 3;

-- Xem
SELECT * FROM v_top_patients;

-- b. Thống kê theo bác sĩ
CREATE VIEW v_doctor_stats AS
SELECT 
    d.doctor_id,
    d.full_name,
    d.department,
    COUNT(a.appointment_id) AS total_appointments,
    COALESCE(SUM(a.fee), 0) AS total_revenue
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.full_name, d.department
ORDER BY total_appointments DESC;

-- Xem
SELECT * FROM v_doctor_stats;
-- Tạo View
CREATE VIEW v_patient_city AS
SELECT 
    patient_id,
    full_name,
    city
FROM patients
WITH CHECK OPTION;

-- Xem trước update
SELECT * FROM v_patient_city WHERE patient_id = 1;

-- UPDATE qua View
UPDATE v_patient_city
SET city = 'Hải Phòng'
WHERE patient_id = 1;

-- Xem sau update
SELECT * FROM v_patient_city WHERE patient_id = 1;

-- Kiểm tra bảng gốc
SELECT patient_id, full_name, city FROM patients WHERE patient_id = 1;