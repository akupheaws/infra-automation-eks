# EKS minor-version upgrade runbook

This guide summarizes the repository's Provision EKS workflow for upgrades spanning multiple Kubernetes minor versions. See the [README](../README.md) and the [upgrade FAQ](https://github.com/akupheaws/infra-automation-eks/discussions/6) for context.

## Before starting

Identify the current and desired cluster versions, the intended AWS account and region, and the workflow inputs. Review Kubernetes and EKS compatibility for workloads, add-ons and clients before each step. Arrange an appropriate change window and recovery plan.

## Advance one minor at a time

Supply each intermediate version to Provision EKS separately. For example, to move from 1.35 to 1.37, target 1.36 first, then 1.37. The workflow rejects skipped minors, downgrades and cluster replacement.

For each target, run with Apply unchecked to preview. Review the plan and intended resources, then rerun with Apply checked when ready. The changing run creates a fresh plan rather than reusing the preview, so reconfirm the account, region and inputs before starting it.

After each step, verify the cluster and workloads are healthy before proceeding to the next version. Stop and investigate unexpected changes or failures rather than continuing the sequence.
