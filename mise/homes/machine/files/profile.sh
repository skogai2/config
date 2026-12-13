# Login shells, interactive or not (agents, ssh, cron wrappers): own
# binaries first, then own mise tools, then the shared ones.
for _d in /usr/local/share/mise/shims "$HOME/.local/share/mise/shims" "$HOME/.local/bin"; do
  # Already further back (the desktop session adds it late)? Move it first.
  case ":$PATH:" in
    ":$_d:"*) ;;
    *) PATH="$_d:$PATH" ;;
  esac
done
unset _d
export PATH
