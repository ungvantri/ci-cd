# TASK 3. THIẾT KẾ KIẾN TRÚC : CI/CD VỚI GITHUB ACTIONS SEFT-HOSTED RUNNER TRÊN EC2

---

## 1. Kiến trúc tổng thể

### 1.1. Sơ đồ

```mermaid
flowchart LR
    Dev([Lập trình viên]) -->|git push| GH[GitHub Repo<br/>GitHub Actions]

    subgraph AWS["AWS Account – us-east-1"]
        subgraph VPC["VPC cicd-vpc 10.0.0.0/16"]
            IGW[Internet Gateway]
            subgraph SubA["cicd-subnet-public-a 10.0.1.0/24 (AZ a)"]
                RUN["EC2 Runner<br/>cicd-ec2-runner<br/>t3.small + LabInstanceProfile"]
            end
            subgraph SubB["cicd-subnet-public-b 10.0.2.0/24 (AZ b)"]
                TASK["ECS Fargate Task<br/>cicd-ecs-service"]
            end
        end
        ECR[(ECR<br/>cicd-ecr-app)]
        S3[(S3<br/>cicd-artifacts-MSSV)]
        CW[CloudWatch Logs<br/>/cicd/ecs/app]
        IMDS{{IMDS 169.254.169.254<br/>credential tạm thời LabRole}}
    end

    RUN -- "HTTPS 443 outbound: nhận job" --> GH
    RUN -. "lấy credential" .-> IMDS
    RUN -->|push image| ECR
    RUN -->|upload artifact| S3
    RUN -->|ecs update-service| TASK
    TASK -->|pull image| ECR
    TASK -->|log| CW
    IGW --- VPC
```

### 1.2. Luồng hoạt động từng bước

| # | Bước | Chi tiết |
|---|---|---|
| 1 | Push code | Lập trình viên push lên branch `main` |
| 2 | Kích hoạt | GitHub Actions tạo job, gán cho runner có label `aws-ec2` |
| 3 | Nhận job | Runner (đã kết nối ra GitHub qua HTTPS) nhận job |
| 4 | Build + test | Runner build Docker image, chạy unit test |
| 5 | Lấy credential | AWS CLI lấy credential tạm thời của LabRole qua IMDSv2 |
| 6 | Push image | Đăng nhập ECR, đẩy image tag `<commit-sha>` |
| 7 | Lưu artifact | Upload báo cáo test/log lên S3 |
| 8 | Deploy | Đăng ký task definition mới, cập nhật ECS service |
| 9 | Xác minh | Chờ service ổn định, kiểm tra health, ghi kết quả |

### 1.3. Thành phần và vai trò

| Thành phần | Vai trò |
|---|---|
| GitHub repo + Actions | Lưu code, điều phối workflow |
| EC2 runner | Thực thi job CI/CD | 
| ECR | Lưu Docker image |
| ECS Fargate | Chạy ứng dụng |
| S3 | Lưu artifact, log build |
| CloudWatch Logs | Log của ECS task và runner |
| LabInstanceProfile/LabRole | Cấp quyền cho runner và ECS |

---

## 2. Cấu hình EC2 runner

| Thuộc tính | Giá trị |
|---|---|
| AMI | Amazon Linux 2023 (x86_64) |
| Instance type | `t3.small` (2 vCPU, 2 GB) |
| EBS | 20 GB gp3 |
| Instance profile | `LabInstanceProfile` |
| IMDS | `HttpTokens=required` (IMDSv2), hop limit 1 |
| Địa chỉ IP | IP public tự gán (không Elastic IP) |
| Cài đặt | Docker, git, jq, GitHub runner (dịch vụ systemd) |
| Label runner | `self-hosted, linux, x64, aws-ec2` |

---

## 3. Thiết kế mạng

### 3.1. VPC và subnet

| Tài nguyên | Tên | Giá trị |
|---|---|---|
| VPC | `cicd-vpc` | CIDR `10.0.0.0/16`, bật DNS hostnames và DNS resolution |
| Subnet public A | `cicd-subnet-public-a` | `10.0.1.0/24`, AZ `us-east-1a`, tự gán IP public |
| Subnet public B | `cicd-subnet-public-b` | `10.0.2.0/24`, AZ `us-east-1b`, tự gán IP public |
| Internet Gateway | `cicd-igw` | Gắn vào `cicd-vpc` |
| Route table | `cicd-rt-public` | `0.0.0.0/0` → `cicd-igw`; gắn với 2 subnet |

### 3.2. Security Group

**`cicd-sg-runner`** (gắn với EC2 runner)

| Hướng | Giao thức/Cổng | Nguồn/Đích |
|---|---|---|
| Inbound | (không có) | |
| Outbound | TCP 443 | `0.0.0.0/0` |
| Outbound | TCP 80 | `0.0.0.0/0` |

**`cicd-sg-ecs-app`** (gắn với ECS task)

