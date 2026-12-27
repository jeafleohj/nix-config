mock_provider "aws" {
  mock_data "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }
}

variables {
  account_id              = "123456789012"
  bucket_name             = "example-nix-cache-test"
  publisher_principal_arn = "arn:aws:iam::123456789012:role/local-developer"
}

run "private_cache" {
  command = plan
  assert {
    condition = (
      aws_s3_bucket_public_access_block.cache.block_public_acls &&
      aws_s3_bucket_public_access_block.cache.ignore_public_acls &&
      aws_s3_bucket_public_access_block.cache.block_public_policy &&
      aws_s3_bucket_public_access_block.cache.restrict_public_buckets &&
      aws_s3_bucket_versioning.cache.versioning_configuration[0].status == "Enabled" &&
      !aws_s3_bucket.cache.force_destroy
    )
    error_message = "Keep the bucket private and versioned."
  }
  assert {
    condition = (
      length(aws_iam_openid_connect_provider.github) == 0 &&
      jsondecode(aws_iam_role.reader.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:sub"] == ["repo:jeafleohj@26931381/nix-config@1490145022:ref:refs/heads/master"] &&
      jsondecode(aws_iam_role.reader.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:aud"] == "sts.amazonaws.com"
    )
    error_message = "Default trust must be restricted to this repository on master."
  }
  assert {
    condition = (
      toset(flatten(jsondecode(aws_iam_role_policy.reader.policy).Statement[*].Action)) == toset(["s3:GetBucketLocation", "s3:ListBucket", "s3:GetObject"]) &&
      alltrue([for s in jsondecode(aws_iam_role_policy.reader.policy).Statement : contains(["arn:aws:s3:::example-nix-cache-test", "arn:aws:s3:::example-nix-cache-test/*"], s.Resource)])
    )
    error_message = "CI must only read this bucket."
  }
  assert {
    condition = (
      jsondecode(aws_iam_role.publisher.assume_role_policy).Statement[0].Principal.AWS == var.publisher_principal_arn &&
      toset(flatten(jsondecode(aws_iam_role_policy.publisher.policy).Statement[*].Action)) == toset(["s3:GetBucketLocation", "s3:ListBucket", "s3:GetObject", "s3:ListBucketMultipartUploads", "s3:PutObject", "s3:AbortMultipartUpload", "s3:ListMultipartUploadParts"])
    )
    error_message = "Only the local publisher should have upload permissions without delete."
  }
}

run "new_provider_and_reviewed_environment" {
  command = plan
  variables {
    create_github_provider = true
    allow_reviewed_prs     = true
  }
  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 1 && length(local.subjects) == 2 && endswith(local.subjects[1], ":environment:nix-cache-read")
    error_message = "The optional subject must be environment scoped."
  }
}

run "reject_ci_as_publisher" {
  command = plan
  variables {
    publisher_principal_arn = "arn:aws:iam::123456789012:role/nix-config-cache-reader"
  }
  expect_failures = [aws_iam_role.publisher]
}

run "reject_external_publisher" {
  command = plan
  variables {
    publisher_principal_arn = "arn:aws:iam::987654321098:role/local-developer"
  }
  expect_failures = [aws_iam_role.publisher]
}
