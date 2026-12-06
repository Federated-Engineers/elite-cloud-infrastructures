resource "aws_iam_openid_connect_provider" "github-actions" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  tags           = merge(local.common_tags, { Name = "elite-open-id" })
}

data "aws_iam_policy_document" "github_actions_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github-actions.arn]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:Federated-Engineers/*",
        "repo:Federated-Engineers@242844222/*"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "github_actions_role" {
  name               = "github-actions-oidc-role"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role.json
  tags               = merge(local.common_tags, { Name = "elite-open-id" })
}

data "aws_iam_policy_document" "ecr_push_policy" {
  statement {
    sid    = "GetAuthorizationToken"
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "AllowPushPull"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage"
    ]
    resources = ["arn:aws:ecr:eu-central-1:049417293525:repository/*"]
  }
}

resource "aws_iam_policy" "ecr_push" {
  name        = "github-actions-ecr-push-policy"
  description = "Allows GitHub Actions to push images to dbt-test ECR"
  policy      = data.aws_iam_policy_document.ecr_push_policy.json
  tags        = merge(local.common_tags, { Name = "elite-open-id" })
}

resource "aws_iam_role_policy_attachment" "ecr_push_attach" {
  role       = aws_iam_role.github_actions_role.name
  policy_arn = aws_iam_policy.ecr_push.arn
}

data "aws_iam_policy_document" "apex_logistics_artifacts_sync_policy" {
  statement {
    sid    = "ListArtifacts"
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = ["arn:aws:s3:::spark-apex-freight-data"]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["artifacts/prod/*"]
    }
  }

  statement {
    sid    = "SyncArtifacts"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = ["arn:aws:s3:::spark-apex-freight-data/artifacts/prod/*"]
  }
}

resource "aws_iam_policy" "apex_logistics_artifacts_sync" {
  name        = "github-actions-apex-logistics-artifacts-sync-policy"
  description = "Allows GitHub Actions to sync Apex Logistics Spark jobs to the prod artifacts folder"
  policy      = data.aws_iam_policy_document.apex_logistics_artifacts_sync_policy.json
  tags        = merge(local.common_tags, { Name = "elite-open-id" })
}

resource "aws_iam_role_policy_attachment" "apex_logistics_artifacts_sync_attach" {
  role       = aws_iam_role.github_actions_role.name
  policy_arn = aws_iam_policy.apex_logistics_artifacts_sync.arn
}