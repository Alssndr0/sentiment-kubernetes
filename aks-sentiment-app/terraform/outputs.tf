# Output values after Terraform creates resources
# These are displayed at the end and can be used by other tools

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.name
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.id
}

output "aks_kubeconfig" {
  description = "Kubeconfig for connecting to AKS"
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true # Don't print this to console (contains credentials)
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = data.azurerm_resource_group.main.name
}

output "acr_login_server" {
  description = "ACR login server URL"
  value       = data.azurerm_container_registry.acr.login_server
}

output "configure_kubectl_command" {
  description = "Command to configure kubectl"
  value       = "az aks get-credentials --resource-group ${data.azurerm_resource_group.main.name} --name ${azurerm_kubernetes_cluster.main.name}"
}