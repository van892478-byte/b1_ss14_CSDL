-- GỌI THỦ TỤC CŨ ĐỂ TÁI HIỆN LỖI
CALL PayHospitalFee(1, 500000);

-- KIỂM TRA LẠI SỰ SAI LỆCH DỮ LIỆU
SELECT * FROM Wallets WHERE Patient_ID = 1;
SELECT * FROM Patient_Invoices WHERE Patient_ID = 1;

-- XÓA THỦ TỤC CŨ
DROP PROCEDURE IF EXISTS PayHospitalFee;

-- TẠO LẠI THỦ TỤC MỚI CÓ KIỂM SOÁT GIAO DỊCH
DELIMITER //
CREATE PROCEDURE PayHospitalFee(
    IN p_Patient_ID INT,
    IN p_Amount DECIMAL(12,2)
)
BEGIN
    -- CƠ CHẾ BẮT LỖI TỰ ĐỘNG
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SELECT 'Lỗi hệ thống: Đã hoàn tác toàn bộ giao dịch thanh toán!' AS Message;
    END;

    -- BẮT ĐẦU GIAO DỊCH
    START TRANSACTION;

    -- BƯỚC 1: Trừ tiền trong ví
    UPDATE Wallets 
    SET Balance = Balance - p_Amount 
    WHERE Patient_ID = p_Patient_ID;

    -- BƯỚC 2: Giảm trừ công nợ
    UPDATE Patient_Invoices 
    SET Debt_Amount = Debt_Amount - p_Amount 
    WHERE Patient_ID = p_Patient_ID;

    -- CHỐT GIAO DỊCH THÀNH CÔNG
    COMMIT;
    SELECT 'Thanh toán thành công!' AS Message;

END //
DELIMITER ;