FROM fedora:rawhide

# OnionShare 2.7.3 desktop. Tag v2.7.3 is commit 17a58b35.
# Fedora rawhide's onionshare RPM is 2.5, so that RPM is not installed.
# The package list is the dependency transaction from
# `dnf install --assumeno onionshare` on this host.
# Weak dependencies from that transaction are left out.
# python3 on rawhide is 3.14. The 2.7.3 desktop requires Python < 3.14,
# so the app is installed on python3.13.
# PySide6 is the Qt 6 toolkit that release uses. xcb-util-cursor and
# the font packages are what that toolkit needs on X11.
# Tor is the Fedora tor binary. OnionShare starts it itself.
# get-tor.py is not run, so there is no bundled Tor under resources/tor.

RUN dnf install -y --setopt=install_weak_deps=False \
    avahi-libs \
    bluez-libs \
    cairo \
    cdparanoia-libs \
    cups-filesystem \
    cups-libs \
    double-conversion \
    flac-libs \
    glib-networking \
    glx-utils \
    graphene \
    gsettings-desktop-schemas \
    gsm \
    gssdp \
    gstreamer1 \
    gstreamer1-plugins-bad-free-libs \
    gstreamer1-plugins-base \
    gupnp \
    gupnp-igd \
    iso-codes \
    lame-libs \
    libXcomposite \
    libXfixes \
    libXv \
    libasyncns \
    libdatrie \
    libdisplay-info \
    libjpeg-turbo \
    libnice \
    libogg \
    libsndfile \
    libsoup3 \
    libthai \
    libtheora \
    libva \
    libvisual \
    libvorbis \
    libwayland-cursor \
    libwayland-egl \
    libwayland-server \
    libxkbcommon-x11 \
    mpg123-libs \
    nautilus-extensions \
    nautilus-python \
    openal-soft \
    opus \
    orc \
    pango \
    pcre2-utf16 \
    polkit-libs \
    pulseaudio-libs \
    python-qt5-rpm-macros \
    python3-blinker \
    python3-click \
    python3-dbus \
    python3-flask \
    python3-gobject-base \
    python3-itsdangerous \
    python3-jinja2 \
    python3-markupsafe \
    python3-pyqt5-sip \
    python3-qt5 \
    python3-qt5-base \
    python3-stem \
    python3-werkzeug \
    qt-settings \
    qt5-filesystem \
    qt5-qtbase \
    qt5-qtbase-common \
    qt5-qtbase-gui \
    qt5-qtconnectivity \
    qt5-qtdeclarative \
    qt5-qtlocation \
    qt5-qtmultimedia \
    qt5-qtsensors \
    qt5-qtserialport \
    qt5-qtsvg \
    qt5-qttools-common \
    qt5-qttools-libs-designer \
    qt5-qttools-libs-help \
    qt5-qtwebchannel \
    qt5-qtwebsockets \
    qt5-qtx11extras \
    qt5-qtxmlpatterns \
    tor \
    torsocks \
    vulkan-loader \
    python3.13 \
    xcb-util-cursor \
    xcb-util-image \
    xcb-util-keysyms \
    xcb-util-renderutil \
    xcb-util-wm \
    libxkbcommon \
    fontconfig \
    dejavu-sans-fonts \
    mesa-libGL \
    libglvnd-glx \
    && dnf clean all \
    && test -x /usr/bin/tor \
    && test -f /usr/share/tor/geoip

# Rawhide has python3.13 and no python3.13-pip package. get-pip.py
# installs pip for that interpreter. The build tools stay so a later
# rebuild can compile a dependency that has no wheel.

RUN dnf install -y --setopt=install_weak_deps=False \
    git \
    gcc \
    python3.13-devel \
    libffi-devel \
    openssl-devel \
    pkgconf-pkg-config \
    && git clone --depth 1 --branch v2.7.3 --progress \
        https://github.com/onionshare/onionshare.git /tmp/onionshare \
    && test "$(git -C /tmp/onionshare rev-parse HEAD)" = "17a58b35b508b08414003d1d454d6bbf229e66a5" \
    && python3.13 -c "import urllib.request; urllib.request.urlretrieve('https://bootstrap.pypa.io/get-pip.py', '/tmp/get-pip.py')" \
    && python3.13 /tmp/get-pip.py --no-cache-dir --break-system-packages \
    && rm -f /tmp/get-pip.py \
    && python3.13 -m pip install --no-cache-dir --break-system-packages /tmp/onionshare/cli \
    && python3.13 -m pip install --no-cache-dir --break-system-packages --no-deps /tmp/onionshare/desktop \
    && python3.13 -m pip install --no-cache-dir --break-system-packages 'PySide6==6.8.2.1' python-gnupg \
    && python3.13 -c "import importlib.metadata as m; assert m.version('onionshare') == '2.7.3'; assert m.version('onionshare-cli') == '2.7.3'; assert m.version('PySide6') == '6.8.2.1'" \
    && grep -q 'from onionshare import main' "$(command -v onionshare)" \
    && rm -f "$(dirname "$(command -v onionshare)")/onionshare-cli" \
    && test ! -e /usr/local/bin/onionshare-cli \
    && rm -rf /tmp/onionshare \
    && dnf clean all \
    && test -x /usr/local/bin/onionshare \
    && test -x /usr/bin/python3.13

RUN useradd -m -u 1000 onionuser \
    && mkdir -p /home/onionuser/.config /home/onionuser/Downloads \
    && chown -R onionuser:onionuser /home/onionuser

USER onionuser
WORKDIR /home/onionuser
ENV LANG=C.UTF-8 \
    QT_QPA_PLATFORM=xcb
ENTRYPOINT ["onionshare"]
