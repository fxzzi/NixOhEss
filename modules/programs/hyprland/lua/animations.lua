for name, points in pairs({
	easeOutQuint = { { 0.23, 1 }, { 0.32, 1 } },
	easeInOutCubic = { { 0.65, 0.05 }, { 0.36, 1 } },
	linear = { { 0, 0 }, { 1, 1 } },
	almostLinear = { { 0.5, 0.5 }, { 0.75, 1 } },
	quick = { { 0.15, 0 }, { 0.1, 1 } },
}) do
	hl.curve(name, {
		type = "bezier",
		points = points,
	})
end

local springs = {
	snappy = { stiffness = 700, damping = 48, mass = 1 },
}
for name, params in pairs(springs) do
	hl.curve(name, {
		type = "spring",
		stiffness = params.stiffness,
		damping = params.damping,
		mass = params.mass,
	})
end

for _, a in ipairs({
	{ "windowsIn", true, 2.5, "easeOutQuint", "popin 70%" },
	{ "windowsOut", true, 1.4, "easeOutQuint", "popin 70%" },
	{ "windowsMove", true, 3, "snappy" },
	{ "layersIn", true, 2.5, "easeOutQuint", "popin 75%" },
	{ "layersOut", true, 1.2, "linear", "popin 75%" },
	{ "fadeIn", true, 1.2, "almostLinear" },
	{ "fadeOut", true, 1.2, "almostLinear" },
	{ "fadeSwitch", true, 1.2, "almostLinear" },
	{ "fadeShadow", true, 1.2, "almostLinear" },
	{ "fadeDim", true, 1.2, "almostLinear" },
	{ "fadeLayers", true, 1.4, "linear" },
	{ "fadePopups", true, 2, "linear" },
	{ "border", true, 2.5, "easeOutQuint" },
	{ "specialWorkspace", true, 3, "snappy", "fade" },
	{ "zoomFactor", true, 4, "snappy" },
	-- wsAnim will be vertical if multi-monitor, otherwise the animation will be weird
	-- and it will look like windows are moving into each other across the monitors.
	{ "workspaces", true, 3, "snappy", nix.monitors.secondary and "slidefadevert 60%" or "slidefade 60%" },
	-- disable the bootup animation
	{ "monitorAdded", false },
}) do
	local isSpring = a[4] and springs[a[4]] ~= nil
	hl.animation({
		leaf = a[1],
		enabled = a[2],
		speed = a[3],
		bezier = not isSpring and a[4] or nil,
		spring = isSpring and a[4] or nil,
		style = a[5],
	})
end
