{ lib, pkgs }:

pkgs.writeShellApplication {
  name = "update-nix-packages";
  runtimeInputs = [
    pkgs.coreutils
    pkgs.git
    pkgs.gnugrep
    pkgs.gnused
    pkgs.jq
    pkgs.nix
    pkgs.nix-update
    pkgs.nixfmt
  ];
  text = ''
        set -euo pipefail

        usage() {
          cat <<'EOF'
    Usage: update-nix-packages [--build] [--all] [<attr> ...]

    Update packages listed in devshell/package-groups.nix using nix-update.
    Each updated package gets its own conventional commit:
      feat(<attr>): update <old> -> <new>

    Options:
      --build     Build the package during update (passed to nix-update)
      --all       Update all allowed packages (default when no attrs are given)
      -h, --help  Show this help

    Notes:
      - --format is always enabled.
      - Only attrs listed in devshell/package-groups.nix are accepted.
      - Packages with an unstable version are skipped.
      - mpv and slock are skipped in --all mode (manual override packages).
    EOF
        }

        build=0
        all=0
        declare -a requested=()

        while [ $# -gt 0 ]; do
          case "$1" in
            --build)
              build=1
              shift
              ;;
            --all)
              all=1
              shift
              ;;
            -h|--help)
              usage
              exit 0
              ;;
            --)
              shift
              while [ $# -gt 0 ]; do
                requested+=("$1")
                shift
              done
              ;;
            -*)
              echo "error: unknown option: $1" >&2
              usage >&2
              exit 2
              ;;
            *)
              requested+=("$1")
              shift
              ;;
          esac
        done

        root=$(git rev-parse --show-toplevel 2>/dev/null || true)
        if [ -z "$root" ]; then
          echo "error: must be run inside a git repository" >&2
          exit 1
        fi
        cd "$root"

        groups_file="$root/devshell/package-groups.nix"
        if [ ! -f "$groups_file" ]; then
          echo "error: missing $groups_file" >&2
          exit 1
        fi

        allowlist_json=$(nix eval --json -f "$groups_file")
        mapfile -t allowlist < <(jq -r '.override[], .data[], .application[]' <<<"$allowlist_json")

        is_allowed() {
          local needle="$1"
          local a
          for a in "''${allowlist[@]}"; do
            if [ "$a" = "$needle" ]; then
              return 0
            fi
          done
          return 1
        }

        declare -a targets=()
        if [ "''${#requested[@]}" -gt 0 ]; then
          for attr in "''${requested[@]}"; do
            if ! is_allowed "$attr"; then
              echo "error: '$attr' is not allowed (must be listed in devshell/package-groups.nix)" >&2
              echo "Allowed packages:" >&2
              printf '  - %s\n' "''${allowlist[@]}" >&2
              exit 2
            fi
            targets+=("$attr")
          done
        else
          all=1
        fi

        if [ "$all" -eq 1 ] && [ "''${#targets[@]}" -eq 0 ]; then
          targets=("''${allowlist[@]}")
        fi

        if [ "''${#targets[@]}" -eq 0 ]; then
          echo "error: no packages selected" >&2
          exit 2
        fi

        system=$(nix eval --impure --raw --expr builtins.currentSystem)

        snapshot_paths() {
          git diff --name-only -- pkgs program-configs default.nix flake.lock
          git ls-files --others --exclude-standard -- pkgs program-configs default.nix flake.lock
        }

        declare -a updated=()
        declare -a skipped=()

        should_skip_for_all() {
          local attr="$1"
          case "$attr" in
            mpv|slock)
              return 0
              ;;
            *)
              return 1
              ;;
          esac
        }

        for attr in "''${targets[@]}"; do
          echo "==> $attr"

          if [ "$all" -eq 1 ] && [ "''${#requested[@]}" -eq 0 ] && should_skip_for_all "$attr"; then
            echo "    skip: manual override package (update manually)"
            skipped+=("$attr (manual override)")
            continue
          fi

          old_version=""
          if old_version=$(nix eval --raw ".#packages.''${system}.''${attr}.version" 2>/dev/null); then
            :
          else
            old_version=""
          fi

          if [[ "$old_version" == *-unstable* || "$old_version" == *unstable-* ]]; then
            echo "    skip: unstable version ($old_version)"
            skipped+=("$attr (unstable: $old_version)")
            continue
          fi

          before_tmp=$(mktemp)
          after_tmp=$(mktemp)
          snapshot_paths | sort -u > "$before_tmp"

          declare -a nix_update_args=(--flake --format)
          if [ "$build" -eq 1 ]; then
            nix_update_args+=(--build)
          fi

          set +e
          nix-update "''${nix_update_args[@]}" "$attr"
          nix_update_status=$?
          set -e

          snapshot_paths | sort -u > "$after_tmp"
          mapfile -t changed < <(comm -13 "$before_tmp" "$after_tmp")
          rm -f "$before_tmp" "$after_tmp"

          if [ "''${#changed[@]}" -eq 0 ]; then
            if [ "$nix_update_status" -ne 0 ]; then
              echo "    skip: nix-update exited $nix_update_status with no file changes"
              skipped+=("$attr (no update)")
              continue
            fi
            echo "    skip: no changes"
            skipped+=("$attr (no changes)")
            continue
          fi

          if [ "$nix_update_status" -ne 0 ]; then
            echo "error: nix-update failed for $attr (exit $nix_update_status) and left changes behind" >&2
            printf '  changed file: %s\n' "''${changed[@]}" >&2
            exit 1
          fi

          new_version=""
          if new_version=$(nix eval --raw ".#packages.''${system}.''${attr}.version" 2>/dev/null); then
            :
          else
            new_version=""
          fi

          if [ -n "$old_version" ] && [ -n "$new_version" ] && [ "$old_version" = "$new_version" ]; then
            echo "    skip: version unchanged ($old_version)"
            git restore --staged --worktree -- "''${changed[@]}" >/dev/null 2>&1 || true
            skipped+=("$attr (unchanged)")
            continue
          fi

          if [[ "$new_version" == *-unstable* || "$new_version" == *unstable-* ]]; then
            echo "    skip: updated version is unstable ($new_version); restoring changes"
            git restore --staged --worktree -- "''${changed[@]}" >/dev/null 2>&1 || true
            skipped+=("$attr (unstable result: $new_version)")
            continue
          fi

          if [ -z "$old_version" ] || [ -z "$new_version" ]; then
            echo "error: could not determine version bump for $attr ($old_version -> $new_version)" >&2
            printf '  changed file: %s\n' "''${changed[@]}" >&2
            exit 1
          fi

          git add -- "''${changed[@]}"
          commit_msg="feat($attr): update $old_version -> $new_version"
          git commit -m "$commit_msg"
          updated+=("$attr: $old_version -> $new_version")
          echo "    committed: $commit_msg"
        done

        echo
        echo "Summary"
        echo "  updated: ''${#updated[@]}"
        if [ "''${#updated[@]}" -gt 0 ]; then
          for item in "''${updated[@]}"; do
            echo "    - $item"
          done
        fi
        echo "  skipped: ''${#skipped[@]}"
        if [ "''${#skipped[@]}" -gt 0 ]; then
          for item in "''${skipped[@]}"; do
            echo "    - $item"
          done
        fi

        if [ "''${#updated[@]}" -eq 0 ]; then
          echo "No package updates committed."
        fi
  '';
}
