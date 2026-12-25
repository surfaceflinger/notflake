{
  coreutils,
  mbuffer,
  python3Packages,
  rage,
  writeShellApplication,
  ...
}:
writeShellApplication {
  name = "swift-backup";

  runtimeInputs = [
    coreutils
    mbuffer
    rage
    (python3Packages.toPythonApplication python3Packages.python-swiftclient)
  ];

  text = ''
    case ''${BUCKET-} in
      ""|-*|*/*) echo 'BUCKET must be a container name without a leading dash or slash' >&2; exit 1 ;;
    esac
    if ! [[ ''${EXPIRY-} =~ ^0*[1-9][0-9]*$ ]]; then
      echo 'EXPIRY must be a positive number of seconds' >&2
      exit 1
    fi

    # swift uploads each segment and the manifest in separate requests
    delete_at="$(date -u --date="$EXPIRY seconds" +%s)"
    archive="$(uname -n)_$(date -u +'%Y-%m-%d_%H-%M-%S.%NZ').age"
    if (( $# == 0 )); then set -- cat; fi
    if ! "$@" | mbuffer -m 512M | rage -R ${../../keys/nat.full.keys} -o - | mbuffer -m 512M |
      swift upload --object-name "$archive" --segment-size 1G -H "X-Delete-At: $delete_at" "$BUCKET" -; then
      # swift treats a failed producer as EOF and can publish a truncated archive
      if (( PIPESTATUS[-1] == 0 )); then
        swift delete "$BUCKET" "$archive"
      fi
      exit 1
    fi
  '';

  derivationArgs.postCheck = ''
    mbuffer() { cat; }
    rage() { cat; }
    truncated() { echo partial; return 7; }
    swift() {
      case $1 in
        upload) cat > "$3" ;;
        delete) [[ $2 == backups ]] && mv "$3" rejected ;;
      esac
    }
    export -f mbuffer rage swift truncated
    if BUCKET=backups EXPIRY=60 "$target" truncated; then exit 1; fi
    test "$(<rejected)" = partial
  '';
}
