policytest {
  targets = ["private_lb.policy.hcl"]
}

# What the module builds when only the required inputs are given.
resource "azurerm_lb" "module_defaults" {
  attrs = {
    sku                       = "Standard"
    frontend_ip_configuration = [{ public_ip_address_id = null }]
  }
}

# A Gateway Load Balancer, for network virtual appliances.
resource "azurerm_lb" "gateway" {
  attrs = {
    sku                       = "Gateway"
    frontend_ip_configuration = [{ public_ip_address_id = null }]
  }
}

resource "azurerm_lb" "basic" {
  expect_failure = true
  attrs = {
    sku                       = "Basic"
    frontend_ip_configuration = [{ public_ip_address_id = null }]
  }
}

# One that is already there, as the provider reads it back.
resource "azurerm_lb" "existing_basic" {
  expect_failure = true
  meta           = { operation = "no-op" }
  attrs = {
    sku                       = "Basic"
    frontend_ip_configuration = [{ public_ip_address_id = "" }]
  }
}

# Public load balancers are left alone.
resource "azurerm_lb" "public_basic" {
  attrs = {
    sku = "Basic"
    frontend_ip_configuration = [{
      public_ip_address_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-example/providers/Microsoft.Network/publicIPAddresses/pip-example"
    }]
  }
}
