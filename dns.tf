# __generated__ by Terraform from "Z046012618S6IRKGQ3QON"
resource "aws_route53_zone" "api" {
  comment           = ""
  delegation_set_id = null
  force_destroy     = false
  name              = var.api_domain
  tags              = {}
  tags_all          = {}
}

# __generated__ by Terraform
resource "aws_route53_record" "api_a" {
  health_check_id = null
  name            = var.api_domain
  records         = [var.ec2_public_ip]
  set_identifier  = null
  ttl             = 300
  type            = "A"
  zone_id         = aws_route53_zone.api.zone_id
}
