
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

module "tags" {
  source  = "rhythmictech/tags/terraform"
  version = "~> 1.1"

  enforce_case = "UPPER"
  names        = [var.name]
  tags         = var.tags
}

locals {
  name            = module.tags.name
  tags            = module.tags.tags_no_name
  bucket_name     = var.s3_bucket_name != null ? var.s3_bucket_name : "${local.name}-cur-reports"
  report_prefix   = var.report_prefix != null ? var.report_prefix : "reports"
  cur_service_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_partition.current.partition == "aws" ? "386209384616" : "454565029882"}:root"
}

resource "aws_s3_bucket" "cur_reports" {
  bucket = local.bucket_name
  tags   = local.tags
}

resource "aws_s3_bucket_versioning" "cur_reports" {
  bucket = aws_s3_bucket.cur_reports.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cur_reports" {
  bucket = aws_s3_bucket.cur_reports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "cur_reports" {
  bucket = aws_s3_bucket.cur_reports.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "cur_reports" {
  bucket = aws_s3_bucket.cur_reports.id
  policy = data.aws_iam_policy_document.cur_reports.json
}

data "aws_iam_policy_document" "cur_reports" {
  statement {
    sid    = "AllowCURDelivery"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["billingreports.amazonaws.com"]
    }

    actions = [
      "s3:GetBucketAcl",
      "s3:GetBucketPolicy"
    ]

    resources = [aws_s3_bucket.cur_reports.arn]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:cur:us-east-1:${data.aws_caller_identity.current.account_id}:definition/${var.report_name}"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  statement {
    sid    = "AllowCURPutObject"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["billingreports.amazonaws.com"]
    }

    actions = ["s3:PutObject"]

    resources = ["${aws_s3_bucket.cur_reports.arn}/${local.report_prefix}/*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:cur:us-east-1:${data.aws_caller_identity.current.account_id}:definition/${var.report_name}"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_cur_report_definition" "cur_report" {
  report_name                = var.report_name
  time_unit                  = var.time_unit
  format                     = var.format
  compression                = var.compression
  additional_schema_elements = var.additional_schema_elements
  s3_bucket                  = aws_s3_bucket.cur_reports.id
  s3_prefix                  = local.report_prefix
  s3_region                  = aws_s3_bucket.cur_reports.region
  additional_artifacts       = var.additional_artifacts
  refresh_closed_reports     = var.refresh_closed_reports
  report_versioning          = var.report_versioning

  depends_on = [aws_s3_bucket_policy.cur_reports]
}
