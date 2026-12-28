# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform from "sg-045c7d8ac89e437da"
resource "aws_security_group" "falcon_rds_sg" {
  description = "Firewall privado para RDS PostgreSQL - solo trafico desde falcon-ec2-sg"
  egress = [{
    cidr_blocks      = ["0.0.0.0/0"]
    description      = ""
    from_port        = 0
    ipv6_cidr_blocks = []
    prefix_list_ids  = []
    protocol         = "-1"
    security_groups  = []
    self             = false
    to_port          = 0
  }]
  ingress = [{
    cidr_blocks      = []
    description      = ""
    from_port        = 5432
    ipv6_cidr_blocks = []
    prefix_list_ids  = []
    protocol         = "tcp"
    security_groups  = ["sg-0d20783cb5006db16"]
    self             = false
    to_port          = 5432
  }]
  name                   = "falcon-rds-sg"
  revoke_rules_on_delete = null
  tags                   = {}
  tags_all               = {}
  vpc_id                 = "vpc-0524f3c2d7145d633"
}

# __generated__ by Terraform from "sg-0d20783cb5006db16"
resource "aws_security_group" "falcon_ec2_sg" {
  description = "Firewall para EC2 de Falcon Booking (SSH solo mi IP, HTTP/HTTPS publico)"
  egress = [{
    cidr_blocks      = ["0.0.0.0/0"]
    description      = ""
    from_port        = 0
    ipv6_cidr_blocks = []
    prefix_list_ids  = []
    protocol         = "-1"
    security_groups  = []
    self             = false
    to_port          = 0
  }]
  ingress = [{
    cidr_blocks      = ["0.0.0.0/0"]
    description      = ""
    from_port        = 443
    ipv6_cidr_blocks = []
    prefix_list_ids  = []
    protocol         = "tcp"
    security_groups  = []
    self             = false
    to_port          = 443
    }, {
    cidr_blocks      = ["0.0.0.0/0"]
    description      = ""
    from_port        = 80
    ipv6_cidr_blocks = []
    prefix_list_ids  = []
    protocol         = "tcp"
    security_groups  = []
    self             = false
    to_port          = 80
    }, {
    cidr_blocks      = []
    description      = ""
    from_port        = 22
    ipv6_cidr_blocks = []
    prefix_list_ids  = ["pl-03915406641cb1f53"]
    protocol         = "tcp"
    security_groups  = []
    self             = false
    to_port          = 22
  }]
  name                   = "falcon-ec2-sg"
  revoke_rules_on_delete = null
  tags                   = {}
  tags_all               = {}
  vpc_id                 = "vpc-0524f3c2d7145d633"
}

# __generated__ by Terraform from "Z046012618S6IRKGQ3QON"
resource "aws_route53_zone" "api" {
  comment           = ""
  delegation_set_id = null
  force_destroy     = false
  name              = "api.falconbooking.org"
  tags              = {}
  tags_all          = {}
}

# __generated__ by Terraform
resource "aws_route53_record" "api_a" {
  health_check_id                  = null
  name                             = "api.falconbooking.org"
  records                          = ["52.15.148.174"]
  set_identifier                   = null
  ttl                              = 300
  type                             = "A"
  zone_id                          = "Z046012618S6IRKGQ3QON"
}
