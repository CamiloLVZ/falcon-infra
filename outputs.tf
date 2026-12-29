output "ec2_security_group_id" {
  description = "EC2 Security Group ID"
  value       = aws_security_group.falcon_ec2_sg.id
}

output "rds_security_group_id" {
  description = "RDS Security Group ID"
  value       = aws_security_group.falcon_rds_sg.id
}

output "route53_zone_id" {
  description = "api.falconbooking.org Hosted Zone ID"
  value       = aws_route53_zone.api.zone_id
}

output "route53_name_servers" {
  description = "NS servers delegated from Cloudflare"
  value       = aws_route53_zone.api.name_servers
}