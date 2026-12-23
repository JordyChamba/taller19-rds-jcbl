provider "aws" {
  region = "us-east-1"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default_vpc" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ==========================================
# SECURITY GROUP
# ==========================================

resource "aws_security_group" "mi-sg-rds" {
  name        = "mi-security-group-rds"
  description = "Security Group PostgreSQL"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "SG-RDS"
  }
}

# Permitir conexiones PostgreSQL desde la VPC
resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  security_group_id = aws_security_group.mi-sg-rds.id
  cidr_ipv4         = data.aws_vpc.default.cidr_block
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

# ==========================================
# DB SUBNET GROUP
# ==========================================

resource "aws_db_subnet_group" "mi-subnet-group" {
  name       = "mi-subnet-group-rds"
  subnet_ids = data.aws_subnets.default_vpc.ids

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
  database_name   = "database1"
  master_username = "postgres"
  master_password = "jpchambac"
  port            = 5432

  db_subnet_group_name = aws_db_subnet_group.mi-subnet-group.name
  vpc_security_group_ids = [
    aws_security_group.mi-sg-rds.id
  ]

  publicly_accessible = false

  backup_retention_period = 1
  storage_encrypted       = true

  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "Mi-Cluster-PostgreSQL"
  }

}

 resource "aws_db_cluster_snapshot" "mi-backup-jc" {
    db_cluster_identifier = aws_rds_cluster.mi-cluster.id
    db_cluster_snapshot_identifier = "mi-cluster-snapshot-22122027"
  }