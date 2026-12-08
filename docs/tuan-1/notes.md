## TASK 1. TÌM HIỂU ĐỀ TÀI VÀ CÁC DỊCH VỤ EC2, ECR, ECS/Lambda, S3, IAM

### 1.1. Tóm tắt đề tài

**Mục tiêu:** dựng một máy EC2 làm *self-hosted runner* cho GitHub Actions, dùng `LabInstanceProfile` thay cho access key, để build, test và deploy lên AWS.

**Sản phẩm:**
1. EC2 runner đã đăng ký với repo GitHub.
2. Workflow: build → test → push ECR → cập nhật ECS/Lambda.
3. Secrets không chứa access key.
4. Báo cáo bảo mật runner.
5. Kèm: ảnh console/CLI (thấy Account ID, Region, thời gian), source/IaC trên Git, sơ đồ kiến trúc, video demo ≤ 10 phút.

**Ràng buộc kỹ thuật (Learner Lab):**

| Hạng mục | Giới hạn |
|---|---|
| Region | us-east-1 hoặc us-west-2 |
| IAM | Chỉ dùng LabRole/LabInstanceProfile, không tạo user/role, không tạo OIDC |
| EC2 | nano đến large, tối đa 9 instance, tối đa 32 vCPU chạy cùng lúc mỗi region |
| EBS | Tối đa 100 GB (gp2/gp3) |
| Tag | Bắt buộc Project/Owner |
| Khác | Stop/xóa tài nguyên sau mỗi buổi, báo cáo chi phí cuối kỳ |

**Kế hoạch 4 tuần:**

| Tuần | Nội dung |
|---|---|
| 1 | Tìm hiểu dịch vụ, thiết kế kiến trúc, vẽ sơ đồ, dựng nền tảng (VPC, IAM, S3), gắn tag |
| 2 | Triển khai chức năng cốt lõi trên AWS, test từng thành phần |
| 3 | Tích hợp, bảo mật, giám sát (CloudWatch), IaC |
| 4 | Test tổng thể, tối ưu chi phí, dọn tài nguyên, báo cáo và demo |

---

### 1.2. Amazon EC2

**EC2** là dịch vụ máy ảo của AWS.

| Khái niệm | Ý nghĩa |
|---|---|
| AMI | Image hệ điều hành dùng để tạo máy. Dùng Amazon Linux 2023 hoặc Ubuntu 22.04/24.04 |
| Instance type | Cấu hình CPU/RAM. Ví dụ `t3.small` (2 vCPU, 2 GB), `t3.medium` (2 vCPU, 4 GB) |
| EBS | Ổ đĩa gắn vào máy ảo EC2. |
| Security Group | Tường lửa ảo, có trạng thái (stateful). Mặc định chặn mọi inbound, cho phép mọi outbound |
| Key pair | Cặp khóa SSH. Có thể bỏ nếu dùng SSM Session Manager |
| User data | Script chạy một lần khi máy khởi động lần đầu |
| Instance profile | Gói IAM role gắn vào EC2 |

---

### 1.3. Amazon ECR (Elastic Container Registry)

**ECR** là nơi lưu Docker image riêng (private registry) trên AWS.

| Khái niệm | Ý nghĩa |
|---|---|
| Registry | Mỗi tài khoản/region có một: `<account-id>.dkr.ecr.<region>.amazonaws.com` |
| Repository | Nơi chứa các phiên bản của một image, ví dụ `cicd-app` |
| Image tag | Nhãn phiên bản. Nên dùng commit SHA thay vì chỉ `latest` để truy vết được |
| Scan on push | Quét lỗ hổng tự động khi push |
| Lifecycle policy | Tự xóa image cũ (ví dụ giữ 10 image mới nhất) để tiết kiệm dung lượng |
| Tag immutability | Cấm ghi đè tag đã có |

---

### 1.4. Amazon ECS và AWS Lambda

#### ECS (Elastic Container Service)

| Khái niệm | Ý nghĩa |
|---|---|
| Cluster | Nhóm logic chứa các service/task |
| Task definition | "Công thức" chạy container: image, CPU/RAM, port, biến môi trường, log |
| Task | Một lần chạy thực tế của task definition |
| Service | Giữ số task mong muốn luôn chạy, hỗ trợ rolling update |
| Fargate | Chạy container không cần quản lý máy chủ (tính tiền theo vCPU/RAM/giờ) |
| Task execution role | Role để ECS kéo image từ ECR và ghi log CloudWatch. Trong Learner Lab dùng `LabRole` |

