# Main Terraform configuration for AKS deployment

# Data source to reference existing resource group
# We created this manually, so we're just referencing it
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# Data source to reference existing ACR
# We created this manually, so we're just referencing it
data "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = data.azurerm_resource_group.main.name
}

# Create AKS Cluster
resource "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  dns_prefix          = "${var.cluster_name}-dns"
  kubernetes_version  = var.kubernetes_version

  # Default node pool configuration
  default_node_pool {
    name       = "default"
    node_count = var.node_count
    vm_size    = var.node_vm_size

    # Enable autoscaling
    enable_auto_scaling = true
    min_count           = var.min_node_count
    max_count           = var.max_node_count

    # Use availability zones for high availability (if available in region)
    # zones = [1, 2, 3]  # Commented out as UK South may not have all zones

    # OS disk configuration - use smaller disk to save cost
    os_disk_size_gb = 40
    os_disk_type    = "Managed"
  }

  # Managed identity for AKS
  # This allows AKS to interact with other Azure services
  identity {
    type = "SystemAssigned"
  }

  # Network profile - using kubenet (simpler, cheaper than Azure CNI)
  network_profile {
    network_plugin    = "kubenet"
    load_balancer_sku = "standard"
    network_policy    = "calico" # Network security policies
  }

  # Enable key features
  # These are mostly free and provide important functionality

  # Auto-upgrade for security patches
  automatic_channel_upgrade = "patch"

  # HTTP application routing (simple ingress for dev)
  http_application_routing_enabled = false # We'll use LoadBalancer instead

  # Azure Monitor integration (basic monitoring is free)
  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  }

  # Tags for resource management
  tags = var.tags
}

# Create Log Analytics Workspace for monitoring
# This is needed for Container Insights
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${var.cluster_name}"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30 # Minimum retention to minimize cost

  tags = var.tags
}

# Role assignment to allow AKS to pull from ACR
# This connects AKS to our container registry
resource "azurerm_role_assignment" "aks_acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = data.azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}