locals {
  bucket_arn  = "arn:aws:s3:::${var.bucket_name}"
  objects_arn = "${local.bucket_arn}/*"
  read_access = [
    {
      Effect   = "Allow"
      Action   = ["s3:GetBucketLocation", "s3:ListBucket"]
      Resource = local.bucket_arn
    },
    {
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = local.objects_arn
    }
  ]
}

resource "aws_iam_role_policy" "reader" {
  name = "read-nix-cache"
  role = aws_iam_role.reader.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = local.read_access
  })
}

resource "aws_iam_role" "publisher" {
  name = "nix-config-cache-publisher"
  lifecycle {
    precondition {
      condition     = startswith(var.publisher_principal_arn, "arn:aws:iam::${var.account_id}:") && var.publisher_principal_arn != "arn:aws:iam::${var.account_id}:role/nix-config-cache-reader"
      error_message = "Use a separate local principal in this account, never the CI reader."
    }
  }
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { AWS = var.publisher_principal_arn }
    }]
  })
}

resource "aws_iam_role_policy" "publisher" {
  name = "publish-nix-cache"
  role = aws_iam_role.publisher.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(local.read_access, [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucketMultipartUploads"]
        Resource = local.bucket_arn
      },
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject", "s3:AbortMultipartUpload", "s3:ListMultipartUploadParts"]
        Resource = local.objects_arn
      }
    ])
  })
}
