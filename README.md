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

1. Protect `main` and restrict who can change workflows and start runs. Every workflow run on `main` gets administrator access to the AWS account.
2. Create the GitHub OIDC role in IAM. **Identity providers → token.actions.githubusercontent.com → Assign role**, with audience `sts.amazonaws.com` and this repository's `main` branch. The workflows expect the role to be named `eks-cluster-role`. It needs permissions for everything in both modules; this setup uses `AdministratorAccess`.
3. Create the S3 state bucket `eks-cluster-akuphe-bucket` in `us-east-1` with **versioning enabled** and **all public access blocked**. Versioning lets you recover an earlier state file. The name and region are set in the `backend "s3"` block in [providers.tf](providers.tf).
4. Add the GitHub Actions secret and variables below.

### GitHub Actions secrets and variables

No AWS access keys are needed. The workflows exchange a GitHub OIDC token for temporary credentials for `eks-cluster-role`.

| Name | Kind | Value |
| --- | --- | --- |
| `AWS_ACCOUNT_ID` | Secret | Required. 12-digit account ID, used to build the `eks-cluster-role` ARN. |
| `AWS_REGION` | Variable | Region of the cluster. Defaults to `us-east-1`, which is also the bucket's region. |
| `EKS_ADMIN_ARN` | Variable | Recommended. IAM role or user ARN for cluster administration. If omitted, only `eks-cluster-role` gets cluster access. |
| `EKS_PUBLIC_ACCESS_CIDRS` | Variable | Optional JSON array of trusted IPv4 CIDRs, e.g. `["203.0.113.10/32"]`. The API defaults to private access only. |

If the workflows fail at **Assume the AWS role via OIDC**, compare the role's trust policy with the [GitHub OIDC subject](https://docs.github.com/en/actions/reference/security/oidc) your repository issues: `repo:OWNER/REPO:ref:refs/heads/main`, or the ID-based `repo:OWNER@ID/REPO@ID:ref:refs/heads/main` for newer repositories.

## Existing infrastructure

**Before the first workflow run**, back up existing state and confirm the AWS account, original region, cluster name and subnet settings. Remove legacy credential variables from any local variable files. If this stack previously used local state, migrate it to the S3 backend from the directory containing that state.

```bash
terraform init -migrate-state
terraform state list
```

The root `moved` blocks map the former VPC and EKS modules into the new directories. Review the upstream [EKS v20](https://github.com/terraform-aws-modules/terraform-aws-eks/blob/master/docs/UPGRADE-20.0.md) and [v21](https://github.com/terraform-aws-modules/terraform-aws-eks/blob/master/docs/UPGRADE-21.0.md) migration guides and inspect the plan for resource replacements, access changes and subnet changes. The old configuration specified 1.27. Check the actual running version before choosing an upgrade step.

## Run the workflows

Open **Actions**, choose the workflow, and select **Run workflow** on `main`. Both use the same S3 state, native S3 locking and a shared concurrency group. Each run creates a fresh plan. An approved run applies its own saved plan.

**Important:** A preview run's plan is not reused. A later run with `Apply` checked or `DESTROY` selected creates a new plan and applies it in that same run without another approval step. Changes to state, inputs, or AWS resources between runs can change the plan. Confirm the account, region, inputs, and intended resources before starting the changing run.

* [**Provision EKS**](.github/workflows/provision.yml) — Leave **Apply** unchecked for a preview. Review the plan and rerun with **Apply** checked. Leave `kubernetes_version` blank for the newest available version. For [upgrades spanning several minors](https://docs.aws.amazon.com/eks/latest/userguide/update-cluster.html), supply each intermediate version in turn, e.g. `1.36` before `1.37` from `1.35`. Provisioning rejects cluster replacement, downgrades and skipped minors.
* [**Decommission EKS**](.github/workflows/decommission.yml) — Back up workload data and remove Kubernetes-managed load balancers and other external resources first. Choose `PLAN` to inspect the destroy plan; it deletes nothing. Start a new run and choose `DESTROY` to delete all resources managed by the root state, including the VPC. The OIDC role and state bucket remain.

For kubectl, use the configured administrator identity with `eks:DescribeCluster` and network access to the endpoint. Run the `configure_kubectl` command printed by Terraform, then `kubectl get nodes`. GitHub-hosted runners manage the stack through AWS APIs and do not need access to the private Kubernetes endpoint.

## Local checks

These checks use mocked AWS responses and do not deploy infrastructure.

```bash
terraform fmt -check -recursive
terraform init -backend=false -lockfile=readonly
terraform validate
terraform test
actionlint
```

## Operator guides

These guides expand on the workflow and lifecycle notes above:

- [Workflow run modes](docs/workflow-run-modes.md): previews, changing runs, and their fresh plans.
- [Private API access](docs/private-api-access.md): prerequisites for reaching the Kubernetes endpoint.
- [EKS upgrades](docs/eks-upgrade-runbook.md): planning sequential minor-version upgrades.
- [Decommission checklist](docs/decommission-checklist.md): workload and external-resource checks before removal.
