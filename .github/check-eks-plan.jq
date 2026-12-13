# Keep control-plane deletion in the decommission workflow.
def check_cluster:
  if .actions | index("delete") then
    error("Provisioning would delete or replace the EKS cluster. Review the migration plan.")
  elif .before == null or .before.version == .after.version then
    true
  else
    (.before.version | split(".") | map(tonumber)) as $current |
    (.after.version | split(".") | map(tonumber)) as $target |
    if $target == [$current[0], $current[1] + 1] then
      true
    elif $target < $current then
      error("Provisioning cannot downgrade the EKS cluster from \(.before.version) to \(.after.version).")
    else
      error("Cannot upgrade from \(.before.version) to \(.after.version) in one step. Set kubernetes_version to \($current[0]).\($current[1] + 1).")
    end
  end;

all(.resource_changes[]? | select(.mode == "managed" and .type == "aws_eks_cluster"); .change | check_cluster)
