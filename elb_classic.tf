# Web Classic ELB across two web subnets, targets both web instances
resource "aws_elb" "web" {
  name            = "${local.name_prefix}-web-elb"
  internal        = true
  subnets         = [aws_subnet.web_a.id, aws_subnet.web_b.id]
  security_groups = [aws_security_group.elb_web.id]

  listener {
    lb_port           = 80
    lb_protocol       = "http"
    instance_port     = 80
    instance_protocol = "http"
  }

  health_check {
    target              = "HTTP:80/"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
    timeout             = 5
  }

  instances = [aws_instance.web_a.id, aws_instance.web_b.id]
  tags      = local.tags
}

# App Classic ELB across two app subnets, targets both app instances
resource "aws_elb" "app" {
  name            = "${local.name_prefix}-app-elb"
  internal        = true
  subnets         = [aws_subnet.app_a.id, aws_subnet.app_b.id]
  security_groups = [aws_security_group.elb_app.id]

  listener {
    lb_port           = 80
    lb_protocol       = "http"
    instance_port     = 8080
    instance_protocol = "http"
  }

  health_check {
    target              = "HTTP:8080/"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
    timeout             = 5
  }

  instances = [aws_instance.app_a.id, aws_instance.app_b.id]
  tags      = local.tags
}
