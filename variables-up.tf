##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

# name: ""                          # (Optional) Fixed Cognito user pool name. Empty uses "<name_prefix>-<system_name>". Default: "".
variable "name" {
  description = "(Optional) Fixed Cognito user pool name. When empty, the name is built from name_prefix and the generated system name. Default: \"\"."
  type        = string
  default     = ""
  nullable    = false
}

# name_prefix: "user-pool"            # (Optional) Prefix of the generated user pool name, used when name is empty. Default: "user-pool".
variable "name_prefix" {
  description = "(Optional) Prefix of the generated Cognito user pool name, used when name is empty. Default: \"user-pool\"."
  type        = string
  default     = "user-pool"
  nullable    = false
}

# deletion_protection: true           # (Optional) Cognito deletion protection: true (ACTIVE) | false (INACTIVE). Default: true.
variable "deletion_protection" {
  description = "(Optional) Whether Cognito deletion protection is active on the user pool. Default: true."
  type        = bool
  default     = true
}

# password_policy:                  # (Optional) Password policy. All keys are required when set. Default: null (provider defaults).
#   minimum_length: 12              # (Required) Minimum password length, 6 to 99.
#   require_lowercase: true         # (Required) Require a lowercase letter: true | false.
#   require_numbers: true           # (Required) Require a number: true | false.
#   require_symbols: true           # (Required) Require a symbol: true | false.
#   require_uppercase: true         # (Required) Require an uppercase letter: true | false.
#   temporary_password_validity_days: 7 # (Required) Days a temporary password stays valid.
variable "password_policy" {
  description = "(Optional) Password policy of the user pool. Default: null (provider defaults)."
  type = object({
    minimum_length                   = number
    require_lowercase                = bool
    require_numbers                  = bool
    require_symbols                  = bool
    require_uppercase                = bool
    temporary_password_validity_days = number
  })
  default = null
}

# enable_mfa: false                   # (Optional) Require MFA for every user: true (ON) | false (OFF). Default: false.
variable "enable_mfa" {
  description = "(Optional) Whether MFA is required for every user. Default: false."
  type        = bool
  default     = false
  nullable    = false
}

# enable_mfa_soft_token: false        # (Optional) Allow software-token MFA, ignored when enable_mfa is false: true | false. Default: false.
variable "enable_mfa_soft_token" {
  description = "(Optional) Whether software-token MFA is allowed when enable_mfa is true. Default: false."
  type        = bool
  default     = false
  nullable    = false
}

# sms_configuration:                # (Optional) SMS delivery settings, needed for SMS MFA or SMS verification. Default: null.
#   external_id: "cognito-sms"      # (Required) External ID used when Cognito assumes the SMS role.
#   sns_caller_arn: "arn:aws:iam::123456789012:role/cognito-sms-role" # (Required) IAM role ARN Cognito uses to publish SMS messages.
#   sns_region: "us-east-1"         # (Optional) SNS region. Default: null (user pool region).
variable "sms_configuration" {
  description = "(Optional) SMS delivery settings, needed for SMS MFA or SMS verification. Default: null."
  type = object({
    external_id    = string
    sns_caller_arn = string
    sns_region     = optional(string, null)
  })
  default = null
}

# username_attributes:                # (Optional) Attributes accepted as sign-in name: email | phone_number. Cannot change after creation. Default: ["email"].
#   - email
variable "username_attributes" {
  description = "(Optional) Attributes accepted as sign-in name: email, phone_number. Default: [\"email\"]."
  type        = list(string)
  default     = ["email"]
  nullable    = false
}

# sms_authentication_message: "Your authentication code is {####}" # (Optional) SMS MFA message, must contain {####}. Default: "Your authentication code is {####}".
variable "sms_authentication_message" {
  description = "(Optional) SMS MFA message, must contain the {####} placeholder. Default: \"Your authentication code is {####}\"."
  type        = string
  default     = "Your authentication code is {####}"
  nullable    = false
}

# sms_verification_message: null    # (Optional) SMS verification message, must contain {####}. Conflicts with verification_message_template.sms_message. Default: null.
variable "sms_verification_message" {
  description = "(Optional) SMS verification message, conflicts with the SMS message of verification_message_template. Default: null."
  type        = string
  default     = null
}

# recovery_mechanisms:              # (Optional) Account recovery options. Default: [].
#   - name: "verified_email"        # (Required) Recovery option: verified_email | verified_phone_number | admin_only.
#     priority: 1                   # (Required) Order of preference, 1 is the highest.
variable "recovery_mechanisms" {
  description = "(Optional) Account recovery options and their priorities. Default: []."
  type = list(object({
    name     = string
    priority = number
  }))
  default  = []
  nullable = false
}

# only_admin_create_user: true      # (Optional) Only administrators can create users: true | false. Default: true.
variable "only_admin_create_user" {
  description = "(Optional) Whether only administrators can create users. Default: true."
  type        = bool
  default     = true
  nullable    = false
}

# invite_message_template:          # (Optional) Invitation sent to users created by an administrator. Default: the values below.
#   email_message: "Your username is {username} and temporary password is {####}." # (Optional) Email body, must contain {username} and {####}. Default: as shown.
#   email_subject: "Your temporary password" # (Optional) Email subject. Default: as shown.
#   sms_message: "Your username is {username} and temporary password is {####}." # (Optional) SMS body, must contain {username} and {####}. Default: as shown.
variable "invite_message_template" {
  description = "(Optional) Invitation messages sent to users created by an administrator. Default: the messages in the type definition."
  type = object({
    email_message = optional(string, "Your username is {username} and temporary password is {####}.")
    email_subject = optional(string, "Your temporary password")
    sms_message   = optional(string, "Your username is {username} and temporary password is {####}.")
  })
  default = {
    email_message = "Your username is {username} and temporary password is {####}."
    email_subject = "Your temporary password"
    sms_message   = "Your username is {username} and temporary password is {####}."
  }
  nullable = false
}

