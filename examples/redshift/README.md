# RedShift Integration Example

This example demonstrates how to configure AWS Cost and Usage Reports (CUR) with RedShift support for advanced cost analysis and data warehousing.

## Features

This example includes:
- **CUR configuration optimized for RedShift** with hourly granularity and CSV format
- **RedShift cluster** configured for cost analysis workloads
- **IAM roles and policies** for secure S3 access from RedShift
- **Logging configuration** to store RedShift logs alongside CUR data

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   AWS Billing   │───▶│   S3 Bucket     │───▶│  RedShift       │
│   Service       │    │   (CUR Data)    │    │  Cluster        │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │
                              ▼
                       ┌─────────────────┐
                       │  Cost Analysis  │
                       │  Dashboards     │
                       └─────────────────┘
```

## Configuration Details

### CUR Settings for RedShift
- **Time Unit**: `HOURLY` - Provides detailed granularity for analysis
- **Format**: `textORcsv` - CSV format compatible with RedShift COPY command
- **Compression**: `GZIP` - Reduces storage costs and transfer time
- **Additional Artifacts**: `REDSHIFT` - Enables RedShift-specific optimizations

### RedShift Cluster
- **Node Type**: `dc2.large` - Optimized for data warehousing workloads
- **Cluster Type**: `single-node` - Cost-effective for small to medium datasets
- **Encryption**: Enabled for data at rest
- **Logging**: Configured to store logs in the same S3 bucket

## Usage

```hcl
module "cur_redshift" {
  source = "../../"

  name        = "analytics-company"
  report_name = "analytics-company-cur-redshift"

  # RedShift-optimized configuration
  time_unit  = "HOURLY"
  format     = "textORcsv"
  compression = "GZIP"

  # Enable RedShift integration
  additional_artifacts = ["REDSHIFT"]

  tags = {
    Environment = "production"
    Owner       = "data-analytics-team"
    Purpose     = "redshift-cost-analysis"
  }
}
```

## Loading CUR Data into RedShift

Once the infrastructure is deployed, you can load CUR data into RedShift using SQL commands:

```sql
-- Create a table for CUR data
CREATE TABLE cur_data (
    identity_line_item_id VARCHAR(256),
    identity_time_interval VARCHAR(256),
    bill_invoice_id VARCHAR(256),
    bill_billing_entity VARCHAR(256),
    bill_bill_type VARCHAR(256),
    bill_payer_account_id VARCHAR(256),
    bill_billing_period_start_date TIMESTAMP,
    bill_billing_period_end_date TIMESTAMP,
    line_item_usage_account_id VARCHAR(256),
    line_item_line_item_type VARCHAR(256),
    line_item_usage_start_date TIMESTAMP,
    line_item_usage_end_date TIMESTAMP,
    line_item_product_code VARCHAR(256),
    line_item_usage_type VARCHAR(256),
    line_item_operation VARCHAR(256),
    line_item_availability_zone VARCHAR(256),
    line_item_resource_id VARCHAR(256),
    line_item_usage_amount DECIMAL(18,9),
    line_item_normalization_factor DECIMAL(18,9),
    line_item_normalized_usage_amount DECIMAL(18,9),
    line_item_currency_code VARCHAR(256),
    line_item_unblended_rate DECIMAL(18,9),
    line_item_unblended_cost DECIMAL(18,9),
    line_item_blended_rate DECIMAL(18,9),
    line_item_blended_cost DECIMAL(18,9),
    line_item_line_item_description VARCHAR(256),
    line_item_tax_type VARCHAR(256),
    line_item_legal_entity VARCHAR(256),
    product_product_name VARCHAR(256),
    product_product_family VARCHAR(256),
    product_servicecode VARCHAR(256),
    product_servicename VARCHAR(256),
    product_region VARCHAR(256),
    pricing_rate_id VARCHAR(256),
    pricing_currency VARCHAR(256),
    pricing_public_on_demand_cost DECIMAL(18,9),
    pricing_public_on_demand_rate DECIMAL(18,9),
    pricing_term VARCHAR(256),
    pricing_unit VARCHAR(256),
    reservation_amortized_upfront_cost_for_usage DECIMAL(18,9),
    reservation_amortized_upfront_fee_for_billing_period DECIMAL(18,9),
    reservation_effective_cost DECIMAL(18,9),
    reservation_end_time TIMESTAMP,
    reservation_modification_status VARCHAR(256),
    reservation_normalized_units_per_reservation DECIMAL(18,9),
    reservation_number_of_reservations DECIMAL(18,9),
    reservation_recurring_fee_for_usage DECIMAL(18,9),
    reservation_start_time TIMESTAMP,
    reservation_subscription_id VARCHAR(256),
    reservation_total_reserved_normalized_units DECIMAL(18,9),
    reservation_total_reserved_units DECIMAL(18,9),
    reservation_units_per_reservation DECIMAL(18,9),
    reservation_unused_amortized_upfront_fee_for_billing_period DECIMAL(18,9),
    reservation_unused_normalized_unit_quantity DECIMAL(18,9),
    reservation_unused_quantity DECIMAL(18,9),
    reservation_unused_recurring_fee DECIMAL(18,9),
    reservation_upfront_value DECIMAL(18,9),
    savings_plan_total_commitment_to_date DECIMAL(18,9),
    savings_plan_savings_plan_a_r_n VARCHAR(256),
    savings_plan_savings_plan_rate DECIMAL(18,9),
    savings_plan_used_commitment DECIMAL(18,9),
    savings_plan_savings_plan_effective_cost DECIMAL(18,9),
    savings_plan_amortized_upfront_commitment_for_billing_period DECIMAL(18,9),
    savings_plan_recurring_commitment_for_billing_period DECIMAL(18,9)
);

