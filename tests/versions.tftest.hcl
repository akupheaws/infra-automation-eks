mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["us-east-1a", "us-east-1b", "us-east-1c"] }
  }

  mock_data "aws_eks_cluster_versions" {
    defaults = {
      cluster_versions = [
        { cluster_version = "1.99" },
        { cluster_version = "1.100" },
        { cluster_version = "1.98" },
      ]
    }
  }

  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
      arn        = "arn:aws:sts::123456789012:assumed-role/github-eks/test"
    }
  }

  mock_data "aws_iam_session_context" {
    defaults = { issuer_arn = "arn:aws:iam::123456789012:role/github-eks" }
  }

  mock_data "aws_iam_policy_document" {
    defaults = { json = "{}" }
  }
}

mock_provider "tls" {}

run "latest_regional_version" {
  command = plan

  assert {
    condition     = output.cluster_version == "1.100"
    error_message = "Select the numerically newest version regardless of AWS response order."
  }
}

run "staged_upgrade" {
  command = plan

  variables {
    k8s_version = "1.99"
  }

  assert {
    condition     = output.cluster_version == "1.99"
    error_message = "An explicit upgrade step should take precedence over the newest version."
  }
}

run "invalid_override" {
  command = plan

  variables {
    k8s_version = "1.37.1"
  }

  expect_failures = [var.k8s_version]
}
