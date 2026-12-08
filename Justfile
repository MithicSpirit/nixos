[default]
default: add standard
standard: gitprepare format check

fmt *args: gitprepare
    nix fmt -- {{ args }}
format: (fmt '.')
    just --fmt

check: gitprepare
    nom flake check --all-systems

undead: && standard
    deadnix --edit

update *inputs: gitprepare && standard
    nom flake update {{ inputs }}

lock *args: gitprepare && standard
    nom flake lock {{ args }}

[no-cd]
gc: && run-gc
    nix-sweep cleanout system --dry-run --non-interactive --keep-min 3 --remove-older 14d --no-size

[no-cd]
clean: clean-artifact
    nix store gc -v

package pkg *args: gitprepare
    nom build '.#{{ pkg }}' {{ args }}

[group('nixos')]
build *args: gitprepare
    nom build '{{ host-path }}' {{ args }}

[group('nixos')]
diff derivation='/run/booted-system': check build
    dix diff --min-size-delta=16MiB '{{ derivation }}' ./result

[group('nixos')]
test: check (activate 'test') system

[group('nixos')]
boot: add check (activate 'boot')

[group('nixos')]
switch: add check (activate 'switch') system

[group('nixos')]
[private]
activate op: build (sudo "nixos " + op)
    sudo nixos-rebuild '{{ op }}' --flake '.#{{ host }}'

[group('nixos')]
see: gitprepare && confirm-see
    nix build '{{ host-path }}' --dry-run

[confirm('Continue?')]
[group('nixos')]
[private]
confirm-see:

# helpers

[private]
clean-artifact:
    rm -f result result-* repl-result-*

[confirm('Clean out system?')]
[no-cd]
[private]
run-gc: (sudo 'Garbage collection') && boot clean
    sudo nix-sweep cleanout system --interactive --keep-min 3 --remove-older 14d --no-size

[no-cd]
[private]
[script]
sudo $reason:
    if [ -n "${WAYLAND_DISPLAY:-}" -o -n "${DISPLAY:-}" ]; then
        id="$(notify-send -pea 'just' 'Sudo prompt' "Waiting (${reason})")"
        if sudo -v; then
            notify-send -r "$id" -t 2000 -u low -ea 'just' 'Sudo prompt' "Done (${reason})"
        else
            notify-send -r "$id" -t 2000 -u low -ea 'just' 'Sudo prompt' "Cancelled (${reason})"
            exit 1
        fi
    else
        sudo -v
    fi

add:
    git add .

[private]
gitprepare:
    git add --intent-to-add .

[no-cd]
[private]
system:
    -@fastfetch

host := `hostname`
host-path := f'.#nixosConfigurations.{{ host }}.config.system.build.toplevel'

set shell := ['bash', '-euo', 'pipefail', '-c']
set script-interpreter := ['bash', '-euxo', 'pipefail']
set unstable

# nonnix

alias flatpak := flatpak-check

[group('non-nix')]
[no-cd]
flatpak-check:
    flatpak update --no-deploy -yu

[group('non-nix')]
[no-cd]
flatpak-update:
    flatpak update
    flatpak ps

alias fwupd := fwupd-check

[group('non-nix')]
[no-cd]
fwupd-check: (sudo 'fwupdmgr check')
    sudo fwupdmgr refresh --force --no-unreported-check
    -sudo fwupdmgr get-updates --no-unreported-check

[group('non-nix')]
[no-cd]
fwupd-update: (sudo 'fwupdmgr update')
    sudo fwupdmgr update --no-unreported-check
