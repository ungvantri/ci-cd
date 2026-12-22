## 1. Nhật ký theo ngày

| Ngày | Công việc | Số giờ | Minh chứng |
|---|---|---|---|
| 5/12/2026 | 1. Đọc đề, tìm hiểu EC2, ECR, ECS/Lambda, S3, IAM LabRole | 2 | `docs/tuan-1/notes.md` |
| 6/12/2026 | 2. Tìm hiểu GitHub Actions self-hosted runner, cơ chế instance profile/IMDS | 1.5 | `docs/tuan-1/notes.md` |
| 6/12/2026 | 3. Thiết kế kiến trúc, chốt quy ước đặt tên và tag | 1.5 | `docs/tuan-1/design.md` |
| 7/12/2026 | 4. Vẽ sơ đồ kiến trúc trên draw.io | 1.5 | `docs/tuan-1/architecture.png` |
| 7/12/2026 | 5. Tạo repo GitHub, cấu trúc thư mục, `.gitignore` | 0.5 | Commit đầu tiên |
| 8/12/2026 | 6. Tạo VPC, subnet, Internet Gateway, route table | 1.5 | `docs/tuan-1/evidence/` |
| 9/12/2026 | 7. Tạo Security Group, S3 bucket, ECR repository, gắn tag | 1.5 | `docs/tuan-1/evidence/` |

## 2. Kết quả đạt được

- Hiểu vai trò các dịch vụ EC2, ECR, ECS/Lambda, S3, IAM
- Hoàn thành sơ đồ kiến trúc
- Tạo VPC, subnet, Internet Gateway, route table
- Tạo Security Group cho runner, ecs
- Xác nhận LabRole/LabInstanceProfile dùng được
- Tạo S3 bucket (chặn public, mã hóa)
- Tạo ECR repository (scan on push)
- Gắn tag Project/Owner cho toàn bộ tài nguyên
- Đẩy tài liệu và sơ đồ lên GitHub

## 3. Kế hoạch tuần 2

1. Tạo EC2 runner với LabInstanceProfile, cài GitHub Actions runner
2. Đăng ký runner với repo, chạy workflow thử
3. Viết workflow build → test → push ECR
4. Triển khai ECS/Lambda và bước deploy

## 4. Link Github

https://github.com/ungvantri/ci-cd
