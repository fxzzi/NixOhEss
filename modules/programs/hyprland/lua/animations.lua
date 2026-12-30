for name, points in pairs({
	easeOutQuint = { { 0.23, 1 }, { 0.32, 1 } },
	easeInOutCubic = { { 0.65, 0.05 }, { 0.36, 1 } },
	linear = { { 0, 0 }, { 1, 1 } },
	almostLinear = { { 0.5, 0.5 }, { 0.75, 1 } },
	quick = { { 0.15, 0 }, { 0.1, 1 } },
}) do
	hl.curve(name, { type = "bezier", points = points })
end

hl.curve("snappy", { type = "spring", stiffness = 700, damping = 48, mass = 1 })

for _, a in ipairs({
	{ "windowsIn", 2.5, "easeOutQuint", "popin 70%" },
	{ "windowsOut", 1.4, "easeOutQuint", "popin 70%" },
	{ "windowsMove", 3, "snappy" },
	{ "layersIn", 2.5, "easeOutQuint", "popin 75%" },
	{ "layersOut", 1.2, "linear", "popin 75%" },
	{ "fadeIn", 1.2, "almostLinear" },
	{ "fadeOut", 1.2, "almostLinear" },
	{ "fadeSwitch", 1.2, "almostLinear" },
	{ "fadeShadow", 1.2, "almostLinear" },
	{ "fadeDim", 1.2, "almostLinear" },
	{ "fadeLayers", 1.4, "linear" },
	{ "fadePopups", 1.2, "linear" },
	{ "border", 2.5, "easeOutQuint" },
	{ "specialWorkspace", 3, "snappy", "fade" },
	{ "zoomFactor", 4, "snappy" },
	-- wsAnim will be vertical if multi-monitor, otherwise the animation will be weird
	-- and it will look like windows are moving into each other across the monitors.
	{ "workspaces", 3, "snappy", nix.monitors.secondary and "slidevert" or "slide" },
}) do
	local curve = a[3] == "snappy" and "spring" or "bezier"
	hl.animation({ leaf = a[1], enabled = true, speed = a[2], [curve] = a[3], style = a[4] })
end

-- disable the bootup animation
hl.animation({ leaf = "monitorAdded", enabled = false })
