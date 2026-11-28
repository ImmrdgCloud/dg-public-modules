output "scale_up_schedule_arn" {
  description = "ARN of the scale-up schedule."
  value       = aws_scheduler_schedule.scale_up.arn
}

output "scale_down_schedule_arn" {
  description = "ARN of the scale-down schedule."
  value       = aws_scheduler_schedule.scale_down.arn
}
