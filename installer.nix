{
  pkgs,
  lib,
  modulesPath,
  self, # Pass `self` from your flake's `specialArgs`
  ...
}:
{
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  # Fast compression since you're building on the fly over the holidays
  isoImage.squashfsCompression = "zstd -Xcompression-level 3";

  # Ensure SSH starts automatically on boot for headless USB-tether access
  systemd.services.sshd.wantedBy = lib.mkForce [ "multi-user.target" ];
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # Replace with your SSH public key (and/or sk-ssh-ed25519@openssh.com key)
  users.users.root.openssh.authorizedKeys.keys = [
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIAZu+e2V/jj2LSttFhBnclFaIz2V8ebejq2JlE0LIqPXAAAABHNzaDo= freyaax400@BladeRunner"
  ];

  # Bake your full flake/git repo into the live environment at /root/flake
  # Using `self.outPath` includes the clean tracked git tree in the Nix store
  environment.etc."nixos-flake".source = self.outPath;
  system.activationScripts.copyFlake = ''
    mkdir -p /root/flake
    cp -rL /etc/nixos-flake/. /root/flake/
    chmod -R u+w /root/flake
  '';

  # Include git and helpful partitioning/network tools in the live ISO
  environment.systemPackages = with pkgs; [
    git
    neovim
    parted
    gptfdisk
    usbutils
    pciutils
  ];
}
