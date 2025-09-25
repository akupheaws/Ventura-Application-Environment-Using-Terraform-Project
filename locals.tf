locals {
  # Consistent name seed for all resources
  name_prefix = "${var.project_name}-${var.environment}"

  # Global tags applied everywhere (adds a Name tag, then merges your required tags)
  tags = merge(
    { Name = local.name_prefix },
    var.tags
  )
}
