# Basic Example

This example demonstrates the basic usage of the AWS Cost and Usage Reporting (CUR) Terraform module.

## Usage

```hcl
module "cur_basic" {
  source = "../../"

  name        = "my-company"
  report_name = "my-company-cur-report"

  tags = {
    Environment = "production"
    Owner       = "finance-team"
    Purpose     = "cost-reporting"
  }
}
```

## What this creates

- An S3 bucket named `MY-COMPANY-cur-reports` (note the uppercase naming convention)
- A CUR report definition named `my-company-cur-report`
- Appropriate bucket policies for the AWS Cost and Usage Reporting service to deliver reports
- Security configurations including:
  - Bucket encryption (AES256)
  - Versioning enabled
  - Public access blocked

## Outputs

- `s3_bucket_name`: Name of the created S3 bucket
- `cur_report_arn`: ARN of the CUR report definition

## Report Configuration

This example uses the module's default settings:
- **Time Unit**: DAILY
- **Format**: Parquet
- **Compression**: GZIP
- **Additional Schema Elements**: RESOURCES
- **Additional Artifacts**: REDSHIFT, QUICKSIGHT, ATHENA
- **Refresh Closed Reports**: true
- **Report Versioning**: CREATE_NEW_REPORT

## Running the Example

```bash
terraform init
terraform plan
terraform apply
```

Note: CUR reports can only be created in the `us-east-1` region, but the S3 bucket can be in any region.
