##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

## Custom domain, grouped layout (preferred).
# The domain "<alias>.<zone>" is created only when both alias and zone are set.
#
# domain:                             # (Optional) Custom domain settings. Default: {}.
#   alias: "login"                    # (Optional) Host label, for example "login" gives "login.auth.example.com". Default: "".
#   zone: "auth.example.com"          # (Optional) Base DNS zone, for example "auth.example.com". Default: "".
#   certificate: true                 # (Optional) Attach an ACM certificate to the domain: true | false. Default: true.
#   certificate_arn: ""               # (Optional) Existing ACM certificate ARN, must be in us-east-1. Empty creates one with the ACM helper module. Default: "".
#
## Flat layout, kept for backward compatibility.
# Each flat key is read only when the matching key under domain is absent.
#
# domain_alias: "login"             # (Optional) Same as domain.alias. Default: "".
variable "domain_alias" {
  description = "(Optional) Host label of the Cognito custom domain. The domain is created only when domain_zone is also set. Default: \"\"."
  type        = string
  default     = ""
  nullable    = false
}

# domain_zone: "auth.example.com"   # (Optional) Same as domain.zone. Default: "".
variable "domain_zone" {
  description = "(Optional) Base DNS zone of the Cognito custom domain. The domain is created only when domain_alias is also set. Default: \"\"."
  type        = string
  default     = ""
  nullable    = false
}

# domain_certificate: true          # (Optional) Same as domain.certificate: true | false. Default: true.
variable "domain_certificate" {
  description = "(Optional) Whether to attach an ACM certificate to the Cognito custom domain. Default: true."
  type        = bool
  default     = true
  nullable    = false
}

# domain_certificate_arn: ""        # (Optional) Same as domain.certificate_arn. Default: "".
variable "domain_certificate_arn" {
  description = "(Optional) Existing ACM certificate ARN in us-east-1 for the custom domain. When empty, the ACM helper module creates one. Default: \"\"."
  type        = string
  default     = ""
  nullable    = false
}

## Cross-account provider for certificate validation records.
# The aliased AWS provider is always generated, because the module requires it. Enabling this sets cross_account_acm.
#
# cross_account:                    # (Optional) Cross-account settings, read by terragrunt.hcl only. Default: {}.
#   enabled: false                  # (Optional) Manage validation records through the cross-account provider: true | false. Default: false.
#   alias: "cross_account"          # (Optional) Provider alias, the module expects "cross_account". Default: "cross_account".
#   region: "us-east-1"             # (Optional) Provider region. Default: default.region of global-inputs.yaml, then "us-east-1".
#   sts_role_arn: "arn:aws:iam::111122223333:role/TerragruntCrossAccountRole" # (Optional) Role to assume. Default: default.sts_role_arn of global-inputs.yaml, then "".
#
## Flat flag, kept for backward compatibility.
# It is read only when cross_account.enabled is absent.
#
# cross_account_acm: false          # (Optional) Same as cross_account.enabled: true | false. Default: false.
variable "cross_account_acm" {
  description = "(Optional) Whether certificate validation records are managed through the aws.cross_account provider. Default: false."
  type        = bool
  default     = false
  nullable    = false
}

# alerts:                             # (Optional) Alert settings passed to the ACM helper module. Default: {}.
#   enabled: false                    # (Optional) Enable certificate alerts: true | false. Default: false.
#   priority: 3                       # (Optional) Alert priority. Default: 3.
#   sns_topic_arn: ""                 # (Optional) SNS topic ARN that receives the alerts. Default: "".
variable "alerts" {
  description = "(Optional) Alert settings passed to the ACM helper module. Default: {}."
  type = object({
    enabled       = optional(bool, false)
    priority      = optional(number, 3)
    sns_topic_arn = optional(string, "")
  })
  default  = {}
  nullable = false
}
