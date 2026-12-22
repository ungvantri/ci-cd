# Báo cáo bảo mật self-hosted runner

## 1. Phạm vi và mô hình hệ thống

Runner là một EC2 `t3.small` trong subnet public, không có rule inbound, chủ động kết nối ra GitHub qua HTTPS 443 để nhận job. Job chạy build trong Docker, đẩy image lên ECR và cập nhật ECS bằng credential tạm thời của `LabRole` lấy qua IMDSv2. Không có access key nào lưu trong GitHub hay trên máy.

## 2. Tài sản cần bảo vệ

| Tài sản | Vì sao quan trọng |
|---|---|
| Credential tạm thời của `LabRole` (qua IMDS) | Cho phép thao tác ECR, ECS, S3, CloudWatch trong tài khoản |
| Máy runner (EC2) | Thực thi code trong workflow |
| Mã nguồn và image trên ECR | Sản phẩm của pipeline |
| Budget Learner Lab | Bị tiêu hao nếu bị lạm dụng |

## 3. Mối đe dọa và biện pháp

| # | Mối đe dọa | Biện pháp đã áp dụng |
|---|---|---|
| 1 | Người lạ chạy workflow độc hại qua pull request từ fork | Workflow chỉ chạy khi `push` vào `main`, không dùng `pull_request`. Bật yêu cầu phê duyệt workflow từ contributor bên ngoài. |
| 2 | Đánh cắp credential qua IMDS | Bắt buộc IMDSv2, hop limit = 1 |
| 3 | Code trong container lấy credential của máy | Build và test chạy trong container, hop limit 1 chặn container gọi IMDS |
| 4 | Tấn công qua cổng quản trị | Security Group không có inbound, quản trị bằng SSM Session Manager |
| 5 | Chiếm quyền máy qua tài khoản chạy runner | Runner chạy bằng user `runner` riêng, không có sudo |
| 6 | Dữ liệu và credential còn sót sau job | `docker logout`, `docker image prune`, xóa file tạm sau mỗi job |
| 7 | Dùng action của bên thứ ba bị lợi dụng | Chỉ cho phép action của GitHub (`actions/checkout`), build và login bằng lệnh CLI |
| 8 | Image có lỗ hổng | Bật Scan on push của ECR, ghi nhận kết quả |

## 4. Rủi ro còn lại

| Rủi ro | Hướng giảm thiểu |
|---|---|
| `LabRole` quá rộng | Chấp nhận do ràng buộc. Giảm thiểu bằng kiểm soát người được chạy workflow |
| User `runner` thuộc nhóm `docker` | Dùng Docker rootless hoặc Podman |
| Subnet public, có IP public | Không có inbound; chấp nhận rủi ro bề mặt IP public |
| Runner giữ trạng thái giữa các job | Dọn sau mỗi job |
| Ai có quyền ghi vào repo đều chạy được code trên runner | Chỉ mời người cần thiết |

