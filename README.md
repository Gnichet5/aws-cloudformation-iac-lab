# aws-cloudformation-iac-lab

AWS Infrastructure as Code lab exploring CloudFormation stacks, Change Sets, and controlled infrastructure evolution (`lab-web-iac`).

> **Reconstruction Note:** The original lab was executed in AWS CloudFormation (`lab-web-iac` + Change Set `add-web-server-v1`). These templates and docs reconstruct that single-stack evolutionary architecture; `cfn-lint` static validation was executed locally without provisioning paid AWS resources.

---

## 1. Overview
Demonstrates declarative AWS infrastructure using a single evolving CloudFormation stack (`lab-web-iac`): first provisioning VPC networking (`templates/network.yaml`), then previewing and applying a Change Set (`add-web-server-v1` via `templates/web-server.yaml`) to add IAM, Security Group, and EC2.

## 2. Problem Statement
Manual console provisioning is error-prone and hard to audit. Direct updates without preview can accidentally replace stateful or networking resources. Change Sets solve this by making infrastructure diffs explicit before execution.

## 3. Architecture
See [docs/architecture.md](docs/architecture.md) for before/after Mermaid diagrams.

## 4. Technologies
- AWS CloudFormation (YAML)
- Amazon VPC, Subnet, Internet Gateway, Route Table
- AWS IAM Role & Instance Profile (`AmazonSSMManagedInstanceCore`)
- Amazon EC2 & Security Groups
- `cfn-lint` for static template validation

## 5. Engineering Decisions
- **Single evolving stack (`lab-web-iac`):** Mirrors the original lab workflow using Change Set `add-web-server-v1`.
- **SSM Parameter for AMI:** Uses `/aws/service/ami-amazon-linux-latest/...` instead of hardcoding region-specific AMI IDs.
- **Explicit `DependsOn`:** Orders IGW attachment before route creation and waits for both the public route and subnet association before EC2 bootstrap.

## 6. Prerequisites
- `cfn-lint` (or Docker Python container) for static validation
- AWS CLI v2 + AWS Account (only if deploying live)

## 7. Quickstart
See the [deployment guide](docs/deployment.md) for creation, Change Set review, Apache checks and teardown.

## 8. Implementation
- `templates/network.yaml`: Stage 1 VPC, Subnet, IGW, Route Table.
- `templates/web-server.yaml`: Stage 2 evolved template adding IAM Role, Instance Profile, Security Group, EC2, and Outputs.

## 9. Validation
Run `cfn-lint templates/*.yaml` for static validation. The [historical lint record](evidence/cfn-lint-validation.txt) covers the initial reconstruction. The revised Apache bootstrap serves both `/` and `/health`. See the [curl checks](docs/deployment.md#verify-apache) for a live stack.

## 10. Observed Results
- Original lab deployed `lab-web-iac`, evolved it via `add-web-server-v1`, and exposed `VpcId`, `SubnetId`, `SecurityGroupId`, `InstanceId`, `PublicIp`, and `WebServerUrl`.

## 11. Troubleshooting
- Missing `--capabilities CAPABILITY_IAM` blocks Change Set creation when `AWS::IAM::Role` is present.
- Missing `DependsOn: GatewayAttachment` causes `DefaultPublicRoute` creation to race with IGW attachment.

## 12. Lessons Learned
- Change Sets provide a safe review gate before mutating live infrastructure.
- Single-command `delete-stack` ensures clean, reproducible teardown.

## 13. Limitations
- Templates are reconstructed from original lab documentation and validated statically with `cfn-lint` (not re-deployed to a live AWS account in this consolidation).

## 14. Cleanup
```bash
region="${AWS_REGION:-us-east-1}"
aws cloudformation delete-stack --region "$region" --stack-name lab-web-iac
aws cloudformation wait stack-delete-complete --region "$region" --stack-name lab-web-iac
```

## 15. Repository Structure
```text
aws-cloudformation-iac-lab/
├── templates/
│   ├── network.yaml
│   └── web-server.yaml
├── scripts/
│   └── deploy-lab.sh
├── docs/
│   ├── architecture.md
│   ├── change-sets.md
│   ├── deployment.md
│   └── cost-management.md
├── evidence/
│   ├── cfn-lint-validation.txt
│   └── README.md
├── .gitignore
├── LICENSE
└── README.md
```
