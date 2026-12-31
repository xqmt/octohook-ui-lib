-- octohook
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xqmt/octohook-ui-lib/refs/heads/main/library.lua"))()

local Window = Library:CreateWindow({
	Title = "octohook",
	Width = 560,
	Height = 510,
	ToggleKey = Enum.KeyCode.RightShift,
	ConfigFolder = "example octohook",
	Backdrop = true,
	BackdropTransparency = 0.44,
	Watermark = true,
	KeybindList = true,
})

---------------------------------------------------------------- helpers
local K = Enum.KeyCode
local rgb = Color3.fromRGB

local function T(sec, name, default, key, listName)
	local t = sec:AddToggle({ Name = name, Default = default == true })
	if key then t:AddKeybind({ Default = key, ListName = listName or name }) end
	return t
end
local function S(sec, name, min, max, default, suffix, step)
	return sec:AddSlider({ Name = name, Min = min, Max = max, Default = default, Suffix = suffix or "", Step = step or 1 })
end
local function D(sec, name, options, default)
	return sec:AddDropdown({ Name = name, Options = options, Default = default or options[1] })
end
local function M(sec, name, options, default)
	return sec:AddMultiDropdown({ Name = name, Options = options, Default = default or {} })
end
local function C(toggle, color, alpha)
	toggle:AddColorPicker({ Default = color, Alpha = alpha or 1 })
	return toggle
end
local function Gear(toggle, title)
	return toggle:AddSubSettings({ Title = title, Width = 216 })
end

local Legit    = Window:AddTab("Legit")
local Rage     = Window:AddTab("Rage")
local Visuals  = Window:AddTab("Visuals")
local World    = Window:AddTab("World")
local Misc     = Window:AddTab("Misc")
local Settings = Window:AddTab("Settings")

local hitboxes = { "Head", "Neck", "Chest", "Stomach", "Arms", "Legs" }

---------------------------------------------------------------- LEGIT
do
	local aim, weapons, trig = Legit:AddSubTab("Aimbot"), Legit:AddSubTab("Weapons"), Legit:AddSubTab("Trigger")

	local main = aim:AddSection("Aim Assist", "Left")
	local en = T(main, "Enable Aim Assist", false, K.E, "Aim Assist")
	local g = Gear(en, "Aim Assist")
	D(g, "Key Mode", { "Hold", "Toggle", "Always" })
	T(g, "Team Check", true)
	T(g, "Visible Check", true)
	T(g, "Aim Through Smoke")
	T(g, "Aim While Flashed")
	C(T(main, "Draw FOV", true), rgb(112, 114, 158), 0.8)
	S(main, "FOV", 0, 30, 4, "°", 0.1)
	S(main, "Smoothness", 1, 30, 8, "", 0.1)
	M(main, "Hitboxes", hitboxes, { "Head", "Chest" })
	D(main, "Target Priority", { "Crosshair", "Distance", "Lowest HP" })

	local human = aim:AddSection("Humanize", "Right")
	T(human, "Randomize Path", true)
	S(human, "Curve Strength", 0, 100, 25, "%")
	S(human, "Reaction Time", 0, 500, 120, "ms", 5)
	S(human, "Target Switch Delay", 0, 1000, 250, "ms", 10)
	D(human, "Smooth Type", { "Linear", "Constant", "Eased" }, "Eased")

	local rcs = aim:AddSection("Recoil Control", "Right")
	T(rcs, "Enable RCS", false, K.Z, "RCS")
	S(rcs, "Pitch", 0, 100, 65, "%")
	S(rcs, "Yaw", 0, 100, 55, "%")
	S(rcs, "Start Bullet", 0, 10, 2)

	for i, weapon in ipairs({ "Pistols", "Rifles", "Snipers", "SMGs" }) do
		local sec = weapons:AddSection(weapon, (i % 2 == 1) and "Left" or "Right")
		T(sec, weapon .. " Override")
		S(sec, weapon .. " FOV", 0, 30, 3, "°", 0.1)
		S(sec, weapon .. " Smooth", 1, 30, 10, "", 0.1)
		S(sec, weapon .. " RCS", 0, 100, 50, "%")
		D(sec, weapon .. " Hitbox", hitboxes)
	end

	local tb = trig:AddSection("Triggerbot", "Left")
	T(tb, "Enable Triggerbot", false, K.X, "Triggerbot")
	S(tb, "Delay Before Shot", 0, 500, 60, "ms", 5)
	S(tb, "Delay Between Shots", 0, 500, 100, "ms", 5)
	S(tb, "Hit Chance", 0, 100, 60, "%")
	M(tb, "Trigger Hitboxes", hitboxes, { "Head" })

	local bt = trig:AddSection("Backtrack", "Right")
	T(bt, "Enable Backtrack")
	S(bt, "Backtrack Time", 0, 200, 120, "ms", 5)
	C(T(bt, "Show Backtrack Ticks"), rgb(198, 132, 152), 0.7)
