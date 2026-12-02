# Change Sets & Rollback Strategies

## Stack Creation vs. Stack Update
- `create-stack`: provisions all resources from scratch.
- `update-stack` (direct): applies changes immediately without previewing resource replacements.
- **Change Set (`add-web-server-v1`):** generates an execution plan (`Add`, `Modify`, `Remove`, `Replacement`) so operators can review impact before applying changes.

## Rollback Behavior
- On failure during `create-stack` or `execute-change-set`, CloudFormation automatically rolls back to the previous known-good stack state (`UPDATE_ROLLBACK_COMPLETE`).
- Using `--capabilities CAPABILITY_IAM` is explicitly required whenever a template creates `AWS::IAM::Role` resources.
