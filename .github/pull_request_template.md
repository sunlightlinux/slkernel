## Description

Brief description of the change and why it is needed.

> The kernel `.config` and the build recipe are not in this repository:
> open those changes against [slpkgs](https://github.com/sunlightlinux/slpkgs)
> (the `linux-next` / `linux-next-full` templates on its `next` branch).
> See CONTRIBUTING.md, "Where a change goes".

## Type of Change

- [ ] Kernel patch added or dropped (`next` and/or `next-full`)
- [ ] Release (`localversion` commit + tag)
- [ ] CI workflow (`main`)
- [ ] Documentation (`main`)

## Testing

- [ ] Kernel package builds with the slpkgs recipe
- [ ] Boot-tested in a VM (QEMU + OVMF, UEFI)
- [ ] Change confirmed via `uname -r`, `zcat /proc/config.gz` / `dmesg`

## Safety Checklist

- [ ] Kernel-branch commits have the `SUNLIGHT:` prefix, a `Change-Id` and
      `Signed-off-by`; a ported patch credits its original author
- [ ] A ported patch is recorded in PATCHES.md
- [ ] No boot-critical option disabled (UEFI `CONFIG_EFI*`, root filesystem,
      block/initramfs)
- [ ] Low-latency preemption profile preserved
- [ ] Upstream delta kept small and justified
