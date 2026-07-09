terraform {
  required_version = ">= 1.9.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.213.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.default_zone
}

# ═══════════════════════════════════════════════════════════════════════════════
# Data sources
# ═══════════════════════════════════════════════════════════════════════════════

data "yandex_client_config" "client" {}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

# ═══════════════════════════════════════════════════════════════════════════════
# Locals
# ═══════════════════════════════════════════════════════════════════════════════

locals {
  zones = ["ru-central1-a", "ru-central1-b", "ru-central1-d"]

  labels = {
    project = var.project_name
    task    = "task4"
    managed = "terraform"
  }

  vm_metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
  }
}

# ═══════════════════════════════════════════════════════════════════════════════
# VPC: network + subnets
# ═══════════════════════════════════════════════════════════════════════════════

resource "yandex_vpc_network" "future_network" {
  name = "${var.project_name}-network"

  labels = local.labels
}

resource "yandex_vpc_subnet" "future_subnets" {
  count = length(local.zones)

  name           = "${var.project_name}-subnet-${count.index + 1}"
  zone           = local.zones[count.index]
  network_id     = yandex_vpc_network.future_network.id
  v4_cidr_blocks = [var.subnet_cidrs[count.index]]
  route_table_id = yandex_vpc_route_table.private_rt.id

  labels = local.labels
}

# ═══════════════════════════════════════════════════════════════════════════════
# NAT gateway + route table for private subnets
# ═══════════════════════════════════════════════════════════════════════════════

resource "yandex_vpc_gateway" "nat_gw" {
  name = "${var.project_name}-nat-gateway"

  shared_egress_gateway {}

  labels = local.labels
}

resource "yandex_vpc_route_table" "private_rt" {
  name       = "${var.project_name}-private-rt"
  network_id = yandex_vpc_network.future_network.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gw.id
  }

  labels = local.labels
}

# ═══════════════════════════════════════════════════════════════════════════════
# Security group
# ═══════════════════════════════════════════════════════════════════════════════

resource "yandex_vpc_security_group" "common_sg" {
  name        = "${var.project_name}-common-sg"
  description = "Common security group for Future 2.0 landing zone"
  network_id  = yandex_vpc_network.future_network.id

  # SSH only from bastion subnet
  ingress {
    protocol       = "TCP"
    description    = "SSH from bastion subnet"
    v4_cidr_blocks = [var.subnet_cidrs[0]]
    port           = 22
  }

  # Any internal VPC traffic
  ingress {
    protocol       = "ANY"
    description    = "Allow intra-VPC traffic"
    v4_cidr_blocks = [var.vpc_cidr]
  }

  # Outbound internet via NAT
  egress {
    protocol       = "ANY"
    description    = "Allow outbound traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  labels = local.labels
}

# ═══════════════════════════════════════════════════════════════════════════════
# Disks
# ═══════════════════════════════════════════════════════════════════════════════

resource "yandex_compute_disk" "bastion_boot" {
  name     = "${var.project_name}-bastion-boot"
  type     = "network-ssd"
  zone     = local.zones[0]
  size     = var.boot_disk_size
  image_id = data.yandex_compute_image.ubuntu.id

  labels = local.labels
}

resource "yandex_compute_disk" "app_boot" {
  name     = "${var.project_name}-app-boot"
  type     = "network-ssd"
  zone     = local.zones[1]
  size     = var.boot_disk_size
  image_id = data.yandex_compute_image.ubuntu.id

  labels = local.labels
}

resource "yandex_compute_disk" "app_data" {
  name = "${var.project_name}-app-data"
  type = "network-ssd"
  zone = local.zones[1]
  size = var.app_data_disk_size

  labels = local.labels
}

resource "yandex_compute_disk" "db_boot" {
  name     = "${var.project_name}-db-boot"
  type     = "network-ssd"
  zone     = local.zones[2]
  size     = var.boot_disk_size
  image_id = data.yandex_compute_image.ubuntu.id

  labels = local.labels
}

resource "yandex_compute_disk" "db_data" {
  name = "${var.project_name}-db-data"
  type = "network-ssd"
  zone = local.zones[2]
  size = var.db_data_disk_size

  labels = local.labels
}

# ═══════════════════════════════════════════════════════════════════════════════
# Virtual machines
# ═══════════════════════════════════════════════════════════════════════════════

resource "yandex_compute_instance" "bastion" {
  name        = "${var.project_name}-bastion"
  platform_id = "standard-v3"
  zone        = local.zones[0]

  resources {
    cores         = var.bastion_cores
    memory        = var.bastion_memory
    core_fraction = 20
  }

  boot_disk {
    disk_id = yandex_compute_disk.bastion_boot.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.future_subnets[0].id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.common_sg.id]
  }

  metadata = local.vm_metadata
  labels   = local.labels
}

resource "yandex_compute_instance" "app" {
  name        = "${var.project_name}-app"
  platform_id = "standard-v3"
  zone        = local.zones[1]

  resources {
    cores         = var.app_cores
    memory        = var.app_memory
    core_fraction = 100
  }

  boot_disk {
    disk_id = yandex_compute_disk.app_boot.id
  }

  secondary_disk {
    disk_id = yandex_compute_disk.app_data.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.future_subnets[1].id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.common_sg.id]
  }

  metadata = local.vm_metadata
  labels   = local.labels

  depends_on = [yandex_vpc_subnet.future_subnets]
}

resource "yandex_compute_instance" "db" {
  name        = "${var.project_name}-db"
  platform_id = "standard-v3"
  zone        = local.zones[2]

  resources {
    cores         = var.db_cores
    memory        = var.db_memory
    core_fraction = 100
  }

  boot_disk {
    disk_id = yandex_compute_disk.db_boot.id
  }

  secondary_disk {
    disk_id = yandex_compute_disk.db_data.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.future_subnets[2].id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.common_sg.id]
  }

  metadata = local.vm_metadata
  labels   = local.labels

  depends_on = [yandex_vpc_subnet.future_subnets]
}

# ═══════════════════════════════════════════════════════════════════════════════
# Service account + IAM (used by workloads to access Object Storage)
# ═══════════════════════════════════════════════════════════════════════════════

resource "yandex_iam_service_account" "workload_sa" {
  name        = "${var.project_name}-workload-sa"
  description = "Service account for Future 2.0 workloads"
  folder_id   = var.folder_id
}

resource "yandex_resourcemanager_folder_iam_member" "storage_editor" {
  folder_id = var.folder_id
  role      = "storage.editor"
  member    = "serviceAccount:${yandex_iam_service_account.workload_sa.id}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# Object Storage bucket (data lake landing zone)
# ═══════════════════════════════════════════════════════════════════════════════

resource "random_string" "bucket_suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "yandex_storage_bucket" "data_lake" {
  bucket     = "${var.project_name}-data-${random_string.bucket_suffix.result}"
  folder_id  = var.folder_id
  depends_on = [yandex_resourcemanager_folder_iam_member.storage_editor]

  force_destroy = true
}
