# ═══════════════════════════════════════════════════════════════════════════════
# Authentication / project
# ═══════════════════════════════════════════════════════════════════════════════

variable "yc_token" {
  description = "Yandex Cloud OAuth token or IAM token for Terraform provider authentication"
  type        = string
  sensitive   = true
}

variable "cloud_id" {
  description = "Yandex Cloud identifier"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud folder identifier where resources will be created"
  type        = string
}

variable "default_zone" {
  description = "Default availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "project_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "future-2-0"
}

# ═══════════════════════════════════════════════════════════════════════════════
# Network
# ═══════════════════════════════════════════════════════════════════════════════

variable "vpc_cidr" {
  description = "Overall VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidrs" {
  description = "CIDR blocks for subnets in ru-central1-a, -b, -c"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

# ═══════════════════════════════════════════════════════════════════════════════
# SSH access
# ═══════════════════════════════════════════════════════════════════════════════

variable "ssh_public_key" {
  description = "SSH public key for Ubuntu user on VMs"
  type        = string
}

# ═══════════════════════════════════════════════════════════════════════════════
# Compute: Bastion
# ═══════════════════════════════════════════════════════════════════════════════

variable "bastion_cores" {
  description = "Number of vCPU for bastion host"
  type        = number
  default     = 2
}

variable "bastion_memory" {
  description = "RAM in GB for bastion host"
  type        = number
  default     = 4
}

# ═══════════════════════════════════════════════════════════════════════════════
# Compute: Application node
# ═══════════════════════════════════════════════════════════════════════════════

variable "app_cores" {
  description = "Number of vCPU for application node"
  type        = number
  default     = 4
}

variable "app_memory" {
  description = "RAM in GB for application node"
  type        = number
  default     = 8
}

variable "app_data_disk_size" {
  description = "Size of application data disk in GB"
  type        = number
  default     = 100
}

# ═══════════════════════════════════════════════════════════════════════════════
# Compute: Database node
# ═══════════════════════════════════════════════════════════════════════════════

variable "db_cores" {
  description = "Number of vCPU for database node"
  type        = number
  default     = 4
}

variable "db_memory" {
  description = "RAM in GB for database node"
  type        = number
  default     = 16
}

variable "db_data_disk_size" {
  description = "Size of database data disk in GB"
  type        = number
  default     = 200
}

# ═══════════════════════════════════════════════════════════════════════════════
# Disks
# ═══════════════════════════════════════════════════════════════════════════════

variable "boot_disk_size" {
  description = "Size of boot disks in GB"
  type        = number
  default     = 50
}
