# Configurations

## Enable Outbound SNAT

Outbound SNAT replaces a private source IP address with a public IP address

```hcl
resource "azurerm_lb_rule" "http" {
  name                           = "http"
  # ...

  disable_outbound_snat = true
}
```

## Configure Metric Namespace In Autoscale Rulesets

```hcl
resource "azurerm_monitor_autoscale_setting" "demo" {
  name                = "autoscale"
  # ...

  profile {
    name = "autoscale-profile"
    # ...

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        # ...

        metric_namespace   = "microsoft.compute/virtualmachinescalesets"

        # Same even if the `dimensions` block is removed
        # dimensions {
        #   name     = "VMName"
        #   operator = "Equals"
        #   values   = ["*"]
        # }
      }
    }

    # ...
  }
  # ...
}

```

## IPQoS None

OpenSSH 10.x marks SSH packets with the voice-priority class (DSCP ef), and the Japanese consumer ISP drops customer-marked ef/cs5 traffic because it reserves those classes for its own phone service, so the very first packet of each SSH connection was dropped. IPQoS none fixes it.

```sh
# Use the flag `-o IPQoS=none`.
ssh -i ~/.ssh/my-ket -p <DESTINATION_PORT> -o IPQoS=none <USERNAME>@<PUBLIC_IP>
```
