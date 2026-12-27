##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

locals {
  # A certificate is only managed here when a custom domain needs one and no ARN is supplied.
  create_certificate = var.domain_certificate && var.domain_certificate_arn == "" && var.domain_alias != "" && var.domain_zone != ""
}

module "certificates" {
  source = "git::https://github.com/cloudopsworks/terraform-module-aws-acm-certificate.git?ref=v1.4.0"
  providers = {
    aws               = aws
    aws.cross_account = aws.cross_account
  }
  is_hub            = var.is_hub
  spoke_def         = var.spoke_def
  org               = var.org
  extra_tags        = var.extra_tags
  create            = local.create_certificate
  domain_zone       = var.domain_zone
  domain_alias      = var.domain_alias
  domain_alternates = []
  cross_account     = var.cross_account_acm
  alerts            = var.alerts
  name_prefix       = format("cognito-%s", local.cognito_name)
}