## 1. Nhật ký theo ngày

| Ngày | Công việc | Số giờ | Minh chứng |
|---|---|---|---|
| [12/12/2026] | 1. Cấu hình git identity (user.name, user.email) và kiểm tra lại commit | 0.5 | |
| [12/12/2026] | 2. Sửa đường dẫn trích dẫn trong báo cáo tuần 1 (`docs/evidence/` → `docs/tuan-1/evidence/`) | 0.5 | Commit `feat(week-2): update worklog week 1` |
| [13/12/2026] | 3. Tạo EC2 runner `cicd-ec2-runner-01` (LabInstanceProfile, IMDSv2, tag) | 0.5 | `docs/tuan-2/evidence/` |
| [13/12/2026] | 4. Cài và đăng ký GitHub Actions runner | 1 | `docs/tuan-2/evidence/` |
| [14/12/2026] | 5. Viết ứng dụng mẫu Spring Boot (Java 21, Maven), Dockerfile nhiều stage, unit test | 2 | `app/` |
| [15/12/2026] | 6. Viết workflow build → test → push ECR chạy trên self-hosted runner | 3 | `.github/workflows/ci.yml` |
| [16/12/2026] | 7. Chạy workflow, chụp minh chứng job chạy trên runner | 0.5 | `docs/tuan-2/evidence/` |

## 2. Kết quả đạt được

- EC2 runner được tạo với LabInstanceProfile, IMDSv2 bắt buộc, gắn tag Project/Owner
- Runner đăng ký với repo, trạng thái online (Idle), chạy dưới dạng dịch vụ systemd
- Workflow build → test → push ECR chạy thành công trên self-hosted runner (label `aws-ec2`)
- Image được push lên ECR với tag theo commit SHA
- Không lưu access key: runner dùng credential của instance profile qua IMDS
- Sửa đường dẫn minh chứng tuần 1 thành `docs/tuan-1/evidence/`
- Cấu hình git identity chuẩn

## 3. Kế hoạch tuần 3

1. Triển khai ECS Fargate và thêm bước deploy (cập nhật service) vào workflow
2. Giám sát: CloudWatch Logs cho ECS và runner
3. Bảo mật runner: IMDSv2, hạn chế workflow từ fork, dọn workspace, viết báo cáo bảo mật
4. Viết IaC (Terraform) để dựng lại toàn bộ hạ tầng

## 4. Link Github

https://github.com/ungvantri/ci-cd

