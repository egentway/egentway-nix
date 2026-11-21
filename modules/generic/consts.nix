{
  flake.modules.generic.consts = {lib, ...}: {
    options.consts = lib.mkOption {
      type = lib.types.attrsOf lib.types.unspecified;
      default = {};
    };

    config.consts = {
      adminEmail = "eman" + "uele.gent" + "iletti" + "@gma" + "il.com";
      workEmail = "eman" + "uele.gent" + "iletti" + "@wayn" + "et.it";
      sshPublicKeys = {
        sysadmin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO5wcKfxqVOL/z4jtzzHTKj8BsWDC0KkXbRH6xeCdium sysadmin@egent.dev";
        wayadmin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIbxj4WuKhRZoLtt6XH8d/w/BwKkS2pXsax+Rxl4LwnR wayadmin";
      };
      devDomain = "egent.dev";
    };
  };
}
