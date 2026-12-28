# Chi phí và dọn tài nguyên ngày 28/12/2026

Bùi Sĩ Khang · MSSV 24110238 · AWS Academy Learner Lab · 967702631932 · us-east-1

## Chi phí ước tính 3,04 USD

Ảnh chụp lúc 17:21:39 giờ Việt Nam ngày 28/12. Hai truy vấn Cost Explorer trong ảnh đều dùng UnblendedCost của toàn tài khoản. **Cả hai chưa loại Credit và Refund**. Chưa xác định hai khoản này có phát sinh hay không.

| Truy vấn | Kỳ tính theo UTC | Kết quả |
|---|---|---|
| Script chi phí theo dịch vụ | 01/12 đến hết 27/12, End 28/12 | 3,04 USD sau làm tròn |
| Đối chiếu tổng tài khoản | 01/12 đến hết 28/12, End 29/12 | 3,0389309436 USD, Estimated = True |

Ngày End không được tính vào kỳ. Ngày 28/12 chưa kết thúc khi lấy dữ liệu. Đây là số tạm tính tại thời điểm chụp.

![k_t4_chiphi_28-12.jpg](https://github.com/user-attachments/assets/60fdec27-8167-4565-84cd-70a1db05085b)

## Dọn tài nguyên ngày 28/12/2026

[Kiểm kê trước dọn](diem-26-12.md) · [Video và báo cáo](../../../reports/week4/khang-967702631932/README.md)

Chạy `don` từ 17:27:41, sau đó chạy `ds sau` lúc 17:31:42 giờ Việt Nam. Danh sách theo tag vẫn trả về một số ID cũ. Tag Editor bị giới hạn quyền trong Learner Lab nên nhóm kiểm tra thêm trực tiếp qua API từng dịch vụ.

![k_t4_don_sau.jpg](https://github.com/user-attachments/assets/01086b19-de72-4898-850b-a838afc86d0f)

### Xác minh lúc 17:32:31 giờ Việt Nam

EC2 cspm-target ở trạng thái terminated. Danh sách EBS, Flow Logs và nhóm bảo mật cspm-* đều trống. Stack cspm-foundation đã xóa. Hai bucket còn lại là prowler-reports-967702631932 và config-bucket-967702631932. AWS Config vẫn ghi nhận cấu hình và Security Hub còn bật khi chụp.

![k_t4_canh9_28-12.jpg](https://github.com/user-attachments/assets/9fe95ae2-5f6b-4a36-a24e-21a6b1662833)
