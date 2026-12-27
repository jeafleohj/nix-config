output "cache_uri" {
  value = "s3://${aws_s3_bucket.cache.bucket}?region=${var.region}"
}

output "github_reader_role_arn" {
  value = aws_iam_role.reader.arn
}

output "local_publisher_role_arn" {
  value = aws_iam_role.publisher.arn
}
