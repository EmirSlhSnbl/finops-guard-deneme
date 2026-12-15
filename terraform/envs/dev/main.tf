terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project     = "deneme-repo"
      Owner       = "emir"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

variable "cpu" {
  type    = number
  default = 1024
}

variable "memory" {
  type    = number
  default = 4096
}

variable "desired_count" {
  type    = number
  default = 5
}

resource "aws_ecs_cluster" "demo" {
  name = "deneme-dev"
}

resource "aws_ecs_task_definition" "app" {
  family                   = "deneme-dev"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory

  container_definitions = jsonencode([
    {
      name                   = "app"
      image                  = "public.ecr.aws/docker/library/nginx:stable"
      essential              = true
      readonlyRootFilesystem = true
      portMappings           = [{ containerPort = 80, protocol = "tcp" }]
    }
  ])
}

resource "aws_ecs_service" "app" {
  name            = "deneme-dev"
  cluster         = aws_ecs_cluster.demo.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = ["subnet-00000000000000001", "subnet-00000000000000002"]
    assign_public_ip = false
  }
}
