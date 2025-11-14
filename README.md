# Target Group Health Monitor

A bash script that monitors AWS Application Load Balancer (ALB) Target Groups, identifies unhealthy EC2 instances, and triggers remediation actions.

## Overview

This script automates the detection and remediation of unhealthy instances in an AWS Target Group by:
1. Resolving the Target Group ARN from its name
2. Querying the Target Group for unhealthy instances
3. Passing unhealthy instance IDs to a remediation script (`iis-reset.sh`) in repo https://github.com/aseelmalkawi/iis-app-pool-stopped-monitoring-and-solution.

## Prerequisites

- AWS CLI installed and configured
- IAM permissions for:
  - `elbv2:DescribeTargetGroups`
  - `elbv2:DescribeTargetHealth`
- Bash shell environment
- `iis-reset.sh` script in the same directory

## Usage

### Environment Variable

The script requires the `TARGET_GROUP_NAME` environment variable to be set from the CI/CD tool, such as actions.

### Direct Execution

```bash
TARGET_GROUP_NAME="your-target-group-name" ./UnhealthyTG.sh
```

## Configuration

### Region

The script is configured to use `us-east-1` by default. To change the region, modify the `region` variable at the top of the script:

```bash
region="us-east-1"  # Change to your desired region
```
Or turn it into a parameter that the script can receive.

## Script Workflow

1. **Validate Input**: Reads the target group name from `$TARGET_GROUP_NAME`
2. **Resolve ARN**: Queries AWS to get the Target Group ARN
3. **Health Check**: Retrieves all targets with `unhealthy` state
4. **Remediation**: Calls `iis-reset.sh` with comma-separated instance IDs
5. **Exit**: Returns 0 if no unhealthy instances found

## GitHub Actions Integration

This script can be triggered via GitHub Actions workflow for automated monitoring and remediation.

### Workflow Setup

Create a workflow file at `.github/workflows/target-group-health.yml`:

```yaml
name: UnhealthyHostsinTargetGroup
on:
  workflow_dispatch:
    inputs:
      TARGET_GROUP_NAME: 
        description: The name of the AWS Target Group
        required: true
        type: string 
jobs:
  UnhealthyHostCount:
      runs-on: your-runner # Linux runner with IAM roles
      steps:
        - uses: actions/checkout@v4
        
        - name: Run the script
          env:
             TARGET_GROUP_NAME: "${{ github.event.inputs.TARGET_GROUP_NAME }}"
          run: ./UnhealthyTG.sh
```

### Triggering the Workflow

1. Navigate to **Actions** tab in your GitHub repository
2. Select **UnhealthyHostsinTargetGroup** workflow
3. Click **Run workflow**
4. Enter the Target Group name
5. Click **Run workflow** button

### Runner Requirements

The GitHub Actions runner must have:
- AWS CLI installed
- IAM role or credentials with appropriate permissions
- Access to the `iis-reset.sh` script in the repository via checkout.

## Output Examples

### Success Case (Unhealthy Instances Found)

```
Target Group ARN: arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/my-targets/1234567890abcdef
Unhealthy instance IDs: i-0123456789abcdef0,i-0abcdef123456789
[iis-reset.sh output follows...]
```

### No Action Required

```
Target Group ARN: arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/my-targets/1234567890abcdef
No unhealthy instances found.
```

## Error Handling

The script uses `set -e` to exit immediately if any command fails. Common failure scenarios:

- **Invalid Target Group Name**: AWS CLI returns an error
- **Missing Permissions**: IAM role lacks required permissions
- **Network Issues**: Cannot reach AWS API endpoints
- **Missing iis-reset.sh**: Remediation script not found

## Dependencies

### Required Scripts

- `iis-reset.sh` - Remediation script that accepts instance IDs as arguments

### AWS CLI Commands Used

- `aws elbv2 describe-target-groups`
- `aws elbv2 describe-target-health`

## Security Considerations

- Ensure IAM permissions follow the least-privilege principle
- Store AWS credentials securely (use IAM roles for GitHub Actions)
- Review `iis-reset.sh` actions before running in production
- Consider implementing approval gates for production environments

## Troubleshooting

### Target Group Not Found

Verify the target group name matches exactly (case-sensitive):

```bash
aws elbv2 describe-target-groups --region us-east-1 --query 'TargetGroups[*].TargetGroupName'
```

### No Output

Check if the script has execute permissions:

```bash
chmod +x UnhealthyTG.sh
```

### AWS CLI Errors

Verify AWS CLI configuration:

```bash
aws sts get-caller-identity
```
