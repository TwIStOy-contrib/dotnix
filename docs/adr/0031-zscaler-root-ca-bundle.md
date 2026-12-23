# Zscaler root CA bundle

`dotnix.darwin.zscaler-ca` builds one PEM, the Mozilla CA bundle plus the Zscaler root (`modules/darwin/zscaler-root-ca.pem`). The same bundle is used for `nix.settings.ssl-cert-file` and for the user session: `NIX_SSL_CERT_FILE`, `SSL_CERT_FILE` and `NODE_EXTRA_CA_CERTS` are exported through `home.sessionVariables`, so the daemon and curl, OpenSSL and Node in the user session see one trust store.
