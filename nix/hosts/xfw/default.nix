# Host configuration for xfw (FW laptop)
{ pkgs, nixos-hardware, ... }:

{
  imports = [
    ./hardware-configuration.nix
    nixos-hardware.nixosModules.framework-intel-core-ultra-series3
    ../../modules/personal.nix
    ../../modules/laptop.nix
  ];

  networking.hostName = "xfw";

  # Boot configuration (host-specific: disk layout, encryption)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 16;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Intel-specific graphics drivers
  hardware.graphics.extraPackages = with pkgs; [
    # intel-compute-runtime-legacy1
    intel-vaapi-driver
    libva-vdpau-driver
  ];

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    model = "pc101";
    variant = "altgr-intl,euro";
  };
  home-manager.users.jon.wayland.windowManager.sway.config.input."type:keyboard" = {
    xkb_layout = "us";
    xkb_model = "pc101";
    xkb_variant = "altgr-intl,euro";
  };

  # ============================================================================
  # Audio: use the SOF (DSP) driver
  # ============================================================================

  # On Panther Lake, `snd_intel_dspcfg` only picks SOF if NHLT advertises
  # DMICs or SoundWire is present (`FLAG_SOF_ONLY_IF_DMIC_OR_SOUNDWIRE`). This
  # machine's BIOS wires the internal mic to the Realtek ALC285 codec instead
  # (pin 0x12, "Fixed Mic at Int", digital), so auto-detection falls back to
  # legacy `snd_hda_intel`. Both work, but we force SOF, which drives the
  # codec through the DSP (`skl_hda_dsp_generic` + `sof-hda-generic.tplg`)
  # and gives DSP-side DC removal plus SOF's UCM speaker DRC/EQ.
  boot.kernelParams = [ "snd_intel_dspcfg.dsp_driver=3" ];

  # Under SOF, PipeWire configures the card through ALSA UCM rather than its
  # own ACP profiles. UCM models the internal mic (`Mic1`, priority 100) and
  # the combo-jack headset mic (`Headset`, priority 200) as conflicting
  # devices, i.e., separate card profiles. The ALC285 can't detect a mic in
  # the combo jack (it only exposes 'Headset Mic Phantom Jack'), so `Headset`
  # gets no JackControl, is always "available", and WirePlumber always picks
  # the Headset profile -- which records silence from the empty jack.
  #
  # We never want to switch to the combo-jack mic automatically, so the patch
  # lowers `Headset`'s priority to 50, below `Mic1`. Profile priority sums
  # the device priorities, so every Mic1 profile now outranks its Headset
  # counterpart, with or without headphones plugged in. The Headset profiles
  # stay around for manual selection (which WirePlumber then remembers).
  # Making 'Headphone Jack' the headset mic's JackControl would fix the
  # always-available problem more generally, and is probably the right
  # upstream fix, but on its own it would still switch to the jack mic
  # whenever headphones are plugged in.
  #
  # alsa-lib symlinks alsa-ucm-conf into its own share/ at build time, so
  # overlaying alsa-ucm-conf would rebuild alsa-lib and everything linking
  # it. Instead, we build a patched copy and point only the processes that
  # open the card (WirePlumber hosts the ALSA monitor; PipeWire for good
  # measure) at it via `ALSA_CONFIG_UCM2`.
  # TODO: upstream the JackControl fix to alsa-ucm-conf. This local patch
  # would still be needed after that, since it encodes a preference.
  systemd.user.services =
    let
      alsa-ucm-conf = pkgs.alsa-ucm-conf.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./alsa-ucm-headset-mic-low-priority.patch ];
      });
      environment.ALSA_CONFIG_UCM2 = "${alsa-ucm-conf}/share/alsa/ucm2";
    in
    {
      pipewire = { inherit environment; };
      wireplumber = { inherit environment; };
    };

  # Fingerprint reader
  services.fprintd = {
    enable = true;
    # tod = { };
  };

  # Firewall
  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