end

---------------------------------------------------------------- RAGE
do
	local aim, acc, aa = Rage:AddSubTab("Ragebot"), Rage:AddSubTab("Accuracy"), Rage:AddSubTab("Anti-Aim")

	local main = aim:AddSection("Ragebot", "Left")
	local en = T(main, "Enable Ragebot", false, K.F, "Ragebot")
	local g = Gear(en, "Ragebot")
	T(g, "Silent Aim", true)
	T(g, "Auto Fire", true)
	T(g, "Auto Scope", true)
	T(g, "Auto Wall", true)
	S(main, "Maximum FOV", 0, 180, 180, "°")
	M(main, "Target Hitboxes", hitboxes, { "Head", "Chest", "Stomach" })
	D(main, "Target Selection", { "Highest Damage", "Crosshair", "Distance", "Lowest HP" })
	T(main, "Force Body Aim", false, K.B, "Body Aim")
	T(main, "Force Safe Point", false, K.N, "Safe Point")

	local dmg = aim:AddSection("Damage", "Right")
	S(dmg, "Minimum Damage", 1, 120, 30, "hp")
	T(dmg, "Damage Override", false, K.V, "Dmg Override")
	S(dmg, "Override Damage", 1, 120, 10, "hp")
	S(dmg, "Head Multipoint", 0, 100, 65, "%")
	S(dmg, "Body Multipoint", 0, 100, 55, "%")
	T(dmg, "Double Tap", false, K.G, "Double Tap")
	T(dmg, "Hide Shots", false, K.H, "Hide Shots")

	local a1 = acc:AddSection("Hit Chance", "Left")
	S(a1, "Hit Chance Amount", 0, 100, 70, "%")
	S(a1, "Noscope Hit Chance", 0, 100, 45, "%")
	T(a1, "Auto Stop", true)
	D(a1, "Stop Mode", { "Early", "Accurate", "Between Shots" }, "Accurate")

	local a2 = acc:AddSection("Resolver", "Right")
	T(a2, "Enable Resolver", true)
	D(a2, "Resolver Mode", { "Adaptive", "Bruteforce", "Static" })
	T(a2, "Predict Movement", true)
	S(a2, "Max Misses", 1, 6, 2)

	local pitch = aa:AddSection("Angles", "Left")
	T(pitch, "Enable Anti-Aim", false, K.T, "Anti-Aim")
	D(pitch, "Pitch", { "None", "Down", "Up", "Zero" }, "Down")
	D(pitch, "Yaw Base", { "Local View", "At Target" }, "At Target")
	S(pitch, "Yaw Offset", -180, 180, 0, "°")
	D(pitch, "Yaw Jitter", { "Off", "Center", "Offset", "Random" })
	S(pitch, "Jitter Range", 0, 180, 35, "°")

	local fake = aa:AddSection("Fake Lag", "Right")
	T(fake, "Enable Fake Lag")
	D(fake, "Lag Mode", { "Static", "Dynamic", "Random" })
	S(fake, "Lag Limit", 1, 16, 14, "t")
	T(fake, "Slow Walk", false, K.C, "Slow Walk")
	S(fake, "Slow Walk Speed", 1, 100, 40, "%")
	T(fake, "Fake Duck", false, K.LeftAlt, "Fake Duck")
