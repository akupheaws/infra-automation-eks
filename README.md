# Amazon EKS with Terraform and GitHub Actions

Run **Provision EKS** to create or update `myapp-eks` in `us-east-1` and **Decommission EKS** to remove it. Both workflows run manually on `main`, default to a preview, and use GitHub OIDC for temporary AWS credentials.

The [root configuration](main.tf) connects two local modules.

| Module | Resources |
| --- | --- |
| [network](modules/network) | VPC, three private and three public subnets by default, a single NAT gateway and load balancer discovery tags |
| [eks](modules/eks) | EKS control plane, IAM and security groups, managed Amazon Linux 2023 nodes, VPC CNI, CoreDNS and kube-proxy |

At plan time Terraform selects the newest Kubernetes minor version in **standard support** in the configured region. [Amazon EKS lists 1.37 as the latest release](https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html) as of December 13, 2026. The control plane and node group use the same target. A new release takes effect when you apply a new plan.

The default group starts with four `t3.micro` nodes. The EKS control plane, instances, NAT gateway and related resources incur AWS charges while deployed.

## One-time setup

1. Protect `main` and restrict who can change workflows and start runs. If deploying from a fork, replace the repository name below with your own.
2. Use an AWS profile or SSO session in the target account and Terraform 1.10 or newer. The workflows use Terraform 1.15.8.
3. Identify the GitHub OIDC repository subject. For a new GitHub.com repository, use the owner and repository **with IDs**. With the GitHub CLI signed in, run the following from the repository root.

```bash
repo=akupheaws/infra-automation-eks
gh api "repos/$repo" --jq '"\(.owner.login)@\(.owner.id)/\(.name)@\(.id)"'
```

Older repositories may use `OWNER/REPOSITORY` without IDs. Check the [GitHub OIDC subject format](https://docs.github.com/en/actions/reference/security/oidc#immutable-subject-claims). The bootstrap role trusts the exact subject `repo:<github_repository>:ref:refs/heads/main` and audience `sts.amazonaws.com`.

### Create or reuse the AWS prerequisites

Skip the [bootstrap](bootstrap) if you already have a suitable role and a dedicated, private, versioned state bucket in the deployment region. The role needs the [GitHub OIDC trust relationship](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws) and [S3 state and lock permissions](https://developer.hashicorp.com/terraform/language/backend/s3#permissions-required) for `infra-automation-eks/terraform.tfstate` and its `.tflock` object.

Otherwise, create `bootstrap/terraform.tfvars` using your actual repository identifier and **an existing managed IAM policy** for deployment.

```hcl
github_repository      = "OWNER@123456/REPOSITORY@987654"
deployment_policy_arn  = "arn:aws:iam::123456789012:policy/EKSDeployment"
aws_region             = "us-east-1"
create_github_provider = true
```

Set `create_github_provider = false` if IAM already has the `token.actions.githubusercontent.com` provider. The bootstrap creates the role, attaches the supplied policy, and grants access to the encrypted, versioned state bucket. Keep the separate local `bootstrap/terraform.tfstate` secure and backed up.

The deployment policy must cover creation, reads, updates, tagging and deletion for the resources in both modules. Scope it to this deployment. It needs EKS clusters, managed nodes, add-ons, access entries and `eks:DescribeClusterVersions`, EC2 networking and launch templates, CloudWatch log groups, KMS keys and aliases, and SSM reads for EKS AMI versions. Include IAM management for the cluster and node roles, policy attachments, cluster encryption policy and the cluster's service account OIDC provider. Limit `iam:PassRole` to the workload roles. A new account may also need permission to create EKS service-linked roles.

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply

gh variable set AWS_ROLE_ARN    --repo "$repo" --body "$(terraform -chdir=bootstrap output -raw aws_role_arn)"
gh variable set TF_STATE_BUCKET --repo "$repo" --body "$(terraform -chdir=bootstrap output -raw tf_state_bucket)"
gh variable set AWS_REGION      --repo "$repo" --body "$(terraform -chdir=bootstrap output -raw aws_region)"
```

### GitHub Actions variables

You can also set these under **Settings → Secrets and variables → Actions → Variables**. No long-lived AWS keys are needed.

| Repository variable | Value |
| --- | --- |
| `AWS_ROLE_ARN` | Required. IAM role assumed through GitHub OIDC. |
| `TF_STATE_BUCKET` | Required. Bucket name without `s3://`. Keep it fixed for the life of the stack. |
| `AWS_REGION` | Region of the bucket and cluster. Defaults to `us-east-1`. |
| `EKS_ADMIN_ARN` | Recommended. Existing IAM role or user ARN for cluster administration. If omitted, only the Terraform caller gets the initial admin entry, normally the GitHub role. |
| `EKS_PUBLIC_ACCESS_CIDRS` | Optional JSON array of trusted IPv4 CIDRs, e.g. `["203.0.113.10/32"]`. Replace the example with your actual egress IP. The API defaults to private access only. |

## Existing infrastructure

**Before the first workflow run**, back up existing state and confirm the AWS account, original region, cluster name and subnet settings. Remove legacy credential variables from any local variable files. If this stack previously used local state, migrate it from the directory containing that state, using the same bucket and region as GitHub.

```bash
terraform init -migrate-state -backend-config="bucket=$TF_STATE_BUCKET" -backend-config="region=$AWS_REGION"
terraform state list
```

Set those shell variables locally first. GitHub repository variables are only available to workflow runs. The root `moved` blocks map the former VPC and EKS modules into the new directories. Review the upstream [EKS v20](https://github.com/terraform-aws-modules/terraform-aws-eks/blob/master/docs/UPGRADE-20.0.md) and [v21](https://github.com/terraform-aws-modules/terraform-aws-eks/blob/master/docs/UPGRADE-21.0.md) migration guides and inspect the plan for resource replacements, access changes and subnet changes. The old configuration specified 1.27. Check the actual running version before choosing an upgrade step.

## Run the workflows

Open **Actions**, choose the workflow, and select **Run workflow** on `main`. Both use the same S3 state, native S3 locking and a shared concurrency group. Each run creates a fresh plan. An approved run applies its own saved plan.

* [**Provision EKS**](.github/workflows/provision.yml) — Leave **Apply** unchecked for a preview. Review the plan and rerun with **Apply** checked. Leave `kubernetes_version` blank for the newest available version. For [upgrades spanning several minors](https://docs.aws.amazon.com/eks/latest/userguide/update-cluster.html), supply each intermediate version in turn, e.g. `1.36` before `1.37` from `1.35`. Provisioning rejects cluster replacement, downgrades and skipped minors.
* [**Decommission EKS**](.github/workflows/decommission.yml) — Back up workload data and remove Kubernetes-managed load balancers and other external resources first. Use `PLAN` to inspect the destroy plan. Rerun with exactly `DESTROY` to delete all resources managed by the root state, including the VPC. The separate OIDC role and state bucket remain available.

For kubectl, use the configured administrator identity with `eks:DescribeCluster` and network access to the endpoint. Run the `configure_kubectl` command printed by Terraform, then `kubectl get nodes`. GitHub-hosted runners manage the stack through AWS APIs and do not need access to the private Kubernetes endpoint.

## Local checks

These checks use mocked AWS responses and do not deploy infrastructure.

```bash
terraform fmt -check -recursive
terraform init -backend=false -lockfile=readonly
terraform validate
terraform test
terraform -chdir=bootstrap init -backend=false -lockfile=readonly
terraform -chdir=bootstrap validate
terraform -chdir=bootstrap test
actionlint
```
