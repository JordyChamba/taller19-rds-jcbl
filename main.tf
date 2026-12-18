provider "aws" {
  region = "us-east-1"
}

# ==========================================
# SECURITY GROUP
# ==========================================

resource "aws_security_group" "mi-sg-rds" {
  name        = "mi-security-group-rds"
  description = "Security Group PostgreSQL"
  vpc_id      = "vpc-0b4e3ec247ede4cc9"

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
  subnet_ids = [
    "subnet-0093019b13f149188",
    "subnet-0e328935b6f3f51d7",
    "subnet-0a01f1d0884d60c66"
  ]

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
  database_name   = "database-1"
  master_username = "postgres"
  master_password = "jpchambac"
  port            = 5432

  # Configuracion de red (sin availability_zones para que RDS elija AZs validas)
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