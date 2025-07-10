# terraform-aws-cur
Terraform module for AWS Cost and Usage Reporting (CUR) setup including S3 bucket creation and configuration.

[![tflint](https://github.com/rhythmictech/terraform-aws-cur/workflows/tflint/badge.svg?branch=master&event=push)](https://github.com/rhythmictech/terraform-aws-cur/actions?query=workflow%3Atflint+event%3Apush+branch%3Amaster)
[![trivy](https://github.com/rhythmictech/terraform-aws-cur/workflows/trivy/badge.svg?branch=master&event=push)](https://github.com/rhythmictech/terraform-aws-cur/actions?query=workflow%3Atrivy+event%3Apush+branch%3Amaster)
[![yamllint](https://github.com/rhythmictech/terraform-aws-cur/workflows/yamllint/badge.svg?branch=master&event=push)](https://github.com/rhythmictech/terraform-aws-cur/actions?query=workflow%3Ayamllint+event%3Apush+branch%3Amaster)
[![misspell](https://github.com/rhythmictech/terraform-aws-cur/workflows/misspell/badge.svg?branch=master&event=push)](https://github.com/rhythmictech/terraform-aws-cur/actions?query=workflow%3Amisspell+event%3Apush+branch%3Amaster)
[![pre-commit-check](https://github.com/rhythmictech/terraform-aws-cur/workflows/pre-commit-check/badge.svg?branch=master&event=push)](https://github.com/rhythmictech/terraform-aws-cur/actions?query=workflow%3Apre-commit-check+event%3Apush+branch%3Amaster)
<a href="https://twitter.com/intent/follow?screen_name=RhythmicTech"><img src="https://img.shields.io/twitter/follow/RhythmicTech?style=social&logo=twitter" alt="follow on Twitter"></a>

## Example
```hcl
module "cur_reports" {
  source = "rhythmictech/cur/aws"

  name        = "my-company"
  report_name = "my-company-cur-report"

  tags = {
    Environment = "production"
    Owner       = "finance-team"
  }
}
```

## About
This module creates and configures AWS Cost and Usage Reports (CUR), including:

- **S3 Bucket**: Secure, encrypted bucket for storing CUR reports
- **CUR Report Definition**: Configured with sensible defaults for most use cases
- **Bucket Policies**: Proper IAM policies for AWS billing service access
- **Security**: Encryption, versioning, and public access blocking
- **Multi-partition Support**: Works with AWS, AWS GovCloud, and AWS China partitions

## Features

- **Opinionated Defaults**: Uses Parquet format, daily granularity, and includes resource details
- **Flexible Configuration**: Override defaults when needed for specific requirements
- **Security Best Practices**: Encryption at rest, versioning, and restricted access
- **Multi-partition Ready**: Automatically detects and supports alternate AWS partitions
- **Easy to Use**: Minimal required configuration - just provide a name and report name

## Important Notes

- **Region Requirement**: CUR reports can only be created in the `us-east-1` region
- **Account Limit**: Each AWS account can have up to 5 CUR reports
- **Report Delivery**: Reports are delivered to S3 typically within 24 hours
- **Billing Impact**: There are no charges for CUR reports, but S3 storage costs apply

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.2.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_tags"></a> [tags](#module\_tags) | rhythmictech/tags/terraform | ~> 1.1 |

## Resources

| Name | Type |
|------|------|
| [aws_cur_report_definition.cur_report](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cur_report_definition) | resource |
| [aws_s3_bucket.cur_reports](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_policy.cur_reports](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.cur_reports](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.cur_reports](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.cur_reports](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.cur_reports](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_additional_artifacts"></a> [additional\_artifacts](#input\_additional\_artifacts) | Additional artifacts to include with the report | `set(string)` | <pre>[<br>  "REDSHIFT",<br>  "QUICKSIGHT",<br>  "ATHENA"<br>]</pre> | no |
| <a name="input_additional_schema_elements"></a> [additional\_schema\_elements](#input\_additional\_schema\_elements) | Additional schema elements to include in the report | `set(string)` | <pre>[<br>  "RESOURCES"<br>]</pre> | no |
| <a name="input_compression"></a> [compression](#input\_compression) | Compression type for the report | `string` | `"GZIP"` | no |
| <a name="input_format"></a> [format](#input\_format) | Format for the report | `string` | `"Parquet"` | no |
| <a name="input_name"></a> [name](#input\_name) | Moniker to apply to all resources in the module | `string` | n/a | yes |
| <a name="input_refresh_closed_reports"></a> [refresh\_closed\_reports](#input\_refresh\_closed\_reports) | Whether to refresh closed reports | `bool` | `true` | no |
| <a name="input_report_name"></a> [report\_name](#input\_report\_name) | Name of the Cost and Usage Report | `string` | n/a | yes |
| <a name="input_report_prefix"></a> [report\_prefix](#input\_report\_prefix) | Prefix for the CUR report files in S3 | `string` | `null` | no |
| <a name="input_report_versioning"></a> [report\_versioning](#input\_report\_versioning) | Whether to create a new report version | `string` | `"CREATE_NEW_REPORT"` | no |
| <a name="input_s3_bucket_name"></a> [s3\_bucket\_name](#input\_s3\_bucket\_name) | Name of the S3 bucket for CUR reports. If not provided, will use '{name}-cur-reports' | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | User-Defined tags | `map(string)` | `{}` | no |
| <a name="input_time_unit"></a> [time\_unit](#input\_time\_unit) | The granularity of the line items in the report | `string` | `"DAILY"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_cur_report_definition_arn"></a> [cur\_report\_definition\_arn](#output\_cur\_report\_definition\_arn) | ARN of the CUR report definition |
| <a name="output_cur_report_definition_name"></a> [cur\_report\_definition\_name](#output\_cur\_report\_definition\_name) | Name of the CUR report definition |
| <a name="output_report_prefix"></a> [report\_prefix](#output\_report\_prefix) | Prefix used for CUR report files in S3 |
| <a name="output_s3_bucket_arn"></a> [s3\_bucket\_arn](#output\_s3\_bucket\_arn) | ARN of the S3 bucket created for CUR reports |
| <a name="output_s3_bucket_domain_name"></a> [s3\_bucket\_domain\_name](#output\_s3\_bucket\_domain\_name) | Domain name of the S3 bucket |
| <a name="output_s3_bucket_name"></a> [s3\_bucket\_name](#output\_s3\_bucket\_name) | Name of the S3 bucket created for CUR reports |
| <a name="output_tags_module"></a> [tags\_module](#output\_tags\_module) | Tags Module in it's entirety |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Getting Started
This workflow has a few prerequisites which are installed through the `./bin/install-x.sh` scripts and are linked below. The install script will also work on your local machine. 

- [pre-commit](https://pre-commit.com)
- [terraform](https://terraform.io)
- [tfenv](https://github.com/tfutils/tfenv)
- [terraform-docs](https://github.com/segmentio/terraform-docs)
- [trivy]([https://github.com/tfsec/tfsec](https://github.com/aquasecurity/trivy))
- [tflint](https://github.com/terraform-linters/tflint)

We use `tfenv` to manage `terraform` versions, so the version is defined in the `versions.tf` and `tfenv` installs the latest compliant version.
`pre-commit` is like a package manager for scripts that integrate with git hooks. We use them to run the rest of the tools before apply. 
`terraform-docs` creates the beautiful docs (above),  `tfsec` scans for security no-nos, `tflint` scans for best practices. 
