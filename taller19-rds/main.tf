terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.69.0"
    }
  }
}
provider "aws" {
  region = "us-east-1"
}
# ==========================================
# SECURITY GROUP
# ==========================================
resource "aws_security_group" "mi-sg-rds" {
  name        = "mi-security-group-rds"
  description = "Security Group PostgreSQL"
  vpc_id      = "vpc-06322f1e2071b9ac9"
  tags = {
    Name = "SG-RDS"
  }
}
# Permitir conexiones PostgreSQL desde la VPC
resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  security_group_id = aws_security_group.mi-sg-rds.id
  cidr_ipv4         = "172.31.0.0/16"
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}
# ==========================================
# DB SUBNET GROUP
# ==========================================
resource "aws_db_subnet_group" "mi-subnet-group" {
  name = "mi-subnet-group-rds"
  subnet_ids = ["subnet-0e07fa3ce6c03de38",
    "subnet-0407def69985a1b67",
    "subnet-052da6b58e4aed6d3",
    "subnet-0b03507c41eb917b3",
    "subnet-031082578941e0c1e",
    "subnet-0485454b9f2d22464"]
  tags = {
    Name = "Mi-Subnet-Group-RDS"
  }
}
# ==========================================
# RDS MULTI-AZ CLUSTER
# ==========================================
resource "aws_rds_cluster" "mi-cluster" {
  cluster_identifier        = "mi-cluster-postgresql"
  engine                    = "postgres"
  engine_version            = "16"
  db_cluster_instance_class = "db.c6gd.medium"
  # Almacenamiento
  allocated_storage = 100
  storage_type      = "io1"
  iops              = 1000
  # Base de datos
  database_name   = "midatabase"
  master_username = "postgres"
  master_password = "postgres"
  port            = 5432
  # Zonas de disponibilidad
  availability_zones = [
    "us-east-1b",
    "us-east-1d",
    "us-east-1f"
  ]
  # Configuracion de red
  db_subnet_group_name = aws_db_subnet_group.mi-subnet-group.name
  vpc_security_group_ids = [
    aws_security_group.mi-sg-rds.id
  ]
  publicly_accessible = false
  # Backups y seguridad
  backup_retention_period = 1
  storage_encrypted       = true
  # Facilitar la eliminacion en el taller
  skip_final_snapshot = true
  deletion_protection = false
  tags = {
    Name = "Mi-Cluster-PostgreSQL"
  }
}

resource "aws_db_cluster_snapshot" "mi-snapshot" {
  db_cluster_identifier          = aws_rds_cluster.mi-cluster.id
  db_cluster_snapshot_identifier = "mi-snapshot-22122026"
}