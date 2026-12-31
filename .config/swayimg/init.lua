-- ~/.config/swayimg/init.lua

swayimg.mode = "viewer"
swayimg.imagelist.adjacent = true
swayimg.viewer.default_scale = "fit"

-- Slide foto kanan / kiri
swayimg.viewer.on_key("Right", function()
    swayimg.viewer.open("next")
end)

swayimg.viewer.on_key("Left", function()
    swayimg.viewer.open("prev")
end)

-- Zoom in / out atas / bawah
swayimg.viewer.on_key("Up", function()
    swayimg.viewer.set_abs_scale(swayimg.viewer.scale * 1.1)
end)

swayimg.viewer.on_key("Down", function()
    swayimg.viewer.set_abs_scale(swayimg.viewer.scale / 1.1)
end)

-- Reset skala & posisi
swayimg.viewer.on_key("r", function()
    swayimg.viewer.reset()
end)

-- Keluar
swayimg.viewer.on_key("q", function()
    swayimg.exit()
end)

swayimg.viewer.on_key("Escape", function()
    swayimg.exit()
end)
