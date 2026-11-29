-- Monitor wiki https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Check monitors:  hyprctl monitors
hl.monitor({output = "", mode = "preferred", position = "auto", scale = "1"})
hl.monitor({output = "HDMI-A-3", mode = "1920x1080@144", position = "0x0", scale = "1"})
hl.monitor({output = "eDP-1", mode = "preferred", position = "0x1080", scale = "1"})

-- hl.monitor({ output = "eDP-1", disabled = true })
-- hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1 })