end

---------------------------------------------------------------- VISUALS
do
	local players, chams, screen = Visuals:AddSubTab("Players"), Visuals:AddSubTab("Chams"), Visuals:AddSubTab("Screen")

	local esp = players:AddSection("Enemy ESP", "Left")
	local en = T(esp, "Enable ESP", true, K.Y, "ESP")
	local g = Gear(en, "ESP Options")
	T(g, "Team Check", true)
	S(g, "Max Distance", 100, 5000, 2000, "m", 100)
	S(g, "Text Size", 8, 18, 12, "px")
	C(T(esp, "Box", true), rgb(224, 225, 232))
	D(esp, "Box Type", { "Full", "Corner", "3D" }, "Corner")
	C(T(esp, "Name", true), rgb(224, 225, 232))
	C(C(T(esp, "Health Bar", true), rgb(90, 200, 120)), rgb(210, 90, 90))
	C(T(esp, "Armor Bar"), rgb(92, 126, 188))
	C(T(esp, "Weapon", true), rgb(162, 166, 182))
	C(T(esp, "Ammo Bar"), rgb(178, 128, 68))
	C(T(esp, "Skeleton"), rgb(224, 225, 232), 0.8)
	C(T(esp, "Snaplines"), rgb(112, 114, 158), 0.6)

	local ex = players:AddSection("Extras", "Right")
	M(ex, "Flags", { "Money", "Armor", "Scoped", "Flashed", "Defusing", "Bomb" }, { "Scoped", "Bomb" })
	C(T(ex, "Out Of View Arrows", true), rgb(112, 114, 158))
	S(ex, "Arrow Radius", 50, 400, 180, "px", 5)
	S(ex, "Arrow Size", 6, 30, 14, "px")
	C(T(ex, "Sound ESP"), rgb(198, 132, 152))
	C(T(ex, "Visible Color Switch"), rgb(90, 200, 120))

	local models = chams:AddSection("Player Chams", "Left")
	C(T(models, "Visible Chams"), rgb(112, 114, 158), 0.8)
	C(T(models, "Hidden Chams"), rgb(168, 66, 78), 0.6)
	D(models, "Material", { "Flat", "Textured", "Glow", "Metallic", "ForceField" })
	C(T(models, "Glow Outline"), rgb(198, 132, 152), 0.7)

	local own = chams:AddSection("Local Chams", "Right")
	C(T(own, "Hand Chams"), rgb(92, 126, 188), 0.8)
	C(T(own, "Weapon Chams"), rgb(132, 96, 178), 0.8)
	D(own, "Local Material", { "Flat", "Glow", "ForceField" })
	C(T(own, "Ragdoll Chams"), rgb(106, 108, 118), 0.5)

	local cross = screen:AddSection("Crosshair & View", "Left")
	C(T(cross, "Custom Crosshair"), rgb(90, 220, 140))
	S(cross, "Crosshair Size", 1, 20, 5, "px")
	S(cross, "Crosshair Gap", 0, 15, 3, "px")
	S(cross, "Camera FOV", 60, 130, 90, "°")
	S(cross, "Viewmodel FOV", 54, 90, 68, "°")
	T(cross, "Third Person", false, K.P, "Third Person")
	S(cross, "Third Person Distance", 50, 250, 120)

	local rem = screen:AddSection("Removals & Hit", "Right")
	M(rem, "Remove", { "Flash", "Smoke", "Scope Overlay", "Recoil Shake", "Post Processing" }, { "Flash" })
	C(T(rem, "Hit Marker", true), rgb(224, 225, 232))
	C(T(rem, "Damage Numbers"), rgb(230, 190, 90))
	D(rem, "Hit Sound", { "Off", "Click", "Bell", "Metal" })
	C(T(rem, "Bullet Tracers"), rgb(112, 114, 158), 0.8)
