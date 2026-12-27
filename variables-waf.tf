##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

## Existing WAFv2 web ACL associated with the user pool.
# Set exactly one of name or id. The web ACL must have REGIONAL scope.
#
# waf:                              # (Optional) Web ACL association. Default: null (no association).
#   name: "my-web-acl"              # (Optional) Web ACL name, looked up in the user pool region. Default: "".
#   id: "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/my-web-acl/11111111-2222-3333-4444-555555555555" # (Optional) Web ACL ARN, a bare UUID is rejected. Default: "".
variable "waf" {
  description = "(Optional) Existing REGIONAL WAFv2 web ACL to associate with the user pool, selected by name or by id (ARN). Default: null (no association)."
  type = object({
    name = optional(string, "")
    id   = optional(string, "")
  })
  default = null

  validation {
    condition     = var.waf == null ? true : (try(var.waf.name, "") != "") != (try(var.waf.id, "") != "")
    error_message = "Set exactly one of waf.name or waf.id."
  }

  validation {
    condition     = try(var.waf.id, "") == "" ? true : can(regex("^arn:[^:]+:wafv2:[^:]+:[0-9]{12}:regional/webacl/[^/]+/[^/]+$", var.waf.id))
    error_message = "The waf.id value must be the ARN of a REGIONAL WAFv2 web ACL (arn:aws:wafv2:<region>:<account>:regional/webacl/<name>/<uuid>). Use waf.name when the ARN is not known."
  }
}
