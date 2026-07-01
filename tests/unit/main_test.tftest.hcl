# Unit Tests for tf-atom-eventbridge-bus-policy-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose
#
# Assertions target plan-KNOWN values only (the tf-label id string, input
# pass-throughs, resource counts, and the enabled flag). Computed values such
# as the policy's real id/arn are unknown under a mock provider, so they are
# not asserted on here.

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required inputs
  event_bus_name = "default"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowAccountToPutEvents"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::123456789012:root" }
        Action    = "events:PutEvents"
        Resource  = "arn:aws:events:eu-west-1:123456789012:event-bus/default"
      }
    ]
  })
}

# ---------------------------------------------------------------------------
# Test: module creates the bus policy when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should be enabled by default."
  }

  assert {
    condition     = output.id == "eg-test-thing"
    error_message = "tf-label id should be 'eg-test-thing' for namespace=eg, stage=test, name=thing."
  }

  assert {
    condition     = output.event_bus_name == "default"
    error_message = "event_bus_name output should pass through the input value 'default'."
  }

  assert {
    condition     = length(aws_cloudwatch_event_bus_policy.this) == 1
    error_message = "Exactly one bus policy resource should be planned when enabled."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_cloudwatch_event_bus_policy.this) == 0
    error_message = "No bus policy resource should be planned when enabled = false."
  }

  assert {
    condition     = output.policy_id == null
    error_message = "policy_id output should be null when the module is disabled."
  }
}
