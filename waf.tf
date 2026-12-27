##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

locals {
  waf_web_acl_arn = try(data.aws_wafv2_web_acl.this[0].arn, var.waf.id, null)
}

# Cognito user pools only accept REGIONAL web ACLs from the user pool region.
data "aws_wafv2_web_acl" "this" {
  count = try(var.waf.name, "") != "" ? 1 : 0
  name  = var.waf.name
  scope = "REGIONAL"
}

resource "aws_wafv2_web_acl_association" "this" {
  count        = var.waf != null ? 1 : 0
  resource_arn = aws_cognito_user_pool.this.arn
  web_acl_arn  = local.waf_web_acl_arn
}
