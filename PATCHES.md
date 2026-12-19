# Sunlight patches

What Sunlight carries on top of AOSP's `android-mainline` branches: its own
patches, the ones brought over from the `linux-sunlight` 7.3 tree, and the
Clear Linux patches evaluated for it. Commits are on `next-full` unless
noted; hashes are as of `7.3.0-lowlatency-sunlight-nf14`.

For `nf14` the series was rebuilt on the same upstream tree, so every hash
changed: fixes are folded into the patch they fix, patches that cancelled each
other are gone, and 128 commits became 80, plus the `localversion` commit of
the release. Folding changed no code; the two new fixes of `nf14` are separate
commits. The tags up to `nf13` keep the old history.

## Versioning (both `next` and `next-full`)

| Patch | Why |
|---|---|
| `SUNLIGHT: Default localversion` | adds the `localversion` file |
| `SUNLIGHT: Append lowlatency keyword at localversion` (folded into the first one on `next-full`) | `-lowlatency-sunlight…` suffix |
| `SUNLIGHT: scripts/setlocalversion: Move localversion* files to the end` | the suffix ends the release string |
| `SUNLIGHT: scripts/setlocalversion: remove "+" tag for git repo short version` | `uname -r` equals the tag, with no `+` |
| `SUNLIGHT: Append next[-full] keyword at localversion`, `Update next keyword at localversion` (on `next-full`, those up to `nf13` are folded into the first one) | the `n<N>` / `nf<N>` suffix of each release |

## From linux-sunlight 7.3 (`next-full` only)

Since `nf8`. These are the `SUNLIGHT:` patches of the `linux-sunlight` tree's
`7.3` branch (`19a3189fdcfb..ad3c76c4434d`, 83 commits), cherry-picked in
their original order onto `nf7`; `nf14` folds some of them together. The
authors are kept: three patches
(`depmod`, `FUTEX_WAIT_MULTIPLE`, `cdrom`) are by their upstream authors, the
rest by Ionut Nechita.

`nf8` was built with the package's configuration and with
`CONFIG_CPU_IDLE_GOV_ADAPTIVE=y`; `nf8` and `nf9` have booted on one ASUS
laptop. The code of `nf14` was built in full with
`sunlight/gcc/config-sunlight-lowlatency` (GCC 14, without debug info, BTF,
`sched_ext` and Rust) and booted in QEMU with `preempt=full` and
`preempt=lazy`, loading the kernel directly. It has not been booted through
UEFI or on hardware yet. The files that the folded scheduler, timer, IRQ and
fork patches touch also compile with `CONFIG_PREEMPT_RT=y`, but no
`PREEMPT_RT` kernel was linked or booted. None of the scheduler, timer or
memory changes has been measured on this tree.

What the `linux-next-full` package gets, through `make olddefconfig` with an
unchanged `files/x86_64-dotconfig`: `CONFIG_SCHED_BORE=y` (its default),
`CONFIG_HZ=1000`, and no adaptive governor. `sunlight/gcc/config-sunlight-lowlatency`
is `linux-sunlight`'s own configuration (858 Hz, `NO_HZ_FULL`, the adaptive
governor); the package does not use it.

### Scheduler, timers, memory

| Commit | Patch |
|---|---|
| `760d6c4` | SCHED: BORE - CPU scheduler v7.3 |
| `f4560a7` | SCHED: prefer prevcpu for wakeup v7 |
| `08c9af1` | sched/fair: implement `sysctl_sched_child_runs_first` |
| `8e3e59e` | sched/core: avoid the lock in `sched_move_task()` when the group does not change; undone by `0d45d6a` |
| `0d45d6a` | (`nf14`) sched/core: always requeue the task in `sched_move_task()`, as mainline does |
| `9b69553` | sched: micro-optimizations |
| `e7f0147` | sched: `rt` mode for `PREEMPT_DYNAMIC`, lazy with a bounded deferral (`kernel.sched_lazy_defer_ticks`) |
| `9090246` | 858 Hz timer frequency (`CONFIG_HZ_858`) |
| `32ce6ea` | x86/irq: ULL optimizations |
| `99ad87e` | mm: ULL optimizations |
| `456bf39` | timer: ULL optimizations |
| `48ff5a611` | isolation: ULL optimizations |
| `e9e9510` | fork: ULL memory pools for `task_struct` and `mm_struct`, taken with interrupts off since `nf9` |
| `5af26b9` | tick/nohz: skip the jiffies update on tick restart for non-timekeeper `nohz_full` CPUs |
| `87e8054` | clocksource: two consecutive skewed intervals before marking unstable |
| `7a8e8ad` | x86/tsc: retry refined calibration when it deviates from the early one |
| `cfe61fd` | cpufreq: `time_in_state` accounting safe on `PREEMPT_RT` |
| `ab39791` | blk-mq: `atomic_t` `quiesce_depth` against lock contention on RT |
| `4fd9090` | workqueue: `wq_cpu_intensive_thresh_us` default 30 ms, not 10 ms |
| `3a5ea58` | sched/psi: minor change |

