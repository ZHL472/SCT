terraform {
  required_providers {
    alicloud = {
      source  = "aliyun/alicloud"
      version = "~> 1.209"
    }
  }
  backend "oss" {
    bucket = "kyk-tf-state"
    prefix = "prod"
    region = "cn-wuhan-lr"
  }
}

provider "alicloud" {
  region = var.region
}

module "vpc" {
  source     = "./modules/vpc"
  cidr_block = "10.0.0.0/16"
  zone_id    = var.zone_id
}

module "ecs" {
  source           = "./modules/ecs"
  vpc_id           = module.vpc.vpc_id
  vswitch_id       = module.vpc.vswitch_id
  security_group_id = module.vpc.sg_id
  instance_type    = "ecs.c6.2xlarge"
  image_id         = "centos_7_9_x64_20G_alibase_20230816.vhd"
  key_name         = var.key_pair_name
}

module "oss" {
  source      = "./modules/oss"
  bucket_name = "kyk-media-${var.env}"
  acl         = "private"
}

variable "region" { default = "cn-wuhan-lr" }
variable "zone_id" { default = "cn-wuhan-lr-a" }
variable "env" { default = "prod" }
variable "key_pair_name" {}
