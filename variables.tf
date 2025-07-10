
variable "name" {
  description = "Moniker to apply to all resources in the module"
  type        = string
}

variable "tags" {
  default     = {}
  description = "User-Defined tags"
  type        = map(string)
}

variable "report_name" {
  description = "Name of the Cost and Usage Report"
  type        = string
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for CUR reports. If not provided, will use '{name}-cur-reports'"
  type        = string
  default     = null
}

variable "report_prefix" {
  description = "Prefix for the CUR report files in S3"
  type        = string
  default     = null
}

variable "time_unit" {
  description = "The granularity of the line items in the report"
  type        = string
  default     = "DAILY"
  validation {
    condition     = contains(["HOURLY", "DAILY", "MONTHLY"], var.time_unit)
    error_message = "time_unit must be one of: HOURLY, DAILY, MONTHLY"
  }
}

variable "format" {
  description = "Format for the report"
  type        = string
  default     = "Parquet"
  validation {
    condition     = contains(["textORcsv", "Parquet"], var.format)
    error_message = "format must be one of: textORcsv, Parquet"
  }
}

variable "compression" {
  description = "Compression type for the report"
  type        = string
  default     = "GZIP"
  validation {
    condition     = contains(["GZIP", "ZIP", "Parquet"], var.compression)
    error_message = "compression must be one of: GZIP, ZIP, Parquet"
  }
}

variable "additional_schema_elements" {
  description = "Additional schema elements to include in the report"
  type        = set(string)
  default     = ["RESOURCES"]
  validation {
    condition     = alltrue([for element in var.additional_schema_elements : contains(["RESOURCES"], element)])
    error_message = "additional_schema_elements must contain only: RESOURCES"
  }
}

variable "additional_artifacts" {
  description = "Additional artifacts to include with the report"
  type        = set(string)
  default     = ["REDSHIFT", "QUICKSIGHT", "ATHENA"]
  validation {
    condition     = alltrue([for artifact in var.additional_artifacts : contains(["REDSHIFT", "QUICKSIGHT", "ATHENA"], artifact)])
    error_message = "additional_artifacts must contain only: REDSHIFT, QUICKSIGHT, ATHENA"
  }
}

variable "refresh_closed_reports" {
  description = "Whether to refresh closed reports"
  type        = bool
  default     = true
}

variable "report_versioning" {
  description = "Whether to create a new report version"
  type        = string
  default     = "CREATE_NEW_REPORT"
  validation {
    condition     = contains(["CREATE_NEW_REPORT", "OVERWRITE_REPORT"], var.report_versioning)
    error_message = "report_versioning must be one of: CREATE_NEW_REPORT, OVERWRITE_REPORT"
  }
}
