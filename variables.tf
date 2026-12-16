variable "nginx_api_keys" {
  description = <<EOT
Map of nginx_api_keys, attributes below
Required:
    - end_date_time
    - name
    - nginx_deployment_id
    - secret_text (or both of the two fields below)
    - secret_text_key_vault_id (with secret_text_key_vault_secret_name, reads secret_text from Key Vault instead)
    - secret_text_key_vault_secret_name (with secret_text_key_vault_id, reads secret_text from Key Vault instead)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    end_date_time                     = string
    name                              = string
    nginx_deployment_id               = string
    secret_text                       = optional(string)
    secret_text_key_vault_id          = optional(string)
    secret_text_key_vault_secret_name = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.nginx_api_keys : (
        v.secret_text != null || (v.secret_text_key_vault_id != null && v.secret_text_key_vault_secret_name != null)
      )
    ])
    error_message = "must set secret_text, or both secret_text_key_vault_id and secret_text_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_api_keys : (
        (v.secret_text_key_vault_id == null) == (v.secret_text_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both secret_text_key_vault_id and secret_text_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_api_keys : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_api_keys : (
        can(regex("^(/[^/]+/[^/]+)+$", v.nginx_deployment_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_api_keys : (
        v.secret_text == null || (length(v.secret_text) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