`0d45d6a` is there because mainline had the same shortcut and reverted it in
76f970ce51c8 ("Revert "sched/core: Reduce cost of sched_move_task when config
autogroup""), after a drop of about 30% in the UnixBench spawn test. The check
also ran before the runqueue lock was taken.

### The adaptive cpuidle governor

| Commit | Patch |
|---|---|
| `89deef6` | cpuidle: adaptive governor with workload-aware C-state selection, SMT-sibling cap, desktop/server profiles, tracepoints, sysfs interface and runtime tunables |
| `c9ebc9e` | sched: restore `nr_iowait_cpu()` for the governor |

`89deef6` holds the former ten commits, with the three fixes of `nf13`: the
moving average of the idle time overflowed when a sample was below it, the
load factor was always 0 because it read an empty runqueue (it uses
`cpu_util_cfs()` now), and the network factor was not refreshed on quiet CPUs.

`CONFIG_CPU_IDLE_GOV_ADAPTIVE` is off unless selected. `c9ebc9e` is new in
this port: upstream b99b7f60c5b4 ("sched: Replace nr_iowait_cpu() with a
bool accessor") removed the function the governor scales its I/O factor
with, and the governor no longer built.

### Hardware

| Commit | Patch |
|---|---|
| `aebc084` | HID: asus: input registration for ROG N-Key keyboards |
| `ca6d0c7` | usb: xhci-pci: force reset on resume, ASUS ROG Zephyrus G14 |
| `8ba6cb3` | ACPI: no duplicate `_S0W` warnings, ASUS ROG Zephyrus G14 |
| `a7a72f4` | ELAN touchpad IDs for ASUS K505ZA / X505ZA; without ELAN1201 since `nf12`, as that touchpad works with `i2c_hid_acpi` |
| `c6fca52` | ACPICA: a Buffer for the Package in `_DSM` argument 4 |
| `91512dc` | drm/amdgpu: TLB flush failures after hibernation resume |
| `6369d26` | drm/amd/display: missing validation status messages |
| `9e4264d` | drm: minor fix in `drm_file.c` |
| `5d2cfd9` | wifi: mt76: mt7921e: FLR to recover the device |
| `ac0104c` | mac80211: no spurious warnings while quiescing for suspend |
| `4c17648` | Bluetooth: btusb: work around a command 0xfc05 TX timeout |
| `c49a5e8` | Bluetooth: btusb: minor change |
| `77a634a` | (`nf14`) Bluetooth: btusb: fix for `c49a5e8`, which released the reset GPIO twice when the MediaTek ISO interface could not be claimed |
| `afaaf8c` | ALSA: usb: PCM and mic resolution for the AB13X USB audio |
| `6e5d2cc` | ALSA: usb: no warning from `init_cur_mix_raw` |
| `dbfeb72` | Logitech C310 webcam quirk |
| `c5344da` | media: dvb-core: use-after-free in `dvb_frontend` |
| `472b300` | cdrom: do not lock the tray when in use (Andy Whitcroft) |
| `3d840a6` | PCI: AB-BA deadlock between `device_lock` and the rescan/remove lock in `remove_store` |
| `f3db6f3` | PCI/IOV: reentrant `pci_lock_rescan_remove()` around `sriov_add_vfs`/`sriov_del_vfs` |
| `9006d36` | X299 system improvement |
| `af64880` | fbdev: minor change in `nvidia.c` and `fbdev.c` |

### Interfaces and build

| Commit | Patch |
|---|---|
| `67e8a14` | futex: `FUTEX_WAIT_MULTIPLE` (opcode 31) (André Almeida) |
| `d36ec3b` | depmod: install modules under a prefix (Michal Suchanek) |
| `4f411155` | x86: no `HAVE_EISA` |
| `32babd8` | `Kconfig.ext` placeholder for non-Kleaf builds |
| `25aceae` | `Kconfig.gki`: `GKI_HIDDEN_ANDROID_CONFIGS` (`ASHMEM` only with `RUST`) and `GKI_HIDDEN_CPU_IDLE_GOV_CONFIGS`; `OF`, `OF_GPIO` and `POWER_RESET` in `GKI_HIDDEN_GPIO_CONFIGS`; build fixes for `VIDEOBUF2_CORE` and `USB_PHY` |
| `816e3b5` | `sunlight/gcc/config-sunlight-lowlatency` |

### Log levels

Messages lowered so a normal boot does not log them as errors or warnings:
`2f8adaf` (acpica, `dd.c`, mt7921, sp5100_tco, nvme, i2c-piix4, sd, SGX,
btintel, xenbus, hdac controller), `e2891f9` (`FAN_TYPE_FAULT`), `a51324c6`
(TDX on unsupported platforms).

### Adapted while porting

Four patches did not apply as they were. Two of them are now `e7f0147`; the
commit messages of the other two end with a `[ Port to next-full: … ]` note:

- `e7f0147`: in this tree `none` and `voluntary` are no longer
  dynamic preemption modes and the `cond_resched`/`irqentry` static calls
  are gone, so the `rt` mode only switches the lazy keys: `full` and `lazy`
  clear the deferral key, `rt` sets the lazy key and the deferral key. The
  Kconfig help lists the modes this tree has.
- `456bf39`: `tick_nohz_restart()` forwards the last tick through
  `tick_nohz_forward_last_tick()`; the prefetches go before it.
- `f4560a7`: the early returns for an idle recent or previous core go
  through `select_idle_smt_cpu()`, as every other exit of
  `select_idle_sibling()` does here. On CPUs with asymmetric SMT priority
  this can pick a different sibling than the original patch did.

### Not brought over, or dropped

| Patch | Why |
|---|---|
| net: no false "Dead loop" detection on `PREEMPT_RT` (in `nf8` and `nf9`) | dropped in `nf10`: it lost packets when two CPUs sent on the same queueless device (WireGuard, veth, bridges, mt7921e Wi-Fi) |
| Default localversion, Append lowlatency keyword at localversion, both `scripts/setlocalversion` patches | `next-full` already has them (see Versioning) |
| Revert "ANDROID: GKI: report fake v7.2-rc9 kernel version" | nothing to revert in this tree |
| `Kconfig.gki`: condition `QCOM_SMEM_STATE` on `QCOM_SOC` | `android-mainline` already conditions it (on `ARCH_QCOM`) |

## Other patches (`next-full` only)

| Since | Commit | Patch | Effect |
|---|---|---|---|
| nf11 | `b0c1228`, `155b168`, `e975d0c`, `b6dcb41`, `89c4902` | module/kallsyms: binary search for module text symbols, also in livepatch modules: the [v4 series] by Stanislaw Gruszka and two preparations for it | faster address lookup in modules |
| nf11 | `a1de553` | module/kallsyms: use that index while the module loads | first load in a KVM guest: i915 109 ms, not 274 ms; amdgpu 159 ms, not 1628 ms |
| nf11 | `0f5f58f` | Revert "ANDROID: certs: improve build reproduction" | no "Problem parsing in-kernel X.509 certificate list" at boot; `SYSTEM_TRUSTED_KEYS` certificates are not skipped |

The load times are those in the commit message of `a1de553`, the median of 5
boots without the hardware. `nf10` had an earlier version of the kallsyms
change, which sorted the symbol table itself; the v4 series replaced it.

[v4 series]: https://lore.kernel.org/all/20261211071623.20407-1-stf_xl@wp.pl/

## Ported from Clear Linux (`next-full` only)

From the Clear Linux kernel (`clearlinux-pkgs/linux`, 6.15.7, archived in
2025). Each was checked against the current tree before porting: that it
still applies, that mainline does not already do the same, and that the
touched files build.

| Since | Commit | Patch | Effect |
|---|---|---|---|
| nf3 | `eb84ccd` | i8042: decrease debug message level to info | less log noise |
| nf3 | `d87a5aa` | pci pme wakeups | PME checks every 4 s, not 1 s: fewer laptop wakeups |
| nf3 | `0862b60` | migrate some systemd defaults to the kernel defaults | no `dummy0` / `bond0` created by default |
| nf3 | `0a769a1` | ata: libahci: ignore staggered spin-up | faster boot; `libahci.ignore_sss=0` restores it |
| nf3 | `910bcfc` | print CPU that faults | the CPU number in crash reports |
| nf3 | `bc06f96` | crypto: kdf: make the module init call a late init call | slightly faster boot |
| nf3 | `7dfd546` | ACPI: align slab for improved memory performance | slightly faster ACPICA |
| nf3 | `4008963` | thermal: intel: powerclamp: don't report an error on other CPUs; check MWAIT first | correct messages |
| nf3 | `d30dd94` | readdir: add unlikely hint on len check | branch hint |
| nf4 | `69761be` | locking: rwsem: spin faster | waiters notice a released rwsem sooner |
| nf4 | `00839c0` | sched/fair: better idle balancing | idle CPUs pull work more often |
| nf4 | `ddd70a5` | init: lower the default timer slack to 50 ns | timers fire closer to their deadline; costs battery |
| nf5 | `24ee26b` | net: sock: increase default number of `_SK_MEM_PACKETS` to 1024 | default socket buffers ~832 KiB, not ~208 KiB |
| nf5 | `ff613be` | net: sock: keep 64 KiB of forward allocation on uncharge | fewer accounting round trips; more memory held per socket |
| nf7 | `c6af36d` | memcg: increase `MEMCG_CHARGE_BATCH` to 127 | fewer memcg charge round trips; per-CPU stock up to 127 pages, not 64 |
| nf7 | `c04ab6b` | cpuidle: psd: power sleep demotion prevention for PCIe NVMe I/O | a CPU stays out of deep idle for 1 ms after submitting NVMe I/O; costs power |
| nf7 | `efd5f91` | itmt_epb: use epb to scale itmt | ITMT core priority scaled by the energy/performance bias |

`24ee26b` changes only the *default* socket buffer sizes
(`net.core.{r,w}mem_default`). Its commit message says the maximums grow as
well; they do not: since a6d4f25888b8 ("net: set net.core.rmem_max and
net.core.wmem_max to 4 MB") the maximums are a fixed 4 MiB.

The timer slack and socket buffer defaults can be changed back where they do
not fit: per service with slinit's `timer-slack-nsec`, and system-wide with
the `net.core.{r,w}mem_default` sysctls.

The three `nf7` patches build with Sunlight's configuration and have not been
measured yet:

- `c6af36d` is Clear's 0174 with 127 instead of 128. 128 does not build:
  since f735eebe55f8 ("memcg: multi-memcg percpu charge cache") the batch
  must fit in an `s8`.
- `c04ab6b` (0173) adds `CONFIG_CPU_IDLE_PSD`, default `y`. It is not tied to
  a CPU vendor, and only the `menu` cpuidle governor honours it. To measure:
  NVMe I/O latency and idle power, with the option on and off.
- `efd5f91` (0128) scales the priority on every system that uses ITMT, not
  only hybrid Intel CPUs: `intel_pstate`, Turbo Boost Max 3.0 and
  `amd-pstate` preferred cores. Until `energy_perf_bias` is written the
  ratio is 244/256 for every CPU; because the result is an integer, two
  priorities that differ by one can become equal. Unlike Clear's patch it
  refreshes the scheduler's cached preferred CPU when the ratio changes. To
  test: core selection on a hybrid Intel CPU and on an AMD CPU with
  preferred cores.

### Already in mainline

Not ported, because the tree already has them or their effect:

- **0108** smpboot: reuse timer calibration — `calibrate_delay_is_known()`
  already reuses CPU0's calibration when the TSC is constant and stable; the
  patch would only add the unsafe case.
- **0130** itmt2 ADL fixes — `intel_pstate_set_itmt_prio()` already falls back
  to the HWP capabilities when CPPC reports 0xff. The patch still applies
  cleanly, and would duplicate that code.
- **0149**, **0150** select: unlikely branch hints.
- **0168** intel_idle: C1 demotion sysfs knob — now
  `/sys/devices/system/cpu/cpuidle/intel_c1_demotion`.

### Not ported

| Patch | Why not |
|---|---|
| 0050 revert ext4 EA inode under buffer lock | a 6.15 fix; does not apply |
| 0102 longer ext4 commit age | loses more data on power loss |
| 0106 intel_idle C-state tweaks | 28 hunks only apply with fuzz, in per-CPU tables |
| 0111 TCP memory tuning | a sysctl does it |
| 0112 wait for partition and retry scan | Sunlight boots through an initramfs; `rootwait` covers it |
| 0114 boot option to allow unsigned modules | weakens module signing |
| 0115 stateless firmware loading | Clear's stateless layout |
| 0117 user.* xattrs on symlinks | changes xattr semantics, for Clear Containers |
| 0120 accept() in LIFO order | puts the exclusive waiter first, against the ordering `inet_csk_wait_for_connect()` relies on; no effect on epoll or `SO_REUSEPORT` servers |
| 0127, 0134 raid6 boot benchmark | do not apply after the move to `lib/raid/raid6`; matter only with software RAID |
| 0131 per-CPU page watermark | does not apply |
| 0133 novector | `-O3 -march=westmere` forces a CPU baseline |
| 0135 initcall_debug output | only matters with `initcall_debug` |
| 0137 libsgrowdown | changes the ELF `mmap_base`, i.e. the ASLR layout |
| 0141 EPP retune | one constant, unclear effect |
| 0156 rate-limit sched_yield | can break games running under Proton |
| 0158 clocksource checks only on AMD | weakens the TSC watchdog on Intel |
| 0164 KVM VMX late init | does not apply; small gain |
| 0166 no CPU limit in sched/fair scaling | longer slices on many cores, against low latency |

Clear itself disabled 0109, 0118, 0125, 0132, 0138, 0147 and 0148; they were
not evaluated further.
