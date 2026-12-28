local function bind(keys, action, opts)
	hl.bind(table.concat(keys, " + "), action, opts)
end

local exec = hl.dsp.exec_raw
local mainMod = "SUPER"

-- annotate the image in clipboard
bind({ mainMod, "A" }, exec("wl-paste | swappy -f -"))

-- binds for apps
bind({ mainMod, "F" }, exec("thunar"))
bind({ mainMod, "T" }, exec("xdg-terminal-exec"))
bind({ mainMod, "B" }, exec("librewolf"))
bind({ mainMod, "SHIFT", "P" }, exec("librewolf --private-window"))
bind({ mainMod, "W" }, exec("Discord"))
bind({ mainMod, "D" }, exec("pkill fuzzel || fuzzel"))
bind({ mainMod, "SHIFT", "E" }, exec("ags -t power-menu"))
bind({ "CTRL", "SHIFT", "Escape" }, exec("xdg-terminal-exec btm"))
-- extra schtuff
local sunset = false
bind({ mainMod, "N" }, function()
	sunset = not sunset
	hl.exec_cmd("hyprctl hyprsunset " .. (sunset and "temperature 3000" or "identity"))
end)
bind({ mainMod, "R" }, exec("random-wall"))
bind({ mainMod, "SHIFT", "R" }, exec("hyprctl reload && dunstify 'Hyprland' 'Reloaded Successfully.'"))
bind({ mainMod, "K" }, exec("hyprctl kill"))
bind({ mainMod, "J" }, exec("ags -t wall-picker"))
bind({ mainMod, "L" }, exec("loginctl lock-session"))
bind(
	{ mainMod, "V" },
	exec(
		[[pkill fuzzel || (sel=$(stash list | fuzzel --width 75 --dmenu --with-nth 2 -p ' ') && [ -n "$sel" ] && printf '%s' "$sel" | stash decode | wl-copy)]]
	)
)

-- media controls
local playerctl = "playerctl -p mpd,%any "
bind({ "XF86AudioPrev" }, exec(playerctl .. "previous"), { locked = true })
bind({ "XF86AudioPlay" }, exec(playerctl .. "play-pause"), { locked = true })
bind({ "XF86AudioNext" }, exec(playerctl .. "next"), { locked = true })

-- shortcuts for OBS
bind({ "CTRL", "SHIFT", "grave" }, hl.dsp.global("com.obsproject.Studio:_toggle_recording"))
bind({ "CTRL", "grave" }, hl.dsp.global("com.obsproject.Studio:OBSBasic.SaveReplayBuffer"))

-- window management
bind({ mainMod, "Q" }, hl.dsp.window.close())
bind({ mainMod, "Space" }, hl.dsp.window.fullscreen(1))
bind({ mainMod, "Tab" }, hl.dsp.window.float({ action = "toggle" }))
bind({ mainMod, "P" }, hl.dsp.window.pseudo())
bind({ mainMod, "S" }, hl.dsp.layout("togglesplit"))

-- focus and move
for _, dir in ipairs({ "left", "right", "up", "down" }) do
	bind({ mainMod, dir }, hl.dsp.focus({ direction = dir }))
	bind({ mainMod, "SHIFT", dir }, hl.dsp.window.move({ direction = dir }))
end

for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	bind({ mainMod, tostring(key) }, hl.dsp.focus({ workspace = i }))
	bind({ mainMod, "SHIFT", tostring(key) }, hl.dsp.window.move({ workspace = i }))
end

-- navigate through workspaces on mouse
bind({ mainMod, "mouse_down" }, hl.dsp.focus({ workspace = "e+1" }))
bind({ mainMod, "mouse_up" }, hl.dsp.focus({ workspace = "e-1" }))

-- resize
for _, resize in ipairs({
	{ "left", -10, 0 },
	{ "right", 10, 0 },
	{ "up", 0, -10 },
	{ "down", 0, 10 },
}) do
	bind(
		{ mainMod, "CTRL", resize[1] },
		hl.dsp.window.resize({ x = resize[2], y = resize[3], relative = true }),
		{ repeating = true }
	)
end

-- audio binds
for _, a in ipairs({
	{ { "XF86AudioRaiseVolume" }, "vol up 5" },
	{ { "SHIFT", "XF86AudioRaiseVolume" }, "vol up 1" },

	{ { "XF86AudioLowerVolume" }, "vol down 5" },
	{ { "SHIFT", "XF86AudioLowerVolume" }, "vol down 1" },

	{ { "XF86AudioMute" }, "vol toggle" },

	{ { "XF86AudioMicMute" }, "mic toggle" },
	{ { mainMod, "SHIFT", "M" }, "mic toggle" },
}) do
	bind(a[1], exec("audio " .. a[2]), { locked = true, repeating = not a[2]:find("toggle") })
end

-- brightness binds
local brightness = nix.isLaptop and "brightness-laptop " or "brightness "
for _, b in ipairs({
	{ "XF86MonBrightnessUp", "up" },
	{ "XF86MonBrightnessDown", "down" },
}) do
	bind({ b[1] }, exec(brightness .. b[2] .. " 5"), { locked = true, repeating = true })
end

-- mouse binds
bind({ mainMod, "mouse:272" }, hl.dsp.window.drag(), { mouse = true }) -- left click
bind({ mainMod, "mouse:273" }, hl.dsp.window.resize(), { mouse = true }) -- right click
-- these binds allow you to easily drag and resize on touchpad
if nix.isLaptop then
	bind({ mainMod, "CONTROL_L" }, hl.dsp.window.drag(), { mouse = true })
	bind({ mainMod, "ALT_L" }, hl.dsp.window.resize(), { mouse = true })
end
