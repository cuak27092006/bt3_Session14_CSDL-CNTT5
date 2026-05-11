--  THAM SỐ

-- INPUT:
-- p_patient_id : Mã bệnh nhân
-- p_medicine_id : Mã thuốc
-- p_quantity : Số lượng thuốc

-- OUTPUT:
-- p_message : Thông báo kết quả

-- Dùng:
-- IN : nhận dữ liệu
-- OUT : trả thông báo

--  GIẢI PHÁP

-- Kiểm tra tồn kho

-- Nếu không đủ:
-- ROLLBACK
-- Báo:
-- "Lỗi: Số lượng tồn kho không đủ"

-- Nếu đủ:
-- Trừ kho thuốc
-- Cộng công nợ
-- COMMIT
-- Báo:
-- "Đã cấp phát thành công"

-- CODE
USE RikkeiClinicDB;
DROP PROCEDURE IF EXISTS DispenseMedicine;

DELIMITER $$

CREATE PROCEDURE DispenseMedicine(
IN p_patient_id INT,
IN p_medicine_id INT,
IN p_quantity INT,
OUT p_message VARCHAR(255)
)
BEGIN


DECLARE v_stock INT;
DECLARE v_price DECIMAL(18,2);

-- Nếu có lỗi thì rollback
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
    ROLLBACK;
    SET p_message = 'Loi he thong';
END;

START TRANSACTION;

-- Lấy tồn kho và giá thuốc
SELECT stock, price
INTO v_stock, v_price
FROM Medicines
WHERE medicine_id = p_medicine_id;

-- Kiểm tra tồn kho
IF v_stock < p_quantity THEN

    ROLLBACK;

    SET p_message = 'Loi: So luong ton kho khong du';

ELSE

    -- Trừ kho thuốc
    UPDATE Medicines
    SET stock = stock - p_quantity
    WHERE medicine_id = p_medicine_id;

    -- Cộng công nợ bệnh nhân
    UPDATE Patient_Invoices
    SET total_due = total_due + (p_quantity * v_price),
        last_updated = NOW()
    WHERE patient_id = p_patient_id;

    COMMIT;

    SET p_message = 'Da cap phat thanh cong';

END IF;


END $$

DELIMITER ;

CALL DispenseMedicine(1, 1, 5, @msg);
SELECT @msg;
SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;

CALL DispenseMedicine(1, 2, 10, @msg);
SELECT @msg;
SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;
