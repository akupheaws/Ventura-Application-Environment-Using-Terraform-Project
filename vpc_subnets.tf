# VPC
resource "aws_vpc" "this" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.tags, { Name = "${local.name_prefix}-vpc" })
}

# Subnets (two AZs per tier)

# Web tier subnets
resource "aws_subnet" "web_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.20.5.0/26"
  availability_zone = var.azs[0]

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-web-a"
    Tier = "private"
  })
}

resource "aws_subnet" "web_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.20.6.0/26"
  availability_zone = var.azs[1]

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-web-b"
    Tier = "private"
  })
}

# App tier subnets
resource "aws_subnet" "app_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.20.10.0/26"
  availability_zone = var.azs[0]

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-app-a"
    Tier = "private"
  })
}

resource "aws_subnet" "app_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.20.11.0/26"
  availability_zone = var.azs[1]

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-app-b"
    Tier = "private"
  })
}

# DB tier subnets
resource "aws_subnet" "db_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.20.15.0/27"
  availability_zone = var.azs[0]

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-db-a"
    Tier = "private"
  })
}

resource "aws_subnet" "db_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.20.15.32/27"
  availability_zone = var.azs[1]

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-db-b"
    Tier = "private"
  })
}

# Route tables (private, one per AZ)
resource "aws_route_table" "private_a" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, { Name = "${local.name_prefix}-rt-a" })
}

resource "aws_route_table" "private_b" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, { Name = "${local.name_prefix}-rt-b" })
}

# Associations (expanded blocks)
# AZ A
resource "aws_route_table_association" "a_web_a" {
  subnet_id      = aws_subnet.web_a.id
  route_table_id = aws_route_table.private_a.id
}

resource "aws_route_table_association" "a_app_a" {
  subnet_id      = aws_subnet.app_a.id
  route_table_id = aws_route_table.private_a.id
}

resource "aws_route_table_association" "a_db_a" {
  subnet_id      = aws_subnet.db_a.id
  route_table_id = aws_route_table.private_a.id
}

# AZ B
resource "aws_route_table_association" "a_web_b" {
  subnet_id      = aws_subnet.web_b.id
  route_table_id = aws_route_table.private_b.id
}

resource "aws_route_table_association" "a_app_b" {
  subnet_id      = aws_subnet.app_b.id
  route_table_id = aws_route_table.private_b.id
}

resource "aws_route_table_association" "a_db_b" {
  subnet_id      = aws_subnet.db_b.id
  route_table_id = aws_route_table.private_b.id
}
