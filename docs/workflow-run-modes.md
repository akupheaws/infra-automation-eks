# EKS workflow run modes

Use this guide to distinguish a preview from a changing run. The [README](../README.md) describes setup and inputs; the [preview FAQ](https://github.com/akupheaws/infra-automation-eks/discussions/3) explains plan reuse.

| Workflow | Preview | Changing run |
| --- | --- | --- |
| Provision EKS | Leave Apply unchecked | Check Apply |
| Decommission EKS | Choose PLAN | Choose DESTROY |

## What the preview means

Each workflow run creates a fresh plan. A later run with Apply checked or DESTROY selected creates and applies a new plan in that same run, without another approval step. It does not execute the previously previewed plan.

State, inputs or AWS resources can change between runs. Review the preview, then reconfirm the AWS account, region, inputs and intended resources before starting a changing run. Do not treat an earlier preview as a guarantee of the later plan.

For a multi-minor upgrade, see the [upgrade runbook](eks-upgrade-runbook.md). Before decommissioning, consult the [decommission checklist](decommission-checklist.md).
