#!/bin/bash
set -e
region="us-east-1"  
TG_NAME="$TARGET_GROUP_NAME"
# Step 1: Resolve Target Group ARN
TG_ARN=$(aws elbv2 describe-target-groups --names "$TG_NAME" --region "$region" --query 'TargetGroups[0].TargetGroupArn' --output text)
echo "Target Group ARN: $TG_ARN"
# Step 2: Get unhealthy EC2 instances
UNHEALTHY_INSTANCES=$(aws elbv2 describe-target-health --target-group-arn "$TG_ARN" --region "$region" --query "join(',', TargetHealthDescriptions[?TargetHealth.State=='unhealthy'].Target.Id)" --output text)
if [ -z "$UNHEALTHY_INSTANCES" ]; then
  echo "No unhealthy instances found."
  exit 0
fi
echo "Unhealthy instance IDs: $UNHEALTHY_INSTANCES"
./iis_reset.sh $UNHEALTHY_INSTANCES
