{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    radeontop
    nvtop
  ];
}
