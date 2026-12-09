# onionshare-docker-image

Unofficial image of [OnionShare](https://onionshare.org) 2.7.3 desktop. The image is Fedora rawhide. The process user is `onionuser` (uid 1000). `--userns=keep-id` expects the host user id to be 1000.

Fedora rawhide's `onionshare` RPM is 2.5. This image installs tag [v2.7.3](https://github.com/onionshare/onionshare/releases/tag/v2.7.3) (commit `17a58b35b508b08414003d1d454d6bbf229e66a5`) and does not install that RPM. The desktop release uses PySide6. Python on rawhide is 3.14, and this release requires Python older than 3.14, so the app runs on Python 3.13.

The image is `ghcr.io/danrobi11/onionshare:latest`.

## How to

Create the config directory first. Podman does not create a missing bind source.

```
mkdir -p "$HOME/onionshare-config"
```

```
podman pull ghcr.io/danrobi11/onionshare:latest

podman run -d --rm --name onionshare \
  --security-opt label=disable \
  --userns=keep-id \
  -e DISPLAY="$DISPLAY" \
  -e QT_QPA_PLATFORM=xcb \
  -e XAUTHORITY=/tmp/.Xauthority \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v "$XAUTHORITY":/tmp/.Xauthority:ro \
  -v "$HOME/onionshare-config":/home/onionuser/.config \
  -v "$HOME/Downloads":/home/onionuser/Downloads \
  ghcr.io/danrobi11/onionshare:latest
```

`$HOME/Downloads` is the host Downloads directory. In the app that folder is `/home/onionuser/Downloads`. Settings and the Tor data directory stay under `~/onionshare-config`.

Podman's default network is left on. Tor needs outbound connections. No host ports are published. The onion address is reached through Tor.

The image runs Fedora's `tor`. OnionShare starts that program itself. To use a Tor daemon that is already running on the host, add `--network=host` and point OnionShare's connection settings at that daemon's control port.

`podman logs onionshare` shows the desktop process.

### X11

Add this to the end of `~/.bashrc` (or ~/.bash_profile):

```
# Allow local X11 access for containers
if [ -n "$DISPLAY" ]; then
  xhost +SI:localuser:$(id -un) >/dev/null 2>&1
fi
```

A desktop session often does not read `~/.bashrc`. For that, put `xhost-local.desktop` in `~/.config/autostart/`:

```
[Desktop Entry]
Type=Application
Name=Xhost Local
Exec=sh -c 'xhost +SI:localuser:"$(id -un)"'
X-GNOME-Autostart-enabled=true
```

The run command mounts the X authority file. That cookie is for the host name, and the container host name is different, so the grant above is what opens the display.

### How to run and update

Add these aliases to `~/.bash_aliases`. Update with `uponionshare` and run with `startonionshare`:

```
alias uponionshare="podman pull ghcr.io/danrobi11/onionshare:latest"

alias startonionshare='podman run -d --rm --name onionshare --security-opt label=disable --userns=keep-id -e DISPLAY="$DISPLAY" -e QT_QPA_PLATFORM=xcb -e XAUTHORITY=/tmp/.Xauthority -v /tmp/.X11-unix:/tmp/.X11-unix -v "$XAUTHORITY":/tmp/.Xauthority:ro -v "$HOME/onionshare-config":/home/onionuser/.config -v "$HOME/Downloads":/home/onionuser/Downloads ghcr.io/danrobi11/onionshare:latest'
```
