# Sunlight patches

What Sunlight carries on top of AOSP's `android-mainline` branches: its own
patches, the ones brought over from the `linux-sunlight` 7.3 tree, and the
Clear Linux patches evaluated for it. Commits are on `next-full` unless
noted; hashes are as of `7.3.0-lowlatency-sunlight-nf18`. The patches added
after `nf14` are in a section of their own, [Since nf14](#since-nf14-next-full-only),
at the end.

For `nf14` the series was rebuilt on the same upstream tree, so every hash
changed: fixes are folded into the patch they fix, patches that cancelled each
other are gone, and 128 commits became 80, plus the `localversion` commit of
the release. Folding changed no code; the two new fixes of `nf14` are separate
commits. The tags up to `nf13` keep the old history. `nf15` to `nf18` were
committed on top of `nf14`, so its hashes still hold.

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

What the `linux-next-full` package got when these patches arrived, through
`make olddefconfig` with an unchanged `files/x86_64-dotconfig`:
`CONFIG_SCHED_BORE=y` (its default), `CONFIG_HZ=1000`, and no adaptive
governor. That file has changed since: from `nf10` it is a 7.3.0
configuration of its own, and the one on slpkgs' `next` for `nf18` sets
`CONFIG_SCHED_BORE=y`, `CONFIG_HZ_858=y`, `CONFIG_NO_HZ_FULL=y` and
`CONFIG_CPU_IDLE_GOV_ADAPTIVE=y` (see README.md, Configuration).
`sunlight/gcc/config-sunlight-lowlatency` is `linux-sunlight`'s own
configuration (858 Hz, `NO_HZ_FULL`, the adaptive governor); the template
does not read it, it copies its own `files/x86_64-dotconfig`.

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
| `32ce6ea` | x86/irq: ULL optimizations; its prefetches in the interrupt entry path are removed in `nf15` (`c44d5d666f`) |
| `99ad87e` | mm: ULL optimizations |
| `456bf39` | timer: ULL optimizations |
| `48ff5a611` | isolation: ULL optimizations |
| `e9e9510` | fork: ULL memory pools for `task_struct` and `mm_struct`, taken with interrupts off since `nf9`; the pools are removed in `nf15` (`8860049008`) |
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
| `c5344da` | media: dvb-core: use-after-free in `dvb_frontend`; reverted in `nf15` (`e485a9e374`) |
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

## Since nf14 (`next-full` only)

`nf15` to `nf18` add patches on top of the `nf14` series; none of them
rewrites it. The rows below are the commit subjects, without the `SUNLIGHT:`
prefix, in the order of the branch within each group. To list them from a
clone: `git log --oneline --no-merges --grep='^SUNLIGHT:'` over
`7.3.0-lowlatency-sunlight-nf14..7.3.0-lowlatency-sunlight-nf18`.

| Tag | Date | Adds |
|---|---|---|
| `nf15` | 2026-12-20 | 220 patches |
| `nf16` | 2026-12-21 | 263 patches |
| `nf17` | 2026-12-23 | none: the upstream merge of 2026-12-23 (`SUNLIGHT: Mainline 12/23/2026 - ANDROID`) |
| `nf18` | 2026-12-24 | 1 patch |

Where they come from, by their commit messages: 127 of the `nf15` patches and
225 of the `nf16` ones say they were taken from a 7.3 stable release (Linux
7.3.1 to 7.3.10), and name the mainline commit and its author; the porter is
the commit author, as for every ported patch. Another 12 in `nf15` also name
a mainline commit as their source. The other 81 in `nf15` and 38 in `nf16`
name none.

Twenty-four of the `nf15` patches carry a `Fixes:` line that names a
Sunlight patch. Three name another `nf15` patch; the others name BORE, the
prevcpu wakeup, `sched_child_runs_first`, the `rt` preemption mode, the ULL
timer, mm, isolation, x86/irq and fork patches, the 858 Hz option, the
adaptive governor, and the `drm_file.c`, `FAN_TYPE_FAULT`, PCI
`remove_store`, `_S0W` and dvb-core patches in the tables above. Three of
them take something back and are marked in those tables: the fork pools, the
interrupt entry prefetches and the dvb-core change.

The eight `config: lowlatency` patches change
`sunlight/gcc/config-sunlight-lowlatency` in the tree. The package is
configured from the slpkgs file, which slpkgs changes separately.

None of these patches has been measured or boot-tested for this document;
what is known about a build is in the slpkgs commit that packages the tag.

### nf15

#### `nf15`: Scheduler, timers, interrupts, idle (33)

| Commit | Patch |
|---|---|
| `83d89b50da` | sched/bore: update BORE from 7.0.0 to 7.0.3 |
| `bf31988cbe` | sched/bore: keep the burst history across class switches |
| `5a22f83a2e` | sched/bore: don't walk all threads with interrupts off |
| `2ad4d98b00` | sched/core: drop the wrong branch hints in context_switch() |
| `1878511936` | sched/numa: make the NUMA balancing knobs work again |
| `8860049008` | fork: drop the per-CPU task_struct and mm_struct pools |
| `a3a82ab970` | cpuidle: adaptive: keep the tick when a short idle is expected |
| `c44d5d666f` | x86/irq: drop the prefetches from the interrupt entry path |
| `52e08f26e6` | cpufreq: times: don't serialize the tick of all CPUs on one lock |
| `94415214c9` | sched/bore: reset the BORE state of children that skip inheritance |
| `14139fa342` | genirq: add irq_thread_prio= to set thread priorities by name |
| `f80823107c` | sched/fair: check affinity and policy before reusing prev_cpu |
| `f74e4b707d` | sched/fair: apply sched_child_runs_first only at fork |
| `c3d223e912` | timers: restore the early return in run_local_timers() |
| `480e965694` | rcu/nocb, isolation: drop wrong hint and useless prefetches |
| `a136368a98` | clocksource: prevent an immediate watchdog rerun after a delay |
| `926027634c` | tick/nohz: reevaluate the tick for kicks flushed outside hardirq |
| `6a45ebee05` | timekeeping: Update offsets on sequence counter retry in ktime_get_update_offsets_now() |
| `4a12b21fad` | sched: document the rt preemption mode and sched_lazy_defer_ticks |
| `d20475ebb8` | docs: sysctl: sched_lazy_defer_ticks is only an upper limit |
| `8f3ab03ff4` | cpuidle: adaptive: follow the power source by notification |
| `6f345584ec` | cpuidle: adaptive: don't boost the prediction past the next timer |
| `b256654fba` | cpuidle: adaptive: count realtime and deadline utilization |
| `06e5c88ad8` | cpuidle: adaptive: do not return a disabled idle state |
| `8bbd3da759` | x86/apic: use the real calibration time in the PM timer check |
| `dd9b998cf6` | workqueue: don't stall a pending pwq without inactive work |
| `92192019ee` | workqueue: wait for running work on ordered workqueues |
| `3e8d9c5a65` | signal: fix a lockup when a signal meets a threaded exec |
| `a4b287dcda` | sched/fair: don't count a delayed task out twice |
| `b5c8860a64` | x86/apic/msi: don't lose an interrupt when it changes CPU |
| `ae770e0747` | sched/fair: forget the throttling when a task becomes real-time |
| `d20a0c97c9` | sched/core: don't unlock the cpuset mutex twice |
| `1f33e4f54e` | sched/deadline: don't refuse a task that can't migrate right now |

#### `nf15`: Sound (57)

| Commit | Patch |
|---|---|
| `2505650102` | ALSA: timer: sleep while waiting for callbacks at close |
| `a5914a1190` | ALSA: rawmidi: count input overruns when the buffer is full |
| `7fa69bf673` | ALSA: rawmidi: deliver sequencer input from highpri workqueue |
| `3e33dab4c9` | ALSA: pcm: provide xrun diagnostics without debug options |
| `d7745ad080` | ALSA: usb-audio: account URBs before submitting them |
| `665cd2f8fe` | ALSA: usb-audio: always finish the PCM close |
| `3e3e27f9cc` | ALSA: usb-audio: show endpoint statistics in proc |
| `1cc96cdd53` | ASoC: amd: renoir: reprogram the PDM DMA after hibernation |
| `e725355b72` | ASoC: amd: renoir: wait for the PDM interrupt on stop |
| `195b32cc66` | ALSA: pcm: never leave a drain wait entry on an unlinked peer |
| `47df1eaa2f` | ALSA: dummy: don't wait for the hrtimer under the stream lock |
| `e96402b833` | ALSA: aloop: use ktime positions with the hrtimer source |
| `f5b4e0047a` | ALSA: aloop: apply the jiffies drift correction to the right stream |
| `1c86ab6c6d` | ALSA: pcm: use a separate lock class for linked groups |
| `680b9cd024` | ALSA: usb-audio: bound packet copies by the PCM buffer size |
| `2f89e027cd` | ALSA: control: Fix UAF in snd_ctl_elem_add() on card disconnect |
| `e7dd42b045` | ALSA: core: Check shutdown flag at D0 power-state, too |
| `8be16d2d4b` | ALSA: timer: Handle userspace-driven timer ioctls from 32-bit tasks |
| `765d14501d` | ALSA: aloop: Update the PCM Slave controls for a matching playback |
| `b15f6d3948` | ALSA: aloop: Don't constrain playback params in notify mode |
| `f3bb32bb2e` | ALSA: usb-audio: don't queue playback URBs after stop |
| `ea588e3873` | ALSA: rawmidi: drain input work before freeing the runtime |
| `d477a0d6ef` | ALSA: pcm: unlink substreams before releasing them |
| `9e079eac0e` | ALSA: pcm: fix ABBA deadlock when preparing linked streams |
| `258c60158b` | ALSA: pcm: derive the audio timestamp for the DEFAULT type |
| `25a181d894` | ALSA: timer: change the slave flags under the timer lock |
| `7538fb3937` | ALSA: seq: keep the queue while its timer is changed |
| `6e3c4d5897` | ASoC: amd: renoir: return 0 when the PDM stream was opened |
| `fd72fdbc0f` | ALSA: hda: stop jack events before unbinding a codec |
| `c1a3ef647b` | ALSA: hda: stop jack events on probe errors and shutdown |
| `879f68f01b` | ALSA: hda: accept period interrupts delayed by bdl_pos_adj |
| `a2583583d7` | ALSA: hda: don't drop the interrupt after a late one |
| `15918cd4ef` | ALSA: rawmidi: don't wait for an unplugged device on close |
| `a17dfa9891` | ALSA: ump: don't lose data on the MIDI 1.0 port |
| `362ee9990f` | ALSA: ump: wait for MIDI input before freeing the client |
| `9a2de903d5` | ALSA: usb-audio: don't retry MIDI at once after a stall |
| `6bb6aa4e8e` | ALSA: seq: ump: fix stuck notes between MIDI 1.0 and 2.0 |
| `41e9f5113f` | ALSA: usb-audio: don't autosuspend MIDI 2.0 devices |
| `d74567a189` | ALSA: pcm: report an xrun in the same status call |
| `ec79b1111b` | ALSA: rawmidi: stop all transfers when a device is unplugged |
| `da0392d1fc` | ALSA: rawmidi: don't wait long for a device that has stopped |
| `53081441db` | ALSA: rawmidi: don't send bytes before they are copied |
| `559a8f1be4` | ALSA: rawmidi: don't overwrite bytes that are being read |
| `0701bb3de0` | ALSA: rawmidi: check for an unplug before going to sleep |
| `d3ce413dd0` | ALSA: usb-audio: copy recorded data before moving the pointer |
| `4c8bd87534` | ALSA: usb-audio: don't leave a MIDI message waiting |
| `f208331aeb` | ALSA: seq: read the queue time under the lock |
| `776de83a4d` | ALSA: usb-audio: keep the order of playback data |
| `6e21912040` | ALSA: usb-audio: keep the data order when playback starts |
| `2b29becf18` | ALSA: timer: copy an event before its slot is reused |
| `9c5c1fbd74` | ALSA: ump: keep the block info while a device is detected |
| `f116f1f6a4` | ALSA: aloop: write silence to the right place |
| `a254055194` | ALSA: pcm: fix playback without period interrupts |
| `dd444c3a30` | ALSA: aloop: don't lose periods with a sound card timer |
| `96a5945fbe` | ALSA: hrtimer: don't tick early when a timer is restarted |
| `b3b005cee4` | ALSA: seq: don't hang when sending a long SysEx message |
| `607a56b26d` | ALSA: pcm: give 32-bit programs the right driver time |

#### `nf15`: Graphics, video and media (31)

| Commit | Patch |
|---|---|
| `7af371f0c0` | drm/vblank: don't wait for the vblank timer callback on start |
| `e485a9e374` | media: dvb-core: drop remove_mutex from dvb_frontend again |
| `a8b8657cf8` | udmabuf: serialize creation of the CPU access sg table |
| `af348f06ea` | drm: check fop_flags before allocating the drm_file |
| `1f01f5c466` | media: videobuf2: drop dma-buf references when attach fails |
| `b2726d8fcb` | media: uvcvideo: Fix NULL deref on events for uninitialized controls |
| `cb9544b45d` | drm/amd/display: take a runtime PM reference only when a CRTC turns on |
| `c4da2198df` | drm/amdgpu: wait for pending page table updates before switching a VM to CPU updates |
| `84dd3a9671` | drm/amdgpu: recompute the dw estimate after allocating a new VM update job |
| `15ef9d830c` | media: v4l2-mem2mem: unregister the right entity on failure |
| `e727525b28` | drm/amd/display: log rejected bandwidth validation as debug |
| `1f87f2d030` | drm/amdgpu/vcn: check for activity under vcn_pg_lock when idle |
| `97b0ef62cf` | drm/amd/display: apply the vblank timing updates in order |
| `cdfafe1d20` | drm/amd/display: take all streams out of self-refresh before a modeset |
| `16098f15f0` | drm/sched: keep a stopped entity out of the run queue |
| `88f623026d` | drm/amd/display: hold the VRR vblank reference only on active CRTCs |
| `0c7e7132d1` | drm/amdgpu: wait for queued user jobs at suspend |
| `102c05c31f` | drm/amdgpu: check the VM before updating it in dma-buf move notify |
| `fe840dcc24` | drm/amdgpu/gfx9: deactivate all compute queues before a MODE2 reset |
| `dd70f35694` | drm/nouveau: clear the fence channel when signaling isn't needed |
| `a2aec54d50` | drm/amdgpu: unlink userptr mappings under the notifier lock |
| `2eb79774e7` | drm/amdgpu: evict memory before hibernation on APUs |
| `3e6e7649ff` | drm/nouveau: disable the fence work at channel teardown |
| `2fc16d4337` | drm/nouveau: cancel the DP IRQ work before freeing a connector |
| `b164fd170e` | drm/amd/display: keep FreeSync flip times across plane resets |
| `48602cc551` | drm/amd/display: keep the nominal vtotal while VRR is inactive |
| `30e4557a76` | media: videobuf2: publish new buffers only when they are ready |
| `ceb97a0f7e` | media: em28xx: take the queue lock when the device is closed |
| `aeebb82e8c` | media: uvcvideo: don't hang when a webcam is closed |
| `30f973ba59` | media: uvcvideo: don't hang on suspend or unplug |
| `06b8ba0874` | media: uvcvideo: don't stop metadata while a packet is decoded |

#### `nf15`: USB, input, platform and buses (16)

| Commit | Patch |
|---|---|
| `a0666e3317` | platform/x86: asus-wmi: serialize WMI method evaluations |
| `65ccab6c54` | usb: xhci: Fix bounce buffer overflow |
| `3249a7ec2a` | xhci: Prevent invalid vdev dereference during sideband unregister |
| `b7f62b87d1` | xhci: give back transfers after a short disconnect |
| `05743d1eec` | xhci: update the port state flags when the hub polls |
| `5e308f25a7` | xhci: refuse URBs for a device without a root port |
| `21916e15c9` | xhci: fix use-after-free after an error in a transfer |
| `ca34ccf081` | HID: usbhid: don't poll devices without input reports |
| `b5a8257747` | platform/x86: asus-wmi: don't use a fan curve the firmware refused |
| `579836b0e0` | PCI: hold a reference to the device in remove_store() |
| `ec4736a035` | ACPICA: keep the GA401QM _S0W check after boot |
| `9d4631fc2f` | usb: uas: don't use UAS with ASMT135x disk adapters |
| `b704d38cbe` | mmc: core: go back to fast transfers after an error |
| `4de3ac8587` | platform/x86/amd/pmc: always wait between two sleep cycles |
| `5f29fbb189` | i2c: designware: read a whole touchpad report per interrupt |
| `63c7b4a1c4` | rtc: cmos: don't turn off the alarm that was just set |

#### `nf15`: Network, Wi-Fi, Bluetooth (17)

| Commit | Patch |
|---|---|
| `8ac6167f81` | wifi: mt76: mt792x: fix negative errno truncation in offload capability |
| `a84d54b1a1` | wifi: mt76: mt7921: stay on the channel until authorized |
| `0217b4f3f2` | Bluetooth: MGMT: don't get stuck when a search can't stop |
| `16c27244a3` | Bluetooth: hci_sync: allow LE Audio when LE is enabled late |
| `0defaede1e` | Bluetooth: btmtk: drop the padding after LE Audio packets |
| `ddbadb4fc6` | Bluetooth: hci_conn: set up a connection before it is visible |
| `cf21888c34` | Bluetooth: L2CAP: don't crash when reading after a link loss |
| `f4c8d0a126` | Bluetooth: hci_sync: find devices with private addresses again |
| `0064743d41` | Bluetooth: MSFT: enable the advertisement filter only if used |
| `b9619489e9` | r8169: start receiving again after the ring was full |
| `6c57faaf9a` | usbnet: don't lose a change of the receive filter |
| `8690d08f81` | net: reset a network card that stays hung |
| `71c09f4c5c` | net: don't hang when threaded NAPI is turned off |
| `ae72015ab0` | wifi: mt76: mt7921: use both antennas to connect |
| `54ba59233a` | wifi: mac80211: don't skip a turn to send |
| `87735fee7d` | wifi: cfg80211: fix use after free on channel change |
| `18f8b61f31` | af_packet: don't block the network during a capture |

#### `nf15`: Storage and filesystems (43)

| Commit | Patch |
|---|---|
| `382bd5bc07` | eventpoll: wake the next waiter when a woken one is killed |
| `a3369b9ab9` | io_uring/wait: wake real-time waiters on time on PREEMPT_RT |
| `73c8e70dea` | ext4: save a converted extent before merging it |
| `bbe8da4e51` | block: don't lose the error of a failed cache flush |
| `a0c17a15da` | btrfs: lock the inode exclusively for sync direct writes |
| `bd5d3e3c49` | btrfs: keep a fsynced file that was moved by link and unlink |
| `058b12080a` | btrfs: fix an endless loop of real-time tasks in sync |
| `2facfcbf6b` | exfat: drop old directory buffers from new file clusters |
| `9c94326671` | exfat: read directories that are longer than their size |
| `4477b87932` | io_uring: don't lose the wakeup of a DEFER_TASKRUN ring |
| `cff73d65b3` | io_uring/mpscq: disable preemption while pushing |
| `6480cc3adb` | exfat: clear the gap before data appended to a file |
| `9731e008ed` | exfat: write all zeros of a skipped range to the disk |
| `d1d21d3c5b` | exfat: finish direct writes before buffered writes |
| `4a5a360ff9` | exfat: clear the end of a block before a partial overwrite |
| `84251642ad` | exfat: fill the volume before a large write fails |
| `0f0103bce8` | exfat: keep data written through mmap after a file grows |
| `97bddd269e` | exfat: free the unused space of a short write |
| `22edcbc5fe` | exfat: don't lose mmap writes while the file is in use |
| `cd4ee56775` | scsi: sd: don't hang when a sleeping USB disk is unplugged |
| `637db22a57` | nvme-pci: don't forget a command during a reset |
| `91a7b4627a` | block: fix a use after free when sync meets a removed disk |
| `e2ae17eba7` | nvme-pci: give the disk time to wake up after suspend |
| `9e88db3511` | smb: client: stop after an error while reading a file |
| `e8d96430df` | netfs: finish reads and writes whose retry fails |
| `0b598f0c42` | smb: client: let umount -f stop repeated requests |
| `38e0394c0e` | smb: client: don't drop cached writes after a short outage |
| `55a83de02a` | fs/ntfs3: don't copy Windows compressed files as zeros |
| `3e4fb760fd` | ntfs: don't hang when a file is made shorter |
| `0798c4fe30` | ntfs: don't report a full disk while there is free space |
| `3105348aca` | ntfs: read fragmented compressed and large sparse files |
| `f6b3749e3a` | fuse: don't show existing files as deleted |
| `5eed4a1436` | NFS: forget a missing directory when mkdir fails |
| `3ac157e482` | ext4: don't bring back old data after zeroing a file |
| `8ea372cee7` | btrfs: fix a race between file cloning and compression |
| `32691d5348` | btrfs: clear the right bytes when cloning a small file |
| `2141be34f5` | btrfs: send: don't miss a hole in an incremental backup |
| `feedbee2ac` | btrfs: report the written part of a failed direct write |
| `28231f9f86` | btrfs: wait for direct writes before clearing a block |
| `ef626f5319` | iomap: don't show old memory after a short write |
| `778324fd5e` | iomap: don't damage a cloned file after a failed write |
| `50e84ae990` | xfs: don't skip free space in fstrim |
| `12bd058d61` | fs/proc: don't skip mapped memory in /proc/PID/maps |

#### `nf15`: Memory management (15)

| Commit | Patch |
|---|---|
| `c75d98c32b` | mm: mglru: move all generations when a memcg goes away |
| `3850a64b29` | mm: mglru: use the live entries in the page table walk |
| `8c2ec9038b` | mm, swap: publish the cluster tables when they are complete |
| `a09da3ec1b` | mm/vmscan: flush writable TLB entries before the unlock |
| `c0f7cdaeb2` | mm/filemap: don't lose a folio lock wakeup to a signal |
| `286fbf4b5c` | mm/vmalloc: drain vmap areas on unbound workqueues |
| `ea3a6bae26` | mm/memory: don't truncate pages that are still mapped |
| `23f34db35e` | mm/huge_memory: fix list corruption in the THP shrinker |
| `3810c37b42` | mm/rmap: don't free lazily freed huge pages in one step |
| `d05d9befbe` | mm, swap: stop looking for swap space during swapoff |
| `79fdf8a0e3` | mm/khugepaged: keep the dirty state when collapsing pages |
| `922c5d6085` | mm/swap: check that a page is still in the swap cache |
| `e527b80cbd` | mm/huge_memory: don't lose a waiter when splitting a page |
| `283749693b` | mm: show a new private page to all threads at once |
| `02c8b47966` | x86/mm: show a new LDT to a CPU that just joined |

#### `nf15`: `sunlight/gcc/config-sunlight-lowlatency` (8)

| Commit | Patch |
|---|---|
| `5ae18182fb` | config: lowlatency: disable HDA power save by default |
| `400f489264` | config: lowlatency: enable the fast lookup of ALSA controls |
| `6e1a9b0a34` | config: lowlatency: use the ORC unwinder |
| `dc4ec39cfd` | config: lowlatency: disable the FPU debug checks |
| `0ef947ad84` | config: lowlatency: disable the VFS debug checks |
| `62b7ff559a` | config: lowlatency: disable the ACPI debugger and debug output |
| `afc776071d` | config: lowlatency: disable latencytop support |
| `5848731d28` | config: lowlatency: disable the AMD secure display CRC |

### nf16

#### `nf16`: Scheduler, timers, interrupts, idle (19)

| Commit | Patch |
|---|---|
| `529327a58a` | timekeeping: Require permission to set auxiliary clocks |
| `449709ff22` | timers: Clear pending_map on CPU hotplug |
| `027b2519ff` | locking/osq: Switch osq_wait_next()/atomic_cmpxchg() ordering |
| `2a14d2ad48` | locking/osq: Fix unlink queue corruption |
| `5e28ec5989` | timekeeping: Read getboottime64() offsets under the sequence counter |
| `dae113aa8f` | timekeeping: Reject cross timestamps for invalid AUX clocks |
| `0af5a42854` | timekeeping: Refresh auxiliary base before offset validation |
| `0768d3bed0` | tick/sched: Make tick_nohz_full_mask and HK_TYPE_KERNEL_NOISE cpumask consistent |
| `37453ba1d0` | futex: Don't check lock_ptr of an unqueued requeue-PI waiter |
| `b72233be32` | sched/core: Use root cfs_rq to track zero_vruntime_fi for core-wide pick |
| `86e7657067` | sched/core: Don't take the idle fast path while the core is forced idle |
| `ca734ddecd` | sched/core: Clear a stale rq->core_pick after dequeue |
| `bda16a358e` | sched/deadline: Don't charge core-sched forced idle to the DL servers |
| `5620129f86` | sched/deadline: Clear stale rq->dl_server when core-sched replaces a pick |
| `ec88e9341f` | posix-cpu-timers: Fix pid refcount leak in do_cpu_nanosleep() signal path |
| `52bb80e2eb` | timers/itimer: Keep a nonzero value at CPU timer expiry |
| `4fb5053f92` | time/namespace: Fix overflow when converting absolute deadlines |
| `e5ca3bfbb9` | posix-timers: Report zero remaining time for disarmed SIGEV_NONE timers |
| `6b9874abbc` | hrtimer: Add cleanup class for on-stack timers |

#### `nf16`: Sound (170)

| Commit | Patch |
|---|---|
| `98227b425c` | ALSA: line6: Clear prev_fbuf on capture buffer release |
| `d7661ac419` | ASoC: amd: ps: fix snd_acp63_remove() teardown ordering |
| `b83974185e` | ALSA: hda/hdmi: clamp num_cvts against cvt_nids[] in hdmi_read_pin_conn |
| `7601821143` | ALSA: hda/hdmi: clamp sad_count in ELD proc write handler |
| `d2d64fa7a1` | ALSA: usb-audio: Add mic resolution quirk for Logitech Webcam C200 |
| `06b102a79f` | ALSA: usb-audio: Fix missing sample-rate control for PreSonus AudioBox USB |
| `8eab226bee` | ALSA: usb-audio: Skip sample-rate read-back on PreSonus AudioBox USB |
| `55d6967cee` | ALSA: compress: fix buffer leak on failed SET_PARAMS |
| `b9e3e89001` | ALSA: compress: reject buffer geometry change on gapless next_track |
| `3a776f1215` | ALSA: compress: add missing OPEN-state gate to SET_METADATA |
| `5d39be57c1` | ALSA: compress: reject restarting an ACTIVE task via origin_seqno |
| `6c0f692c12` | ALSA: line6: Handle period elapsed calls outside the locks |
| `cbcb48d2c3` | ALSA: ua101: Bound packet copies by the PCM buffer size |
| `2c6f36db35` | ALSA: hda: Reject codec reset on ASoC (ext_ops) buses |
| `d3fe3689bb` | ALSA: us122l: Add missing NULL check in usb_stream_hwdep_mmap() |
| `a99e5e7801` | ALSA: us122l: Fix NULL dereference at hwdep open and release |
| `7669d38af8` | ALSA: usx2y: Initialize idle URBs before submitting streams |
| `990ca9f4bc` | ALSA: hwdep: Serialize DSP load requests |
| `efd17de9bf` | ALSA: bcd2000: Fix use-after-free of MIDI URBs on file close |
| `951ceeef06` | ALSA: usx2y: Refuse a retried DSP load after a failure |
| `c0a53fcc19` | ALSA: line6: Reject capture buffers smaller than two packets |
| `e895b5a90c` | ALSA: caiaq: free the EP4 URB when input setup fails |
| `9e9eeaa6e1` | ALSA: usx2y: Require a buffer of two URBs |
| `1922d7e1d9` | ALSA: usx2y: Guard the playback copy |
| `951a5fa4c5` | ALSA: usb-audio: keep MIDI input running for Roland TD-11 |
| `b047d2f23c` | ALSA: usb-audio: Protect Roland control activation |
| `b74c6fa1fb` | ALSA: pcm: Optimize cpu_latency_qos_\*() calls |
| `90b91ef237` | ALSA: caiaq: Serialize access to the EP1 command buffer |
| `a24f50997a` | ALSA: caiaq: Fix the Kore controller key map |
| `7a62e73e12` | ALSA: ump: Avoid dereference with max_src_size=0 |
| `e3e8d08ce1` | ALSA: caiaq: Allow zero-length packet handling for EP1 |
| `4fe53d9a69` | ALSA: hda: Fix potential UAF for gating jack |
| `8bab65a0e0` | ALSA: core: Add missing barriers for power_ref vs card->shutdown |
| `16f9bc2794` | ALSA: seq: Fix missing direction and ump_group handling in 32bit compat ioctl |
| `eb4822769a` | ALSA: info: Fix memory leak at card removal |
| `07c2015bd7` | ALSA: aloop: Avoid a bad mixure of guard() and goto |
| `d779feacc7` | ALSA: core: Fix leaks at snd_card_init() error paths |
| `2f15c8b0e8` | ALSA: hda: Use linked list for jack table |
| `5ce79bab04` | ALSA: hda: Avoid non-operational GPU warning at regular device removal |
| `19f81ed206` | ALSA: hda: Don't free card at probe error in vga_switcheroo handler |
| `56b5f0d08d` | ALSA: caiaq: Fix races at MIDI URB and trigger accesses |
| `ff221cb176` | ALSA: line6: Reject too small max packet sizes |
| `ab44b4be3c` | ALSA: line6: Fix potential OOB write in line6_capture_copy() |
| `5cc32b7daf` | ALSA: hda: intel: Cancel delayed work at shutdown, too |
| `00d575ef3c` | ALSA: hda: Stop unsol event and jack polling at hda-ext device removal, too |
| `31a01f93d9` | ALSA: hda: Add NULL check for the driver pointer at unsol event work |
| `8735403e17` | ALSA: seq: Wait for one RCU grace period when deleting all ports |
| `7360182af3` | ALSA: timer: Pin the module for userspace timer controllers |
| `b6ba876b68` | ALSA: control_led: Fix deadlock between sysfs writes and card disconnect |
| `354c1543ce` | ALSA: jack: Remove debugfs before freeing unregistered jacks |
| `484944df05` | ALSA: hda: intel: Don't free card in the probe work |
| `4a9f18fc0b` | ALSA: pcm: Protect delay DMA sync against concurrent HW_FREE |
| `6e750928ab` | ASoC: amd: raven: Fix acp3x_dma_close() being skipped on rollback |
| `0b225f9fee` | ALSA: jack: Fix kctl free at error in snd_jack_kctl_new() |
| `236e0ff8f7` | ALSA: pcm: Protect delay DMA sync in forward and rewind, too |
| `cd452b9f16` | ALSA: line6: Use kzalloc() for PCM buffer allocation |
| `63f23e932b` | ALSA: vmaster: Serialize hook registration with control callbacks |
| `8254cf13d9` | ALSA: core: Serialize snd_refcount put and sync |
| `5b669f8223` | ALSA: vmaster: Protect follower lookup and setup |
| `7b5fdbae2e` | ALSA: 6fire: take stream_mutex in the Digital Thru control |
| `9eaeb33d72` | ALSA: jack: Protect the index scan against control removal |
| `9f6879e8cc` | ALSA: pcm: Protect the unregister notifier traversal |
| `f45b538b34` | ALSA: pcm: Remove channel-map controls before freeing substreams |
| `1ceaa015e6` | ALSA: usb-audio: Avoid applying boot quirk for Behringer UMC204HD |
| `bcf36c71a3` | ALSA: jack: Pin the module while debugfs files are open |
| `6a47c83237` | ALSA: pcm: Protect channel-map reads against runtime detach |
| `652b7148fa` | ALSA: aloop: Keep shared timer callbacks alive through close |
| `7c485f896e` | ALSA: aloop: Keep the timer source alive until card release |
| `72491353e3` | ASoC: amd: raven: Fix memory leak in acp3x_dma_close() |
| `e241b2bc38` | ALSA: us122l: mark hwdep mappings VM_MIXEDMAP |
| `fb4876e476` | ALSA: usb-audio: Add correct datainterval in the quirks-table for Microbook II |
| `b02ae8264d` | ALSA: memalloc: Free the new pages when WC DMA mapping fails |
| `9daf48e04a` | ALSA: hda/core: Fix double free on stream page allocation failure |
| `44a801f922` | ALSA: firewire: fix inverted streaming speed between tx and rx streams |
| `55b8ca64ee` | ALSA: caiaq: Kill EP1 URB before unregistering the input device |
| `9066f61bc0` | ALSA: usb-audio: Drop capture packets with bogus actual_length |
| `d76d890c62` | ALSA: usb-audio: Ignore trailing whitespace in quirk_flags |
| `1162f14255` | ALSA: hda: intel: Release i915 power also when delayed probe fails |
| `181d0c0be9` | ALSA: usb-audio: Add always_set_rate quirk for Yamaha MODX M |
| `83679d0b27` | ALSA: firewire-lib: Abort the FCP transaction on a bus reset |
| `fa2a7c2918` | ALSA: fireworks: Abort the transaction on a bus reset |
| `a0358b0ea1` | ALSA: FCP: avoid leaking uninitialized heap memory in fcp_ioctl_cmd() |
| `d7c32f0af0` | ALSA: compress: Set metadata_set only after successful callback |
| `2b3794afea` | ALSA: usx2y: Count completions apart from the URB array length |
| `6a092b6b97` | ALSA: usx2y: Account for every period a URB completes |
| `3b1815225f` | ALSA: memalloc: Fix DMA allocation retry cleanup |
| `c8001210e9` | ALSA: usb-audio: Fix Scarlett 8i6 Gen 1 router source numbering |
| `eb05931a99` | ALSA: usb-audio: Add QUIRK_FLAG_GET_SAMPLE_RATE for Razer Kiyo X |
| `c73b363907` | ALSA: usb-audio: Babyface Pro: keep the mixer value out of the index bits |
| `c62d2cf69f` | ALSA: ctxfi: wait for a running system-timer callback in the free path |
| `41f84f0b9f` | ALSA: us144mkii: Do not submit a MIDI URB when there is no data |
| `5e097da105` | ALSA: ua101: clamp playback packet sizes instead of rejecting UA-1000 |
| `531c8b122f` | ALSA: usb-audio: Add quirk flags for NexiGo HelloCam Lite webcam |
| `dca150dec8` | ALSA: usb-audio: Fix UAC2 mixer unit request handling |
| `867f54f29f` | ALSA: usb-audio: Check mixer matrix size for UAC2/3 at parsing |
| `5653d0e6c6` | ALSA: usb-audio: Fix invalid UAC2/3 mixer unit matrix evaluation |
| `d52a248e9a` | ALSA: usb-audio: Fix mixer bitmap cache over 32 channels |
| `12f822a7ca` | ALSA: usb-audio: Fix data race at mixer_ctl_feature_info() |
| `03384b89ad` | ALSA: usb: us16x08: Fix racy accesses of mixer elements |
| `473a8b86b1` | ALSA: usb-audio: Use fixed control index for us16x08 mixer elements |
| `c68bde49a3` | ALSA: usb-audio: Fix missing 64bit conversions for 64 channel enhancement |
| `d89b7b5f28` | ALSA: usb-audio: Skip controls of UAC2/3 mixer units with short bitmap |
| `d016e54604` | ALSA: usb-audio: don't free MIDI 2.0 URBs during a disconnect |
| `a58fe61da0` | ALSA: emux: Fix UAF of soundfont zones at note-on |
| `6a60d3d71d` | ALSA: mpu401: shut down timer before freeing MPU |
| `6fb799bbeb` | ALSA: hda/tas2781: Assign total_sz at the end of the function |
| `0bb49a9a0a` | ALSA: hda/tas2781: Skip invalid TAS2563 UEFI calibration data |
| `f8a6a498fa` | ALSA: seq: oss: Skip events until fully initialized |
| `cce6bc4eca` | ALSA: mtpav: restore negation dropped in guard() conversion |
| `40314d2420` | ALSA: emux: Stop voices before freeing zones in all cases |
| `798d7e5e28` | ASoC: hdac_hda: Balance the runtime PM disable in codec remove |
| `6677579b8c` | ALSA: hda/tas2781: Only accept CRC-less V1 data if all entries are valid |
| `956b2eb75d` | ASoC: hdac_hda: Allocate the private data at codec driver bind |
| `cdce98baff` | ASoC: SOF: amd: return -EINVAL for unknown PCI revision in acp7x suspend |
| `dd1cc45fd9` | ASoC: SOF: amd: fix amd_sof_acp_remove() teardown ordering |
| `9a7bee9b98` | ASoC: SOF: amd: fix amd_sof_acp_probe() error unwind ordering |
| `1557c11c0d` | ALSA: oxygen: use helper to activate the SPDIF PCM control |
| `b7eb4cb721` | ALSA: via82xx: use helper to activate DXS controls |
| `1bbcb6c7df` | ALSA: seq: Drop the bogus RCU guard from clientptr() |
| `037915873b` | ALSA: virtio: reset I/O message fill level on prepare |
| `6c6dcd6f26` | ASoC: amd: acp: Fix .close() being skipped on rollback |
| `63da2f1f49` | ASoC: amd: ps: Fix acp63_pdm_dma_close() being skipped on rollback |
| `1f99442260` | ASoC: amd: ps: Fix acp63_sdw_dma_close() being skipped on rollback |
| `fd727cd9c9` | ASoC: amd: vangogh: Fix acp5x_dma_close() being skipped on rollback |
| `f345cf5e68` | ASoC: amd: yc: Fix acp6x_pdm_dma_close() being skipped on rollback |
| `1a98419c61` | ASoC: soc-link: Correct stream stop operations in snd_soc_link_trigger |
| `70df21ac14` | ASoC: ops: Fix return value in snd_soc_limit_volume() |
| `0eb9f6c986` | ASoC: soc-component: Fix return type of snd_soc_pcm_component_pointer() |
| `4d857d30d0` | ALSA: oss: Keep emulation modules loaded until object teardown |
| `f6fa272071` | ALSA: hda/tas2781: Prevent throwing away custom calibration addresses |
| `23f8fe63b9` | ALSA: hda: cs35l56: Fix mixed cleanup and goto in cs35l56_hda_fw_load() |
| `e63c9f7bc1` | ALSA: hda: cs35l56: Stop cs_dsp before calling cs_dsp_power_down() |
| `f4acb4ebbc` | ASoC: soc-core: copy the DAI link names into the card |
| `843d466835` | ASoC: amd: ps: guard adata->sdw dereferences with NULL check in IRQ handler |
| `f6fd09df78` | ASoC: SOF: amd: guard adata->sdw dereferences with NULL check in IRQ handler |
| `3e78799600` | ALSA: hda: Fix [codec] ID matching in patch files for IDs with bit 31 set |
| `25cdf8eba4` | ASoC: SOF: ipc4-topology: Fix pin format leak in process widget setup |
| `488745c166` | ASoC: SOF: control: reject out-of-range enum values |
| `3fda74fe9d` | ASoC: amd: acp: fix PDM ring buffer address on ACP7.x resume |
| `3f3b0598d1` | ALSA: oss: Fix deadlock at unregistering (again) |
| `9910db066f` | ALSA: hda/tas2781-spi: Set tas_hda->dev in probe |
| `99e64c2bc0` | ALSA: hda/realtek: Restore headset mic COEF and restart HP JD on init |
| `eec966d2b9` | ALSA: hda: cs35l41: Fix ACPI device reference leak on probe failure |
| `f7d45dff83` | ALSA: hda/core: Stop capability walk on empty capability header |
| `035ca90e89` | ALSA: pcm: don't lose timer ticks when an interrupt is late |
| `7b384accd5` | ALSA: hda: don't drop the first period interrupt after a pause |
| `52dc70b99c` | ALSA: usb-audio: stop paused streams at suspend, too |
| `c339bb73a2` | ALSA: usb-audio: clear packet sizes left from the previous stream |
| `e9511db067` | ALSA: usb-audio: don't restart MIDI 2.0 input during its stop |
| `b1ab3330a2` | ALSA: usb-audio: don't stop all MIDI 2.0 ports when one closes |
| `71a21fd606` | ALSA: timer: don't lose or delay ticks while a callback is busy |
| `72c63192b9` | ALSA: seq: don't let the queue time jump back after a late tick |
| `4b9946d3cb` | ALSA: seq: apply a change of only the tempo base |
| `26c1e1bab7` | ALSA: ump: pass MIDI Stop to UMP |
| `5c19a340b5` | ALSA: ump: keep the RPN/NRPN selection after a data entry |
| `4fb63d83b7` | ALSA: seq: convert MIDI 2.0 RPN and NRPN to MIDI 1.0 |
| `560e1e2f1e` | ALSA: seq: keep MIDI running status in order |
| `c04ae8f267` | ALSA: seq: virmidi: don't stop output on a delivery error |
| `531485e021` | ALSA: pcm: don't fail delay, rewind and forward during a prepare |
| `a225c278ad` | ALSA: seq: ump: update the ports when a block changes its protocol |
| `c2709d186e` | ALSA: usb-audio: midi2: go on with output after a transfer error |
| `37c272fe41` | ALSA: ump: take a Data Entry MSB alone as a value with LSB 0 |
| `fc48620a9d` | ALSA: timer: run a late callback again only once |
| `ec69254a15` | ALSA: usb-audio: midi2: keep the output when the endpoint stalls |
| `271fa93ab0` | ALSA: seq: don't fail a write that reached other subscribers |
| `15545d8527` | ALSA: rawmidi: wake up waiting writers on drop |
| `ea0ebdb4af` | ALSA: hda: don't drop the period interrupt after a late one |
| `9ed7571d2e` | ALSA: rawmidi: don't ack more than is pending |
| `4dffab48dc` | ALSA: usb-audio: wait for the capture completion before freeing |
| `4b8a5927ec` | ALSA: pcm: keep the audio timestamp counting on long runs |

#### `nf16`: Graphics, video and media (36)

| Commit | Patch |
|---|---|
| `55fef73557` | media: v4l2-ctrls: do nothing if controls[0] == NULL in cluster functions |
| `cf56c1f3be` | media: v4l2-common: Fix P010 format info |
| `fff2e0b19c` | media: uvcvideo: Add autosuspend quirk for AVerMedia Live Gamer HD 2 |
| `7d9c6ac779` | media: uvcvideo: Force UVC version for Avermedia GC515 |
| `c9ae9c099b` | dma-buf: Fix IOVA offset when linking phys vecs to sgt |
| `b2e12b97be` | drm/sched: Fix out of bounds entity priority check |
| `57f021a7bc` | drm/sched: Adjust run-queue when changing priority at runtime |
| `90abb251ab` | dma-buf: Restore the scatterlist entry count before freeing |
| `48e8cfc174` | dma-buf: keep the DMA flags in the DMABUF_DEBUG copy |
| `fc499574f4` | dma-buf: validate the attachment before asserting its reservation lock |
| `7abc174fa2` | drm/amdgpu: keep the CS user fence BO in GTT |
| `2b37820865` | drm/amdgpu: finish GPU recovery callbacks before restarting schedulers |
| `d67b5dd6a8` | drm/amdgpu: stop the schedulers before preparing the GPU reset |
| `0a3b6e6d1d` | drm/amdgpu: Fix duplicate dependency fence releases |
| `12b2f153bb` | drm/amdgpu: rewrite all PTEs of the BOs after a VM reset |
| `498512760b` | drm/amdgpu: don't drop the gang dependency fence twice |
| `206642a1ef` | drm/amdgpu: clear the entire mapping when partially unmapping |
| `45156071e7` | media: videobuf2: finish prepared buffers in VIDIOC_REMOVE_BUFS |
| `86ea264328` | media: videobuf2: Attach deduplicated DMA-buf using maximum plane length |
| `beed2876f8` | dma-buf: dma-fence: Fix timestamp misordering |
| `0d33a08d33` | drm/amdgpu: keep the commit padding when re-emitting submissions |
| `4f4150d7a0` | drm/amdgpu: Fix timestamp misordering |
| `ea1d9883f6` | drm/sched: Prevent overwrite of non-existing timestamp |
| `0577e4b56d` | drm/amd/display: Disallow idle on cursor update during ISM hysteresis |
| `8f6ede2b71` | media: v4l2-ctrls: default HEVC SPS chroma format to 4:2:0 |
| `669a81c5ea` | drm/amdgpu: don't touch GFX registers when GFXOFF can't be left |
| `63abce3098` | drm/vblank: don't deliver a queued sequence event a frame late |
| `1754c1c972` | drm/syncobj: fix a leak when a timeline point can't be imported |
| `7bf4a7b656` | media: uvcvideo: check the read access of all requested controls |
| `5998a1572e` | drm/amd/pm: give up on an SMU that stopped answering |
| `582cbf3d9e` | drm/amd/pm: don't wait for GFX to wake up when the SMU refused |
| `e91e060d13` | drm/amd/display: don't wait again for a Renoir SMU that is gone |
| `2ce5e99d62` | drm/amd/display: try the Renoir SMU again after a resume or reset |
| `9587dfe0b6` | drm/amd/pm: don't give up on an SMU after one slow answer |
| `93beb7b156` | media: uvcvideo: hand out the frames in order |
| `4207f98c55` | media: uvcvideo: don't stop a bulk stream on a transfer error |

#### `nf16`: USB, input, platform and buses (38)

| Commit | Patch |
|---|---|
| `ef2d8cbb8c` | platform/x86: asus-wmi: fix use-after-free unregistering kbd_led led |
| `3e7e76900c` | HID: asus: do not send keyboard init reports to touchpads |
| `051ddfa1e9` | usb: core: don't set drvdata to NULL in usb_unbind_interface() |
| `5b05134da5` | usb: xhci-pci: Add AMD 600 series to xhci-pci-prom21 |
| `ada55b92d9` | platform/x86/amd/pmf: Validate the APTS state index |
| `2ad49221e3` | platform/x86: asus-wmi: fix unclear usage of bd->props.power |
| `80ed24e773` | platform/x86: asus-wmi: fix screenpad power state detection |
| `ebe7e065bc` | platform/x86/amd/pmf: Fix power_supply refcount leak in amd_pmf_get_battery_prop() |
| `84193f9abf` | platform/x86/amd/pmc: Fix RTC reference leak in amd_pmc_verify_czn_rtc() |
| `48037c1812` | platform/x86: asus-wmi: Add ASUS_WMI_DEVID_DGPU_POWER_STATE define |
| `311bd5a114` | platform/x86: asus-armoury: Prevent disabling dGPU when in use |
| `f2998259d2` | platform/x86: asus-wmi: validate custom fan curves on enable |
| `447ba5923d` | platform/x86/amd/pmc: clear devm-managed pointers on remove to prevent stale reuse |
| `ff41961152` | HID: asus: document and harden the worker teardown |
| `416b56c5e3` | usb: xhci: disable the correct slot on alloc_dev failure |
| `c54ad05263` | usb: xhci: clear stale bandwidth data after hibernation |
| `30314eb3bd` | firewire: core: fix use-after-free in build_tree() error path |
| `54c52de18f` | xhci: check for halted host before accessing virt devices in xhci_check_args() |
| `d5863c70c7` | usb: quirks: add WINDOWS_CONFIG_REQ_SIZE for Razer BlackShark V3 |
| `e50e3acff5` | usb: hcd: Cancel BH giveback works on removal |
| `aad87db9bb` | usb: core: Add quirk for Gigabyte Aorus Waterforce X II AIO coolers |
| `5c5eb9f29b` | usb: core: hcd: Skip PHY rollback on failed autoresume |
| `4a4c37c0be` | xhci: Give back URB under lock in xhci_urb_dequeue() |
| `0dbc286539` | usb: xhci: Fix ep0 maxpacket update on enabled slots |
| `6d750c3e79` | usb: xhci: Demote isoch buffer overrun message to debug level |
| `91340ae73a` | xhci: sideband: avoid use-after-free of stale virt device pointer |
| `23c500a36e` | xhci: sideband: check virt device under xhci lock when stopping endpoints |
| `dd67526b19` | firewire: ohci: retry page batch allocation in ar_context_init() |
| `7d8d2a014b` | firewire: core: retry page batch allocation in fw_iso_buffer_alloc() |
| `c358847083` | firewire: core: defer old_rom assignment until kmemdup() succeeds |
| `9a21339106` | platform/x86/amd: hfi: Fix a use-after-free when unloading the driver |
| `204f05dd83` | platform/x86/amd/pmf: Add AMDI0112 ACPI ID |
| `b34a99f3a5` | platform/x86/amd: hfi: Fix out-of-bounds reads when parsing ranking data |
| `0e637bb47b` | platform/x86: asus-wmi: fix TUF keyboard power state shutdown naming |
| `efc9c56d3f` | platform/x86/amd/pmf: fix compat ioctl handling |
| `e31bd5298d` | driver core: fix parent lock use-after-free on USB disconnect |
| `44621d27b0` | driver core: take parent lock on deferred probe |
| `2c89a5abaa` | driver core: take parent lock in async device attach |

### nf18

| Commit | Patch |
|---|---|
| `73b94f169e` | sched/fair: rebuild the load when a task switches to fair |

`73b94f169e` combines two patches posted to LKML ("sched/fair: Rebuild load
weight when switching to fair" and "sched/fair: Keep load_avg in sync after
reweighting"), taken from CachyMod 7.4, as its commit message says.
