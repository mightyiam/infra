{
  nixos.modules.base = {
    services.watt = {
      enable = true;
      extraFlags = [
        "-q" # log level warn
      ];
      settings.rule = let
        cpu.low = {
          energy-perf-bias = {
            "if".is-energy-perf-bias-available = "power";
            "then" = "power";
          };
          energy-performance-preference = {
            "if".is-energy-performance-preference-available = "power";
            "then" = "power";
          };
          governor = {
            "if".is-governor-available = "powersave";
            "then" = "powersave";
          };
          turbo = {
            "if" = "?turbo-available";
            "then" = false;
          };
        };
      in [
        {
          name = "emergency-thermal-protection";
          "if" = {
            value = "$cpu-temperature";
            is-more-than = 85;
          };
          priority = 100;

          cpu = cpu.low;
        }

        {
          name = "critical-battery-preservation";
          "if".all = [
            "?discharging"
            {
              value = "%power-supply-charge";
              is-less-than = 0.3;
            }
          ];
          priority = 90;

          power.platform-profile = {
            "if".is-platform-profile-available = "low-power";
            "then" = "low-power";
          };
          cpu = cpu.low;
        }

        {
          name = "high-load-performance-sustainance";
          "if".all = [
            {
              value.cpu-usage-since = "2sec";
              is-more-than = 0.8;
            }
            {
              value = "$cpu-idle-seconds";
              is-less-than = 30;
            }
            {
              value = "$cpu-temperature";
              is-less-than = 75;
            }
          ];
          priority = 80;

          cpu = {
            energy-perf-bias = {
              "if".all = [{not.is-driver-loaded = "intel_pstate";} {is-energy-perf-bias-available = "performance";}];
              "then" = "performance";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "performance";
              "then" = "performance";
            };
            governor = {
              "else" = {
                "if".is-governor-available = "performance";
                "then" = "performance";
              };
              "if".all = [{is-driver-loaded = "intel_pstate";} {is-energy-performance-preference-available = "performance";}];
              "then" = "powersave";
            };
            turbo = {
              "if" = "?turbo-available";
              "then" = true;
            };
          };
        }

        {
          name = "plugged-in-performance";
          "if".all = [
            {not = "?discharging";}
            {
              value = {cpu-usage-since = "1sec";};
              is-more-than = 0.1;
            }
            {
              value = "$cpu-temperature";
              is-less-than = 80;
            }
          ];
          priority = 70;

          cpu = {
            energy-perf-bias = {
              "if".all = [{not.is-driver-loaded = "intel_pstate";} {is-energy-perf-bias-available = "balance-performance";}];
              "then" = "balance-performance";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "performance";
              "then" = "performance";
            };
            governor = {
              "if".all = [{is-driver-loaded = "intel_pstate";} {is-energy-performance-preference-available = "performance";}];
              "then" = "powersave";
              "else" = {
                "if".is-governor-available = "performance";
                "then" = "performance";
              };
            };
            turbo = {
              "if" = "?turbo-available";
              "then" = true;
            };
          };
        }

        {
          name = "moderate-load-balanced-performance";
          "if".all = [
            {
              value.cpu-usage-since = "5sec";
              is-more-than = 0.4;
            }
            {
              value.cpu-usage-since = "5sec";
              is-less-than = 0.8;
            }
          ];
          priority = 60;

          cpu = {
            energy-perf-bias = {
              "if".is-energy-perf-bias-available = "balance-performance";
              "then" = "balance-performance";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "balance_performance";
              "then" = "balance_performance";
            };
            governor.first-available-governor = ["schedutil" "powersave"];
          };
        }

        {
          name = "low-activity-power-saving";
          priority = 50;
          "if".all = [
            {
              value.cpu-usage-since = "10sec";
              is-less-than = 0.2;
            }
            {
              value = "$cpu-idle-seconds";
              is-more-than = 60;
            }
          ];

          cpu = cpu.low;
        }

        {
          name = "extended-idle-power-saving";
          "if" = {
            value = "$cpu-idle-seconds";
            is-more-than = 300;
          };
          priority = 40;

          cpu = {
            energy-perf-bias = {
              "if".is-energy-perf-bias-available = "power";
              "then" = "power";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "power";
              "then" = "power";
            };
            frequency-mhz-maximum = {
              "if" = "?frequency-available";
              "then" = 1600;
            };
            governor = {
              "if".is-governor-available = "powersave";
              "then" = "powersave";
            };
            turbo = {
              "if" = "?turbo-available";
              "then" = false;
            };
          };
        }

        {
          name = "discharging-battery-conservation";
          "if".all = [
            "?discharging"
            {
              value = "%power-supply-charge";
              is-less-than = 0.5;
            }
          ];
          priority = 30;

          cpu = {
            energy-perf-bias = {
              "if".is-energy-perf-bias-available = "power";
              "then" = "power";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "power";
              "then" = "power";
            };
            frequency-mhz-maximum = {
              "if" = "?frequency-available";
              "then" = 2000;
            };
            governor = {
              "if".is-governor-available = "powersave";
              "then" = "powersave";
            };
            turbo = {
              "if" = "?turbo-available";
              "then" = false;
            };
          };
          power.platform-profile = {
            "if".is-platform-profile-available = "low-power";
            "then" = "low-power";
          };
        }

        {
          name = "battery-balanced";
          "if" = "?discharging";
          priority = 20;

          cpu = {
            energy-perf-bias = {
              "if".is-energy-perf-bias-available = "balance-performance";
              "then" = "balance-performance";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "power";
              "then" = "power";
            };
            frequency-mhz-maximum = {
              "if" = "?frequency-available";
              "then" = 1800;
            };
            frequency-mhz-minimum = {
              "if" = "?frequency-available";
              "then" = "$cpu-frequency-minimum";
            };
            governor = {
              "if".is-governor-available = "powersave";
              "then" = "powersave";
            };
            turbo = {
              "if" = "?turbo-available";
              "then" = false;
            };
          };
        }

        {
          name = "default-balanced";
          priority = 0;

          cpu = {
            energy-perf-bias = {
              "if".is-energy-perf-bias-available = "balance-performance";
              "then" = "balance-performance";
            };
            energy-performance-preference = {
              "if".is-energy-performance-preference-available = "balance_performance";
              "then" = "balance_performance";
            };
            governor.first-available-governor = ["schedutil" "powersave"];
          };
        }
      ];
    };
  };
}
