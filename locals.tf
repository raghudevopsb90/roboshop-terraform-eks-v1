locals {
  common_tags = {
    project = "roboshop"
    env     = var.environment
  }

  subnet_groups = {
    public = var.public_subnets
    app    = var.app_subnets
    db     = var.db_subnets
  }

  subnets = merge([
    for tier, group in local.subnet_groups : {
      for name, subnet in group : name => {
        tier = tier
        cidr = subnet.cidr
        az   = subnet.az
      }
    }
  ]...)
}
