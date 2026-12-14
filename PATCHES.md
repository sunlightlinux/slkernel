# Sunlight patches

What Sunlight carries on top of AOSP's `android-mainline` branches: its own
patches, the ones brought over from the `linux-sunlight` 7.3 tree, and the
Clear Linux patches evaluated for it. Commits are on `next-full` unless
noted; hashes are as of `7.3.0-lowlatency-sunlight-nf9`.

## Versioning (both `next` and `next-full`)

| Patch | Why |
|---|---|
| `SUNLIGHT: Default localversion` | adds the `localversion` file |
| `SUNLIGHT: Append lowlatency keyword at localversion` | `-lowlatency-sunlight…` suffix |
| `SUNLIGHT: scripts/setlocalversion: Move localversion* files to the end` | the suffix ends the release string |
| `SUNLIGHT: scripts/setlocalversion: remove "+" tag for git repo short version` | `uname -r` equals the tag, with no `+` |
| `SUNLIGHT: Append next[-full] keyword at localversion`, `Update next keyword at localversion` | the `n<N>` / `nf<N>` suffix of each release |

## From linux-sunlight 7.3 (`next-full` only)

Since `nf8`. These are the `SUNLIGHT:` patches of the `linux-sunlight` tree's
`7.3` branch (`19a3189fdcfb..ad3c76c4434d`, 83 commits), cherry-picked in
their original order onto `nf7`. The authors are kept: three patches
(`depmod`, `FUTEX_WAIT_MULTIPLE`, `cdrom`) are by their upstream authors, the
rest by Ionut Nechita.

The whole tree builds with the package's configuration and with
`CONFIG_CPU_IDLE_GOV_ADAPTIVE=y`; `nf8` has booted on one ASUS laptop, `nf9`
has not been booted yet. The
`rt` preemption mode was not built with `CONFIG_PREEMPT_RT=y`, and none of
the scheduler, timer or memory changes has been measured on this tree.

What the `linux-next-full` package gets, through `make olddefconfig` with an
unchanged `files/x86_64-dotconfig`: `CONFIG_SCHED_BORE=y` (its default),
`CONFIG_HZ=1000`, and no adaptive governor. `sunlight/gcc/config-sunlight-lowlatency`
is `linux-sunlight`'s own configuration (858 Hz, `NO_HZ_FULL`, the adaptive
governor); the package does not use it.

### Scheduler, timers, memory

| Commit | Patch |
|---|---|
| `d99d36b0` | SCHED: BORE - CPU scheduler v7.3 |
| `f0ea94f` | SCHED: prefer prevcpu for wakeup v7 |
| `66fb0ab` | sched/fair: implement `sysctl_sched_child_runs_first` |
| `77861410` | sched/core: avoid the lock in `sched_move_task()` when the group does not change |
| `b056d09` | sched: update the runqueue clock in `sched_move_task()` |
| `e9156a1` | sched: micro-optimizations |
| `4cefedc` | sched: `rt` mode for `PREEMPT_DYNAMIC` |
| `bc20faa` | sched: make the `rt` mode lazy with a bounded deferral (`kernel.sched_lazy_defer_ticks`) |
| `ece1fc7` | 858 Hz timer frequency (`CONFIG_HZ_858`) |
| `12597d8` | x86/irq: ULL optimizations |
| `307e9d7` | mm: ULL optimizations |
| `ad3b8d1` | timer: ULL optimizations |
| `cce8de6` | ULL: `CONFIG_HZ_858` in the ULL optimizations |
| `7ebc997` | isolation: ULL optimizations |
| `b80286a`, `f21becd`, `db3e234` | fork: ULL memory pools for `task_struct` and `mm_struct`, a NULL dereference fix, and (`nf9`) the pools taken with interrupts off |
| `49591203` | tick/nohz: skip the jiffies update on tick restart for non-timekeeper `nohz_full` CPUs |
| `3171773` | clocksource: two consecutive skewed intervals before marking unstable |
| `ead1f51` | x86/tsc: retry refined calibration when it deviates from the early one |
| `5d1c01d` | cpufreq: `time_in_state` accounting safe on `PREEMPT_RT` |
| `dcaea5e` | blk-mq: `atomic_t` `quiesce_depth` against lock contention on RT |
| `0051131` | net: no false "Dead loop" detection on `PREEMPT_RT` |
| `77826ce` | workqueue: `wq_cpu_intensive_thresh_us` default 30 ms, not 10 ms |
| `c537e00` | sched/psi: minor change |

### The adaptive cpuidle governor

