resource "aws_lb_listener" "http-redirect-to-https" {
  count = var.enable_https ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = 443
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

locals {
  // Policies that support post-quantum key exchange, require TLS 1.2+, and exclude ciphers without forward secrecy or using SHA-1.
  // See https://docs.aws.amazon.com/elasticloadbalancing/latest/application/describe-ssl-policies.html
  strong_ssl_policies = [
    "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09",
    "ELBSecurityPolicy-TLS13-1-2-PQ-2025-09",
    "ELBSecurityPolicy-TLS13-1-3-PQ-2025-09",
    "ELBSecurityPolicy-TLS13-1-2-Res-FIPS-PQ-2025-09",
    "ELBSecurityPolicy-TLS13-1-2-FIPS-PQ-2025-09",
    "ELBSecurityPolicy-TLS13-1-3-FIPS-PQ-2025-09",
    "ELBSecurityPolicy-TLS13-1-2-CNSA2-INTEROP2-FIPS-PQ-2026-07",
    "ELBSecurityPolicy-TLS13-1-3-CNSA2-INTEROP1-FIPS-PQ-2026-07",
  ]
}

// This emits a warning without blocking the plan or apply.
check "strong_ssl_policy" {
  assert {
    condition     = !var.enable_https || contains(local.strong_ssl_policies, var.ssl_policy)
    error_message = "ssl_policy ${var.ssl_policy} is not a recommended policy. It may lack post-quantum key exchange, or allow older protocols or ciphers."
  }
}

resource "aws_lb_listener" "https" {
  count = var.enable_https ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  protocol          = "HTTPS"
  port              = 443
  ssl_policy        = var.ssl_policy
  certificate_arn   = local.certificate_arn
  tags              = local.tags

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}

resource "aws_security_group_rule" "lb-https-from-world" {
  count = var.enable_https && var.is_publicly_accessible ? 1 : 0

  security_group_id = aws_security_group.lb.id
  cidr_blocks       = local.allow_ips
  type              = "ingress"
  protocol          = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_security_group_rule" "lb-https-from-vpc" {
  count = var.enable_https && !var.is_publicly_accessible ? 1 : 0

  security_group_id = aws_security_group.lb.id
  cidr_blocks       = [local.vpc_cidr]
  type              = "ingress"
  protocol          = "tcp"
  from_port         = 443
  to_port           = 443
}
