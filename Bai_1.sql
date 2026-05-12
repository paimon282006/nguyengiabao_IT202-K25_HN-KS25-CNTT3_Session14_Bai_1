
CREATE DATABASE DB_Bai1_VienPhi;
USE DB_Bai1_VienPhi;

-- Tạo bảng dữ liệu
CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL
);

-- Nạp dữ liệu mẫu
INSERT INTO Wallets (patient_id, balance) 
VALUES (1, 1000000);

INSERT INTO Patient_Invoices (patient_id, total_due) 
VALUES (1, 400000);

-- Viết Procedure
DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT, 
    IN p_amount DECIMAL(18,2)
)
BEGIN
    DECLARE v_current_balance DECIMAL(18,2);

    -- Lấy số dư hiện tại để đối chiếu
    SELECT balance INTO v_current_balance 
    FROM Wallets 
    WHERE patient_id = p_patient_id;

    -- BẮT ĐẦU GIAO DỊCH
    START TRANSACTION;

    -- Bước 1: Trừ tiền ví
    UPDATE Wallets 
    SET balance = balance - p_amount 
    WHERE patient_id = p_patient_id;

    -- Bước 2: Giảm nợ
    UPDATE Patient_Invoices 
    SET total_due = total_due - p_amount 
    WHERE patient_id = p_patient_id;

    -- Kiểm tra điều kiện để chốt (COMMIT) hoặc hủy (ROLLBACK)
    IF v_current_balance >= p_amount AND p_amount > 0 THEN
        COMMIT;
    ELSE
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Số dư không đủ hoặc số tiền không hợp lệ!';
    END IF;
END //

DELIMITER ;

CALL PayHospitalFee(1, 100000); 
SELECT * FROM Wallets;          -- Kiểm tra ví (còn 900k)
SELECT * FROM Patient_Invoices; -- Kiểm tra nợ (còn 300k)