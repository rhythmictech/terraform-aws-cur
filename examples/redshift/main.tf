module "cur_redshift" {
  source = "../../"

  name        = "analytics-company"
  report_name = "analytics-company-cur-redshift"

  # RedShift-optimized configuration
  time_unit   = "HOURLY"
  format      = "textORcsv"
  compression = "GZIP"

  # Enable RedShift integration
  additional_artifacts = ["REDSHIFT"]

  # Custom S3 configuration for RedShift integration
  s3_bucket_name = "analytics-company-cur-redshift-reports"
  report_prefix  = "cur-data"

  tags = {
    Environment = "production"
    Owner       = "data-analytics-team"
    Purpose     = "redshift-cost-analysis"
    DataSource  = "cur-reports"
  }
}

# Example RedShift cluster for cost analysis
resource "aws_redshift_cluster" "cost_analysis" {
  cluster_identifier = "cost-analysis-cluster"
  database_name      = "costanalysis"
  master_username    = "admin"
  master_password    = var.redshift_master_password
  node_type          = var.redshift_node_type
  cluster_type       = var.redshift_cluster_type
  number_of_nodes    = var.redshift_cluster_type == "multi-node" ? var.redshift_number_of_nodes : null

  # Enable encryption
  encrypted = true

  # Enable logging
  logging {
    enable        = true
    bucket_name   = module.cur_redshift.s3_bucket_name
    s3_key_prefix = "redshift-logs/"
  }

  tags = {
    Environment = "production"
    Owner       = "data-analytics-team"
    Purpose     = "cost-analysis"
  }
}

# IAM role for RedShift to access CUR S3 bucket
resource "aws_iam_role" "redshift_cur_role" {
  name = "redshift-cur-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Environment = "production"
    Owner       = "data-analytics-team"
    Purpose     = "redshift-cur-access"
  }
}

# IAM policy for RedShift to read CUR data
resource "aws_iam_role_policy" "redshift_cur_policy" {
  name = "redshift-cur-access-policy"
  role = aws_iam_role.redshift_cur_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          module.cur_redshift.s3_bucket_arn,
          "${module.cur_redshift.s3_bucket_arn}/*"
        ]
      }
    ]
  })
}

# Attach the role to the RedShift cluster
resource "aws_redshift_cluster_iam_roles" "cost_analysis_roles" {
  cluster_identifier = aws_redshift_cluster.cost_analysis.cluster_identifier
  iam_role_arns      = [aws_iam_role.redshift_cur_role.arn]
}
