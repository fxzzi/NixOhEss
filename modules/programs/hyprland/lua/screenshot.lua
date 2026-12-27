local bin = nix.bin
local grim = bin.grim .. " -t png -l 3 "
local slurp = bin.slurp .. [[ -b "#0a0a0a99" -s "#FFFFFF03" -c "$(cat ~/.cache/wallust/accent.txt)" -w 2]]

-- `capture` is a command that writes to "$file"
local function shoot(capture)
	hl.exec_cmd(table.concat({
		"mkdir -p ~/Pictures/Screenshots",
		os.date('export file="$HOME/Pictures/Screenshots/Screenshot from %y.%m.%d %H:%M:%S.png"'),
		capture,
		bin.wlCopy .. ' < "$file" || exit', -- no file if cancelled
		bin.dunstify .. [[ -a screenshot -r 9998 -i "$file" Screenshot "Copied to clipboard"]],
		bin.canberra .. " -i camera-shutter",
	}, "\n"))
end

hl.bind("Print", function()
	local mon = hl.get_active_monitor()
	-- capture fullscreen windows directly, so bars etc. aren't included
	local win = mon.active_workspace.fullscreen_window
	shoot(grim .. (win and "-T " .. win.stable_id or "-o " .. mon.name) .. ' "$file"')
end)

hl.bind("SUPER + Print", function()
	local win = hl.get_active_window()
	if win then
		shoot(grim .. "-T " .. win.stable_id .. ' "$file"')
	end
end)

for _, keys in ipairs({ "SHIFT + Print", "SUPER + SHIFT + S" }) do
	hl.bind(keys, function()
		shoot("pgrep -x still || " .. bin.still .. " -c '" .. slurp .. " | " .. grim .. [[-g - "$file"']])
	end)
end