# verification_message_template:    # (Optional) Verification messages. Default: null (provider defaults).
#   confirm_with_link: false        # (Optional) Verify email by link: true (CONFIRM_WITH_LINK) | false (CONFIRM_WITH_CODE). Default: false.
#   email_message: "Your verification code is {####}" # (Optional) Email body for codes, must contain {####}. Default: as shown.
#   email_message_by_link: "Please Click {##Click Here##} to verify your email address." # (Optional) Email body for links, must contain {##text##}. Default: as shown.
#   email_subject: "Your verification code" # (Optional) Email subject for codes. Default: as shown.
#   email_subject_by_link: "Your verification link" # (Optional) Email subject for links. Default: as shown.
#   sms_message: "Your verification code is {####}" # (Optional) SMS body, must contain {####}. Default: as shown.
variable "verification_message_template" {
  description = "(Optional) Verification messages for code or link verification. Default: null (provider defaults)."
  type = object({
    confirm_with_link     = optional(bool, false)
    email_message         = optional(string, "Your verification code is {####}")
    email_message_by_link = optional(string, "Please Click {##Click Here##} to verify your email address.")
    email_subject         = optional(string, "Your verification code")
    email_subject_by_link = optional(string, "Your verification link")
    sms_message           = optional(string, "Your verification code is {####}")
  })
  default = null
}

# schema:                           # (Optional) Custom user attributes. Existing attributes cannot be changed or removed. Default: [].
#   - name: "tenant_id"             # (Required) Attribute name.
#     attribute_data_type: "String" # (Required) Data type: String | Number | Boolean | DateTime.
#     developer_only_attribute: false # (Optional) Only administrators can change the attribute: true | false. Default: false.
#     mutable: true                 # (Optional) The value can change after it is set: true | false. Default: true.
#     required: false               # (Optional) Required at sign-up, standard attributes only: true | false. Default: false.
#     string_attribute_constraints: # (Optional) Limits for String attributes. Default: null.
#       min_length: "1"             # (Optional) Minimum length. Default: null.
#       max_length: "64"            # (Optional) Maximum length. Default: null.
#   - name: "seat_count"            # (Required) Attribute name.
#     attribute_data_type: "Number" # (Required) Data type: String | Number | Boolean | DateTime.
#     number_attribute_constraints: # (Optional) Limits for Number attributes. Default: null.
#       min_value: "1"              # (Optional) Minimum value. Default: null.
#       max_value: "500"            # (Optional) Maximum value. Default: null.
variable "schema" {
  description = "(Optional) Custom user attributes. Default: []."
  type = list(object({
    attribute_data_type      = string
    developer_only_attribute = optional(bool, false)
    mutable                  = optional(bool, true)
    name                     = string
    number_attribute_constraints = optional(object({
      max_value = optional(string, null)
      min_value = optional(string, null)
    }), null)
    required = optional(bool, false)
    string_attribute_constraints = optional(object({
      max_length = optional(string, null)
      min_length = optional(string, null)
    }), null)
  }))
  default  = []
  nullable = false
}

# email_configuration:              # (Optional) Email delivery settings. Default: null (provider defaults).
#   default_method: true            # (Optional) Sender: true (COGNITO_DEFAULT) | false (DEVELOPER, uses SES). Default: true.
#   from: null                      # (Optional) From address, for DEVELOPER only. Default: null.
#   reply_to_address: null          # (Optional) Reply-to address. Default: null.
#   ses_configuration_set: null     # (Optional) SES configuration set name. Default: null.
#   ses_source_arn: null            # (Optional) Verified SES identity ARN, needed for DEVELOPER. Default: null.
variable "email_configuration" {
  description = "(Optional) Email delivery settings, Cognito default or SES. Default: null (provider defaults)."
  type = object({
    default_method        = optional(bool, true)
    from                  = optional(string, null)
    reply_to_address      = optional(string, null)
    ses_configuration_set = optional(string, null)
    ses_source_arn        = optional(string, null)
  })
  default = null
}

# device_configuration:             # (Optional) Remembered-device behavior. Default: null.
#   challenge_required: false       # (Optional) Challenge users on new devices: true | false. Default: false.
#   remember_on_prompt: false       # (Optional) Remember a device only when the user agrees: true | false. Default: false.
variable "device_configuration" {
  description = "(Optional) Remembered-device behavior of the user pool. Default: null."
  type = object({
    challenge_required = optional(bool, false)
    remember_on_prompt = optional(bool, false)
  })
  default = null
}

# resource_servers:                 # (Optional) OAuth resource servers. Default: [].
#   - name: "example-api"           # (Required) Resource server name, unique in this list.
#     identifier: "https://api.example.com" # (Required) Resource server identifier, unique in the user pool.
#     scopes:                       # (Required) OAuth scopes of this API, [] for none.
#       - name: "read"              # (Required) Scope name.
#         description: "Read access" # (Required) Scope description.
variable "resource_servers" {
  description = "(Optional) OAuth resource servers and their scopes. Default: []."
  type        = any
  default     = []
  nullable    = false
}
