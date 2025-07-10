
module "cur_basic" {
  source = "../.."

  name        = "my-company"
  report_name = "my-company-cur-report"

  tags = {
    Environment = "production"
    Owner       = "finance-team"
    Purpose     = "cost-reporting"
  }
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket created for CUR reports"
  value       = module.cur_basic.s3_bucket_name
}

output "cur_report_arn" {
  description = "ARN of the CUR report definition"
  value       = module.cur_basic.cur_report_definition_arn
}
