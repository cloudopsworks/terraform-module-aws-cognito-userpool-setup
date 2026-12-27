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
  mock_resource "aws_acm_certificate" {
    defaults = { arn = "arn:aws:acm:us-east-1:123456789012:certificate/mock" }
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
  domain_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/existing"
}

run "no_domain_by_default" {
  command = plan

  assert {
    condition     = length(aws_cognito_user_pool_domain.this) == 0
    error_message = "No domain must be created without an alias and zone."
  }

  assert {
    condition     = length(output.cognito_custom_domain) == 0
    error_message = "The custom domain output must be empty."
  }
}

run "alias_without_zone_creates_no_domain" {
  command = plan

  variables {
    domain_alias = "login"
  }

  assert {
    condition     = length(aws_cognito_user_pool_domain.this) == 0
    error_message = "Both domain_alias and domain_zone are needed to create a domain."
  }
}

run "existing_certificate" {
  command = plan

  variables {
    domain_alias = "login"
    domain_zone  = "auth.example.com"
  }

  assert {
    condition     = aws_cognito_user_pool_domain.this[0].domain == "login.auth.example.com"
    error_message = "The domain must be <domain_alias>.<domain_zone>."
  }

  assert {
    condition     = aws_cognito_user_pool_domain.this[0].certificate_arn == var.domain_certificate_arn
    error_message = "The supplied certificate must be attached."
  }
}

run "domain_without_certificate" {
  command = plan

  variables {
    domain_alias       = "login"
    domain_zone        = "auth.example.com"
    domain_certificate = false
  }

  assert {
    condition     = aws_cognito_user_pool_domain.this[0].certificate_arn == null
    error_message = "domain_certificate = false must not attach a certificate."
  }
}

run "managed_certificate" {
  command = plan

  variables {
    domain_alias           = "login"
    domain_zone            = "auth.example.com"
    domain_certificate_arn = ""
  }

  assert {
    condition     = length(aws_cognito_user_pool_domain.this) == 1
    error_message = "The domain must be planned with the certificate helper module."
  }
}

run "managed_certificate_cross_account" {
  command = plan

  variables {
    domain_alias           = "login"
    domain_zone            = "auth.example.com"
    domain_certificate_arn = ""
    cross_account_acm      = true
  }

  assert {
    condition     = length(aws_cognito_user_pool_domain.this) == 1
    error_message = "The domain must be planned with cross-account validation."
  }
}
