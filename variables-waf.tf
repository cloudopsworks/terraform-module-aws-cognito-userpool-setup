##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

# waf:                       # (Optional) Existing WAFv2 web ACL to associate with the user pool. Set exactly one of name or id. Default: null (no association)
#   name: "my-web-acl"       # (Optional) Web ACL name, looked up with REGIONAL scope in the user pool region. Default: ""
#   id: "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/my-web-acl/11111111-2222-3333-4444-555555555555" # (Optional) Web ACL identifier in ARN format; a bare UUID is not accepted because AWS cannot resolve it. Default: ""
variable "waf" {
  description = "(Optional) Existing regional WAFv2 web ACL to associate with the user pool, selected by name or by id (ARN format). Defaults to null, no association."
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
