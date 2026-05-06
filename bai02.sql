-- 1. PHÂN TÍCH KIẾN TRÚC: VI PHẠM QUY TẮC TOÁN HỌC CỦA PHÉP GOM NHÓM
-- Lỗi ONLY_FULL_GROUP_BY xảy ra do sự xung đột logic giữa cột định danh (non-aggregated) và hàm tổng hợp.
-- Khi gom nhóm theo hotel_id, database sẽ gộp nhiều dòng thành một dòng duy nhất đại diện cho khách sạn đó.
-- Cột MIN(price_per_night) có logic rõ ràng: chọn ra con số nhỏ nhất trong nhóm.
-- Tuy nhiên, cột room_name lại gây ra sự nhập nhằng (ambiguous): Trong một khách sạn có nhiều loại phòng khác nhau (Standard, Deluxe, Suite...), 
-- SQL không thể tự quyết định việc hiển thị tên phòng nào khi các dòng bị gộp lại.
-- Về mặt toán học, mọi cột xuất hiện trong SELECT mà không nằm trong hàm tổng hợp (như SUM, MIN, MAX) thì bắt buộc phải xuất hiện trong GROUP BY để đảm bảo tính nhất quán của dữ liệu.

-- 2. THỰC THI: CÂU TRUY VẤN TỐI ƯU ĐỂ LẤY GIÁ RẺ NHẤT (THEO YÊU CẦU NGHIỆP VỤ)

-- Lấy ra mã định danh khách sạn
SELECT 
    hotel_id, 
-- Sử dụng hàm tổng hợp MIN để tìm giá thấp nhất trong tất cả các phòng thuộc khách sạn đó
    MIN(price_per_night) AS min_price
-- Truy xuất từ bảng Rooms
FROM Rooms
-- Gom nhóm theo từng khách sạn riêng biệt để thực hiện phép tính MIN
GROUP BY hotel_id;

-- Ghi chú: Để giải quyết bài toán hiển thị nhãn "Giá chỉ từ: X VNĐ", chúng ta chỉ cần 
-- hai thông tin này là đủ. Việc loại bỏ room_name giúp câu lệnh tuân thủ chế độ Strict Mode 
-- của MySQL 8.0 và đảm bảo kết quả trả về chính xác 100%.