#### Lambda (container image)

| Khái niệm | Ý nghĩa |
|---|---|
| Function | Đơn vị code chạy theo sự kiện, tính tiền theo lần gọi và thời gian chạy |
| Container image | Lambda hỗ trợ deploy bằng image từ ECR (image phải ở cùng region) |
| Execution role | Role Lambda dùng khi chạy. |

---

### 1.5. Amazon S3

**S3** là lưu trữ đối tượng (object storage). Trong dự án dùng để lưu artifact build, log, file cache.

| Khái niệm | Ý nghĩa |
|---|---|
| Bucket | Thùng chứa, tên phải duy nhất toàn cầu (ví dụ `cicd-artifacts-<mssv>`) |
| Object / key | File và đường dẫn của nó trong bucket |
| Block Public Access | Chặn truy cập công khai. Luôn bật |
| Default encryption | Mã hóa phía server (SSE-S3) cho mọi object mới |
| Versioning | Giữ nhiều phiên bản của một object |
| Lifecycle rule | Tự xóa/chuyển object cũ theo thời gian |

---

### 1.6. IAM

**IAM** quản lý "ai được làm gì" trên AWS.

| Khái niệm | Ý nghĩa |
|---|---|
| User | Danh tính con người/ứng dụng, có thể có access key dài hạn |
| Role | Danh tính được "mượn" tạm thời, cấp credential ngắn hạn |
| Policy | Văn bản JSON liệt kê quyền cho phép/từ chối |
| Trust policy | Quy định ai được phép assume role đó |
| Instance profile | Vỏ bọc để gắn một role vào EC2 |

---

## TASK 2. TÌM HIỂU CI/CD, GITHUB ACTIONS SELF-HOSTED RUNNER, INSTANCE PROFILE

### 2.1. CI/CD
**CI/CD** là quá trình tự động hóa việc build, test và deploy code lên môi trường thật mà không cần lập trình viên phải thực hiện thủ công.

---

### 2.2. GitHub Actions và runner

- **Workflow**: file YAML trong `.github/workflows/`, chạy khi có sự kiện (push, pull_request, ...).
- **Job**: nhóm các bước (step) chạy trên một runner.
- **Runner**: là một máy (vật lý, máy ảo hoặc container) dùng để thực thi các job (build, test, deploy, …) trong workflow CI/CD khi có một sự kiện trên github được kích hoạt (push, pull, request,…).
  - **GitHub-hosted runner**: máy ảo do GitHub quản lý, sạch mới mỗi job.
  - **Self-hosted runner**: máy do mình quản lý (ở đây là EC2).

**So sánh:**

| Tiêu chí | GitHub-hosted | Self-hosted (EC2) |
|---|---|---|
| Quản lý máy | GitHub | Mình tự lo (cập nhật, vá lỗi, dọn dẹp) |
| Môi trường | Sạch mỗi job | Giữ trạng thái giữa các job |
| Truy cập tài nguyên AWS | Cần credential/OIDC | Dùng thẳng instance profile |
| Chi phí | Có hạn mức miễn phí, sau đó tính phút | Trả tiền EC2 |
| Tùy biến cấu hình/cache | Hạn chế | Tự do |
| Rủi ro bảo mật | Thấp | Cao hơn |


### 2.2. Instance profile và IMDS

#### Khái niệm

- **Instance profile** là thứ gắn role vào EC2.
- **IMDS (Instance Metadata Service)** là dịch vụ cục bộ tại địa chỉ `169.254.169.254` (chỉ truy cập được từ bên trong máy EC2). Nó cung cấp thông tin về máy và credential tạm thời của role gắn vào máy.

#### Luồng hoạt động

```
EC2 (có LabInstanceProfile)
   │  1. AWS CLI/SDK cần credential
   ▼
IMDS 169.254.169.254
   │  2. trả credential tạm thời của LabRole (tự xoay vòng trước khi hết hạn)
   ▼
AWS CLI/SDK ký request ──► ECR / ECS / S3 ...
```