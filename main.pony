use @system[I32](command: Pointer[U8] tag)

actor Main
  new create(env: Env) =>
    let args = env.args

    if args.size() < 2 then
      env.out.print("Usage: gen_keys <agent|dev|path> <context> [custom-name]")
      return
    end

    let mode_arg = args(1)
    var mode: String = mode_arg
    var context: String = ""
    var custom: String = ""

    if mode_arg == "agent" or mode_arg == "dev" then
      if args.size() < 3 then
        env.out.print("Missing context for " + mode_arg)
        return
      end
      context = args(2)
      if args.size() >= 4 then
        custom = args(3)
      end
    else
      context = mode_arg
      mode = "path"
      if args.size() >= 3 then
        custom = args(2)
      end
    end

    var dir: String = ""
    var prefix: String = ""
    var suffix: String = ""

    if mode == "agent" then
      dir = "$HOME/Vault/keys/Agent/" + context
      prefix = "Agent_"
      suffix = "_ID"
    elseif mode == "dev" then
      dir = "$HOME/Vault/keys/Github/Dev/" + context
      prefix = "Acct_"
      suffix = ""
    else
      dir = context
      prefix = ""
      suffix = ""
    end

    var fname_logic: String = ""
    if mode == "agent" then
      fname_logic = if custom != "" then
        "fname=\"" + custom + "\"; "
      else
        "nn=$(printf '%02d' \"$n\"); fname=\"" + prefix + "\"$nn\"" + suffix + "\"; "
      end
    elseif mode == "dev" then
      fname_logic = if custom != "" then
        "fname=\"Acct_" + custom + "\"; "
      else
        "nn=$(printf '%02d' \"$n\"); fname=\"" + prefix + "\"$nn\"" + suffix + "\"; "
      end
    else
      fname_logic = if custom != "" then
        "fname=\"" + custom + "\"; "
      else
        "nn=$(printf '%02d' \"$n\"); fname=\"" + prefix + "\"$nn\"" + suffix + "\"; "
      end
    end

    let cmd =
      "set -e; " +
      "dir=\"" + dir + "\"; " +
      "mkdir -p \"$dir\"; " +
      "cf=\"$dir/.counter\"; " +
      "n=1; if [ -f \"$cf\" ]; then n=$(cat \"$cf\"); fi; n=$((n+1)); echo \"$n\" > \"$cf\"; " +
      fname_logic +
      "ssh-keygen -t ed25519 -f \"$dir/$fname\" -N \"\" -C \"local_key_binder\" >/dev/null; " +
      "echo \"Generated $dir/$fname\""

    let rc = @system(cmd.cstring())
    if rc != 0 then
      env.out.print("Command failed with exit code " + rc.string())
    end
