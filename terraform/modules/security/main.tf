# Load balancer firewall
resource "aws_security_group" "alb" {
  name        = "${var.name}-alb-sg"
  description = "Allow HTTP to the load balancer"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-alb-sg" }
}

# App servers firewall
resource "aws_security_group" "app" {
  name        = "${var.name}-app-sg"
  description = "Allow traffic only from the load balancer"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-app-sg" }
}

# Internet -> ALB on port 80
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  for_each          = toset(var.allowed_http_cidrs)
  security_group_id = aws_security_group.alb.id
  description       = "HTTP from allowed networks"
  cidr_ipv4         = each.value
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# ALB -> app only (not "anywhere")
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "ALB to app servers"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"

  # LocalStack forgets the description of SG-to-SG rules, which looks like drift.
  lifecycle {
    ignore_changes = [description]
  }
}

# App accepts traffic only from the ALB
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "App port from ALB only"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"

  # LocalStack forgets the description of SG-to-SG rules, which looks like drift.
  lifecycle {
    ignore_changes = [description]
  }
}

# App can call out on HTTPS only (updates, APIs) through the NAT
resource "aws_vpc_security_group_egress_rule" "app_https_out" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS outbound"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
