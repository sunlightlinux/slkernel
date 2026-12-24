# slkernel

[![Sync android-mainline](https://github.com/sunlightlinux/slkernel/actions/workflows/sync-android-mainline.yml/badge.svg?branch=main)](https://github.com/sunlightlinux/slkernel/actions/workflows/sync-android-mainline.yml)
[![Sync next](https://github.com/sunlightlinux/slkernel/actions/workflows/sync-next.yml/badge.svg?branch=main)](https://github.com/sunlightlinux/slkernel/actions/workflows/sync-next.yml)
[![Kernel: GPL-2.0](https://img.shields.io/badge/kernel-GPL--2.0-blue)](#license)
[![Docs and CI: Apache-2.0](https://img.shields.io/badge/docs%20%26%20CI-Apache--2.0-blue)](LICENSE)

<sub>Part of **[Sunlight Linux](https://github.com/sunlightlinux)** · [slinit](https://github.com/sunlightlinux/slinit) · [slpam](https://github.com/sunlightlinux/slpam) · [slinstaller](https://github.com/sunlightlinux/slinstaller) · **slkernel** · [slpkgs](https://github.com/sunlightlinux/slpkgs) · [slxbps](https://github.com/sunlightlinux/slxbps) · [sldist](https://github.com/sunlightlinux/sldist) · [sldocs](https://github.com/sunlightlinux/sldocs) · [.github](https://github.com/sunlightlinux/.github) · [slmanifests](https://github.com/sunlightlinux/slmanifests) · [ci](https://github.com/sunlightlinux/ci)</sub>

**The Linux kernel of Sunlight Linux: AOSP's `android-mainline` branches
plus Sunlight's patches, released as tags.** CI merges
upstream into the kernel branches; each release is a `localversion` tag,
shipped as the `linux-next` and `linux-next-full` packages.

| Project | Details |
|---|---|
| **Latest release** | `7.3.0-lowlatency-sunlight-n5` (`linux-next`) and `7.3.0-lowlatency-sunlight-nf18` (`linux-next-full`), both tagged 2026-12-24; tags only, no GitHub releases |
| **Release contract** | `uname -r` of a kernel built from a tag is the tag name — see [the release-tag spec][tags-spec] |
| **Upstream** | [AOSP kernel/common]: `android-mainline` and `android-mainline-desktop`, Linux 7.3.0 at every tag so far |
| **Requires** | x86_64 with UEFI firmware (Sunlight is UEFI-only); the build recipe and `.config` live in [slpkgs], on its `next` branch |
| **License** | Kernel branches: GPL-2.0 (Linux); documentation and CI on `main`: [Apache 2.0](LICENSE) |

The upstream is Linux mainline as carried by the Android Common Kernel
(AOSP's own commits are prefixed `ANDROID:`, `UPSTREAM:`, `FROMGIT:`).
Sunlight's commits are prefixed `SUNLIGHT:`: on `next`, only the patches
that make `uname -r` equal the tag; on `next-full`, those plus seventeen
performance and log-noise patches ported from Clear Linux, the patches of
`linux-sunlight` 7.3, a few others and, since `nf15`, 484 patches, most of
them mainline commits taken from the 7.3 stable releases, each listed in
[PATCHES.md](PATCHES.md). slkernel takes over from `linux-sunlight`, the
organization's standalone kernel tree, which is being retired at 7.4.

**Deliberately out of scope:** choosing or bumping a Linux release (the
tree is whatever AOSP's branches carry, and CI merges it, never rebases);
the kernel `.config` and the package recipe, which belong to slpkgs; and
patches with a config-only or runtime alternative (a sysctl, a slinit
service option), or that weaken a protection such as module signing.

> **New here?** Read [Branches](#branches) and
> [Versions and tags](#versions-and-tags) below: which branch is which, and
> what a tag promises. To change a kernel branch, then read
> [CONTRIBUTING.md](CONTRIBUTING.md).

## Branches

The kernel source lives on its own branches; `main` holds only the
documentation and the CI that keeps those branches current.

| Branch | What it is | Package |
|---|---|---|
| `main` | documentation and CI workflows | — |
| `mainline-check` | AOSP `android-mainline`, merged by CI | — |
| `mainline-check-full` | AOSP `android-mainline-desktop`, merged by CI | — |
| `next` | `mainline-check` + Sunlight's versioning patches | `linux-next` |
| `next-full` | `mainline-check-full` + versioning and [PATCHES.md](PATCHES.md) patches | `linux-next-full` (default kernel since 2026-12-06: slpkgs' `sunlight-base` depends on it on x86_64; `linux-next` before) |

Read the kernel branches with `git show <branch>:<path>` or a
`git worktree`; switching a `main` checkout to them replaces the whole tree.

## How the source stays current

Two GitHub Actions workflows on `main` move upstream changes forward, each
as a `SUNLIGHT: Mainline <date> - ANDROID` merge commit:

| Workflow | When | Merges |
|---|---|---|
| **Sync android-mainline** | scheduled at 03:00 and 15:00 UTC, or by hand | `android-mainline` → `mainline-check`, `android-mainline-desktop` → `mainline-check-full` |
| **Sync next** | after every run of the first, or by hand | `mainline-check` → `next`, `mainline-check-full` → `next-full` |

After a merge it pushed, **Sync next** also lists the files that both
upstream and a Sunlight patch changed
([`sunlight-overlap.sh`](.github/scripts/sunlight-overlap.sh)); when there
are any, Claude is shown the two sides and says in the run summary which
patches deserve another look. A merge that applies cleanly can still
leave a patch calling something upstream renamed. It is advice and cannot
fail the sync. A failed run of either workflow gets a short triage in
its own summary, written by its last job (`ci-triage.yml`).

GitHub may start a scheduled run hours late or skip it, hence two a day; a
run with nothing new exits early. Both merge with `git merge-tree` in a
blobless clone and push only when there is something new. A merge conflict
fails the job instead of guessing: merge the branches by hand, push, and
the next run carries on. Because `next` and `next-full` move on their own,
pull before committing to them locally.

## Versions and tags

Every release of the kernel is a tag on its branch:

```
7.3.0-lowlatency-sunlight-n<N>    on next       (linux-next)
7.3.0-lowlatency-sunlight-nf<N>   on next-full  (linux-next-full)
```

| Tag | Date | Branch |
|---|---|---|
| `n1`, `n2`, `n3` | 2026-11-15, 2026-11-22, 2026-12-01 | `next` |
| `n4`, `n5` | 2026-12-22, 2026-12-24 | `next` |
| `nf1` | 2026-11-15 | `next-full` |
| `nf2` .. `nf5` | 2026-11-22 | `next-full` |
| `nf6` | 2026-12-01 | `next-full` |
| `nf7` | 2026-12-04 | `next-full` |
| `nf8`, `nf9` | 2026-12-13 | `next-full` |
| `nf10` | 2026-12-15 | `next-full` |
| `nf11`, `nf12` | 2026-12-16 | `next-full` |
| `nf13` | 2026-12-17 | `next-full` |
| `nf14` | 2026-12-19 | `next-full` |
| `nf15` | 2026-12-20 | `next-full` |
| `nf16` | 2026-12-21 | `next-full` |
| `nf17` | 2026-12-23 | `next-full` |
| `nf18` | 2026-12-24 | `next-full` |

The Sunlight patches on `next-full` were rebuilt by hand for `nf14` (see
[PATCHES.md](PATCHES.md)), so the branch does not descend from `nf13` and a
clone from before needs `git fetch` and a reset to `origin/next-full`, not a
pull. The older tags are unchanged, and since then they are all that
holds the commits of `nf1` to `nf13`: no branch contains them, so
deleting one of those tags would let the source of a kernel that was
shipped be collected. `nf15` to `nf18` each descend from the tag before
them.

A tag is not yet a package. On 2026-12-24 the slpkgs templates on its
`next` branch name `n5` (`linux-next` 7.3.0, revision 6) and `nf18`
(`linux-next-full` 7.3.0, revision 21); whether a revision has been built
and published is the mirror's business, not this repository's.

Each tag sits on the commit that writes the `localversion` file at the top
of the tree, and the release suffix comes from that file alone:

```
$ git show 7.3.0-lowlatency-sunlight-nf18:localversion
-lowlatency-sunlight-nf18
$ uname -r          # a kernel built from that tag
7.3.0-lowlatency-sunlight-nf18
```

The tags are lightweight. Upstream's `scripts/setlocalversion` only
considers *annotated* tags when it looks for a tag matching
`localversion`, so it never finds these; the two `setlocalversion`
patches in [PATCHES.md](PATCHES.md) put the file's contents at the end of
the release string and drop the `+` it would otherwise append.

`7.3.0` is the Linux version of the tree; `n<N>` and `nf<N>` are separate
counters, one per branch. The branch tips move past the last tag with
every upstream merge, so a tag, not a branch, names a shipped kernel.

## Building a release

The build recipe is in slpkgs, as `linux-next` and `linux-next-full`
templates (each with `-headers` and `-dbg` subpackages) modelled on
void-packages' `srcpkgs/linux*`, on slpkgs' `next` branch
([`linux-next`][tpl-next-live], [`linux-next-full`][tpl-next-full-live];
as first published, for `n2` and `nf5`: [`linux-next`][tpl-next],
[`linux-next-full`][tpl-next-full], links that survive force-pushes to
slpkgs' `next`).

1. Commit the new suffix to `localversion` and tag the commit (see
   [CONTRIBUTING.md](CONTRIBUTING.md#cutting-a-release)).
2. Make the source tarball from the tag:
   ```bash
   git archive --format=tar.gz --prefix=linux-next-full-7.3.0/ \
       7.3.0-lowlatency-sunlight-nf18 > linux-next-full-7.3.0-nf18.tar.gz
   ```
   The prefix is the package name and version, without the suffix. Each tag
   gets its own tarball name, so earlier revisions keep their checksums.
3. Publish the tarball to the Sunlight mirror's `sources/` directory.
4. In the slpkgs template, bump `revision`, the distfile name, `checksum`
   and `_kernver` (which must equal the `uname -r` above).
5. Build with `./xbps-src pkg linux-next-full`, then sign and publish the
   packages to the mirror.

> **Warning:** a broken kernel can leave a system unbootable, and the
> failure shows only after the build succeeds. Boot every new kernel in a VM
> (QEMU + OVMF, since Sunlight is UEFI-only) before publishing it. A newly
> installed kernel sits next to the previous one, which stays in the GRUB
> menu as a fallback.

## Configuration

The kernel `.config` is not on any branch of this repository. Each package
has its own in slpkgs: [`srcpkgs/linux-next/files/x86_64-dotconfig`][dotconfig]
and [`srcpkgs/linux-next-full/files/x86_64-dotconfig`][dotconfig-full].
The templates' `do_configure` copies the file to `.config` and runs
`make olddefconfig` against the tag's tree, so the file is only the input:
the kernel's configuration is what `olddefconfig` makes of it for 7.3.0.

The two files were byte-identical until 2026-12-14. Since `nf10`
`linux-next-full` has a 7.3.0 configuration of its own (see below); the
table describes the `linux-next` file.

| Area | The file in slpkgs | The kernel built from a tag |
|---|---|---|
| Origin | Void's `linux6.18` dotconfig as of void-packages `c1c64954f37` ("linux6.18: update to 6.18.32"), with one line changed, and since 2026-12-13 a second one (`CONFIG_LEDS_BRIGHTNESS_HW_CHANGED=y`) | brought up to 7.3.0 by `olddefconfig` |
| Release suffix | `CONFIG_LOCALVERSION=""` (Void's is `"_1"`), so `localversion` alone supplies the suffix | unchanged |
| Preemption | `CONFIG_PREEMPT_VOLUNTARY=y`, `# CONFIG_PREEMPT is not set`, `CONFIG_PREEMPT_DYNAMIC=y`, `CONFIG_HZ=1000` | `CONFIG_PREEMPT=y`, `CONFIG_PREEMPT_DYNAMIC=y`, `CONFIG_HZ=1000`: full preemption by default, `preempt=lazy` the only alternative at boot |
| Storage | disk controllers and filesystems as modules (`CONFIG_EXT4_FS=m`, `CONFIG_SATA_AHCI=m`; `CONFIG_BLK_DEV_NVME=y`), so an initramfs is required; Sunlight's base brings dracut through `linux-base` | unchanged |
| UEFI | `CONFIG_EFI=y`, `CONFIG_EFI_STUB=y`, `CONFIG_EFIVAR_FS=y` | unchanged |

The preemption row differs because in the 7.3.0 tree
`PREEMPT_VOLUNTARY` depends on `!ARCH_HAS_PREEMPT_LAZY`, which
`arch/x86/Kconfig` selects, so `olddefconfig` cannot keep the file's
choice and resolves it to `CONFIG_PREEMPT=y`. The right-hand column was
measured by running `make ARCH=x86_64 olddefconfig` with that file on a
`git archive` of the `n2` and `nf5` tags (both gave the same values);
no built kernel's `/proc/config.gz` was read. On a running kernel,
`zcat /proc/config.gz | grep -E 'CONFIG_PREEMPT[=_ ]'` and the
`Dynamic Preempt:` line in `dmesg` confirm it.

**Correction (2026-11-28).** Before commit `7c4af55` this section
stated `CONFIG_PREEMPT=y` with `PREEMPT_DYNAMIC` as the configuration;
`7c4af55` marked that as not verified, because Void's file sets
`CONFIG_PREEMPT_VOLUNTARY=y`. The original statement is right about the
built kernel and wrong about the file: the file in slpkgs does not set
`CONFIG_PREEMPT=y`; `olddefconfig` does, because it cannot keep
voluntary preemption on x86 in this tree. Setting voluntary preemption
in the file therefore has no effect on these kernels.

The `linux-next-full` file, as on slpkgs' `next` on 2026-12-24 (the `nf18`
template): a `Linux/x86_64 7.3.0` configuration, described by the slpkgs
commit that introduced it for `nf10` as the kernel default plus
`sunlight-config.sh`. It sets `CONFIG_PREEMPT=y` with
`CONFIG_PREEMPT_DYNAMIC=y`, `CONFIG_HZ_858=y`, `CONFIG_NO_HZ_FULL=y`,
`CONFIG_SCHED_BORE=y` and `CONFIG_CPU_IDLE_GOV_ADAPTIVE=y`; XFS, Btrfs, F2FS,
VFAT and NVMe are built in, ext4 and AHCI are modules; `CONFIG_EFI=y`,
`CONFIG_EFI_STUB=y`, `CONFIG_EFIVAR_FS=m`. These are the values in the file;
what `olddefconfig` makes of them was not measured here.

What is and is not known about the config is tracked in sldocs'
[kernel configuration record][config-doc]. `linux-next` still builds from
the adapted Void file; a dedicated Sunlight config for it is still to come.

## Where this fits

slkernel is one of the projects of the Sunlight Linux tree, wired together
by [slmanifests]:

```bash
repo init -u https://github.com/sunlightlinux/slmanifests.git -b main
repo sync -j4
# slkernel lands at kernel/
```

## Documentation

| Document | What it covers |
|---|---|
| [PATCHES.md](PATCHES.md) | the Sunlight patches on `next` and `next-full`, and every Clear Linux patch evaluated for them, with why it was ported or not |
| [CONTRIBUTING.md](CONTRIBUTING.md) | where a change goes, commit format and Change-Id hook, porting a patch, cutting a release |
| [SECURITY.md](SECURITY.md) | what is security-relevant here, and how to report an issue |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | community standards |
| [CLAUDE.md](CLAUDE.md) | guidelines for LLM-assisted work on the kernel and its config |
| [EXAMPLES.md](EXAMPLES.md) | worked examples for those guidelines |
| [Release-tag spec][tags-spec] (sldocs) | what a tag promises a packager, checked against the repository |
| [Kernel configuration record][config-doc] (sldocs) | what is known about the `.config` |

## Testing

There is no test suite in this repository; the test of a kernel is booting
it. Build the package with the slpkgs recipe, boot it in QEMU with OVMF
against a scratch image, and confirm the change took effect with
`uname -r`, `/boot/config-*` (or `/proc/config.gz`) and `dmesg`.

What `main` holds is checked by Sunlight's Jenkins ([Jenkinsfile](Jenkinsfile)):
`.github/scripts/check-md.sh` (relative links, typographic quotes in the
documents) and `shellcheck` on the scripts. Both run from a checkout.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Kernel patches go to `next` and/or
`next-full` with a `SUNLIGHT:` subject and a Gerrit `Change-Id`; changes to
the documentation and workflows go to `main`.

## License

The documentation and workflows on `main` are under the
[Apache License 2.0](LICENSE). The kernel on the other branches is Linux,
licensed GPL-2.0 (see `COPYING` there); Sunlight's patches to it are under
the same terms.

[slpkgs]: https://github.com/sunlightlinux/slpkgs
[tpl-next]: https://github.com/sunlightlinux/slpkgs/tree/21a8fc38ba87061cb9328e69643749ba6e5f66a6/srcpkgs/linux-next
[tpl-next-full]: https://github.com/sunlightlinux/slpkgs/tree/21a8fc38ba87061cb9328e69643749ba6e5f66a6/srcpkgs/linux-next-full
[tpl-next-live]: https://github.com/sunlightlinux/slpkgs/tree/next/srcpkgs/linux-next
[tpl-next-full-live]: https://github.com/sunlightlinux/slpkgs/tree/next/srcpkgs/linux-next-full
[dotconfig]: https://github.com/sunlightlinux/slpkgs/blob/21a8fc38ba87061cb9328e69643749ba6e5f66a6/srcpkgs/linux-next/files/x86_64-dotconfig
[dotconfig-full]: https://github.com/sunlightlinux/slpkgs/blob/next/srcpkgs/linux-next-full/files/x86_64-dotconfig
[slmanifests]: https://github.com/sunlightlinux/slmanifests
[AOSP kernel/common]: https://android.googlesource.com/kernel/common
[tags-spec]: https://github.com/sunlightlinux/sldocs/blob/1fd7989a20e869d59201d4742159faef991dad4c/specs/slkernel-release-tags.md
[config-doc]: https://github.com/sunlightlinux/sldocs/blob/1fd7989a20e869d59201d4742159faef991dad4c/config/slkernel-kernel-config.md
