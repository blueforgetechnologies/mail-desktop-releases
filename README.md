# Blueforge Mail desktop downloads

This repository only holds what people download for the Blueforge Mail desktop app, made by
Blueforge Technologies. The app's code lives elsewhere.

- Windows: https://helm.blueforgetechnologies.org/mail/desktop/windows
- Mac: https://helm.blueforgetechnologies.org/mail/desktop/mac
- Linux (Sam OS, Fedora, any computer with Flatpak): https://helm.blueforgetechnologies.org/mail/desktop/linux
- The right one for the computer you are on: https://helm.blueforgetechnologies.org/mail/desktop

Windows and Mac update themselves from the newest release here, read through
`https://helm.blueforgetechnologies.org/mail/desktop/update/`.

Linux updates come through Flatpak from Mail's signed channel on this repository's GitHub
Pages (`linux/repo/`, read through Mail's own forward
`https://helm.blueforgetechnologies.org/mail/desktop/linux/repo/`). Every version in it is
signed with the Mail key in `linux/mail-linux-channel.gpg`
(fingerprint `C050 7D5C 6613 1151 7F73 D849 FF74 6E70 1FBC 0DCC`); installed copies refuse
anything else. Each Linux build is the release `linux-v<version>`, and the "Linux channel"
workflow signs it into the channel.
