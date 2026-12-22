## 1. Nhật ký theo ngày

| Ngày | Công việc | Số giờ | Minh chứng |
|---|---|---|---|
| [20/12/2026] | 1. Cài Terraform, dùng terraform viết cấu hình hạ tầng cho ECS Fargate, CloudWatch log group | 2 | `infra/app` |
| [21/12/2026] | 2. Hoàn thiện workflow CD deploy lên ECS, chạy thử CI → CD, dọn workspace | 2 | `.github\workflows\ci.yml`, `.github\workflows\cd.yml`|
| [22/12/2026] | 3. Giám sát: xem log ECS trên CloudWatch Logs | 0.5 | `docs/tuan-3/evidence/` |
| [22/12/2026] | 4. Bảo mật runner: hạn chế workflow từ fork | 0.5 | `docs/tuan-3/evidence/` |
| [22/12/2026] | 5. Viết báo cáo bảo mật | 1 | `docs/tuan-3/security-report.md` |
| [21/12/2026] | 6. Dùng terraform viết cấu hình hạ tầng cho VPC, SG, ECR, S3, EC2 | 2 | `infra/base/` |

## 2. Kết quả đạt được

- ECS Fargate (cluster, task definition, service) được tạo bằng Terraform và chạy ổn định
- Workflow CD tự deploy image mới lên ECS sau khi CI thành công, không dùng access key
- Log của ứng dụng được gửi lên CloudWatch Logs (`/cicd/ecs/app`)
- Runner được hardening: hạn chế workflow từ fork, dọn Docker sau mỗi job
- Hoàn thành báo cáo bảo mật runner
- Hạ tầng nền được mã hóa thành Terraform, có thể dựng lại sau khi Learner Lab reset

## 3. Kế hoạch tuần 4

1. Test tổng thể toàn bộ pipeline
2. Lưu artifact (báo cáo test) lên S3 trong pipeline
2. Tối ưu chi phí, báo cáo chi phí cuối kỳ
3. Dọn dẹp tài nguyên (`terraform destroy`, xóa image ECR, bucket S3)
4. Hoàn thiện báo cáo cuối kỳ, quay video demo (tối đa 10 phút)

## 4. Link Github

https://github.com/ungvantri/ci-cd

