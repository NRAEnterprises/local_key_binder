# local_key_binder

SSH key generator for agents and dev accounts with organized vault paths and monotonic numbering.

## Install

### Desktop (Linux / macOS)

Prerequisites:

- Pony compiler (`ponyc`) via `ponyup`: `ponyup update ponyc release` — https://github.com/ponylang/ponyup
- OpenSSH client (`ssh-keygen`): `apt install openssh-client` on Debian/Ubuntu, `brew install openssh` on macOS
- `git` and `make`

Add the toolchain and user binary directories to your `PATH`:

```sh
export PATH="$HOME/.local/share/ponyup/bin:$HOME/.local/bin:$PATH"
echo 'export PATH="$HOME/.local/share/ponyup/bin:$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

Verify the compiler:

```sh
which ponyc
ponyc --version
```

Clone, build, install:

```sh
git clone https://github.com/<you>/local_key_binder.git
cd local_key_binder
make install
```

`make install` builds the binary and installs `gen_keys`, `gen_keys_agent`, and `gen_keys_dev` into `~/.local/bin`.

### Termux (optional)

`install.sh` detects Termux automatically and installs into `$PREFIX/bin` instead of `~/.local/bin`. See [Termux notes](#termux-notes).

## Usage

```sh
# Agent keys (default naming Agent_01_ID, Agent_02_ID, ...)
gen_keys_agent my-project
gen_keys_agent my-project custom-name

# Dev keys (default naming Acct_01, Acct_02, ...)
gen_keys_dev my-account
gen_keys_dev my-account custom-suffix

# Generic path
gen_keys "$HOME/keys/somewhere" my-key-name
```

Paths:

- Agent: `~/Vault/keys/Agent/<project>/`
- Dev: `~/Vault/keys/Github/Dev/<account>/`

## Numbering

Each context directory keeps a `.counter` file. Numbers start at `01` and widen automatically (`09` → `10` → `100`, never zero-padded beyond natural width).

## Publishing

Pony packages are distributed via Git repositories and Corral. Tag a release and push:

```sh
git tag v0.1.0
git push origin main --tags
```

## Termux notes

`install.sh` detects Termux (`$TERMUX_VERSION` or `/data/data/com.termux` present) and installs into `$PREFIX/bin`, which is already on `PATH` in Termux.

Prerequisites:

```sh
pkg install ponyc openssh git make curl
```

If you install the compiler through `ponyup` instead of `pkg`, add it to `PATH`:

```sh
export PATH="$HOME/.local/share/ponyup/bin:$PATH"
echo 'export PATH="$HOME/.local/share/ponyup/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

Clone, build, install:

```sh
git clone https://github.com/<you>/local_key_binder.git
cd local_key_binder
make install
```

Expected paths:

```sh
gen_keys_agent my-project
# -> ~/Vault/keys/Agent/my-project/Agent_01_ID

gen_keys_dev my-account
# -> ~/Vault/keys/Github/Dev/my-account/Acct_01
```
