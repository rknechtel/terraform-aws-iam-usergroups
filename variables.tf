# Variables

variable "cost_center" {
  description = "Cost Center To Use"
  type        = string
  default     = "1005" # prod
}

variable "default_tags" {
  description = "Tags to use"
  type        = map(string)
  default     = {}
}

variable "group_map" {
  description = "Map of User Groups to create."
  type        = set(string)
  default     = []
}

variable "user_group_map" {
  description = "IAM User Group Mappings to IAM Users"
  default = {
    ServerAdmin     = ["user1", "user2"]
    DeveloperAccess = ["user3"]
  }
}

variable "user_path" {
  description = "Path in which to create the user."
  type        = string
  default     = "/"
}

variable "pgp_key" {
  description = "Either a base-64 encoded PGP public key, or a keybase username in the form keybase:username.  Used to encrypt new user passwords, skip providing to skip generating passwords."
  type        = string
  default     = ""
}

# user_tags_map
variable "user_tags_map" {
  description = "Tags for IAM Users."
  # type        = map(map))
  default = {
    user1  = {
      tag1 = "value1"
      tag2 = "value2"
      tag3 = "value3"
    }
    user2  = {
      tag1 = "value1"
      tag2 = "value2"
      tag3 = "value3"
    }
    user3  = {
      tag1 = "value1"
      tag2 = "value2"
      tag3 = "value3"
    }
 }
}

variable "group_path" {
  description = "Path in which to create the group."
  type        = string
  default     = "/"
}

variable "policy_path" {
  description = "Path in which to create the policy."
  type        = string
  default     = "/"
}

variable "login_profile_enabled" {
  description = "Whether to create IAM user login profile"
  type        = bool
  default     = true
}

variable "password_length" {
description = "The length of the generated password"
  type        = number
  default     = 14
}

variable "password_reset_required" {
  description = "Is user required to change the password on login."
  type        = bool
  default     = true
}


# Note: 
# When destroying a user, do we want to destroy even if it has non-Terraform Managed:
# IAM access keys, Login Profile or MFA devices.
# Without force_destroy an IAM User with these non-Terraform Managed items will fail to be destroyed.
variable "force_destroy_users" {
  description = "Should we force-destroy IAM users"
  type        = bool
  default     = true
}

variable "permissions_boundary" {
  description = "The ARN of the policy that is used to set the permissions boundary for the user"
  type        = string
  default     = ""
}

variable "group_policy_json" {
  description = "Each key refers to an IAM group included in the variable user_group_map, and each value should contain a Policy JSON string to create as an inline policy for the group."
  default     = {}
}

variable "group_policy_arns" {
  description = "Defines the zero-to-multiple policy arn's to be attached to their respective groups. Groups listed here must also be listed in var.user_group_map"
  default = {
    admins     = ["arn:aws:iam::aws:policy/AdministratorAccess", "arn:aws:iam::aws:policy/AmazonS3FullAccess"]
    developers = []
    s3         = ["arn:aws:iam::aws:policy/AmazonS3FullAccess"]
    readonly   = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  }
}
