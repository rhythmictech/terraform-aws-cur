output "s3_bucket_name" {
  description = "Name of the S3 bucket created for CUR reports"
  value       = module.cur_redshift.s3_bucket_name
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket created for CUR reports"
  value       = module.cur_redshift.s3_bucket_arn
}

output "cur_report_arn" {
  description = "ARN of the CUR report definition"
  value       = module.cur_redshift.cur_report_definition_arn
}

output "redshift_cluster_id" {
  description = "RedShift cluster identifier"
  value       = aws_redshift_cluster.cost_analysis.cluster_identifier
}

output "redshift_cluster_endpoint" {
  description = "RedShift cluster endpoint"
  value       = aws_redshift_cluster.cost_analysis.endpoint
}

output "redshift_cluster_database" {
  description = "RedShift cluster database name"
  value       = aws_redshift_cluster.cost_analysis.database_name
}

output "redshift_iam_role_arn" {
  description = "ARN of the IAM role for RedShift S3 access"
  value       = aws_iam_role.redshift_cur_role.arn
}

output "copy_command_template" {
  description = "Template COPY command for loading CUR data into RedShift"
  value       = <<-EOT
    COPY cur_data
    FROM 's3://${module.cur_redshift.s3_bucket_name}/${module.cur_redshift.report_prefix}/'
    IAM_ROLE '${aws_iam_role.redshift_cur_role.arn}'
    FORMAT AS CSV
    GZIP
    IGNOREHEADER 1
    DATEFORMAT 'YYYY-MM-DD HH:MI:SS'
    TIMEFORMAT 'YYYY-MM-DD HH:MI:SS';
  EOT
}