-- Load data from S3 (replace with your actual S3 path)
COPY cur_data 
FROM 's3://analytics-company-cur-redshift-reports/cur-data/'
IAM_ROLE 'arn:aws:iam::123456789012:role/redshift-cur-access-role'
FORMAT AS CSV
GZIP
IGNOREHEADER 1
DATEFORMAT 'YYYY-MM-DD HH:MI:SS'
TIMEFORMAT 'YYYY-MM-DD HH:MI:SS';
```

## Sample Analysis Queries

### Top 10 Most Expensive Services
```sql
SELECT 
    product_servicename,
    SUM(line_item_blended_cost) as total_cost
FROM cur_data
WHERE line_item_usage_start_date >= DATEADD(month, -1, GETDATE())
GROUP BY product_servicename
ORDER BY total_cost DESC
LIMIT 10;
```

### Monthly Cost Trend
```sql
SELECT 
    DATE_TRUNC('month', line_item_usage_start_date) as month,
    SUM(line_item_blended_cost) as monthly_cost
FROM cur_data
GROUP BY DATE_TRUNC('month', line_item_usage_start_date)
ORDER BY month;
```

### Cost by Account
```sql
SELECT 
    line_item_usage_account_id,
    SUM(line_item_blended_cost) as account_cost
FROM cur_data
WHERE line_item_usage_start_date >= DATEADD(month, -1, GETDATE())
GROUP BY line_item_usage_account_id
ORDER BY account_cost DESC;
```

## Security Considerations

- **IAM Roles**: Uses least-privilege IAM roles for RedShift S3 access
- **Encryption**: RedShift cluster encrypted at rest
- **Network**: Consider placing RedShift in a private subnet with VPC endpoints
- **Access**: Implement proper database user management and query logging

## Cost Optimization

- **Instance Sizing**: Start with `dc2.large` and scale based on workload
- **Reserved Instances**: Consider RedShift Reserved Instances for predictable workloads
- **Data Lifecycle**: Implement data archiving strategies for older CUR data
- **Compression**: CUR data is pre-compressed, reducing storage costs

## Deployment

```bash
cd examples/redshift
terraform init
terraform plan
terraform apply
```

## Clean Up

```bash
terraform destroy
```

**Warning**: This will destroy the RedShift cluster and all data. Ensure you have backups if needed.

## Next Steps

1. **Connect BI Tools**: Connect tools like Tableau, Power BI, or AWS QuickSight
2. **Automated ETL**: Set up automated data loading with AWS Glue or Lambda
3. **Cost Alerting**: Create CloudWatch alarms for cost anomalies
4. **Data Retention**: Implement data lifecycle policies for cost optimization
