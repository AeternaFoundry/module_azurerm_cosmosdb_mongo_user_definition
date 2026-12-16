variable "cosmosdb_mongo_user_definitions" {
  description = <<EOT
Map of cosmosdb_mongo_user_definitions, attributes below
Required:
    - cosmos_mongo_database_id
    - password (or both of the two fields below)
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
    - username
Optional:
    - inherited_role_names
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cosmos_mongo_database_id       = string
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    username                       = string
    inherited_role_names           = optional(list(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_user_definitions : (
        v.password != null || (v.password_key_vault_id != null && v.password_key_vault_secret_name != null)
      )
    ])
    error_message = "must set password, or both password_key_vault_id and password_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_user_definitions : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_user_definitions : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cosmos_mongo_database_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_user_definitions : (
        length(v.username) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_user_definitions : (
        v.password == null || (length(v.password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_user_definitions : (
        v.inherited_role_names == null || (alltrue([for x in v.inherited_role_names : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
}

