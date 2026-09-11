-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("GDK_SCALE", "1.25")
hl.env("HYPRCURSOR_SIZE", "24")
-- Fedora's systemd socket-activated OpenSSH agent.
hl.env("SSH_AUTH_SOCK", os.getenv("XDG_RUNTIME_DIR") .. "/ssh-agent.socket")

-- Let modern Qt6 apps use native Wayland text input first. Qt5 and legacy
-- applications can still opt into the Fcitx platform plugin per application.
hl.env("QT_IM_MODULES", "wayland;fcitx;ibus")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("XMODIFIERS", "@im=fcitx")

-- toolkit-specific scale
hl.env("GDK_SCALE", "2")
hl.env("HYPRCURSOR_SIZE", "48")
hl.env("XCURSOR_SIZE", "48")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
