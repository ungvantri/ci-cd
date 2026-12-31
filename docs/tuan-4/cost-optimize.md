# Tối ưu hóa chi phí

| Biện pháp | Tác dụng |
|---|---|
| Không dùng NAT Gateway | Tránh phí cố định theo giờ và theo dữ liệu |
| t3.small và EBS 20 GB | Cấu hình nhỏ nhất đủ build Docker |
| Stop EC2 cuối mỗi buổi | Không tính giờ chạy và IPv4 khi không dùng |
| Fargate 0,5 vCPU và 1 GB | Đã cân nhắc 0,25 vCPU và 0,5 GB nhưng không dùng vì Spring Boot dễ thiếu bộ nhớ |
| Giữ log CloudWatch 7 ngày | Giới hạn dung lượng log |
| Cache layer của Docker và dọn image rác | Rút ngắn thời gian build và giữ ổ đĩa gọn |
| Dựng bằng Terraform và terraform destroy | Xóa gọn, không sót tài nguyên tính phí |

