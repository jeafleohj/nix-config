locals {
  issuer         = "token.actions.githubusercontent.com"
  subject_prefix = "repo:jeafleohj@26931381/nix-config@1490145022"
  subjects = concat(
    ["${local.subject_prefix}:ref:refs/heads/master"],
    var.allow_reviewed_prs ? ["${local.subject_prefix}:environment:nix-cache-read"] : []
  )
  provider_arn = var.create_github_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_github_provider ? 0 : 1
  url   = "https://${local.issuer}"
}

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.create_github_provider ? 1 : 0
  url            = "https://${local.issuer}"
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "reader" {
  name = "nix-config-cache-reader"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = local.provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.issuer}:aud" = "sts.amazonaws.com"
          "${local.issuer}:sub" = local.subjects
        }
      }
    }]
  })
}
