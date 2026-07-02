variable "bucket_name" {}
variable "acl" { default = "private" }

resource "alicloud_oss_bucket" "media" {
  bucket = var.bucket_name
  acl    = var.acl

  lifecycle_rule {
    id      = "raw-footage-archive"
    prefix  = "raw/"
    enabled = true
    transition {
      days          = 30
      storage_class = "IA"
    }
    transition {
      days          = 90
      storage_class = "Archive"
    }
  }

  cors_rule {
    allowed_origins = ["https://api.kanyikan.example.com"]
    allowed_methods = ["GET", "PUT"]
    allowed_headers = ["*"]
    max_age_seconds = 3600
  }
}

output "bucket_domain" { value = alicloud_oss_bucket.media.extranet_endpoint }
