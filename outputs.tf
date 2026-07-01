output "enabled" {
  description = "Whether the module is enabled."
  value       = local.enabled
}

output "id" {
  description = "The tf-label generated identifier for this module instance."
  value       = module.this.id
}

output "event_bus_name" {
  description = "The name of the event bus the policy is attached to (null when disabled)."
  value       = local.enabled ? var.event_bus_name : null
}

output "policy_id" {
  description = "The ID (event bus name) of the attached bus policy (null when disabled)."
  value       = local.enabled ? one(aws_cloudwatch_event_bus_policy.this[*].id) : null
}
