##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

mock_provider "aws" {
  mock_data "aws_region" {
    defaults = { id = "us-east-1", region = "us-east-1" }
  }
  mock_data "aws_wafv2_web_acl" {
    defaults = { arn = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/byname/11111111-2222-3333-4444-555555555555" }
  }
  mock_resource "aws_cognito_user_pool" {
    defaults = { arn = "arn:aws:cognito-idp:us-east-1:123456789012:userpool/us-east-1_abc" }
  }
}

mock_provider "aws" {
  alias = "cross_account"
}

variables {
  org = {
    organization_name = "acme"
    organization_unit = "platform"
    environment_type  = "development"
    environment_name  = "dev"
  }
  domain_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/x"
}

run "no_waf_by_default" {
  command = plan

  assert {
    condition     = length(aws_wafv2_web_acl_association.this) == 0 && output.waf_web_acl_arn == null
    error_message = "No web ACL must be associated when waf is not set."
  }
}

run "waf_by_name" {
  command = plan

  variables {
    waf = { name = "byname" }
  }

  assert {
    condition     = output.waf_web_acl_arn == data.aws_wafv2_web_acl.this[0].arn && strcontains(output.waf_web_acl_arn, "/byname/")
    error_message = "waf.name must resolve to the ARN returned by the lookup."
  }
}

run "waf_by_id" {
  command = plan

  variables {
    waf = { id = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/byid/11111111-2222-3333-4444-555555555555" }
  }

  assert {
    condition     = strcontains(output.waf_web_acl_arn, "/byid/") && length(data.aws_wafv2_web_acl.this) == 0
    error_message = "waf.id must be used directly, without a lookup."
  }
}

run "rejects_name_and_id" {
  command = plan

  variables {
    waf = { name = "n", id = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/byid/1" }
  }

  expect_failures = [var.waf]
}

run "rejects_empty_waf" {
  command = plan

  variables {
    waf = {}
  }

  expect_failures = [var.waf]
}

run "rejects_bare_uuid" {
  command = plan

  variables {
    waf = { id = "11111111-2222-3333-4444-555555555555" }
  }

  expect_failures = [var.waf]
}

run "rejects_cloudfront_scope" {
  command = plan

  variables {
    waf = { id = "arn:aws:wafv2:us-east-1:123456789012:global/webacl/byid/1" }
  }

  expect_failures = [var.waf]
}