end

---------------------------------------------------------------- WORLD
do
	local env, items = World:AddSubTab("Environment"), World:AddSubTab("Items")

	local light = env:AddSection("Lighting", "Left")
	C(T(light, "Night Mode"), rgb(40, 44, 70))
	S(light, "Brightness", 0, 100, 50, "%")
	S(light, "Time Of Day", 0, 24, 14, "h", 0.5)
	C(T(light, "Custom Ambient"), rgb(120, 110, 150))
	T(light, "Full Bright")

	local sky = env:AddSection("Sky & Fog", "Right")
	D(sky, "Skybox", { "Default", "Night", "Sunset", "Galaxy", "Overcast" })
	C(T(sky, "Custom Fog"), rgb(92, 126, 188), 0.6)
	S(sky, "Fog Start", 0, 1000, 50, "", 10)
	S(sky, "Fog End", 100, 5000, 1500, "", 50)
	D(sky, "Weather", { "None", "Rain", "Snow", "Ash" })

	local drop = items:AddSection("Item ESP", "Left")
	C(T(drop, "Dropped Weapons"), rgb(162, 166, 182))
	C(T(drop, "Bomb ESP", true), rgb(210, 90, 90))
	C(T(drop, "Defuse Kits"), rgb(92, 160, 210))
	T(drop, "Bomb Timer", true)

	local nade = items:AddSection("Grenades", "Right")
	C(T(nade, "Grenade Prediction", true), rgb(112, 114, 158))
	C(T(nade, "Grenade ESP"), rgb(230, 190, 90))
	C(T(nade, "Smoke Color"), rgb(198, 132, 152), 0.7)
	C(T(nade, "Molotov Radius"), rgb(220, 120, 60), 0.6)
	T(nade, "Lineup Helper")
end

---------------------------------------------------------------- MISC
do
	local move, general = Misc:AddSubTab("Movement"), Misc:AddSubTab("General")

	local mv = move:AddSection("Movement", "Left")
	T(mv, "Bunny Hop")
	T(mv, "Auto Strafe")
	S(mv, "Strafe Smoothing", 0, 100, 50, "%")
	T(mv, "Edge Jump", false, K.J, "Edge Jump")
	T(mv, "Jump Bug", false, K.K, "Jump Bug")
	T(mv, "Quick Stop")

	local info = move:AddSection("Indicators", "Right")
	C(T(info, "Velocity Indicator"), rgb(224, 225, 232))
	C(T(info, "Keystrokes"), rgb(112, 114, 158))
	C(T(info, "Spectator List", true), rgb(162, 166, 182))
	T(info, "Bomb Info", true)

	local auto = general:AddSection("Automation", "Left")
	T(auto, "Auto Accept")
	T(auto, "Auto Buy")
	D(auto, "Primary", { "None", "AK-47 / M4", "AWP", "Scout" })
	D(auto, "Secondary", { "None", "Deagle", "Five-SeveN / Tec-9" })
	M(auto, "Equipment", { "Armor", "Helmet", "Kit", "HE", "Flash", "Smoke", "Molotov" }, { "Armor", "Helmet" })

	local other = general:AddSection("Other", "Right")
	T(other, "Clan Tag")
	other:AddTextbox({ Name = "Tag Text", Placeholder = "Enter tag...", Default = "octohook" })
	T(other, "Kill Say")
	other:AddTextbox({ Name = "Message", Placeholder = "Enter message...", Default = "gg" })
	other:AddButtonRow({ { Name = "Test", Callback = function() end }, { Name = "Unload Skins", Danger = true, Callback = function() end } })
end

---------------------------------------------------------------- SETTINGS (ค่าเริ่มต้นของ library)
Window:AddSettingsSections(Settings)
