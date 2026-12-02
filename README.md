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
- **Single evolving stack (`lab-web-iac`):** Mirrors the original lab workflow using Change Set `add-web-server-v1` instead of splitting into multiple stacks artificially.
- **SSM Parameter for AMI:** Uses `/aws/service/ami-amazon-linux-latest/...` instead of hardcoding region-specific AMI IDs.
- **Explicit `DependsOn`:** Guarantees IGW attachment before `0.0.0.0/0` route creation and routing before EC2 `UserData`.

## 6. Prerequisites
- `cfn-lint` (or Docker Python container) for static validation
- AWS CLI v2 + AWS Account (only if deploying live)

## 7. Quickstart
See `scripts/deploy-lab.sh` for the full `create-stack` → `create-change-set` → `describe-change-set` → `execute-change-set` flow.

## 8. Implementation
- `templates/network.yaml`: Stage 1 VPC, Subnet, IGW, Route Table.
- `templates/web-server.yaml`: Stage 2 evolved template adding IAM Role, Instance Profile, Security Group, EC2, and Outputs.

## 9. Validation
- Static validation via `cfn-lint` recorded in `evidence/cfn-lint-validation.txt`.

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
aws cloudformation delete-stack --stack-name lab-web-iac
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
