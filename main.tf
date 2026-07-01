# -----------------------------------------------------------------------------
# EventBridge Bus Resource-Based Policy
#
# Attaches a resource-based policy to an existing Amazon EventBridge event bus.
# The policy controls which principals (AWS accounts, organizations, or roles)
# may put events onto the bus.
# -----------------------------------------------------------------------------
resource "aws_cloudwatch_event_bus_policy" "this" {
  count = local.enabled ? 1 : 0

  event_bus_name = var.event_bus_name
  policy         = var.policy
}
