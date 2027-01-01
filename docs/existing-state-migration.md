# Existing state migration checklist

This checklist expands the [existing infrastructure notes](../README.md#existing-infrastructure) for a stack already managed by Terraform. It does not import unmanaged resources or make an unexpected plan safe to apply.

## Before migration

Coordinate with other operators and stop concurrent runs. Back up the existing state securely before changing the backend; state may contain sensitive values. Confirm the AWS account, original region, cluster name and subnet settings, and check the destination backend configuration in [providers.tf](../providers.tf).

Remove legacy credential variables from local variable files as described in the README. S3 versioning helps recover earlier remote state objects, but is not a substitute for a protected backup of the state being migrated.

## Migrate and review

From the directory containing the local state, follow the README's migration and state-list steps. Compare the listed addresses with the expected stack. A state listing alone does not prove that the real infrastructure matches the configuration.

Review the root moved blocks and the upstream EKS v20 and v21 migration guides linked in the README. Preview the workflow and inspect the plan for replacements, access changes and subnet changes. Check the actual running Kubernetes version before choosing an upgrade step.

## Decision point

If initialization fails, expected addresses are missing, or the plan is unexpected, stop and investigate before any changing run. Keep the backup and consult the relevant Terraform and AWS documentation rather than editing state speculatively.

Once the plan is understood, follow [workflow run modes](workflow-run-modes.md). A later changing run makes a fresh plan, so reconfirm the account, region, inputs and intended resources before starting it.
