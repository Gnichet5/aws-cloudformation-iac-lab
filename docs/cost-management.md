# Cost Management & Stack Deletion

Delete the entire stack cleanly in a single command (CloudFormation deletes resources in reverse dependency order):

```bash
aws cloudformation delete-stack --stack-name lab-web-iac
aws cloudformation wait stack-delete-complete --stack-name lab-web-iac
```
