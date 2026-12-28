# Import EC2 Security Group 
import {
  to = aws_security_group.falcon_ec2_sg
  id = "sg-0d20783cb5006db16"
}

# Import RDS Security Group
import {
  to = aws_security_group.falcon_rds_sg
  id = "sg-045c7d8ac89e437da"
}

# Import Route53 Hosted Zone
import {
  to = aws_route53_zone.api
  id = "Z046012618S6IRKGQ3QON"
}

# Import 'A' record of api.falconbooking.org
import {
  to = aws_route53_record.api_a
  id = "Z046012618S6IRKGQ3QON_api.falconbooking.org_A"
}