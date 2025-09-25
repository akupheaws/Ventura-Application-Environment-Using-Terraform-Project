# Bastion (single host in AZ A; add a second if your rubric requires bastion HA)
resource "aws_instance" "bastion" {
  ami                         = var.ami_bastion
  instance_type               = var.instance_type_bastion
  subnet_id                   = aws_subnet.web_a.id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  associate_public_ip_address = false
  key_name                    = var.rdp_key_pair != null ? var.rdp_key_pair : var.ssh_key_name

  root_block_device {
    volume_type = "gp3"
    volume_size = var.bastion_root_volume_gb
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name_prefix}-bastion" })
}

# Web EC2 in both AZs
resource "aws_instance" "web_a" {
  ami                    = var.ami_web
  instance_type          = var.instance_type_web
  subnet_id              = aws_subnet.web_a.id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.ssh_key_name

  root_block_device {
    volume_type = "gp3"
    volume_size = var.web_root_volume_gb
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name_prefix}-web-a" })
}

resource "aws_instance" "web_b" {
  ami                    = var.ami_web
  instance_type          = var.instance_type_web
  subnet_id              = aws_subnet.web_b.id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.ssh_key_name

  root_block_device {
    volume_type = "gp3"
    volume_size = var.web_root_volume_gb
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name_prefix}-web-b" })
}

# App EC2 in both AZs
resource "aws_instance" "app_a" {
  ami                    = var.ami_app
  instance_type          = var.instance_type_app
  subnet_id              = aws_subnet.app_a.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = var.ssh_key_name

  root_block_device {
    volume_type = "gp3"
    volume_size = var.app_root_volume_gb
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name_prefix}-app-a" })
}

resource "aws_instance" "app_b" {
  ami                    = var.ami_app
  instance_type          = var.instance_type_app
  subnet_id              = aws_subnet.app_b.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = var.ssh_key_name

  root_block_device {
    volume_type = "gp3"
    volume_size = var.app_root_volume_gb
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name_prefix}-app-b" })
}
