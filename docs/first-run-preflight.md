# First-run preflight

Use this checklist with the [README](../README.md) before a new deployment. For a stack already managed by Terraform, also follow the [existing state migration checklist](existing-state-migration.md).

## Scope and cost

Confirm the AWS account, cluster region, name and network inputs. The cluster region defaults to `us-east-1`; the S3 backend's bucket and region are configured separately in [providers.tf](../providers.tf). Changing the cluster region variable alone does not change that backend.

The default node group starts with four `t3.micro` nodes. The EKS control plane, instances, NAT gateway and related resources incur AWS charges while deployed. Agree on the intended lifetime and cost before proceeding.

## Identity and state

Protect `main` and restrict who can edit workflows or start runs. The README's lab setup uses an OIDC role with AdministratorAccess; that is broad account access, not a least-privilege production design. Check the OIDC audience and the role's trust against the repository's actual `main` subject, including the ID-based form if issued. The `AWS_ACCOUNT_ID` secret supplies the account ID used to build the role ARN; no long-lived AWS access keys are needed.

Confirm the backend bucket and region match `providers.tf`, with versioning enabled and public access blocked as described in the README. Treat state as sensitive. Back up existing state before migration; versioning is not a substitute for a protected backup.

## Access and preview

Set the recommended `EKS_ADMIN_ARN` for cluster administration and verify that identity's access. The API defaults to private access only; optional `EKS_PUBLIC_ACCESS_CIDRS` specifies trusted IPv4 CIDRs. See [private API access](private-api-access.md) for the network and identity prerequisites for `kubectl`.

Run Provision EKS on `main` with Apply unchecked and review the preview for the intended resources and changes. A later changing run creates and applies a fresh plan without another approval step; it does not reuse the preview. Reconfirm account, region and inputs before starting it. See [workflow run modes](workflow-run-modes.md).

Stop and investigate if the identity, backend, access settings or plan are not what you expect.
