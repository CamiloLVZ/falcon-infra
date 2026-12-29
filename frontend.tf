# Private S3 bucket hosting the React/Vite static build
resource "aws_s3_bucket" "frontend" {
  bucket        = "falcon-booking-frontend"
  force_destroy = false
}

# Block all public access (enforces private-only bucket access)
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Bucket policy allowing s3:GetObject exclusively from this CloudFront distribution (OAC)
resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  policy = jsonencode({
    Version = "2008-10-17"
    Id      = "PolicyForCloudFrontPrivateContent"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        Condition = {
          ArnLike = {
            "AWS:SourceArn" = aws_cloudfront_distribution.frontend.arn
          }
        }
      }
    ]
  })
}

# CloudFront distribution (global CDN, HTTPS termination, and SPA routing)
resource "aws_cloudfront_distribution" "frontend" {
  aliases             = ["falconbooking.org", "www.falconbooking.org"]
  default_root_object = "index.html"
  enabled             = true
  http_version        = "http2"
  is_ipv6_enabled     = true
  price_class         = "PriceClass_All"
  retain_on_delete    = false
  wait_for_deployment = true

  origin {
    domain_name              = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_id                = "falcon-booking-frontend.s3.us-east-2.amazonaws.com-my0icti161p"
    origin_access_control_id = "EJNK04ZKUMPZT"
    connection_attempts      = 3
    connection_timeout       = 10
  }

  default_cache_behavior {
    target_origin_id       = "falcon-booking-frontend.s3.us-east-2.amazonaws.com-my0icti161p"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6" # Managed-CachingOptimized
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
  }

  # SPA routing: serve /index.html with HTTP 200 on S3 403/404 responses
  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn            = "arn:aws:acm:us-east-1:485106655804:certificate/8cc53ff9-3d97-4480-82ee-25e3a9dc2cca"
    cloudfront_default_certificate = false
    minimum_protocol_version       = "TLSv1.2_2025"
    ssl_support_method             = "sni-only"
  }

  tags = {
    Name = "falcon-booking-frontend"
  }
}