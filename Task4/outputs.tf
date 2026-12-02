output "network_id" {
  description = "ID of the created VPC network"
  value       = yandex_vpc_network.future_network.id
}

output "subnet_ids" {
  description = "IDs of the created subnets"
  value       = yandex_vpc_subnet.future_subnets[*].id
}

output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
}

output "app_private_ip" {
  description = "Private IP address of the application node"
  value       = yandex_compute_instance.app.network_interface[0].ip_address
}

output "db_private_ip" {
  description = "Private IP address of the database node"
  value       = yandex_compute_instance.db.network_interface[0].ip_address
}

output "data_bucket_name" {
  description = "Name of the Object Storage data-lake bucket"
  value       = yandex_storage_bucket.data_lake.bucket
}

output "workload_service_account_id" {
  description = "ID of the workload service account"
  value       = yandex_iam_service_account.workload_sa.id
}
