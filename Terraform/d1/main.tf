#create s3 bucket

resource "aws_s3_bucket" "terraform_bucket" {
  bucket = var.bucketname
}

# Configure bucket ownership controls
# It configures how ownership of uploaded files is handled

resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.terraform_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

#These settings disable all four bucket-level public access protections
#Configure public access block

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.terraform_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

#Gives public read permission through the bucket ACL.

resource "aws_s3_bucket_acl" "example" {
  depends_on = [
    aws_s3_bucket_ownership_controls.example,
    aws_s3_bucket_public_access_block.example,
  ]

  bucket = aws_s3_bucket.terraform_bucket.id
  acl    = "public-read"
}


#adding objects into s3

resource "aws_s3_object" "index" {
  bucket = aws_s3_bucket.terraform_bucket.id
  key    = "index.html"
  source = "index.html"
  acl = "public-read"
  content_type = "text/html"
}


#adding error.html

resource "aws_s3_object" "error" {
  bucket = aws_s3_bucket.terraform_bucket.id
  key    = "error.html"
  source = "error.html"
  acl = "public-read"
  content_type = "text/html"
}



resource "aws_s3_bucket_website_configuration" "example" {
  bucket = aws_s3_bucket.terraform_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }

  depends_on = [aws_s3_bucket_acl.example]
}
