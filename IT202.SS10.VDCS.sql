-- [Bài tập] BÁO CÁO TÀI CHÍNH KHOA

-- PHẦN 1: KHỞI TẠO CẤU TRÚC BẢNG VÀ DỮ LIỆU MẪU

DROP TABLE IF EXISTS Invoices;
DROP TABLE IF EXISTS Patients;
DROP TABLE IF EXISTS Departments;

-- Bảng Khoa
CREATE TABLE Departments (
    Dept_ID   INT PRIMARY KEY,
    Dept_Name VARCHAR(100)
);

-- Bảng Bệnh nhân
CREATE TABLE Patients (
    Patient_ID INT PRIMARY KEY,
    Full_Name  VARCHAR(100),
    Dept_ID    INT,
    FOREIGN KEY (Dept_ID) REFERENCES Departments(Dept_ID)
);

-- Bảng Hóa đơn (Kết nối bệnh nhân và khoa)
CREATE TABLE Invoices (
    Invoice_ID INT PRIMARY KEY,
    Patient_ID INT,
    Dept_ID    INT,
    Amount     DECIMAL(10, 2),
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID),
    FOREIGN KEY (Dept_ID)    REFERENCES Departments(Dept_ID)
);

-- PHẦN 2: CHÈN DỮ LIỆU MẪU

-- Dữ liệu khoa
INSERT INTO Departments VALUES (1, 'Nội'), (2, 'Ngoại'), (3, 'Nhi');

-- Dữ liệu bệnh nhân
INSERT INTO Patients VALUES
    (1, 'Nguyen Van A', 1),
    (2, 'Tran Thi B',  2),
    (3, 'Le Van C',    3),
    (4, 'Pham Thi D',  1),
    (5, 'Hoang Van E', 2);

-- Dữ liệu hóa đơn
INSERT INTO Invoices VALUES
    (101, 1, 1,  500.00),
    (102, 2, 2, 1300.00),
    (103, 3, 2, 1000.00),
    (104, 4, 1,  750.00),
    (105, 5, 3,  450.00);

-- PHẦN 3: TẠO VIEW BÁO CÁO - Department_Revenue_View

-- View tổng hợp: Tên khoa | Tổng số bệnh nhân | Tổng doanh thu
-- View này là Read-only vì chứa các hàm gộp (SUM, COUNT)

DROP VIEW IF EXISTS Department_Revenue_View;

CREATE VIEW Department_Revenue_View AS
SELECT
    d.Dept_ID,
    d.Dept_Name            AS Ten_Khoa,
    COUNT(i.Patient_ID)    AS Tong_So_Benh_Nhan,
    SUM(i.Amount)          AS Tong_Doanh_Thu
FROM Departments d
LEFT JOIN Invoices i ON d.Dept_ID = i.Dept_ID
GROUP BY d.Dept_ID, d.Dept_Name;

-- PHẦN 4: KIỂM THỬ TÍNH TOÀN VẸN

-- 4A: Truy vấn SELECT để kiểm tra kết quả tính toán
SELECT * FROM Department_Revenue_View;

-- Kết quả mong đợi:
-- | Dept_ID | Ten_Khoa | Tong_So_Benh_Nhan | Tong_Doanh_Thu |
-- |---------|----------|-------------------|----------------|
-- |    1    |   Nội    |         2         |    1250.00     |
-- |    2    |  Ngoại   |         2         |    2300.00     |
-- |    3    |   Nhi    |         1         |     450.00     |


-- 4B: Giả lập hành vi kế toán - thử UPDATE trực tiếp trên View
-- Hệ thống sẽ TỪ CHỐI vì View chứa hàm gộp => Read-only
UPDATE Department_Revenue_View
SET Tong_Doanh_Thu = 9999999
WHERE Ten_Khoa = 'Nội';

-- Lỗi dự kiến:
-- ERROR 1288 (HY000): The target table Department_Revenue_View
-- of the UPDATE is not updatable

-- PHẦN 5: TỔNG HỢP BÁO CÁO - NHẬN XÉT

/*
  KẾT QUẢ:
  ┌──────────────┬────────────────────┬────────────────┐
  │ Ten_Khoa     │ Tong_So_Benh_Nhan  │ Tong_Doanh_Thu │
  ├──────────────┼────────────────────┼────────────────┤
  │ Nội          │         2          │    1250.00      │
  │ Ngoại        │         2          │    2300.00      │
  │ Nhi          │         1          │     450.00      │
  └──────────────┴────────────────────┴────────────────┘

  NHẬN XÉT:
  1. Bảo mật nghiệp vụ: View chỉ trả về số tổng hợp, kế toán
     không thể truy cập chi tiết từng bệnh nhân → đảm bảo riêng tư.

  2. Tính chất Updatable View: View chứa GROUP BY, SUM, COUNT
     là NON-UPDATABLE. MySQL sẽ báo lỗi ERROR 1288 khi cố UPDATE,
     đảm bảo tính minh bạch của báo cáo tài chính.

  3. Kết hợp 3 bảng (Departments - Patients - Invoices) qua JOIN
     cho phép tổng hợp dữ liệu chính xác từ nhiều nguồn.
*/
