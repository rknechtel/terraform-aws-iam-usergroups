########################################################################################################
#----------------------       AWS IAM Users and Groups Infrastructure        --------------------------#
########################################################################################################

locals {
  login_profiles = var.pgp_key == "" ? [] : distinct(flatten(keys(var.user_group_map)))
}


# ------------- Create IAM User Groups and IAM Users ---------------------------- #

# *********************
# Create IAM User(s)
# *********************

# Ref: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user
resource "aws_iam_user" "master_user" {
  for_each             = toset(flatten(keys(var.user_group_map)))
  name                 = each.key
  path                 = var.user_path
  force_destroy        = var.force_destroy_users
  permissions_boundary = var.permissions_boundary
  tags                 = try(var.user_tags_map[each.key], var.default_tags)
}


# Ref: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_login_profile
resource "aws_iam_user_login_profile" "master_profile" {
  for_each                = toset(local.login_profiles)
  user                    = aws_iam_user.master_user[each.key].name
  password_length         = var.password_length
  password_reset_required = var.password_reset_required
  pgp_key                 = var.pgp_key

  depends_on              = [aws_iam_user.master_user]

  lifecycle {
    ignore_changes = [password_length, password_reset_required, pgp_key]
  }
}


# **************************
# Create IAM User Group(s)
# **************************

# Ref: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group
resource "aws_iam_group" "master_group" {
  for_each = var.group_map
  name     = each.value
  path     = var.group_path
}

# Ref: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_group_membership
resource "aws_iam_user_group_membership" "master_groupmemberships" {
  for_each = var.user_group_map
  user     = each.key
  groups   = each.value
  depends_on = [
    aws_iam_user.master_user
  ]
}

####  Attach Managed Policy ARNs to Groups  ####

# Ref: https://registry.terraform.io/providers/rgeraskin/aws2/latest/docs/resources/iam_group_policy_attachment
resource "aws_iam_group_policy_attachment" "master_policyattach" {
  for_each   = toset(flatten([for group, arnlist in var.group_policy_arns : [for arn in arnlist : join(",", [group, arn])]]))
  group      = split(",", each.key)[0]
  policy_arn = split(",", each.key)[1]
}

# ------------- Attach Custom Policies to Groups ---------------------------- #

# Ref: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy
resource "aws_iam_group_policy" "master_grouppolicy" {
  for_each = var.group_policy_json
  name     = "${each.key}-policy"
  group    = aws_iam_group.master_group[each.key].name
  policy   = each.value
}

