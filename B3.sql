-- 1. Bảo vệ quan điểm (Dưới góc độ Tech Lead):
/*
   - Cơ chế Short-circuit (Dừng sớm) của EXISTS: Khi quét dữ liệu, EXISTS chỉ quan tâm đến việc 
     "có tồn tại ít nhất một bản ghi thỏa mãn điều kiện hay không". Ngay khi tìm thấy dòng đầu tiên 
     khớp điều kiện, nó sẽ lập tức dừng quét và trả về TRUE mà không cần kiểm tra phần còn lại của bảng.
   
   - Tại sao Bạn B chiến thắng về hiệu năng trên 5 triệu users: 
     + NOT IN phải quét toàn bộ danh sách kết quả của Subquery và nạp vào bộ nhớ trước khi so sánh. 
       Nếu bảng Payments lớn, điều này cực kỳ tốn tài nguyên. Đặc biệt, nếu Subquery của NOT IN 
       có chứa giá trị NULL, toàn bộ truy vấn sẽ không trả về kết quả nào (lỗi logic phổ biến).
     + NOT EXISTS tận dụng cơ chế Short-circuit và Index hiệu quả hơn. Với 5 triệu users, 
       NOT EXISTS chỉ cần kiểm tra sự tồn tại, giúp tiết kiệm CPU và I/O hơn hẳn.
*/

-- 2. Thực thi: Truy vấn lấy danh sách Email bằng NOT EXISTS và Correlated Subquery

SELECT s.email
FROM Students AS s
WHERE NOT EXISTS (
    SELECT 1 
    FROM Payments AS p 
    WHERE p.student_id = s.student_id 
      AND p.payment_year = 2024
);

/* Giải thích: 
   - Truy vấn lồng tương quan (Correlated Subquery) giúp kiểm tra từng user (s.student_id) 
     có xuất hiện trong bảng thanh toán năm 2024 hay không.
   - Nếu không tìm thấy bất kỳ dòng nào (NOT EXISTS), Email của học viên đó sẽ được chọn.
*/