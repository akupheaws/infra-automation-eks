mock_provider "aws" {
  mock_data "aws_iam_openid_connect_provider" {
    defaults = {
      arn            = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
      client_id_list = ["sts.amazonaws.com"]
    }
  }
}

variables {
  github_repository      = "example@12345/infra@67890"
  deployment_policy_arn  = "arn:aws:iam::123456789012:policy/EKSDeployment"
  create_github_provider = false
}

run "trust_only_main" {
  command = plan

  assert {
    condition = jsondecode(aws_iam_role.github.assume_role_policy).Statement[0].Condition.StringEquals == {
      "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
      "token.actions.githubusercontent.com:sub" = "repo:example@12345/infra@67890:ref:refs/heads/main"
    }
    error_message = "Only this repository's main branch with the AWS STS audience may assume the role."
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 0
    error_message = "Reuse the existing GitHub OIDC provider."
  }
}

run "new_provider" {
  command = plan

  variables {
    create_github_provider = true
    github_repository      = "example/infra"
  }

  assert {
    condition     = aws_iam_openid_connect_provider.github[0].url == "https://token.actions.githubusercontent.com"
    error_message = "Register the GitHub Actions issuer."
  }
}

run "reject_wildcard" {
  command = plan

  variables {
    github_repository = "example/*"
  }

  expect_failures = [var.github_repository]
}
