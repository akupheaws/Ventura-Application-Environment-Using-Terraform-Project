# S3 bucket for static content (private; CloudFront reads via OAI)
resource "aws_s3_bucket" "static" {
  bucket = "${local.name_prefix}-static"
  tags   = local.tags
}

# Keep bucket private (no public ACL)
resource "aws_s3_bucket_acl" "static" {
  bucket = aws_s3_bucket.static.id
  acl    = "private"
}

# Enable versioning
resource "aws_s3_bucket_versioning" "static_v" {
  bucket = aws_s3_bucket.static.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt objects with SSE-S3 (AES256)
resource "aws_s3_bucket_server_side_encryption_configuration" "static_enc" {
  bucket = aws_s3_bucket.static.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Separate logs bucket for S3 access logs
resource "aws_s3_bucket" "logs" {
  bucket = "${local.name_prefix}-s3-logs"
  tags   = local.tags
}

resource "aws_s3_bucket_versioning" "logs_v" {
  bucket = aws_s3_bucket.logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Send access logs from static → logs bucket
resource "aws_s3_bucket_logging" "static_log" {
  bucket        = aws_s3_bucket.static.id
  target_bucket = aws_s3_bucket.logs.id
  target_prefix = "s3-access/"
}

# Lifecycle: Standard → IA → Glacier → Expire (apply to whole bucket)
resource "aws_s3_bucket_lifecycle_configuration" "static_lc" {
  bucket = aws_s3_bucket.static.id

  rule {
    id     = "lifecycle"
    status = "Enabled"

    # Required in provider v5 to apply to the whole bucket
    filter {}

    transition {
      days          = 120
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 730
      storage_class = "GLACIER"
    }

    expiration {
      days = 2555
    }
  }
}

# CloudFront → S3 using OAI (default cert)
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "${local.name_prefix}-oai"
}

resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket.static.bucket_regional_domain_name
    origin_id   = "s3-origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }

  default_cache_behavior {
    target_origin_id       = "s3-origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = local.tags
}

# Allow CloudFront OAI to read objects from S3
data "aws_iam_policy_document" "bucket_policy" {
  statement {
    sid       = "AllowCloudFrontRead"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.static.arn}/*"]

    principals {
      type        = "CanonicalUser"
      identifiers = [aws_cloudfront_origin_access_identity.oai.s3_canonical_user_id]
    }
  }
}

resource "aws_s3_bucket_policy" "static" {
  bucket = aws_s3_bucket.static.id
  policy = data.aws_iam_policy_document.bucket_policy.json
}
