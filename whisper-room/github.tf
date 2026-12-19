# Lets the whisper-room repo's deploy workflow log in to the relay, with no stored AWS keys.
# The workflow proves who it is with GitHub's OIDC token; AWS hands it short-lived credentials for this role.

# The GitHub OIDC provider exists once per account; the portfolio-aryan project created it.
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# WHO: only workflows from this repo, running on the deploy branch.
data "aws_iam_policy_document" "github_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${var.github_repo_subject}:ref:refs/heads/${var.deploy_branch}"]
    }
  }
}

resource "aws_iam_role" "github_deploy" {
  name                 = "github-deploy-${var.project_name}"
  assume_role_policy   = data.aws_iam_policy_document.github_assume.json
  max_session_duration = 3600
}

# WHAT: only fetch a temporary SSH login for this one instance. Nothing else in the account.
data "aws_iam_policy_document" "deploy_permissions" {
  statement {
    sid       = "SshIntoRelay"
    actions   = ["lightsail:GetInstanceAccessDetails"]
    resources = [aws_lightsail_instance.relay.arn]
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "${var.project_name}-deploy"
  role   = aws_iam_role.github_deploy.id
  policy = data.aws_iam_policy_document.deploy_permissions.json
}

# Paste into the whisper-room repo's DEPLOY_ROLE_ARN Actions variable.
output "github_deploy_role_arn" {
  value = aws_iam_role.github_deploy.arn
}
