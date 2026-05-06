-- 1. Xóa Procedure cũ nếu tồn tại
DROP PROCEDURE IF EXISTS GetPatientDebt;

-- 2. Triển khai Procedure GetPatientDebt
DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(15,2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    -- Bước 1: Thiết kế luồng - Chặn kịch bản cả 2 đầu vào đều trống (NULL)
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_status_message = 'Lỗi: Hệ thống yêu cầu Mã bệnh nhân hoặc Số điện thoại để tra cứu.';
    
    ELSE
        -- Bước 2: Thiết kế luồng - Ưu tiên tra cứu theo ID, sau đó đến Phone
        SET p_total_debt = NULL; -- Khởi tạo biến kiểm tra

        IF p_patient_id IS NOT NULL THEN
            -- Tra theo ID
            SELECT total_debt INTO p_total_debt 
            FROM Patients 
            WHERE patient_id = p_patient_id;
        ELSE
            -- Tra theo Phone
            SELECT total_debt INTO p_total_debt 
            FROM Patients 
            WHERE phone = p_phone;
        END IF;

        -- Bước 3: Thiết kế luồng - Kiểm tra kết quả trả về
        IF p_total_debt IS NULL THEN
            SET p_total_debt = 0;
            SET p_status_message = 'Thông báo: Không tìm thấy thông tin bệnh nhân trong hệ thống.';
        ELSE
            SET p_status_message = 'Thành công: Đã tìm thấy dữ liệu công nợ.';
        END IF;

    END IF;
END //

DELIMITER ;



-- Chuẩn bị biến hứng kết quả
SET @debt = 0;
SET @msg = '';

-- (1) Trường hợp: Chỉ truyền ID (Giả sử ID 1 tồn tại)
CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT 'Test Case 1 (ID Only)' AS Scenario, @debt AS Debt, @msg AS Message;

-- (2) Trường hợp: Chỉ truyền Số điện thoại
CALL GetPatientDebt(NULL, '0905123456', @debt, @msg);
SELECT 'Test Case 2 (Phone Only)' AS Scenario, @debt AS Debt, @msg AS Message;

-- (3) Trường hợp: Truyền NULL cả hai (Chặn lỗi theo yêu cầu Tech Lead)
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT 'Test Case 3 (All NULL)' AS Scenario, @debt AS Debt, @msg AS Message;

-- (4) Trường hợp: Truyền dữ liệu không tồn tại
CALL GetPatientDebt(99999, '000000000', @debt, @msg);
SELECT 'Test Case 4 (Not Found)' AS Scenario, @debt AS Debt, @msg AS Message;