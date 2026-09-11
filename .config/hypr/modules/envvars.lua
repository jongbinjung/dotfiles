-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("GDK_SCALE", "1.25")
hl.env("HYPRCURSOR_SIZE", "24")
-- Fedora's systemd socket-activated OpenSSH agent.
hl.env("SSH_AUTH_SOCK", os.getenv("XDG_RUNTIME_DIR") .. "/ssh-agent.socket")

hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
-- Prefer fcitx's Qt immodule over Qt's builtin text-input so all apps share
-- one IM state path (was: "wayland;fcitx;ibus"). Revert that order if some
-- Qt6 app's preedit/candidate popup regresses.
hl.env("QT_IM_MODULES", "fcitx;ibus")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("XMODIFIERS", "@im=fcitx")

-- toolkit-specific scale
hl.env("GDK_SCALE", "2")
hl.env("HYPRCURSOR_SIZE", "48")
hl.env("XCURSOR_SIZE", "48")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
