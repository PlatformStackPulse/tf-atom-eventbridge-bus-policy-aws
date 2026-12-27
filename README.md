# tf-atom-eventbridge-bus-policy-aws

[![Terraform Format](https://img.shields.io/badge/terraform-fmt-blue?logo=terraform)](https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws/actions)
[![Terraform Validate](https://img.shields.io/badge/terraform-validate-blue?logo=terraform)](https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws/actions)
[![TFLint](https://img.shields.io/badge/tflint-passing-brightgreen?logo=terraform)](https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws/actions)
[![Terraform Test](https://img.shields.io/badge/tests-2%20passed-brightgreen?logo=terraform)](https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws/actions)
[![Security Scan](https://img.shields.io/badge/trivy-passing-brightgreen?logo=aqua)](https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws/actions)
[![Conventional Commits](https://img.shields.io/badge/commits-conventional-blue?logo=conventionalcommits)](https://conventionalcommits.org)
[![Documentation](https://img.shields.io/badge/docs-terraform--docs-blue?logo=readthedocs)](https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws/actions)
[![License](https://img.shields.io/badge/license-MIT-blue?logo=opensourceinitiative)](LICENSE)

<!-- Badges: Update REPO_OWNER/REPO_NAME after creating from template -->

Terraform atom that attaches a resource-based policy to an Amazon EventBridge event bus. The policy governs which principals (AWS accounts, organizations, or roles) may `events:PutEvents` and manage rules on the target bus. Standard `null-label` context inputs (namespace, stage, name, tags, `enabled`, ...) are provided by the embedded `tf-label` module.

## Features

- **EventBridge bus policy** — Manages an `aws_cloudwatch_event_bus_policy` on the default or any custom event bus
- **JSON policy pass-through** — Accepts any valid resource-based policy document (typically from `jsonencode(...)` or an `aws_iam_policy_document`)
- **Conditional creation** — `enabled = false` provisions nothing (all resources are counted)
- **tf-label context** — Consistent naming/tagging via the standard `null-label` interface
- **Input validation** — Rejects empty bus names and non-JSON policy documents at plan time
- **Native Terraform testing** — Real `terraform test` unit suite with a mock AWS provider
- **CI/CD ready** — Format, validate, TFLint, `terraform test`, Trivy, and terraform-docs gates

## CI Pipeline

When a PR is merged to `main`, all CI checks run automatically. On success, a release is created:

```
PR merged → CI runs → All pass → Auto-tag (semver) → GitHub Release
```

| Check | Description | Status |
|-------|-------------|--------|
| Format | `terraform fmt -check -recursive` | Must pass |
| Validate | `terraform validate` on module + examples | Must pass |
| Lint | TFLint with AWS ruleset (preset "all") | Must pass |
| Test | `terraform test` with mock providers | Must pass |
| Security | Trivy IaC scan (HIGH/CRITICAL) | Must pass |
| Docs | terraform-docs freshness check | Must pass |
| Commit Lint | Conventional commit format (PR only) | Must pass |

## Quick Start

### Create a New Module

```bash
# Create repo from template (name MUST follow: terraform-<PROVIDER>-<NAME>)
gh repo create PlatformStackPulse/terraform-aws-my-module --template PlatformStackPulse/Terraform-module-base-template --public

# Clone
git clone git@github.com:PlatformStackPulse/terraform-aws-my-module.git
cd terraform-aws-my-module

# Install tools and hooks
make dev-setup
make hooks

# Run all checks
make all
```

### Customise the Template

1. Replace the example S3 resources in `main.tf` with your actual resources
2. Update `variables.tf`, `outputs.tf`, and `versions.tf`
3. Write tests in `tests/unit/main_test.tftest.hcl`
4. Update `examples/complete/` with real usage
5. Update `.github/CODEOWNERS`
6. Update this `README.md`

See [TEMPLATE_GUIDE.md](TEMPLATE_GUIDE.md) for detailed instructions.

## Usage

```hcl
module "event_bus_policy" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-eventbridge-bus-policy-aws.git?ref=v1.0.1"

  # tf-label context
  namespace = "eg"
  stage     = "prod"
  name      = "orders"

  # module-specific required inputs
  event_bus_name = "orders-event-bus"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowPartnerAccountToPutEvents"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::123456789012:root" }
        Action    = "events:PutEvents"
        Resource  = "arn:aws:events:eu-west-1:123456789012:event-bus/orders-event-bus"
      }
    ]
  })

  tags = {
    Project = "orders-platform"
    Owner   = "platform-engineering"
  }
}
```

To provision nothing (e.g. behind a feature flag), set `enabled = false`.

## Module Structure

```
├── main.tf           # Primary resource definitions
├── variables.tf      # Input variables
├── outputs.tf        # Output values
├── versions.tf       # Terraform and provider version constraints
├── locals.tf         # Local values and naming conventions
├── data.tf           # Data sources
├── examples/         # Usage examples for consumers
│   └── complete/     # Full-featured example
├── tests/            # Terraform native tests
│   ├── unit/         # Unit tests with mock providers
│   └── integration/  # Integration tests (real AWS)
├── .github/          # GitHub Actions + templates
├── scripts/          # Automation scripts
└── Makefile          # Build automation
```

## Make Targets

```
make help              Show all targets
make init              Initialize the module
make fmt               Format all Terraform files
make fmt-check         Check formatting (CI mode)
make validate          Validate the module
make lint              Run TFLint
make test              Run all tests
make test-unit         Run unit tests only
make test-integration  Run integration tests
make security          Run Trivy security scan
make docs              Generate terraform-docs
make clean             Remove .terraform dirs
make all               Run all checks
make dev-setup         Install development tools
make hooks             Install pre-commit hooks
make changelog         Regenerate CHANGELOG.md
make version           Show current version
make release           Create version tag (BUMP=patch|minor|major)
```

## Publishing

### Terraform Registry (Public)

The [Terraform Registry](https://registry.terraform.io) automatically publishes new versions when you create a GitHub Release:

1. **Name your repo** following the convention: `terraform-<PROVIDER>-<NAME>` (e.g., `terraform-aws-vpc`)
2. **Connect** at [registry.terraform.io/github/create](https://registry.terraform.io/github/create)
3. **Tag and release** — every semver tag (`v1.0.0`) is auto-published

### Terraform Cloud / Enterprise (Private)

1. Connect your VCS provider in TFC/TFE settings
2. Create a Module in the private registry pointing to this repo
3. Semver tags trigger automatic version publication

### JFrog Artifactory

Set these repository variables/secrets in GitHub:
- `ARTIFACTORY_ENABLED` = `true` (variable)
- `ARTIFACTORY_URL` — e.g., `https://myorg.jfrog.io/artifactory` (variable)
- `ARTIFACTORY_REPO` — e.g., `terraform-modules` (variable)
- `ARTIFACTORY_TOKEN` (secret)

### GitLab Terraform Registry

To publish to GitLab, add a `publish-gitlab` job in `.github/workflows/auto-release.yml` and set:
- `GITLAB_TOKEN` (secret)
- `GITLAB_PROJECT_ID` (variable)

## CI/CD Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `ci.yml` | Push (all branches), PR to main, manual | Format, validate, lint, test, security |
| `auto-release.yml` | CI passes on main | Auto-tag stable release + GitHub Release + artifacts |
| `preview-release.yml` | CI passes on feature branch | Create pre-release with branch version |
| `codeql.yml` | Weekly + push main | SAST security analysis |
| `dependencies.yml` | Weekly | Check for provider updates |
| `changelog.yml` | Push main | Auto-update CHANGELOG.md |
| `version-bump.yml` | Manual | Bump patch/minor/major version |

## Git & Release Strategy

This template follows **Trunk-Based Development with Preview Artifacts**.

### Versioning

All versions follow [Semantic Versioning 2.0.0](https://semver.org/):

| Type | Format | Example | Source |
|------|--------|---------|--------|
| Stable | `MAJOR.MINOR.PATCH` | `v1.4.0` | main branch |
| Preview | `MAJOR.MINOR.PATCH-BRANCH.RUN` | `v1.5.0-feat-add-ecs.12` | feature branch |

### Release Flow

```
Developer creates feature branch (feat/*, fix/*, feature/*)
        ↓
Push triggers CI (format, validate, lint, test, security)
        ↓
CI passes → Preview Release created (pre-release tag)
        ↓
Other branches/environments can consume preview version
        ↓
PR merged to main
        ↓
CI runs on main → Auto Release creates stable tag + GitHub Release + artifacts
```

### Consuming Modules

**Stable release (production):**
```hcl
module "this" {
  source = "github.com/ORG/REPO?ref=v1.4.0"
}
```

**Preview release (testing/integration):**
```hcl
module "this" {
  source = "github.com/ORG/REPO?ref=v1.5.0-feat-add-ecs.12"
}
```

### Version Bump Rules (Conventional Commits)

| Commit prefix | Bump | Example |
|---------------|------|---------|
| `feat!:` or `BREAKING CHANGE` | Major | `v1.0.0` → `v2.0.0` |
| `feat:` | Minor | `v1.4.0` → `v1.5.0` |
| `fix:`, `docs:`, `chore:`, etc. | Patch | `v1.4.0` → `v1.4.1` |

## Pre-Commit Hooks

Installed via `make hooks`. Runs on every commit:

- `terraform_fmt` — Format check
- `terraform_validate` — Syntax validation
- `terraform_tflint` — Linting with AWS rules
- `terraform_docs` — Auto-generate documentation
- `terraform_trivy` — Security scanning (HIGH/CRITICAL)
- `gitlint` — Conventional commit message validation

## Module Documentation

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0.0 |

### Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0.0 |

### Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_this"></a> [this](#module\_this) | git::https://github.com/PlatformStackPulse/tf-label.git | v1.0.0 |

### Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_event_bus_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_bus_policy) | resource |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_event_bus_name"></a> [event\_bus\_name](#input\_event\_bus\_name) | The name of the EventBridge event bus to attach the resource-based policy to.<br/>Use "default" for the account's default event bus, or the name of a custom bus. | `string` | n/a | yes |
| <a name="input_policy"></a> [policy](#input\_policy) | The resource-based policy document (JSON) to attach to the event bus.<br/>Controls which principals may put events onto the bus. Typically produced<br/>with jsonencode(...) or an aws\_iam\_policy\_document data source. | `string` | n/a | yes |
| <a name="input_attributes"></a> [attributes](#input\_attributes) | ID element. Additional attributes (e.g. `workers` or `cluster`) to add to `id`,<br/>in the order they appear in the list. New attributes are appended to the<br/>end of the list. The elements of the list are joined by the `delimiter`<br/>and treated as a single ID element. | `list(string)` | `[]` | no |
| <a name="input_context"></a> [context](#input\_context) | Single object for setting entire context at once.<br/>See description of individual variables for details.<br/>Leave string and numeric variables as `null` to use default value.<br/>Individual variable settings (non-null) override settings in context object,<br/>except for attributes and tags, which are merged. | <pre>object({<br/>    enabled             = optional(bool, true)<br/>    namespace           = optional(string, null)<br/>    tenant              = optional(string, null)<br/>    environment         = optional(string, null)<br/>    stage               = optional(string, null)<br/>    name                = optional(string, null)<br/>    delimiter           = optional(string, null)<br/>    attributes          = optional(list(string), [])<br/>    tags                = optional(map(string), {})<br/>    label_order         = optional(list(string), null)<br/>    regex_replace_chars = optional(string, null)<br/>    id_length_limit     = optional(number, null)<br/>    label_key_case      = optional(string, null)<br/>    label_value_case    = optional(string, null)<br/>    labels_as_tags      = optional(set(string), null)<br/>    descriptor_formats = optional(map(object({<br/>      format = string<br/>      labels = list(string)<br/>    })), {})<br/>  })</pre> | `{}` | no |
| <a name="input_delimiter"></a> [delimiter](#input\_delimiter) | Delimiter to be used between ID elements.<br/>Defaults to `-` (hyphen). Set to `""` to use no delimiter at all. | `string` | `null` | no |
| <a name="input_descriptor_formats"></a> [descriptor\_formats](#input\_descriptor\_formats) | Describe additional descriptors to be output in the `descriptors` output map.<br/>Map of maps. Keys are names of descriptors. Values are maps of the form<br/>`{<br/>   format = string<br/>   labels = list(string)<br/>}`<br/>`format` is a Terraform format string to be passed to the `format()` function.<br/>`labels` is a list of labels, in order, to pass to `format()` function.<br/>Label values will be normalized before being passed to `format()` so they will be<br/>identical to how they appear in `id`.<br/>Default is `{}` (`descriptors` output will be empty). | <pre>map(object({<br/>    format = string<br/>    labels = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Set to false to prevent the module from creating any resources. | `bool` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | ID element. Usually used for region e.g. 'uw2', 'us-west-2', OR role 'prod', 'staging', 'dev', 'UAT'. | `string` | `null` | no |
| <a name="input_id_length_limit"></a> [id\_length\_limit](#input\_id\_length\_limit) | Limit `id` to this many characters (minimum 6).<br/>Set to `0` for unlimited length.<br/>Set to `null` to keep the existing setting, which defaults to `0`.<br/>Does not affect `id_full`. | `number` | `null` | no |
| <a name="input_label_key_case"></a> [label\_key\_case](#input\_label\_key\_case) | Controls the letter case of the `tags` keys (label names) for tags generated by this module.<br/>Does not affect keys of tags passed in via the `tags` input.<br/>Possible values: `lower`, `title`, `upper`.<br/>Default value: `title`. | `string` | `null` | no |
| <a name="input_label_order"></a> [label\_order](#input\_label\_order) | The order in which the labels (ID elements) appear in the `id`.<br/>Defaults to ["namespace", "environment", "stage", "name", "attributes"].<br/>You can omit any of the 6 labels ("tenant" is the 6th), but at least one must be present. | `list(string)` | `null` | no |
| <a name="input_label_value_case"></a> [label\_value\_case](#input\_label\_value\_case) | Controls the letter case of ID elements (labels) as included in `id`,<br/>set as tag values, and output by this module individually.<br/>Does not affect values of tags passed in via the `tags` input.<br/>Possible values: `lower`, `title`, `upper` and `none` (no transformation).<br/>Set this to `title` and set `delimiter` to `""` to yield Pascal Case IDs.<br/>Default value: `lower`. | `string` | `null` | no |
| <a name="input_labels_as_tags"></a> [labels\_as\_tags](#input\_labels\_as\_tags) | Set of labels (ID elements) to include as tags in the `tags` output.<br/>Default is to include all labels.<br/>Tags with empty values will not be included in the `tags` output.<br/>Set to `[]` to suppress all generated tags.<br/>Note: The value of the `name` tag, if included, will be the `id`, not the `name`. | `set(string)` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | ID element. Usually the component or solution name, e.g. 'app' or 'jenkins'.<br/>This is the only ID element not also included as a `tag`.<br/>The "name" tag is set to the full `id` string. There is no tag with the value of the `name` input. | `string` | `null` | no |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | ID element. Usually an abbreviation of your organization name, e.g. 'eg' or 'cp', to help ensure generated IDs are globally unique. | `string` | `null` | no |
| <a name="input_regex_replace_chars"></a> [regex\_replace\_chars](#input\_regex\_replace\_chars) | Terraform regular expression (regex) string.<br/>Characters matching the regex will be removed from the ID elements.<br/>If not set, `"/[^a-zA-Z0-9-]/"` is used to remove all characters other than hyphens, letters and digits. | `string` | `null` | no |
| <a name="input_stage"></a> [stage](#input\_stage) | ID element. Usually used to indicate role, e.g. 'prod', 'staging', 'source', 'build', 'test', 'deploy', 'release'. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags (e.g. `{'BusinessUnit': 'XYZ'}`).<br/>Neither the tag keys nor the tag values will be modified by this module. | `map(string)` | `{}` | no |
| <a name="input_tenant"></a> [tenant](#input\_tenant) | ID element. A customer identifier, indicating who this instance of a resource is for. | `string` | `null` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_enabled"></a> [enabled](#output\_enabled) | Whether the module is enabled. |
| <a name="output_event_bus_name"></a> [event\_bus\_name](#output\_event\_bus\_name) | The name of the event bus the policy is attached to (null when disabled). |
| <a name="output_id"></a> [id](#output\_id) | The tf-label generated identifier for this module instance. |
| <a name="output_policy_id"></a> [policy\_id](#output\_policy\_id) | The ID (event bus name) of the attached bus policy (null when disabled). |
<!-- END_TF_DOCS -->

## Tests

Native `terraform test` unit tests live in [`tests/unit/main_test.tftest.hcl`](tests/unit/main_test.tftest.hcl). They use a `mock_provider "aws"` (no real AWS calls, no credentials) and assert only on plan-known values — the `tf-label` id, input pass-throughs, resource counts, and the `enabled` flag.

```bash
terraform init -backend=false
terraform test -test-directory=tests/unit          # or: make test-unit
```

Covered cases:

| Run | Command | Asserts |
|-----|---------|---------|
| `creates_when_enabled` | `plan` | `enabled == true`, `id == "eg-test-thing"`, `event_bus_name` pass-through, exactly one policy resource planned |
| `disabled_creates_nothing` | `plan` (`enabled = false`) | zero policy resources planned, `policy_id == null` |

Integration tests against real AWS are stubbed in [`tests/integration/main_test.tftest.hcl`](tests/integration/main_test.tftest.hcl) and run with `terraform test -test-directory=tests/integration`.

## Learning Materials

| Document | Description |
|----------|-------------|
| [docs/TERRAFORM_FLAGS.md](docs/TERRAFORM_FLAGS.md) | Terraform CLI flags reference (`-refresh`, `-upgrade`, etc.) |
| [docs/TFENV.md](docs/TFENV.md) | tfenv version manager guide |
| [docs/MAKEFILE_ENV.md](docs/MAKEFILE_ENV.md) | Makefile targets and `.env` configuration |
| [TEMPLATE_GUIDE.md](TEMPLATE_GUIDE.md) | Step-by-step guide to customise this template |
| [WORKFLOW.md](WORKFLOW.md) | Branching strategy and CI/CD pipeline |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Development workflow and guidelines |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development workflow and guidelines.

## Security

See [SECURITY.md](SECURITY.md) for vulnerability reporting.

## License

[MIT](LICENSE)
