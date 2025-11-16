{ config, lib, pkgs, ... }:

{
  # Basic system settings
  time.timeZone = "Australia/Melbourne";

  # Essential packages
  environment.systemPackages = with pkgs; [
    bat
    btop
    curl
    git
    htop
    neovim
    rsync
    wget
  ];

  # Nix settings
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Use systemd-networkd (not NetworkManager)
  networking.useDHCP = false;

  # Neovim as default editor
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
  };

  # Fish shell
  programs.fish.enable = true;
  users.defaultUserShell = pkgs.fish;

  # SSH configuration
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # SSH host keys in /persist
  services.openssh.hostKeys = [
    {
      path = "/persist/ssh_host_rsa_key";
      type = "rsa";
      bits = 4096;
    }
    {
      path = "/persist/ssh_host_ed25519_key";
      type = "ed25519";
    }
  ];

  # fail2ban for SSH protection
  services.fail2ban = {
    enable = true;
    bantime-increment.enable = true;
  };

  # Root SSH authorized keys
  users.users.root.openssh.authorizedKeys.keyFiles = [
    ../keys/rootlab.pub
  ];

  # Impermanence configuration
  environment.persistence."/persist" = {
    enable = true;
    hideMounts = true;
    directories = [
      "/var/lib/nixos"
      "/var/log"
    ];
    files = [
      "/etc/machine-id"
    ];
    users.root = {
      home = "/root";
      files = [
        ".local/share/fish/fish_history"
      ];
    };
  };

  # Mark /persist as needed for boot
  fileSystems."/persist".neededForBoot = true;

  # Rollback root filesystem on boot (with error handling)
  boot.initrd.postResumeCommands = lib.mkAfter ''
    # Only rollback if the snapshot exists
    if zfs list -t snapshot rpool/root@blank >/dev/null 2>&1; then
      zfs rollback -r rpool/root@blank
    else
      echo "Warning: rpool/root@blank snapshot not found, skipping rollback"
    fi
  '';

  # Enable verbose boot for debugging
  boot.initrd.verbose = true;

  system.stateVersion = "24.11";
}