| Hướng | Giao thức/Cổng | Nguồn/Đích |
|---|---|---|
| Inbound | TCP `<cổng ứng dụng>` (ví dụ 8080) | `<IP-của-tôi>/32` |
| Outbound | TCP 443 | `0.0.0.0/0` |

### 3.3. IAM

| Mục | Giá trị |
|---|---|
| EC2 runner | `LabInstanceProfile` (chứa `LabRole`) |
| ECS task execution role | `LabRole` |
| ECS task role | `LabRole` |
| IAM user/access key | Không tạo, không dùng |

---

## 4. Quy ước đặt tên và tag

### 4.1. Quy tắc chung

```
cicd-<loại-tài-nguyên>-<mô-tả>[-<hậu-tố>]
```

- Chữ thường, ngăn cách bằng dấu gạch ngang `-`, không dấu, không khoảng trắng.
- Tiền tố `cicd` cho mọi tài nguyên của dự án.
- Dùng hậu tố `a`, `b` cho AZ; `01`, `02` cho nhiều bản thể.
- Các tài nguyên bắt buộc tên duy nhất toàn cầu (S3) thêm MSSV.

### 4.2. Bảng tên tài nguyên

| Loại | Tên |
|---|---|
| VPC | `cicd-vpc` |
| Subnet | `cicd-subnet-public-a`, `cicd-subnet-public-b` |
| Internet Gateway | `cicd-igw` |
| Route table | `cicd-rt-public` |
| Security Group | `cicd-sg-runner`, `cicd-sg-ecs-app` |
| EC2 runner | `cicd-ec2-runner-01` |
| EBS volume | `cicd-ebs-runner-01` |
| ECR repository | `cicd-ecr-app` |
| S3 bucket | `cicd-artifacts-<mssv>` |
| ECS cluster | `cicd-ecs-cluster` |
| ECS task definition | `cicd-ecs-task` |
| ECS service | `cicd-ecs-service` |
| CloudWatch log group | `/cicd/ecs/app`, `/cicd/runner` |

### 4.3. Tag bắt buộc

Gắn trên **mọi tài nguyên hỗ trợ tag**:

| Key | Value |
|---|---|
| `Project` | `cicd-selfhosted-runner` |
| `Owner` | `[mssv-hoặc-họ-tên]` |
| `Environment` | `lab` | Phân biệt môi trường |
| `Phase` | `phase1` |
| `ManagedBy` | `terraform` hoặc `manual` |

---

## 5. Cấu trúc repo

```
.
├── .github/
│   └── workflows/
│       └── ci-cd.yml          # workflow build → test → push ECR → deploy
├── app/                       # ứng dụng mẫu + Dockerfile + test
├── infra/                     # Terraform (vpc.tf, sg.tf, ec2.tf, ecr.tf, s3.tf, ecs.tf, variables.tf)
├── docs/
│   ├── notes.md               # ghi chú tìm hiểu
│   ├── design.md              # thiết kế kiến trúc
│   ├── architecture.png       # sơ đồ vẽ draw.io
│   └── evidence/              # ảnh chụp console/CLI
├── worklog/                   # báo cáo tiến độ hàng tuần
├── .gitignore                
└── README.md
```

---

## 6. Thiết kế bảo mật

| Rủi ro | Biện pháp trong thiết kế |
|---|---|
| Lộ credential | Không lưu key; dùng instance profile; không commit `.pem`, `.tfstate`, `.tfvars` |
| Đánh cắp credential qua IMDS | Bắt buộc IMDSv2; giữ hop limit 1 |
| Code độc hại chạy trên runner | Repo private; bật yêu cầu phê duyệt workflow cho contributor ngoài; không chạy workflow từ fork |
| Mở cổng quản trị | Runner không có inbound; quản trị qua SSM |
| S3 bị lộ | Block Public Access, mã hóa mặc định |
| Image có lỗ hổng | Bật scan on push ở ECR |

---

## 7. Ước tính chi phí

| Tài nguyên | Đơn giá tham khảo (us-east-1) | Giả định sử dụng | Ước tính |
|---|---|---|---|
| EC2 `t3.small` | ~0,021 USD/giờ | 40 giờ/tuần | ~0,8 USD/tuần |
| EBS 20 GB gp3 | ~0,08 USD/GB/tháng | Giữ cả tháng | ~1,6 USD/tháng |
| IP public IPv4 | ~0,005 USD/giờ/IP | Chạy cùng EC2 | ~0,2 USD/tuần |
| ECS Fargate (0,25 vCPU, 0,5 GB) | ~0,012 USD/giờ | 20 giờ/tuần | ~0,25 USD/tuần |
| ECR | ~0,10 USD/GB/tháng | < 1 GB | < 0,1 USD |
| S3 | ~0,023 USD/GB/tháng | < 1 GB | < 0,1 USD |