| Commit | Patch |
|---|---|
| `58950dc` | cpuidle: adaptive governor with workload-aware C-state selection |
| `c6011f1` | fixes: network init, workqueue race, battery boost |
| `4c5be17` | hot-path performance for big servers |
| `d3ee183` | SMT-sibling cap and the desktop/server profile choice |
| `bad221f` | EMA refresh inversion fix, stricter promotion on AC |
| `bb3dd5f` | hot-path skip and a 500 ms residency cap on server |
| `58b8106` | tracepoints, sysfs interface, runtime tunables |
| `6a2709b` | sched: restore `nr_iowait_cpu()` for the governor |

`CONFIG_CPU_IDLE_GOV_ADAPTIVE` is off unless selected. `6a2709b` is new in
this port: upstream b99b7f60c5b4 ("sched: Replace nr_iowait_cpu() with a
bool accessor") removed the function the governor scales its I/O factor
with, and the governor no longer built.

### Hardware

| Commit | Patch |
|---|---|
| `e4e5bea` | HID: asus: input registration for ROG N-Key keyboards |
| `d6ca881` | usb: xhci-pci: force reset on resume, ASUS ROG Zephyrus G14 |
| `8cec529c` | ACPI: no duplicate `_S0W` warnings, ASUS ROG Zephyrus G14 |
| `8cafc94` | ELAN touchpad ID for ASUS K505ZA / X505ZA |
| `53eafe2` | ACPICA: a Buffer for the Package in `_DSM` argument 4 |
| `45b9f6d` | drm/amdgpu: TLB flush failures after hibernation resume |
| `9c45d7f` | drm/amd/display: missing validation status messages |
| `db7cb4e` | drm: minor fix in `drm_file.c` |
| `d2b9a4f` | wifi: mt76: mt7921e: FLR to recover the device |
| `f675c68` | mac80211: no spurious warnings while quiescing for suspend |
| `2788465` | Bluetooth: btusb: work around a command 0xfc05 TX timeout |
| `383cd27` | Bluetooth: btusb: minor change |
| `1de4c9f` | ALSA: usb: PCM and mic resolution for the AB13X USB audio |
| `a7aed4c` | ALSA: usb: no warning from `init_cur_mix_raw` |
| `69fdd70` | Logitech C310 webcam quirk |
| `eb3398d` | media: dvb-core: use-after-free in `dvb_frontend` |
| `42391aa` | cdrom: do not lock the tray when in use (Andy Whitcroft) |
| `4545ebf` | PCI: AB-BA deadlock between `device_lock` and the rescan/remove lock in `remove_store` |
| `03544eb` | PCI/IOV: reentrant `pci_lock_rescan_remove()` around `sriov_add_vfs`/`sriov_del_vfs` |
| `a61c313` | X299 system improvement |
| `c2d87f5` | fbdev: minor change in `nvidia.c` and `fbdev.c` |

### Interfaces and build

| Commit | Patch |
|---|---|
| `961bc4b` | futex: `FUTEX_WAIT_MULTIPLE` (opcode 31) (André Almeida) |
| `e31d24d` | depmod: install modules under a prefix (Michal Suchanek) |
| `b6905f2` | x86: no `HAVE_EISA` |
| `63d60e5` | `Kconfig.ext` placeholder for non-Kleaf builds |
| `a1a7be5`, `39a4a6d` | `GKI_HIDDEN_ANDROID_CONFIGS`, and a build fix for it |
| `130233b` | `GKI_HIDDEN_CPU_IDLE_GOV_CONFIGS` |
| `39ddbd6`, `c787b79` | `OF`, `OF_GPIO` and `POWER_RESET` in `GKI_HIDDEN_GPIO_CONFIGS` |
| `a19e80c`, `cf7f158` | build fixes for `VIDEOBUF2_CORE` and `USB_PHY` |
| `9f91dea` | `Kconfig.gki`: `ASHMEM` select conditional on `RUST` |
| `b622bab` | `sunlight/gcc/config-sunlight-lowlatency` |

### Log levels

Messages lowered so a normal boot does not log them as errors or warnings:
`4bf1185`, `cb241bd`, `e0ff41c` (general), `76253a8` (`FAN_TYPE_FAULT`),
`b846743`, `fad1c5b4` (`dd.c`), `491f2ef` (SGX), `9c82c7c` (btintel),
`575e974` (i2c-piix4), `5a9ef26` (xenbus), `eadeedc` (hdac controller),
`74312a9` (TDX on unsupported platforms).

### Adapted while porting

Four patches did not apply as they were; each commit message ends with a
`[ Port to next-full: … ]` note:

- `4cefedc` and `bc20faa`: in this tree `none` and `voluntary` are no longer
  dynamic preemption modes and the `cond_resched`/`irqentry` static calls
  are gone, so the `rt` mode only switches the lazy keys: `full` and `lazy`
  clear the deferral key, `rt` sets the lazy key and the deferral key. The
  Kconfig help lists the modes this tree has.
- `ad3b8d1`: `tick_nohz_restart()` forwards the last tick through
  `tick_nohz_forward_last_tick()`; the prefetches go before it.
- `f0ea94f`: the early returns for an idle recent or previous core go
  through `select_idle_smt_cpu()`, as every other exit of
  `select_idle_sibling()` does here. On CPUs with asymmetric SMT priority
  this can pick a different sibling than the original patch did.

### Not brought over

| Patch | Why |
|---|---|
| Default localversion, Append lowlatency keyword at localversion, both `scripts/setlocalversion` patches | `next-full` already has them (see Versioning) |
| Revert "ANDROID: GKI: report fake v7.2-rc9 kernel version" | nothing to revert in this tree |
| `Kconfig.gki`: condition `QCOM_SMEM_STATE` on `QCOM_SOC` | `android-mainline` already conditions it (on `ARCH_QCOM`) |

## Ported from Clear Linux (`next-full` only)

From the Clear Linux kernel (`clearlinux-pkgs/linux`, 6.15.7, archived in
2025). Each was checked against the current tree before porting: that it
still applies, that mainline does not already do the same, and that the
touched files build.

| Since | Commit | Patch | Effect |
|---|---|---|---|
| nf3 | `bb1f37b` | i8042: decrease debug message level to info | less log noise |
| nf3 | `d248f55` | pci pme wakeups | PME checks every 4 s, not 1 s: fewer laptop wakeups |
| nf3 | `9d5b678` | migrate some systemd defaults to the kernel defaults | no `dummy0` / `bond0` created by default |
| nf3 | `8e44e05` | ata: libahci: ignore staggered spin-up | faster boot; `libahci.ignore_sss=0` restores it |
| nf3 | `6a0cab2` | print CPU that faults | the CPU number in crash reports |
| nf3 | `0bb904d` | don't report an error if PowerClamp run on other CPU | correct messages |
| nf3 | `4130ac4` | crypto: kdf: make the module init call a late init call | slightly faster boot |
| nf3 | `78227256` | ACPI: align slab for improved memory performance | slightly faster ACPICA |
| nf3 | `c8c796e` | thermal: intel: powerclamp: check MWAIT first | correct messages |
| nf3 | `8b32d9d` | readdir: add unlikely hint on len check | branch hint |
| nf4 | `23cba8d` | locking: rwsem: spin faster | waiters notice a released rwsem sooner |
| nf4 | `1086193` | sched/fair: better idle balancing | idle CPUs pull work more often |
| nf4 | `b978103` | init: lower the default timer slack to 50 ns | timers fire closer to their deadline; costs battery |
| nf5 | `4004a4a` | net: sock: increase default number of `_SK_MEM_PACKETS` to 1024 | default socket buffers ~832 KiB, not ~208 KiB |
| nf5 | `9df054c` | net: sock: keep 64 KiB of forward allocation on uncharge | fewer accounting round trips; more memory held per socket |
| nf7 | `d4341fe` | memcg: increase `MEMCG_CHARGE_BATCH` to 127 | fewer memcg charge round trips; per-CPU stock up to 127 pages, not 64 |
| nf7 | `3f97af2` | cpuidle: psd: power sleep demotion prevention for PCIe NVMe I/O | a CPU stays out of deep idle for 1 ms after submitting NVMe I/O; costs power |
| nf7 | `7cca55a` | itmt_epb: use epb to scale itmt | ITMT core priority scaled by the energy/performance bias |

`4004a4a` changes only the *default* socket buffer sizes
(`net.core.{r,w}mem_default`). Its commit message says the maximums grow as
well; they do not: since a6d4f25888b8 ("net: set net.core.rmem_max and
net.core.wmem_max to 4 MB") the maximums are a fixed 4 MiB.

The timer slack and socket buffer defaults can be changed back where they do
not fit: per service with slinit's `timer-slack-nsec`, and system-wide with
the `net.core.{r,w}mem_default` sysctls.

The three `nf7` patches build with Sunlight's configuration and have not been
measured yet:

- `d4341fe` is Clear's 0174 with 127 instead of 128. 128 does not build:
  since f735eebe55f8 ("memcg: multi-memcg percpu charge cache") the batch
  must fit in an `s8`.
- `3f97af2` (0173) adds `CONFIG_CPU_IDLE_PSD`, default `y`. It is not tied to
  a CPU vendor, and only the `menu` cpuidle governor honours it. To measure:
  NVMe I/O latency and idle power, with the option on and off.
- `7cca55a` (0128) scales the priority on every system that uses ITMT, not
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
