output "cluster_name" {
  description = "EKS cluster name for the post-install stack."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint for the post-install stack."
  value       = module.eks.cluster_endpoint
}

output "cluster_ca_certificate" {
  description = "Base64 encoded EKS cluster CA certificate for the post-install stack."
  value       = module.eks.cluster_ca_certificate
}
