# Deployment guide

The original exercise deployed the stack on AWS. The templates in this repository reconstruct that workflow. Run `cfn-lint templates/*.yaml` locally to check the templates without provisioning infrastructure.

## Create and update the stack

From the repository root, run [the deployment script](../scripts/deploy-lab.sh) in Bash. It requires AWS CLI credentials and defaults to `us-east-1`. Set `AWS_REGION` before running it to select a different region. The script creates the network stack, describes the `add-web-server-v1` Change Set and then executes it automatically. To review changes before applying them, run its commands individually and pause after `describe-change-set`.

The instance accepts HTTP on port 80 from `AllowedHttpCidr`, which defaults to public access for the exercise. Restrict it in the Change Set parameters when appropriate. Administrative access uses Systems Manager with the instance's SSM role.

## Verify Apache

Allow time for EC2 User Data to install Apache. Then use the same region as the deployment:

```bash
region="${AWS_REGION:-us-east-1}"
url=$(aws cloudformation describe-stacks --region "$region" --stack-name lab-web-iac \
  --query "Stacks[0].Outputs[?OutputKey=='WebServerUrl'].OutputValue | [0]" --output text)
curl -fsS "$url/"
curl -fsS "$url/health"
```

The first request returns the original HTML heading. The second returns HTTP 200 with the body `ok`. This static endpoint checks that Apache can serve a response. EC2 runs User Data at first boot by default. If an existing instance predates this route, updating its User Data alone does not rerun the bootstrap. Use a freshly provisioned instance to verify the revised template.

## Remove the stack

```bash
region="${AWS_REGION:-us-east-1}"
aws cloudformation delete-stack --region "$region" --stack-name lab-web-iac
aws cloudformation wait stack-delete-complete --region "$region" --stack-name lab-web-iac
```
