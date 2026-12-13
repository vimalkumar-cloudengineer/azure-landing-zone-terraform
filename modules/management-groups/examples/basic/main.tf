# Default Azure landing zone hierarchy under a top-level group named "alz".
module "management_groups" {
  source = "../.."

  root = {
    name         = "alz"
    display_name = "Azure landing zones"
  }

  subscription_placement = {
    connectivity = {
      subscription_id  = "22222222-2222-2222-2222-222222222222"
      management_group = "connectivity"
    }
  }
}

output "management_group_ids" {
  description = "IDs of all management groups."
  value       = module.management_groups.ids
}
