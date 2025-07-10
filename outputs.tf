
output "tags_module" {
  description = "Tags Module in it's entirety"
  value       = module.tags
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket created for CUR reports"
  value       = aws_s3_bucket.cur_reports.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket created for CUR reports"
  value       = aws_s3_bucket.cur_reports.arn
}

output "s3_bucket_domain_name" {
  description = "Domain name of the S3 bucket"
  value       = aws_s3_bucket.cur_reports.bucket_domain_name
}

output "cur_report_definition_name" {
  description = "Name of the CUR report definition"
  value       = aws_cur_report_definition.cur_report.report_name
}

output "cur_report_definition_arn" {
  description = "ARN of the CUR report definition"
  value       = aws_cur_report_definition.cur_report.arn
}

output "report_prefix" {
  description = "Prefix used for CUR report files in S3"
  value       = local.report_prefix
}
