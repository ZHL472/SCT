variable "cidr_block" {}
variable "zone_id" {}

resource "alicloud_vpc" "kyk" {
  vpc_name   = "kyk-vpc"
  cidr_block = var.cidr_block
}

resource "alicloud_vswitch" "kyk" {
  vswitch_name = "kyk-vsw"
  vpc_id       = alicloud_vpc.kyk.id
  cidr_block   = cidrsubnet(var.cidr_block, 8, 1)
  zone_id      = var.zone_id
}

resource "alicloud_security_group" "kyk" {
  name   = "kyk-sg"
  vpc_id = alicloud_vpc.kyk.id
}

resource "alicloud_security_group_rule" "allow_http" {
  security_group_id = alicloud_security_group.kyk.id
  type              = "ingress"
  ip_protocol       = "tcp"
  port_range        = "80/80"
  cidr_ip           = "0.0.0.0/0"
}

resource "alicloud_security_group_rule" "allow_https" {
  security_group_id = alicloud_security_group.kyk.id
  type              = "ingress"
  ip_protocol       = "tcp"
  port_range        = "443/443"
  cidr_ip           = "0.0.0.0/0"
}

output "vpc_id" { value = alicloud_vpc.kyk.id }
output "vswitch_id" { value = alicloud_vswitch.kyk.id }
output "sg_id" { value = alicloud_security_group.kyk.id }
