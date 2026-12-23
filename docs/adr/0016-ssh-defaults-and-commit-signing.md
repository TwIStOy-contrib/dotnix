# ssh defaults and commit signing

`programs.ssh.enableDefaultConfig = false` on the NIXOS hosts: home-manager's defaults (`forwardAgent = false`, `compression = false`, `controlMaster = "no"`, ...) are just OpenSSH's built-in defaults, so they are not written and the removal warning is silenced.

For `github.com` the signing key comes from the `remote-sign-key` agenix secret, with `IdentityAgent = "none"` and `IdentitiesOnly = true`, so a forwarded or broken `SSH_AUTH_SOCK` never affects git.

Git commits are signed by default. On darwin the key is the main signing key held by 1Password (`op-ssh-sign`); everywhere else it is the dedicated key decrypted by agenix.
