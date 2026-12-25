# libssh2 for Swift Package Manager

[libssh2](https://libssh2.org) with [OpenSSL](https://openssl-library.org), compiled from source for iOS 17 and later. [Cloud Access Swift](https://github.com/cryptomator/cloud-access-swift) uses it for its SFTP provider.

```swift
import CLibSSH2
```

## What Is Inside

| Library | Version |
| --- | --- |
| libssh2 | commit [`96270bd97c`](https://github.com/libssh2/libssh2/commit/96270bd97cfce2fa3e9d71a8d27d169c8fc233ac) of 2026-12-25, because the latest release (1.11.1) has known vulnerabilities |
| OpenSSL | 3.5.10, the long-term support series |

- **SSH and SFTP only.** Of OpenSSL, only the files that libssh2 needs are included. libssh2 comes without its SSH agent, SCP, public key subsystem and known hosts file support, although its header still declares their functions.
- **No outdated algorithms.** SHA-1, MD5, DSA, 3DES, RC4 and Blowfish are off for connections, and so is compression. OpenSSL keeps MD5, because the passphrase of an older PEM key file needs it. bcrypt, which protects OpenSSH's key files, is built on Blowfish.
- **No assembly.** The sources are the same for every architecture. AES is OpenSSL's constant-time version. The GHASH of AES-GCM uses lookup tables, so prefer AES-CTR or ChaCha20-Poly1305.
- **Separate from other copies.** Every external symbol starts with `clibssh2_`, and OpenSSL's headers are in `clibssh2_openssl/`, so an app can link another OpenSSL or libssh2 beside this one. In code, the functions keep their names.
- **One patch**, in `Scripts/patches`: libssh2 didn't free an SFTP channel's memory after a disconnect message from the server, or the packet of a one-step rename that was sent only partly.

## Updating

Everything in `Sources` is generated, so don't edit it by hand.

1. Change the version or commit and its SHA-256 at the top of `Scripts/update.py`, and the table above.
2. Run `Scripts/update.py`. It needs Xcode, Perl and Python 3. It downloads both libraries, checks them, and writes `Sources`.
3. Run `Scripts/check-build.sh <folder>`. It builds for a device and the simulator, and checks the symbols' prefix. If a file is reported that another one includes, add it to `exclude` in `Package.swift`.
4. Run the SFTP tests of Cloud Access Swift against the change, then publish a new version.

CI repeats steps 2 and 3, and fails if the sources differ.

## Security Advisories

Both libraries parse data from a server before the login, so apply their security fixes quickly:

- libssh2: [advisories](https://github.com/libssh2/libssh2/security/advisories) and [commits](https://github.com/libssh2/libssh2/commits/master)
- OpenSSL: [vulnerabilities](https://openssl-library.org/news/vulnerabilities/) and [releases](https://github.com/openssl/openssl/releases)

## License

This package is under the [BSD 3-Clause License](LICENSE.txt). The libraries in it keep their own licenses, so an app that uses it has to follow those, too:

- libssh2: [BSD 3-Clause License](Sources/CLibSSH2/COPYING)
- OpenSSL: [Apache License 2.0](Sources/COpenSSL/LICENSE.txt)
