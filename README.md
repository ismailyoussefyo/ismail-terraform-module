# Lambda error alarm

One instance monitors one function in the provider account and region. Use separate environment accounts or unique function names. Supply an existing standard SNS topic with permissions for CloudWatch and confirmed subscriptions.

```hcl
module "worker_alarm" {
  source        = "../ismail-terraform-module"
  function_name = "example-worker"
  topic_arn     = "arn:aws:sns:us-east-1:123456789012:example-alerts"
}
```

The example assumes a sibling checkout. The default threshold is one error in five minutes. Override error_threshold with a positive integer. The output is alarm_arn. Missing samples count as healthy, so an OK notification alone cannot prove a daily job recovered. Monitor missing invocations separately.

## Local checks

Use Terraform 1.7 or later. Install the AWS provider even for mocked tests. No AWS credentials are needed for these plan tests.

```sh
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform test
```

## GitHub Actions

Push to main, open a PR targeting main, or select Actions → Terraform module CI → Run workflow. The caller pins the reusable workflow in ismailyoussefyo/ismail-github-action to a commit SHA. If the shared repository is private, allow access from this repository under its Settings → Actions → General → Access.

Terraform 1.13.3 runs formatting, backend-free initialization, validation and seven plan tests with a mocked AWS provider. The runner downloads the provider for its schema. No AWS credentials, HCP Terraform tokens, or deployment permissions are needed.

TFLint, Checkov and Gitleaks run alongside Terraform. Formatting, validation and tests each run in their own job. The Terraform module required check depends on the full reusable workflow.

To test failure handling, change the default threshold to 2 on a temporary branch and open a PR. The default alarm test should fail. Restore 1 and verify that the gate passes.

## Enforce merge requirements

Publishing the JSON alone does not enable GitHub rules. Publish the pinned shared workflow first. Once this caller has run, go to Settings → Rules → Rulesets → New ruleset → Import a ruleset. Select .github/rulesets/main.json from this repository, confirm the GitHub Actions check Terraform module required, and save with Active enforcement. Confirm that main has no bypass actors. The ruleset requires a current branch, resolved conversations and one independent approval after the most recent reviewable push.

Test with a collaborator who has write access. Leave a passing PR unapproved and verify merge is blocked. Push a formatting error and check that terraform-fmt fails while terraform-validate still runs. Fix it and confirm that a fresh approval is required before merge. A solo author cannot satisfy independent review.


dfkdfmf
