# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# CONFIGURE TERRAFORM
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
terraform {
  required_version = ">= 1.9.0, <= 1.17.3"
  required_providers {
    # https://registry.terraform.io/providers/aminueza/minio/latest/docs
    minio = {
      source  = "aminueza/minio"
      version = "3.50.0"
    }
    # https://registry.terraform.io/providers/hashicorp/vault/latest/docs
    vault = {
      source  = "hashicorp/vault"
      version = "5.14.0"
    }
  }
}
module "yaml" {
  source    = "../../modules/data/yaml-loader"
  namespace = "synology.techtales.io"
}

module "users" {
  for_each = module.yaml.data.users
  source   = "../../modules/minio/user"
  config   = each.value
}

module "buckets" {
  for_each = module.yaml.data.buckets
  source   = "../../modules/minio/bucket"
  config   = each.value
}

module "bucket_policies" {
  for_each = module.yaml.data.policies
  source   = "../../modules/minio/policy"
  config   = each.value
  user     = module.users[each.value.user].data.name
}

module "admin_policies" {
  for_each = module.yaml.data.admin_policies
  source   = "../../modules/minio/admin-policy"
  config   = each.value
  user     = module.users[each.value.spec.user].data.name
}
