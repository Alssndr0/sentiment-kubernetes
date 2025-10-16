# Input variables for our AKS deployment
# These can be overridden via terraform.tfvars or command line

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-aks-sentiment-dev-westeurope"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "westeurope"
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-sentiment-dev"
}

variable "kubernetes_version" {
  description = "Kubernetes version for AKS"
  type        = string
  default     = "1.31.11" # Using a stable version
}

variable "node_count" {
  description = "Initial number of nodes in the default node pool"
  type        = number
  default     = 1 # Start with 1 to minimize cost
}

variable "node_vm_size" {
  description = "VM size for the nodes"
  type        = string
  default     = "Standard_D2s_v6" 
}

variable "min_node_count" {
  description = "Minimum number of nodes for autoscaling"
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum number of nodes for autoscaling"
  type        = number
  default     = 2
}

variable "acr_name" {
  description = "Name of the Azure Container Registry"
  type        = string
  default     = "acrsentimentdevwe"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "sentiment-analysis"
    ManagedBy   = "terraform"
  }
}