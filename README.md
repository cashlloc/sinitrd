# sinitrd: Simple Init RAM Disk
Because "sinitramfs" was too long :D

## Requirements
- bash
- python3
- podman
- yq

## config.yaml
For now, `config.yaml` has little configuration options.
This is a huge WIP.

- priv: 
    Can be (sudo|doas|run0)
- hostname: 
    **not implemented yet** 
    input the desired hostname in initramfs
- tag: 
    Only used for debugging purposes, can be changed. But, "latest" is the default value.
- kernel: 
    Can be (download|install)
    **download**: Uses kernel-img to import a kernel image and its modules
    **install**: Uses your current installed kernel and its modules
- kernel-img:
    As part of the ostreefy project, a default kernel image will be provided based on
    Ubuntu's kernel config and Graphene's linux-hardened with a support for OSTree systems.
    The Fedora kernel layout should be respected: 
        /usr/lib/modules/$(kver) should have vmlinuz
- init\_file:
    Input the source for your initramfs's init.
    For now, only files under the same directory are accepted.
- pkgs:
    Optional field.
    Default are set to cryptsetup, dropbear and bind-tools.
    Can be changed or simply not set.
- clean: 
    Can be (true|false).
    If true, the container image generated will be removed after building.

## Run it
`(sudo|doas|run0) bash sinitrd.sh`
 
