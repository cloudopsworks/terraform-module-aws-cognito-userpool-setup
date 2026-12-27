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

run "secure_defaults" {
  command = plan

  assert {
    condition     = aws_cognito_user_pool.this.deletion_protection == "ACTIVE"
    error_message = "Deletion protection must be active by default."
  }

  assert {
    condition     = aws_cognito_user_pool.this.mfa_configuration == "OFF"
    error_message = "MFA must be off by default."
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.admin_create_user_config).allow_admin_create_user_only == true
    error_message = "Only administrators must create users by default."
  }

  assert {
    condition     = contains(aws_cognito_user_pool.this.username_attributes, "email")
    error_message = "Email must be the default username attribute."
  }
}

run "generated_name" {
  command = plan

  variables {
    name_prefix = "auth"
    spoke_def   = "007"
  }

  assert {
    condition     = aws_cognito_user_pool.this.name == "auth-platform-dev-development-007-usea1"
    error_message = "The name must be built from name_prefix and the system name."
  }
}

run "explicit_name_wins" {
  command = plan

  variables {
    name        = "fixed-pool"
    name_prefix = "auth"
  }

  assert {
    condition     = aws_cognito_user_pool.this.name == "fixed-pool"
    error_message = "An explicit name must override name_prefix."
  }
}

run "deletion_protection_disabled" {
  command = plan

  variables {
    deletion_protection = false
  }

  assert {
    condition     = aws_cognito_user_pool.this.deletion_protection == "INACTIVE"
    error_message = "deletion_protection = false must render INACTIVE."
  }
}

run "extra_tags_are_merged" {
  command = plan

  variables {
    extra_tags = { Team = "identity" }
  }

  assert {
    condition     = aws_cognito_user_pool.this.tags["Team"] == "identity" && length(aws_cognito_user_pool.this.tags) > 1
    error_message = "extra_tags must be merged with the common tags."
  }
}

run "mfa_with_software_token" {
  command = plan

  variables {
    enable_mfa            = true
    enable_mfa_soft_token = true
  }

  assert {
    condition     = aws_cognito_user_pool.this.mfa_configuration == "ON"
    error_message = "enable_mfa must turn MFA on."
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.software_token_mfa_configuration).enabled == true
    error_message = "Software token MFA must be enabled."
  }
}

run "software_token_needs_mfa" {
  command = plan

  variables {
    enable_mfa            = false
    enable_mfa_soft_token = true
  }

  assert {
    condition     = length(aws_cognito_user_pool.this.software_token_mfa_configuration) == 0
    error_message = "Software token MFA must be ignored when MFA is off."
  }
}

run "password_policy" {
  command = plan

  variables {
    password_policy = {
      minimum_length                   = 14
      require_lowercase                = true
      require_numbers                  = true
      require_symbols                  = false
      require_uppercase                = true
      temporary_password_validity_days = 3
    }
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.password_policy).minimum_length == 14 && one(aws_cognito_user_pool.this.password_policy).temporary_password_validity_days == 3
    error_message = "Password limits must be passed through."
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.password_policy).require_symbols == false && one(aws_cognito_user_pool.this.password_policy).require_uppercase == true
    error_message = "Password character rules must be passed through."
  }
}

run "ses_email_configuration" {
  command = plan

  variables {
    email_configuration = {
      default_method = false
      from           = "no-reply@example.com"
      ses_source_arn = "arn:aws:ses:us-east-1:123456789012:identity/example.com"
    }
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.email_configuration).email_sending_account == "DEVELOPER"
    error_message = "default_method = false must select DEVELOPER."
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.email_configuration).from_email_address == "no-reply@example.com"
    error_message = "The from address must be passed through."
  }
}

run "verification_by_link" {
  command = plan

  variables {
    verification_message_template = { confirm_with_link = true }
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.verification_message_template).default_email_option == "CONFIRM_WITH_LINK"
    error_message = "confirm_with_link must select CONFIRM_WITH_LINK."
  }
}

run "recovery_mechanisms" {
  command = plan

  variables {
    recovery_mechanisms = [
      { name = "verified_email", priority = 1 },
      { name = "verified_phone_number", priority = 2 },
    ]
  }

  assert {
    condition     = { for m in one(aws_cognito_user_pool.this.account_recovery_setting).recovery_mechanism : m.name => m.priority } == { verified_email = 1, verified_phone_number = 2 }
    error_message = "Every recovery mechanism must keep its priority."
  }
}

run "custom_schema_attribute" {
  command = plan

  variables {
    schema = [{
      name                         = "tenant_id"
      attribute_data_type          = "String"
      string_attribute_constraints = { min_length = "1", max_length = "64" }
    }]
  }

  assert {
    condition     = one(aws_cognito_user_pool.this.schema).name == "tenant_id" && one(aws_cognito_user_pool.this.schema).mutable == true && one(aws_cognito_user_pool.this.schema).required == false
    error_message = "The attribute must be rendered with its default flags."
  }

  assert {
    condition     = one(one(aws_cognito_user_pool.this.schema).string_attribute_constraints).max_length == "64"
    error_message = "String constraints must be passed through."
  }
}

run "resource_servers" {
  command = plan

  variables {
    resource_servers = [
      {
        name       = "orders"
        identifier = "https://orders.example.com"
        scopes = [
          { name = "read", description = "Read access" },
          { name = "write", description = "Write access" },
        ]
      },
      {
        name       = "billing"
        identifier = "https://billing.example.com"
        scopes     = [{ name = "read", description = "Read access" }]
      },
    ]
  }

  assert {
    condition     = length(aws_cognito_resource_server.this) == 2
    error_message = "One resource server must be created per entry."
  }

  assert {
    condition     = aws_cognito_resource_server.this["orders"].identifier == "https://orders.example.com" && length(aws_cognito_resource_server.this["orders"].scope) == 2
    error_message = "Resource servers must be keyed by name and keep their scopes."
  }
}

run "rejects_invalid_spoke_def" {
  command = plan

  variables {
    spoke_def = "1"
  }

  expect_failures = [var.spoke_def]
}
