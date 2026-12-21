resource "aws_security_group" "runner" {
  name        = "${var.name_prefix}-sg-runner"
  description = "Self-hosted runner: no inbound, outbound 80/443"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name_prefix}-sg-runner" }
}

resource "aws_security_group" "ecs_app" {
  name        = "${var.name_prefix}-sg-ecs-app"
  description = "ECS app: inbound app port from my IP only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "App port from my IP"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    description = "HTTPS (ECR, CloudWatch)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name_prefix}-sg-ecs-app" }
}
