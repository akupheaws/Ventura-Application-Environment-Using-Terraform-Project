# DB subnet group must span two AZs (for HA readiness and/or Multi-AZ use)
resource "aws_db_subnet_group" "db" {
  name       = "${local.name_prefix}-db-subnets"
  subnet_ids = [aws_subnet.db_a.id, aws_subnet.db_b.id]
  tags       = local.tags
}

resource "aws_db_parameter_group" "mysql" {
  name   = "${local.name_prefix}-mysql-pg"
  family = "mysql8.0"
  tags   = local.tags
}

# Instance stays single-AZ unless we set multi_az = true
resource "aws_db_instance" "mysql" {
  identifier        = "${local.name_prefix}-mysql"
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.m5d.large"
  allocated_storage = 500
  storage_type      = "gp3"

  username = var.db_username
  password = data.aws_ssm_parameter.rds-password-parameter-data.type

  multi_az               = false
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.db.id]

  db_subnet_group_name = aws_db_subnet_group.db.name
  parameter_group_name = aws_db_parameter_group.mysql.name

  backup_retention_period = 7
  skip_final_snapshot     = true

  tags = local.tags
}
