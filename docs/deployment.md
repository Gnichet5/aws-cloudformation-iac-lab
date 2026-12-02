# Deployment Guide

1. Validate templates locally with `cfn-lint templates/*.yaml`.
2. Deploy `templates/network.yaml` as stack `lab-web-iac`.
3. Create and inspect Change Set `add-web-server-v1` using `templates/web-server.yaml` with `--capabilities CAPABILITY_IAM`.
4. Execute the Change Set and verify `Outputs` (`VpcId`, `SubnetId`, `SecurityGroupId`, `InstanceId`, `PublicIp`, `WebServerUrl`).
