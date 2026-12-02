# Replace placeholders with your Yandex Cloud values before running terraform plan/apply.
# Never commit real secrets to git.

yc_token  = "<YC_TOKEN>"
cloud_id  = "<CLOUD_ID>"
folder_id = "<FOLDER_ID>"

ssh_public_key = "<PUBKEY>"

# Optional overrides (defaults are shown in variables.tf):
# default_zone       = "ru-central1-a"
# project_name       = "future-2-0"
# vpc_cidr           = "10.0.0.0/16"
# subnet_cidrs       = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
# bastion_cores      = 2
# bastion_memory     = 4
# app_cores          = 4
# app_memory         = 8
# app_data_disk_size = 100
# db_cores           = 4
# db_memory          = 16
# db_data_disk_size  = 200
# Reduced to fit the YC disk-size quota for the test folder.
boot_disk_size     = 10
app_data_disk_size = 10
db_data_disk_size  = 20
# boot_disk_size     = 50
