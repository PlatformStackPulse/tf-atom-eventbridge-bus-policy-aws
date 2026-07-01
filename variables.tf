# -----------------------------------------------------------------------------
# Module-Specific Variables
#
# Note: Standard labeling variables (enabled, namespace, tenant, environment,
# stage, name, delimiter, attributes, tags, label_order, etc.) are provided
# by context.tf via the tf-label module.
# -----------------------------------------------------------------------------

variable "event_bus_name" {
  type        = string
  description = <<-EOT
    The name of the EventBridge event bus to attach the resource-based policy to.
    Use "default" for the account's default event bus, or the name of a custom bus.
  EOT

  validation {
    condition     = length(var.event_bus_name) > 0 && length(var.event_bus_name) <= 256
    error_message = "event_bus_name must be between 1 and 256 characters."
  }
}

variable "policy" {
  type        = string
  description = <<-EOT
    The resource-based policy document (JSON) to attach to the event bus.
    Controls which principals may put events onto the bus. Typically produced
    with jsonencode(...) or an aws_iam_policy_document data source.
  EOT

  validation {
    condition     = can(jsondecode(var.policy))
    error_message = "policy must be a valid JSON document."
  }
}
