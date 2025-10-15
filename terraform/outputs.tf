# Network Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = aws_subnet.private[*].id
}

# ECR Outputs
output "backend_ecr_repository_url" {
  description = "URL of the backend ECR repository"
  value       = aws_ecr_repository.backend.repository_url
}

output "frontend_ecr_repository_url" {
  description = "URL of the frontend ECR repository"
  value       = aws_ecr_repository.frontend.repository_url
}

# ECS Outputs
output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

output "backend_service_name" {
  description = "Name of the backend ECS service"
  value       = aws_ecs_service.backend.name
}

output "frontend_service_name" {
  description = "Name of the frontend ECS service"
  value       = aws_ecs_service.frontend.name
}

# ALB Outputs
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.main.zone_id
}

output "backend_url" {
  description = "URL for the backend API"
  value       = "http://${aws_lb.main.dns_name}/api"
}

output "frontend_url" {
  description = "URL for the frontend application"
  value       = "http://${aws_lb.main.dns_name}"
}

output "api_docs_url" {
  description = "URL for the API documentation"
  value       = "http://${aws_lb.main.dns_name}/api/docs"
}

# S3 Outputs
output "s3_bucket_name" {
  description = "Name of the S3 bucket for question papers"
  value       = aws_s3_bucket.question_papers.bucket
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.question_papers.arn
}

# RDS Outputs (Conditional)
output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = var.create_rds ? aws_db_instance.main[0].endpoint : null
}

output "rds_connection_string" {
  description = "RDS connection string"
  value       = var.create_rds ? "postgresql://${var.rds_username}:${var.rds_password}@${aws_db_instance.main[0].endpoint}/ssc_rag" : null
  sensitive   = true
}

# Security Group Outputs
output "alb_security_group_id" {
  description = "Security group ID of the ALB"
  value       = aws_security_group.alb.id
}

output "backend_security_group_id" {
  description = "Security group ID for backend tasks"
  value       = aws_security_group.backend.id
}

output "frontend_security_group_id" {
  description = "Security group ID for frontend tasks"
  value       = aws_security_group.frontend.id
}

# IAM Outputs
output "ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  value       = aws_iam_role.ecs_task_execution.arn
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task role"
  value       = aws_iam_role.ecs_task.arn
}

# CloudWatch Outputs
output "backend_log_group_name" {
  description = "Name of the backend CloudWatch log group"
  value       = aws_cloudwatch_log_group.backend.name
}

output "frontend_log_group_name" {
  description = "Name of the frontend CloudWatch log group"
  value       = aws_cloudwatch_log_group.frontend.name
}

# Auto Scaling Outputs
output "backend_autoscaling_group_name" {
  description = "Name of the backend auto scaling group"
  value       = aws_appautoscaling_target.backend.resource_id
}

output "frontend_autoscaling_group_name" {
  description = "Name of the frontend auto scaling group"
  value       = aws_appautoscaling_target.frontend.resource_id
}

# Route53 Outputs (if using custom domain)
output "route53_zone_id" {
  description = "Route53 hosted zone ID"
  value       = try(aws_route53_zone.main[0].zone_id, null)
}

output "route53_name_servers" {
  description = "Route53 name servers"
  value       = try(aws_route53_zone.main[0].name_servers, null)
}

# Certificate Outputs (if using HTTPS)
output "acm_certificate_arn" {
  description = "ARN of the ACM certificate"
  value       = try(aws_acm_certificate.main[0].arn, null)
}

# Deployment Instructions Output
output "deployment_instructions" {
  description = "Instructions for deploying the application"
  value = <<EOT

🎉 SSC RAG Infrastructure deployed successfully!

📋 Next Steps:

1. 🐳 Build and push Docker images:
   Backend:
   aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.backend.repository_url}
   docker build -t ${aws_ecr_repository.backend.repository_url}:latest ./backend
   docker push ${aws_ecr_repository.backend.repository_url}:latest

   Frontend:
   docker build -t ${aws_ecr_repository.frontend.repository_url}:latest ./frontend  
   docker push ${aws_ecr_repository.frontend.repository_url}:latest

2. 🔄 Force new deployment:
   aws ecs update-service --cluster ${aws_ecs_cluster.main.name} --service ${aws_ecs_service.backend.name} --force-new-deployment
   aws ecs update-service --cluster ${aws_ecs_cluster.main.name} --service ${aws_ecs_service.frontend.name} --force-new-deployment

3. 🌐 Access your application:
   Frontend: http://${aws_lb.main.dns_name}
   Backend API: http://${aws_lb.main.dns_name}/api
   API Documentation: http://${aws_lb.main.dns_name}/api/docs

4. 📁 Upload question papers to S3:
   aws s3 cp your-file.pdf s3://${aws_s3_bucket.question_papers.bucket}/

5. 📊 Monitor your application:
   CloudWatch Logs: https://console.aws.amazon.com/cloudwatch/home
   ECS Service: https://console.aws.amazon.com/ecs/home

🔧 Configuration:
- Environment: ${var.environment}
- Region: ${var.aws_region}
- VPC: ${aws_vpc.main.id}
- ECS Cluster: ${aws_ecs_cluster.main.name}

EOT
}

# Health Check URLs
output "health_check_urls" {
  description = "URLs for health checks"
  value = {
    backend_health = "http://${aws_lb.main.dns_name}/api/health"
    frontend_health = "http://${aws_lb.main.dns_name}/health"
  }
}

# Cost Estimation Output
output "estimated_monthly_cost" {
  description = "Estimated monthly cost for the infrastructure"
  value = <<EOT
Estimated Monthly Costs (approximate):

• ECS Fargate: $20-40 (depending on usage)
• ALB: $20
• S3: $1-5 (depending on storage)
• CloudWatch: $5-10
• RDS (if enabled): $15-30
• Data Transfer: $5-15

Total Estimated: $60-120/month

Note: Actual costs may vary based on usage patterns.
EOT
}
