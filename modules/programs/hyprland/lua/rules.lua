-- layer rules
hl.layer_rule({ match = { namespace = "launcher" }, blur = true, ignore_alpha = 0.75 })
hl.layer_rule({ match = { namespace = "power-menu" }, blur = true, ignore_alpha = 0.75, dim_around = true })
hl.layer_rule({ match = { namespace = "polkit" }, blur = true, ignore_alpha = 0.75, dim_around = true })
hl.layer_rule({ match = { namespace = "wall-picker" }, blur = true, ignore_alpha = 0.75 })
hl.layer_rule({ match = { namespace = "bar-.*" }, blur = true, blur_popups = true, xray = true, ignore_alpha = 0.75 })
hl.layer_rule({ match = { namespace = "notifications" }, blur = true, ignore_alpha = 0.75, animation = "slide" })
hl.layer_rule({ match = { namespace = "hyprpaper" }, animation = "fade" })

-- show `still` below `slurp`, but above notifications
-- used to freeze screen during selection screenshots
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true, order = -2 })
hl.layer_rule({ match = { namespace = "still" }, no_anim = true, order = -1 })
hl.layer_rule({ match = { namespace = "hyprpicker" }, no_anim = true })

-- video content rules
hl.window_rule({
	match = { class = "com.stremio.Stremio" },
	render_unfocused = true,
	content = "video",
})
hl.window_rule({
	match = { content = "video" },
	idle_inhibit = "fullscreen",
})

-- so that mpv knows if we have HDR
hl.window_rule({
	match = { class = "mpv" },
	prefer_hdr = true,
})

hl.window_rule({ match = { class = "atril" }, idle_inhibit = "focus" })

-- oled flicker is annoying on some apps
hl.window_rule({ match = { class = "dev.notashelf.beer" }, idle_inhibit = "fullscreen", no_vrr = true })
hl.window_rule({ match = { class = "org.gnome.Loupe" }, no_vrr = true })

-- apply to everything
hl.window_rule({
	match = { class = ".*" },
	-- ignore maximize requests from apps. You'll probably like this.
	suppress_event = "maximize",
	-- thank god this can be disabled
	no_xdg_drags = true,
})

-- dialogs
for _, match in ipairs({
	{ title = "File Operation Progress.*" },
	{ title = "Confirm to replace files.*" },
	{ title = "Select a File.*" },
	{ title = "Save As.*" },
	{ title = "Rename.*" },
	{ class = "xdg-desktop-portal-gtk" },
	{ class = "org.gnome.FileRoller", title = "Extract.*" },
}) do
	hl.window_rule({ match = match, float = true })
end

-- disable blur for slow apps
hl.window_rule({ match = { class = "steam" }, no_blur = true })
hl.window_rule({ match = { class = "discord" }, no_blur = true })
