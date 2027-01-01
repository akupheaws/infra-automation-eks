# EKS decommission readiness

This checklist supplements the [README](../README.md) and the [decommission FAQ](https://github.com/akupheaws/infra-automation-eks/discussions/4). Review the workflow and a preview plan for the target environment; a changing run generates a new plan.

## Prepare

Inventory workload data and dependencies, back up what must be retained, and verify recovery. Remove Kubernetes-managed load balancers and other external resources intended for decommissioning first. Confirm the AWS account, region, state and workflow inputs, and identify the intended scope.

## Preview

Run Decommission EKS with PLAN to inspect the destroy plan. PLAN deletes nothing. Review the planned removals, including the VPC managed by the root state; stop and investigate unexpected changes before proceeding.

## Changing run

A later DESTROY run creates a fresh plan and applies it without another approval step; it does not reuse the preview. Reconfirm the account, region, inputs and intended scope before starting it.

## Verify

Check the workflow result and the remaining resource inventory. DESTROY removes resources managed by the root state; the OIDC role and state bucket remain. Check separately for external resources and retained backups.
