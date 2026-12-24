# The secure default of this module's load balancers. In an HCP Terraform or Terraform Enterprise policy set
# it checks every azurerm_lb without a public IP address in a plan, whichever module or resource block it
# comes from.
policy {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}

resource_policy "azurerm_lb" "private_lb_not_basic_sku" {
  enforcement_level = "advisory"

  # A frontend with a public address belongs to a public load balancer. The provider reads back an
  # empty string when there is none.
  filter = core::alltrue([
    for frontend in attrs.frontend_ip_configuration : frontend.public_ip_address_id == null || frontend.public_ip_address_id == ""
  ])

  enforce {
    condition     = attrs.sku == "Standard" || attrs.sku == "Gateway"
    error_message = "Set sku to Standard, so that inbound traffic from outside the virtual network is closed until a network security group allows it. Basic is retired, and changing sku replaces the load balancer."
  }
}
