# Accessing the private Kubernetes API

This guide supplements the [README](../README.md) and the [private API FAQ](https://github.com/akupheaws/infra-automation-eks/discussions/5). It separates AWS identity, network reachability and Kubernetes authorization when checking access.

## Before configuring kubectl

Confirm the intended AWS account, region and cluster. Use the configured administrator identity with `eks:DescribeCluster` and a network path that can resolve and reach the private endpoint. Being able to call AWS APIs alone does not establish connectivity to the Kubernetes API.

## Configure and verify

Run the `configure_kubectl` command printed by Terraform for the intended cluster. Check the active kubeconfig context, then run `kubectl get nodes` from the same network and identity context. Treat the result as a connectivity and access check, not as a deployment step.

## If the check fails

If configuring kubeconfig fails, check the selected AWS identity, account, region and `eks:DescribeCluster` permission. A DNS error or timeout can indicate an endpoint resolution or network path problem; investigate that path rather than exposing the endpoint merely to make the check pass. An unauthorized or forbidden response calls for checking the active context and the identity's cluster access. The error and environment should guide diagnosis; these symptoms are not exclusive.

GitHub-hosted runners manage the stack through AWS APIs and do not need access to the private Kubernetes endpoint. A successful workflow therefore does not by itself prove that a workstation can reach the endpoint.
