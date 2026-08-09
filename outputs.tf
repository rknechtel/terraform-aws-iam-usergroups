output "user_login_profiles" {
  description = "Map of user logins created"
  value       = aws_iam_user.master_user
}

output "user_groups" {
  description = "Map of groups created"
  value       = aws_iam_group.master_group
}
