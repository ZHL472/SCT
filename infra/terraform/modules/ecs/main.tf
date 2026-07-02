variable "vpc_id" {}
variable "vswitch_id" {}
variable "security_group_id" {}
variable "instance_type" {}
variable "image_id" {}
variable "key_name" {}

resource "alicloud_instance" "kyk_cloud" {
  instance_name        = "kyk-cloud-server"
  instance_type        = var.instance_type
  image_id            = var.image_id
  security_groups     = [var.security_group_id]
  vswitch_id          = var.vswitch_id
  key_name            = var.key_name
  internet_max_bandwidth_out = 50
  system_disk_category = "cloud_essd"
  system_disk_size     = 100
  data_disks {
    category = "cloud_essd"
    size     = 500
    name     = "kyk-data"
  }
  tags = {
    Project = "KanYiKan"
    Env     = "prod"
  }
}

output "public_ip" { value = alicloud_instance.kyk_cloud.public_ip }
output "instance_id" { value = alicloud_instance.kyk_cloud.id }
