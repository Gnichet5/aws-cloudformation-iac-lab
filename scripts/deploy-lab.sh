#!/usr/bin/env bash
set -euo pipefail

STACK_NAME="lab-web-iac"
CHANGE_SET_NAME="add-web-server-v1"
REGION="${AWS_REGION:-us-east-1}"

echo "1) Creating base network stack: ${STACK_NAME}"
aws cloudformation create-stack \
  --region "${REGION}" \
  --stack-name "${STACK_NAME}" \
  --template-body file://templates/network.yaml

aws cloudformation wait stack-create-complete --region "${REGION}" --stack-name "${STACK_NAME}"

echo "2) Creating Change Set: ${CHANGE_SET_NAME}"
aws cloudformation create-change-set \
  --region "${REGION}" \
  --stack-name "${STACK_NAME}" \
  --change-set-name "${CHANGE_SET_NAME}" \
  --template-body file://templates/web-server.yaml \
  --capabilities CAPABILITY_IAM

aws cloudformation wait change-set-create-complete \
  --region "${REGION}" \
  --stack-name "${STACK_NAME}" \
  --change-set-name "${CHANGE_SET_NAME}"

echo "3) Inspecting Change Set before execution"
aws cloudformation describe-change-set \
  --region "${REGION}" \
  --stack-name "${STACK_NAME}" \
  --change-set-name "${CHANGE_SET_NAME}"

echo "4) Executing Change Set"
aws cloudformation execute-change-set \
  --region "${REGION}" \
  --stack-name "${STACK_NAME}" \
  --change-set-name "${CHANGE_SET_NAME}"

aws cloudformation wait stack-update-complete --region "${REGION}" --stack-name "${STACK_NAME}"

echo "5) Stack Outputs:"
aws cloudformation describe-stacks \
  --region "${REGION}" \
  --stack-name "${STACK_NAME}" \
  --query "Stacks[0].Outputs"
