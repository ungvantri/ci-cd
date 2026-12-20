data "aws_caller_identity" "current" {}

locals {
  account_id   = data.aws_caller_identity.current.account_id
  lab_role_arn = "arn:aws:iam::${local.account_id}:role/LabRole"
  image        = "${local.account_id}.dkr.ecr.${var.region}.amazonaws.com/${var.name_prefix}-ecr-app:${var.image_tag}"
}

data "aws_subnets" "public" {
  filter {
    name   = "tag:Name"
    values = ["${var.name_prefix}-subnet-public-*"]
  }
}

data "aws_security_group" "ecs_app" {
  name = "${var.name_prefix}-sg-ecs-app"
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.name_prefix}/ecs/app"
  retention_in_days = var.log_retention_days
}

resource "aws_ecs_cluster" "main" {
  name = "${var.name_prefix}-ecs-cluster"
}

resource "aws_ecs_task_definition" "app" {
  family                   = "${var.name_prefix}-ecs-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = local.lab_role_arn
  task_role_arn            = local.lab_role_arn

  container_definitions = jsonencode([
    {
      name         = "app"
      image        = local.image
      essential    = true
      portMappings = [{ containerPort = var.app_port, protocol = "tcp" }]
      environment  = [{ name = "JAVA_TOOL_OPTIONS", value = "-XX:MaxRAMPercentage=75" }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "app"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "app" {
  name            = "${var.name_prefix}-ecs-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.public.ids
    security_groups  = [data.aws_security_group.ecs_app.id]
    assign_public_ip = true
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  lifecycle {
    ignore_changes = [task_definition]
  }
}