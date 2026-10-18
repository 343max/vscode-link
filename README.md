# vscode-link

Prints a clickable terminal link (and an iTerm2/WezTerm `open_url` user
variable) that opens the current directory in a local VS Code window using
Remote - SSH.

## Usage

```sh
vscode-link                 # vscode://
vscode-link --codium        # vscodium://
vscode-link --insiders      # vscode-insiders://
vscode-link -p myeditor .   # any custom scheme
```

The scheme can also be set with `VSCODELINK_PROTOCOL`:

```sh
VSCODELINK_PROTOCOL=vscodium vscode-link
```

`VSCODELINK_HOST` overrides the host to connect to. Otherwise the host is
taken from `$SSH_CONNECTION` when connected via SSH, falling back to
`hostname`.

The remote editor side needs the `ssh-remote` authority, which is provided by
the official Remote - SSH extension in VS Code and by the
[Open Remote - SSH](https://github.com/jeanp413/open-remote-ssh) extension in
VSCodium.
