# Prepare EPICS Base without compiling

This page installs a prebuilt Experimental Physics and Industrial Control System (EPICS) Base from the EPICS-env-distribution repository, so `softIoc` and `caget` run on the host without a compilation. The soft input/output controller (IOC) test of the installer and the page [Archive a test PV and check the stored samples](verify-pv.md) need both programs.

## Prerequisites

- A host that runs one of the operating systems of [Prepare the host for the appliance](prepare-host.md), with `git` and network access to `github.com`.
- `sudo` rights, for the step that creates the folder `/opt/epics`.

## Steps

1. Create the folder `/opt/epics` and give it to your user. The folder must not exist yet, or must be empty.

   ```bash
   sudo install -d -o "$USER" -g "$(id -gn)" /opt/epics
   ```

2. In `/opt/epics`, clone the distribution at the tag `1.5.0` without the file contents. The tag holds EPICS Base 7.0.10.

   ```bash
   cd /opt/epics
   git clone --depth 1 --filter=blob:none --sparse --branch 1.5.0 https://github.com/jeonghanlee/EPICS-env-distribution .
   ```

   The clone ends at the tag, so `git` prints a notice about a detached `HEAD`. The notice is expected.

3. In `/opt/epics`, fetch the tree of your operating system. The distribution holds one tree for each operating system, and only this tree is downloaded.

   ```bash
   git sparse-checkout set 1.5.0/<os_dir>/7.0.10
   ```

   `<os_dir>` is the folder of your operating system:

   | Operating system | `<os_dir>` |
   | :--- | :--- |
   | Debian 13 | `debian-13` |
   | Rocky Linux 8 | `rocky-8.10` |
   | Rocky Linux 10.2 | `rocky-10.2` |
   | Ubuntu 24.04 | `ubuntu-24.04` |
   | Ubuntu 26.04 | `ubuntu-26.04` |

4. In your shell, source the environment script of the tree. It exports `EPICS_BASE` and adds the programs of EPICS Base to `PATH`.

   ```bash
   source /opt/epics/1.5.0/<os_dir>/7.0.10/setEpicsEnv.bash
   ```

   The script prints the variables that it sets, from `EPICS_BASE` to `LD_LIBRARY_PATH`. A new shell does not keep them; source the script again in each shell that runs the installer or the verification script.

5. Optional: source the script in every bash login shell of the host. The file `/etc/profile.d/epics-env.sh` holds one line.

   ```bash
   echo "source /opt/epics/1.5.0/<os_dir>/7.0.10/setEpicsEnv.bash" | sudo tee /etc/profile.d/epics-env.sh
   ```

## Verification

Print `EPICS_BASE` and the two programs that the installer and the verification script call:

```bash
echo "$EPICS_BASE"
command -v softIoc caget
```

On Debian 13 the output is:

```text
/opt/epics/1.5.0/debian-13/7.0.10/base
/opt/epics/1.5.0/debian-13/7.0.10/base/bin/linux-x86_64/softIoc
/opt/epics/1.5.0/debian-13/7.0.10/base/bin/linux-x86_64/caget
```

On another operating system, `<os_dir>` takes the place of `debian-13`. With `EPICS_BASE` exported, the answer `y` to the soft IOC test question of the installer works.
