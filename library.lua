--// ============================================================
--//  octohook — Clean Matte Dark UI Library (UI Only | Mobile & PC)
--//  - Verdana Bold (all UI) & Verdana Bold Italic (Window Title)
--//  - Unified TextSize across Mobile & PC + Custom Text Size Toggle & Slider
--//  - Subtle selected dropdown fill
--//  - Smooth Sub-Settings Fade (no topbar, no X button, fixed scale)
--//  - Compact 12x12 Toggle boxes
--//  - Exact text-fit sizing for Keybind buttons & Slider ValueBox
--//  - Crisp 2px corners on Watermark & Keybind List
--//  - Smooth Anti-Stutter Notify System (Left / Right / Center, 1s - 8s)
--//  - 12 built-in Theme Presets & Config Manager (file / memory)
--// ============================================================

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local TextService      = game:GetService("TextService")
local HttpService      = game:GetService("HttpService")
local Players          = game:GetService("Players")
local Workspace        = game:GetService("Workspace")
local Stats            = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

-- Clean up previous execution safely
local function getEnv()
	local ok, env = pcall(function()
		return (getgenv and getgenv()) or _G
	end)
	return (ok and type(env) == "table") and env or _G
end

local ENV = getEnv()
if ENV.__MOTH_UILIB_CLEANUP__ then
	pcall(ENV.__MOTH_UILIB_CLEANUP__)
	ENV.__MOTH_UILIB_CLEANUP__ = nil
end

local function getSafeGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then return hui end

	local ok2, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok2 and core then
		local canParent = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = core
			f:Destroy()
		end)
		if canParent then return core end
	end

	return LocalPlayer:WaitForChild("PlayerGui")
end

--// Custom Font Loader (Verdana Bold & Bold Italic from GitHub)
local function loadCustomFont(fileName, rawUrl, weight, style, fallbackEnum)
	local fallbackFont = Font.fromEnum(fallbackEnum or Enum.Font.GothamBold)
	local ok, result = pcall(function()
		local getAsset = (getcustomasset or getsynasset)
		if type(getAsset) ~= "function"
			or type(writefile) ~= "function"
			or type(isfile) ~= "function"
			or type(isfolder) ~= "function"
			or type(makefolder) ~= "function" then
			return fallbackFont
		end

		local folder = "OctohookUI"
		local fontFolder = folder .. "/fonts"
		if not isfolder(folder) then makefolder(folder) end
		if not isfolder(fontFolder) then makefolder(fontFolder) end

		local ttfPath = fontFolder .. "/" .. fileName
		if not isfile(ttfPath) then
			local data = game:HttpGet(rawUrl)
			if type(data) ~= "string" or #data < 100 then
				return fallbackFont
			end
			writefile(ttfPath, data)
		end

		local fontFamily = fileName:gsub("%.ttf$", "")
		local manifestPath = fontFolder .. "/" .. fontFamily .. ".font"
		local manifestData = {
			name = fontFamily,
			faces = {
				{
					name = (style == Enum.FontStyle.Italic) and "Bold Italic" or "Bold",
					weight = 700,
					style = (style == Enum.FontStyle.Italic) and "italic" or "normal",
					assetId = getAsset(ttfPath),
				},
			},
		}
		writefile(manifestPath, HttpService:JSONEncode(manifestData))
		return Font.new(getAsset(manifestPath), weight, style)
	end)
	return (ok and result) or fallbackFont
end

local FONT_BOLD = loadCustomFont(
	"Verdana-Bold.ttf",
	"https://raw.githubusercontent.com/Kyles-World/Verdana-Font/main/Original%20Version/Verdana-Bold.ttf",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal,
	Enum.Font.GothamBold
)

local FONT_BOLD_ITALIC = loadCustomFont(
	"Verdana-BoldItalic.ttf",
	"https://raw.githubusercontent.com/Kyles-World/Verdana-Font/main/Original%20Version/Verdana-BoldItalic.ttf",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Italic,
	Enum.Font.GothamBold
)

--// 12 Curated Dark Matte Theme Presets
local THEME_PRESET_ORDER = {
	"Octohook",
	"Sakura",
	"Midnight",
	"Emerald",
	"Crimson",
	"Amethyst",
	"Nordic",
	"Amber",
	"Rosewood",
	"Teal Abyss",
	"Obsidian",
	"Moss",
}

local THEME_PRESETS = {
	["Octohook"] = {
		Outline    = Color3.fromRGB(5, 5, 6),
		Inline     = Color3.fromRGB(40, 40, 46),
		Element    = Color3.fromRGB(25, 25, 30),
		Text       = Color3.fromRGB(224, 225, 232),
		TextDim    = Color3.fromRGB(106, 108, 118),
		Background = Color3.fromRGB(18, 18, 20),
		Accent     = Color3.fromRGB(112, 114, 158),
	},
	["Sakura"] = {
		Outline    = Color3.fromRGB(8, 5, 6),
		Inline     = Color3.fromRGB(48, 38, 44),
		Element    = Color3.fromRGB(30, 24, 28),
		Text       = Color3.fromRGB(234, 224, 228),
		TextDim    = Color3.fromRGB(124, 104, 112),
		Background = Color3.fromRGB(20, 16, 18),
		Accent     = Color3.fromRGB(198, 132, 152),
	},
	["Midnight"] = {
		Outline    = Color3.fromRGB(4, 6, 10),
		Inline     = Color3.fromRGB(34, 42, 58),
		Element    = Color3.fromRGB(22, 27, 38),
		Text       = Color3.fromRGB(218, 226, 238),
		TextDim    = Color3.fromRGB(98, 112, 134),
		Background = Color3.fromRGB(14, 18, 26),
		Accent     = Color3.fromRGB(92, 126, 188),
	},
	["Emerald"] = {
		Outline    = Color3.fromRGB(4, 7, 6),
		Inline     = Color3.fromRGB(32, 46, 40),
		Element    = Color3.fromRGB(20, 29, 25),
		Text       = Color3.fromRGB(218, 232, 226),
		TextDim    = Color3.fromRGB(96, 118, 108),
		Background = Color3.fromRGB(13, 19, 16),
		Accent     = Color3.fromRGB(66, 144, 108),
	},
	["Crimson"] = {
		Outline    = Color3.fromRGB(8, 4, 5),
		Inline     = Color3.fromRGB(50, 34, 37),
		Element    = Color3.fromRGB(31, 21, 23),
		Text       = Color3.fromRGB(232, 222, 224),
		TextDim    = Color3.fromRGB(124, 100, 104),
		Background = Color3.fromRGB(20, 14, 15),
		Accent     = Color3.fromRGB(168, 66, 78),
	},
	["Amethyst"] = {
		Outline    = Color3.fromRGB(6, 4, 9),
		Inline     = Color3.fromRGB(44, 36, 56),
		Element    = Color3.fromRGB(27, 22, 35),
		Text       = Color3.fromRGB(226, 220, 236),
		TextDim    = Color3.fromRGB(112, 102, 130),
		Background = Color3.fromRGB(18, 14, 24),
		Accent     = Color3.fromRGB(132, 96, 178),
	},
	["Nordic"] = {
		Outline    = Color3.fromRGB(6, 8, 11),
		Inline     = Color3.fromRGB(42, 50, 62),
		Element    = Color3.fromRGB(27, 32, 40),
		Text       = Color3.fromRGB(218, 226, 234),
		TextDim    = Color3.fromRGB(106, 118, 132),
		Background = Color3.fromRGB(19, 23, 30),
		Accent     = Color3.fromRGB(106, 144, 166),
	},
	["Amber"] = {
		Outline    = Color3.fromRGB(8, 6, 4),
		Inline     = Color3.fromRGB(50, 42, 33),
		Element    = Color3.fromRGB(31, 26, 21),
		Text       = Color3.fromRGB(232, 226, 216),
		TextDim    = Color3.fromRGB(124, 112, 96),
		Background = Color3.fromRGB(20, 17, 13),
		Accent     = Color3.fromRGB(178, 128, 68),
	},
	["Rosewood"] = {
		Outline    = Color3.fromRGB(8, 5, 7),
		Inline     = Color3.fromRGB(48, 36, 42),
		Element    = Color3.fromRGB(30, 22, 27),
		Text       = Color3.fromRGB(230, 220, 226),
		TextDim    = Color3.fromRGB(120, 102, 112),
		Background = Color3.fromRGB(20, 14, 18),
		Accent     = Color3.fromRGB(158, 96, 118),
	},
	["Teal Abyss"] = {
		Outline    = Color3.fromRGB(4, 7, 8),
		Inline     = Color3.fromRGB(32, 46, 50),
		Element    = Color3.fromRGB(20, 29, 32),
		Text       = Color3.fromRGB(218, 230, 232),
		TextDim    = Color3.fromRGB(96, 116, 120),
		Background = Color3.fromRGB(13, 19, 21),
		Accent     = Color3.fromRGB(64, 142, 152),
	},
	["Obsidian"] = {
		Outline    = Color3.fromRGB(3, 3, 4),
		Inline     = Color3.fromRGB(38, 38, 42),
		Element    = Color3.fromRGB(23, 23, 26),
		Text       = Color3.fromRGB(224, 224, 228),
		TextDim    = Color3.fromRGB(102, 102, 108),
		Background = Color3.fromRGB(14, 14, 16),
		Accent     = Color3.fromRGB(140, 142, 150),
	},
	["Moss"] = {
		Outline    = Color3.fromRGB(7, 7, 5),
		Inline     = Color3.fromRGB(46, 45, 38),
		Element    = Color3.fromRGB(29, 28, 24),
		Text       = Color3.fromRGB(226, 224, 214),
		TextDim    = Color3.fromRGB(116, 114, 98),
		Background = Color3.fromRGB(20, 19, 16),
		Accent     = Color3.fromRGB(138, 142, 82),
	},
}

local DEFAULT_CORE_THEME = THEME_PRESETS["Octohook"]

--// Color & Clean Same-Hue Tonal Gradient Helpers
local function shiftValue(c, delta)
	local h, s, v = c:ToHSV()
	if v > 0.85 and delta > 0 then
		return Color3.fromHSV(h, s, math.clamp(v - delta, 0, 1))
	elseif v < 0.06 and delta < 0 then
		return Color3.fromHSV(h, s, math.clamp(v + math.abs(delta), 0, 1))
	end
	return Color3.fromHSV(h, s, math.clamp(v + delta, 0, 1))
end

local function buildPalette(core)
	local bg  = core.Background
	local el  = core.Element
	local inl = core.Inline
	local txt = core.Text
	local dim = core.TextDim
	local acc = core.Accent
	local ah, as, av = acc:ToHSV()
	local isMono = (as < 0.06)

	local gradStart = Color3.fromHSV(ah, isMono and 0 or math.clamp(as * 0.92, 0, 1), math.clamp(av + 0.07, 0.12, 0.98))
	local gradMid   = Color3.fromHSV(ah, isMono and 0 or as, math.clamp(av, 0.08, 0.92))
	local gradEnd   = Color3.fromHSV(ah, isMono and 0 or math.clamp(as + 0.06, 0, 1), math.clamp(av * 0.78, 0.05, 0.76))

	return {
		Outline         = core.Outline,
		Inline          = inl,
		Divider         = inl:Lerp(bg, 0.22),
		SectionBorder   = inl:Lerp(bg, 0.14),
		ControlBorder   = inl,
		Element         = el,
		ControlBg       = el,
		ControlHover    = shiftValue(el, 0.045),
		ToggleOffBg     = shiftValue(el, -0.02),
		ToggleOffEdge   = inl,
		Background      = bg,
		SectionBg       = shiftValue(bg, 0.015),
		Text            = txt,
		TextBright      = txt,
		TextMain        = txt:Lerp(dim, 0.10),
		TextValue       = dim:Lerp(txt, 0.36),
		TextDim         = dim,
		Accent          = acc,
		AccentGradStart = gradStart,
		AccentGradMid   = gradMid,
		AccentGradEnd   = gradEnd,
		FontBold        = FONT_BOLD,
		FontBoldItalic  = FONT_BOLD_ITALIC,
	}
end

local function getSwatchGradientColors(col)
	local h, s, v = col:ToHSV()
	if v < 0.06 then return nil end
	local isMono = (s < 0.05)
	return Color3.fromHSV(h, isMono and 0 or math.clamp(s * 0.94, 0, 1), math.clamp(v + 0.05, 0, 1)),
		Color3.fromHSV(h, s, math.clamp(v, 0, 1)),
		Color3.fromHSV(h, isMono and 0 or math.clamp(s + 0.05, 0, 1), math.clamp(v * 0.80, 0, 1))
end

local function measureTextWidth(text, textSize, fontFace)
	local ok, sz = pcall(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = tostring(text or "")
		params.Font = fontFace
		params.Size = textSize
		params.Width = 1000
		return TextService:GetTextBoundsAsync(params)
	end)
	return (ok and sz) and math.ceil(sz.X) or (#tostring(text or "") * math.ceil(textSize * 0.65))
end

local function stepCriticalSpring(x, v, target, omega, dt)
	local offset = x - target
	local expTerm = math.exp(-omega * dt)
	local temp = (v + omega * offset) * dt
	local newX = target + (offset + temp) * expTerm
	local newV = (v - omega * temp) * expTerm
	return newX, newV
end

local function easeOutCubic(t)
	local u = 1 - math.clamp(t, 0, 1)
	return 1 - u * u * u
end

local function easeOutQuart(t)
	local u = 1 - math.clamp(t, 0, 1)
	return 1 - u * u * u * u
end

local function easeOutSine(t)
	return math.sin(math.clamp(t, 0, 1) * (math.pi * 0.5))
end

local function buildFadedNumberSeq(restStops, fadeT)
	local kps = table.create(#restStops)
	for i, stop in ipairs(restStops) do
		local tr = stop[2] + (1 - stop[2]) * fadeT
		kps[i] = NumberSequenceKeypoint.new(stop[1], math.clamp(tr, 0, 1))
	end
	return NumberSequence.new(kps)
end

--// UI & Utility Helpers
local function create(className, props, parent)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function addCorner(inst, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end

local function addStroke(inst, color, thickness, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, inst)
end

local function addGradient(inst, colors, rotation, transparencies)
	local cks = {}
	local n = #colors
	if n == 1 then
		cks = { ColorSequenceKeypoint.new(0, colors[1]), ColorSequenceKeypoint.new(1, colors[1]) }
	else
		for i, c in ipairs(colors) do
			table.insert(cks, ColorSequenceKeypoint.new((i - 1) / (n - 1), c))
		end
	end
	local g = create("UIGradient", {
		Color = ColorSequence.new(cks),
		Rotation = rotation or 0,
	}, inst)
	if transparencies then
		local tks = {}
		local tn = #transparencies
		if tn == 1 then
			tks = { NumberSequenceKeypoint.new(0, transparencies[1]), NumberSequenceKeypoint.new(1, transparencies[1]) }
		else
			for i, t in ipairs(transparencies) do
				table.insert(tks, NumberSequenceKeypoint.new((i - 1) / (tn - 1), t))
			end
		end
		g.Transparency = NumberSequence.new(tks)
	end
	return g
end

local function setThreeStopGradient(grad, c0, c1, c2)
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c0),
		ColorSequenceKeypoint.new(0.5, c1),
		ColorSequenceKeypoint.new(1, c2),
	})
end

local function applyDoubleBorder(frame, outerColor, inlineColor, radius, inlineTrans)
	local outer = addStroke(frame, outerColor, 1, 0)
	local inlineHolder = create("Frame", {
		Name = "_InlineBorder",
		Size = UDim2.new(1, -2, 1, -2),
		Position = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = frame.ZIndex,
	}, frame)
	if radius and radius > 0 then
		addCorner(inlineHolder, math.max(0, radius - 1))
	end
	local inline = addStroke(inlineHolder, inlineColor, 1, inlineTrans or 0)
	return outer, inline, inlineHolder
end

local ActiveTweens = setmetatable({}, { __mode = "k" })
local function playTween(target, slot, duration, props, style, dir)
	if not target or not target.Parent then return nil end
	local slots = ActiveTweens[target]
	if not slots then
		slots = {}
		ActiveTweens[target] = slots
	end
	local prev = slots[slot]
	if prev then pcall(function() prev:Cancel() end) end
	local tw = TweenService:Create(
		target,
		TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	slots[slot] = tw
	tw:Play()
	return tw
end

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then warn("[UI Callback Error]: " .. tostring(err)) end
end

local function findIndex(list, item)
	for i, v in ipairs(list) do
		if v == item then return i end
	end
	return nil
end

local function getDecimalPlaces(step)
	local s = tostring(step or 1)
	local dot = string.find(s, ".", 1, true)
	if not dot then return 0 end
	return math.min(4, #s - dot)
end

local function roundToStep(value, minVal, step)
	step = (step and step > 0) and step or 1
	local snapped = minVal + math.floor(((value - minVal) / step) + 0.5) * step
	local dec = getDecimalPlaces(step)
	if dec > 0 then
		local mult = 10 ^ dec
		snapped = math.floor(snapped * mult + 0.5) / mult
	end
	if math.abs(snapped) < 1e-9 then snapped = 0 end
	return snapped
end

local function formatNumber(val, step)
	if math.abs(val) < 1e-9 then val = 0 end
	local dec = getDecimalPlaces(step)
	if dec == 0 then
		return string.format("%d", math.floor(val + (val >= 0 and 0.5 or -0.5)))
	end
	return string.format("%." .. dec .. "f", val)
end

local function stripTrailingSuffix(text, suffix)
	local trimmed = (text or ""):match("^%s*(.-)%s*$") or ""
	if suffix and suffix ~= "" and #trimmed >= #suffix then
		if string.lower(trimmed:sub(-#suffix)) == string.lower(suffix) then
			trimmed = trimmed:sub(1, #trimmed - #suffix)
		end
	end
	return trimmed:gsub("%s+", "")
end

local function parseSliderNumber(raw, suffix)
	local cleaned = stripTrailingSuffix(raw, suffix):gsub(",", ".")
	local direct = tonumber(cleaned)
	if direct then return direct end
	local extracted = cleaned:match("[-+]?%d*%.?%d+")
	return extracted and tonumber(extracted) or nil
end

local function colorToHex(c)
	return string.format("#%02X%02X%02X",
		math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
		math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
		math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
	)
end

local function escapeRichText(str)
	return tostring(str or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end

local function formatTitleRichText(title, accent)
	local s = tostring(title or "octohook")
	local prefix, hookWord = string.match(s, "^(.-)([Hh][Oo][Oo][Kk])$")
	if hookWord then
		return escapeRichText(prefix)
			.. string.format('<font color="%s">%s</font>', colorToHex(accent), escapeRichText(hookWord))
	end
	return escapeRichText(s)
end

local function parseHex(str)
	if type(str) ~= "string" then return nil end
	local clean = str:gsub("#", ""):gsub("%s+", "")
	if #clean == 3 then
		clean = clean:sub(1, 1):rep(2) .. clean:sub(2, 2):rep(2) .. clean:sub(3, 3):rep(2)
	end
	if #clean ~= 6 then return nil end
	local r = tonumber(clean:sub(1, 2), 16)
	local g = tonumber(clean:sub(3, 4), 16)
	local b = tonumber(clean:sub(5, 6), 16)
	if not (r and g and b) then return nil end
	return Color3.fromRGB(r, g, b)
end

local function sanitizeConfigName(raw)
	local s = tostring(raw or ""):match("^%s*(.-)%s*$") or ""
	s = s:gsub('[\\/:%*%?"<>|]+', ""):gsub("%s+", "_")
	return s
end

local function clampPopupPos(pos, size, scale, bounds)
	local sw = size.X * scale
	local sh = size.Y * scale
	local pad = 6
	return Vector2.new(
		math.clamp(pos.X, pad, math.max(pad, bounds.X - sw - pad)),
		math.clamp(pos.Y, pad, math.max(pad, bounds.Y - sh - pad))
	)
end

local function shallowCopyArray(src)
	local out = {}
	if type(src) == "table" then
		for i, v in ipairs(src) do out[i] = v end
	end
	return out
end

local KEY_ALIASES = {
	LeftShift = "LS", RightShift = "RS",
	LeftControl = "LC", RightControl = "RC",
	LeftAlt = "LA", RightAlt = "RA",
	LeftSuper = "LWin", RightSuper = "RWin",
	Backspace = "Bk", Return = "Ent",
	CapsLock = "Caps", PageUp = "PgU", PageDown = "PgD",
	Insert = "Ins", Delete = "Del", Space = "Spc",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5",
	Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
	Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]",
	Semicolon = ";", Quote = "'", Comma = ",", Period = ".", Slash = "/",
	BackSlash = "\\", Backquote = "`",
}

local function formatKeyName(key)
	if not key or key == "None" or key == Enum.KeyCode.Unknown then return "-" end
	local name = typeof(key) == "EnumItem" and key.Name or tostring(key)
	return KEY_ALIASES[name] or name
end

local function resolveKeyCode(raw)
	if typeof(raw) == "EnumItem" and raw.EnumType == Enum.KeyCode then
		if raw == Enum.KeyCode.Unknown then return nil end
		return raw
	end
	if type(raw) == "string" and raw ~= "" and raw ~= "None" and raw ~= "-" then
		local ok, kc = pcall(function() return Enum.KeyCode[raw] end)
		if ok and kc and kc ~= Enum.KeyCode.Unknown then return kc end
	end
	return nil
end

local function getRealPingMs()
	local ok, val = pcall(function()
		local net = Stats:FindFirstChild("Network")
		if net then
			local items = net:FindFirstChild("ServerStatsItem")
			if items then
				local dataPing = items:FindFirstChild("Data Ping")
				if dataPing then
					if dataPing.GetValue then
						return math.floor(tonumber(dataPing:GetValue()) or 0)
					end
					if dataPing.GetValueString then
						local s = tostring(dataPing:GetValueString())
						local n = s:match("%d+")
						if n then return tonumber(n) end
					end
				end
			end
		end
		return math.floor((LocalPlayer:GetNetworkPing() or 0) * 1000)
	end)
	return (ok and val) and math.max(0, val) or 0
end

-- Snapshot / Restore Transparency
local function collectFadeTarget(inst, out)
	local entry = { Inst = inst }
	local hasProp = false

	if inst:IsA("GuiObject") then
		if inst.BackgroundTransparency < 0.999 then
			entry.Bg = inst.BackgroundTransparency
			hasProp = true
		end
		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			if inst.TextTransparency < 0.999 then
				entry.Txt = inst.TextTransparency
				hasProp = true
			end
			if inst.TextStrokeTransparency < 0.999 then
				entry.TxtStroke = inst.TextStrokeTransparency
				hasProp = true
			end
		end
		if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
			if inst.ImageTransparency < 0.999 then
				entry.Img = inst.ImageTransparency
				hasProp = true
			end
		end
		if inst:IsA("ScrollingFrame") then
			if inst.ScrollBarImageTransparency < 0.999 then
				entry.Bar = inst.ScrollBarImageTransparency
				hasProp = true
			end
		end
	elseif inst:IsA("UIStroke") then
		if inst.Transparency < 0.999 then
			entry.Stroke = inst.Transparency
			hasProp = true
		end
	elseif inst:IsA("UIGradient") then
		local stops = {}
		local anyOpaque = false
		for _, kp in ipairs(inst.Transparency.Keypoints) do
			if kp.Value < 0.999 then anyOpaque = true end
			table.insert(stops, { kp.Time, kp.Value })
		end
		if anyOpaque then
			entry.GradStops = stops
			hasProp = true
		end
	end

	if hasProp then table.insert(out, entry) end
end

local function captureFadeSnapshot(root)
	local snap = {}
	collectFadeTarget(root, snap)
	local function walk(node)
		for _, child in ipairs(node:GetChildren()) do
			if child:IsA("GuiObject") then
				if child.Visible then
					collectFadeTarget(child, snap)
					walk(child)
				end
			else
				collectFadeTarget(child, snap)
			end
		end
	end
	walk(root)
	return snap
end

local function applyFadeSnapshot(snap, fadeT)
	fadeT = math.clamp(fadeT, 0, 1)
	for _, entry in ipairs(snap) do
		local inst = entry.Inst
		if inst and inst.Parent then
			if entry.Bg ~= nil then inst.BackgroundTransparency = entry.Bg + (1 - entry.Bg) * fadeT end
			if entry.Txt ~= nil then inst.TextTransparency = entry.Txt + (1 - entry.Txt) * fadeT end
			if entry.TxtStroke ~= nil then inst.TextStrokeTransparency = entry.TxtStroke + (1 - entry.TxtStroke) * fadeT end
			if entry.Img ~= nil then inst.ImageTransparency = entry.Img + (1 - entry.Img) * fadeT end
			if entry.Bar ~= nil then inst.ScrollBarImageTransparency = entry.Bar + (1 - entry.Bar) * fadeT end
			if entry.Stroke ~= nil then inst.Transparency = entry.Stroke + (1 - entry.Stroke) * fadeT end
			if entry.GradStops ~= nil then inst.Transparency = buildFadedNumberSeq(entry.GradStops, fadeT) end
		end
	end
end

-- Pure-Frame Vector Icons
local function drawSearchIcon(parent, color)
	local holder = create("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 8, 0.5, -6), BackgroundTransparency = 1, Active = false }, parent)
	local ring = create("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 }, holder)
	addCorner(ring, 99)
	local rs = addStroke(ring, color, 1.3, 0)
	local handle = create("Frame", { Size = UDim2.fromOffset(4, 1.5), Position = UDim2.fromOffset(7, 8), Rotation = 45, BackgroundColor3 = color, BorderSizePixel = 0 }, holder)
	return rs, handle
end

local function drawDownTriangle(parent, color)
	local holder = create("Frame", { Size = UDim2.fromOffset(7, 5), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -12, 0.5, 0), BackgroundTransparency = 1, Active = false }, parent)
	local bars = {}
	local widths = { 7, 5, 3, 1 }
	for row, w in ipairs(widths) do
		local bar = create("Frame", { Size = UDim2.fromOffset(w, 1), Position = UDim2.fromOffset(math.floor((7 - w) / 2), row - 1), BackgroundColor3 = color, BorderSizePixel = 0 }, holder)
		table.insert(bars, bar)
	end
	return holder, bars
end

local function createCheckerboard(parent, imageId, cornerRadius, tilePx, zIndex)
	local img = create("ImageLabel", {
		Name = "_CheckerBg",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(40, 40, 46),
		BorderSizePixel = 0,
		Image = imageId,
		ImageColor3 = Color3.fromRGB(165, 168, 178),
		ImageTransparency = 0.30,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(tilePx or 8, tilePx or 8),
		Active = false,
		ZIndex = zIndex or parent.ZIndex,
	}, parent)
	if cornerRadius and cornerRadius > 0 then addCorner(img, cornerRadius) end
	return img
end

--// Config Persistence Layer (Executor FS with Memory fallback)
local function createConfigStorage(folderName)
	local rootFolder = folderName or "OctohookUI"
	local cfgFolder = rootFolder .. "/configs"

	local hasFS = pcall(function()
		return type(isfolder) == "function"
			and type(makefolder) == "function"
			and type(writefile) == "function"
			and type(readfile) == "function"
			and type(isfile) == "function"
			and type(listfiles) == "function"
			and type(delfile) == "function"
	end)
	local fsReady = false
	if hasFS then
		fsReady = pcall(function()
			if not isfolder(rootFolder) then makefolder(rootFolder) end
			if not isfolder(cfgFolder) then makefolder(cfgFolder) end
		end)
	end

	ENV.__MOTH_UILIB_MEM_CONFIGS__ = ENV.__MOTH_UILIB_MEM_CONFIGS__ or {}
	local mem = ENV.__MOTH_UILIB_MEM_CONFIGS__

	local Storage = { IsFileMode = fsReady }

	function Storage:List()
		local names, seen = {}, {}
		if self.IsFileMode then
			local ok, files = pcall(listfiles, cfgFolder)
			if ok and type(files) == "table" then
				for _, path in ipairs(files) do
					local base = tostring(path):match("[^/\\]+$") or tostring(path)
					local nm = base:match("^(.+)%.json$")
					if nm and nm ~= "" and not seen[nm] then seen[nm] = true; table.insert(names, nm) end
				end
			end
		end
		for nm in pairs(mem) do
			if not seen[nm] then seen[nm] = true; table.insert(names, nm) end
		end
		table.sort(names)
		return names
	end

	function Storage:Save(name, payload)
		local okEnc, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
		if not okEnc then return false, "JSON encode failed" end
		if self.IsFileMode then
			if pcall(writefile, cfgFolder .. "/" .. name .. ".json", encoded) then return true, "Saved (file)" end
		end
		mem[name] = encoded
		return true, "Saved (memory)"
	end

	function Storage:Load(name)
		local raw
		if self.IsFileMode then
			local path = cfgFolder .. "/" .. name .. ".json"
			local okExist, exists = pcall(isfile, path)
			if okExist and exists then
				local okRead, content = pcall(readfile, path)
				if okRead and type(content) == "string" then raw = content end
			end
		end
		if not raw then raw = mem[name] end
		if not raw then return nil, "Config not found" end
		local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if not okDec or type(decoded) ~= "table" then return nil, "Invalid JSON" end
		return decoded
	end

	function Storage:Delete(name)
		local removed = false
		if self.IsFileMode then
			local path = cfgFolder .. "/" .. name .. ".json"
			local okExist, exists = pcall(isfile, path)
			if okExist and exists and pcall(delfile, path) then removed = true end
		end
		if mem[name] ~= nil then mem[name] = nil; removed = true end
		return removed
	end

	return Storage
end

--// Library Core
local Library = {}
Library.__index = Library

function Library:CreateWindow(config)
	config = config or {}

	local CoreTheme = {}
	for k, v in pairs(DEFAULT_CORE_THEME) do CoreTheme[k] = v end
	if type(config.Preset) == "string" and THEME_PRESETS[config.Preset] then
		for k, v in pairs(THEME_PRESETS[config.Preset]) do CoreTheme[k] = v end
	end
	if type(config.Theme) == "table" then
		for k, v in pairs(config.Theme) do
			if CoreTheme[k] ~= nil and typeof(v) == "Color3" then CoreTheme[k] = v end
		end
	end
	if config.Accent and typeof(config.Accent) == "Color3" then CoreTheme.Accent = config.Accent end

	local Theme = buildPalette(CoreTheme)
	local ThemeBindings = {}
	local ThemePickers = {}

	local function bindTheme(fn)
		table.insert(ThemeBindings, fn)
		safeCall(fn, Theme)
	end

	local function refreshAllThemeBindings()
		local fresh = buildPalette(CoreTheme)
		for k, v in pairs(fresh) do Theme[k] = v end
		for _, fn in ipairs(ThemeBindings) do safeCall(fn, Theme) end
	end

	--// Unified Text Size System (Same on Mobile & PC)
	local DefaultTextSize       = math.clamp(math.floor(tonumber(config.TextSize) or 11), 8, 18)
	local CustomTextSizeEnabled = (config.CustomTextSize == true)
	local CustomTextSizeValue   = DefaultTextSize
	local CurrentTextSize       = DefaultTextSize
	local TextElements          = setmetatable({}, { __mode = "k" })
	local TextFitUpdaters       = {}

	local function registerText(inst)
		if inst and (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then
			TextElements[inst] = true
			inst.TextSize = CurrentTextSize
		end
		return inst
	end

	local function registerTextFit(fn)
		if type(fn) == "function" then
			table.insert(TextFitUpdaters, fn)
		end
	end

	local refreshKeybindListUI
	local function applyAllTextSizes()
		local target = CustomTextSizeEnabled and CustomTextSizeValue or DefaultTextSize
		CurrentTextSize = math.clamp(math.floor(target + 0.5), 8, 18)
		for inst in pairs(TextElements) do
			if inst and inst.Parent then
				inst.TextSize = CurrentTextSize
			end
		end
		for _, fn in ipairs(TextFitUpdaters) do
			safeCall(fn)
		end
		if refreshKeybindListUI then
			safeCall(refreshKeybindListUI)
		end
	end

	local TitleText           = config.Title or "octohook"
	local ToggleKey           = resolveKeyCode(config.ToggleKey) or Enum.KeyCode.RightShift
	local BaseWidth           = config.Width or 560
	local BaseHeight          = config.Height or 510
	local CheckerImage        = config.CheckerImage or "rbxassetid://3887014957"
	local DefaultSettingsIcon = config.SettingsIcon or "rbxassetid://6031280882"
	local ConfigStore         = createConfigStorage(config.ConfigFolder or "OctohookUI")
	local BackdropAlpha       = (config.BackdropTransparency ~= nil) and config.BackdropTransparency or 0.44
	local BackdropEnabled     = (config.Backdrop ~= false)
	local WatermarkEnabled    = (config.Watermark ~= false)
	local KeybindListEnabled  = (config.KeybindList ~= false)

	--// Notify Settings Defaults
	local NotifySide          = (config.NotifySide == "Left" or config.NotifySide == "Center" or config.NotifySide == "Right") and config.NotifySide or "Right"
	local NotifyDuration      = math.clamp(tonumber(config.NotifyTime) or 3, 1, 8)
	local MAX_ACTIVE_NOTIFS   = 6

	local Connections = {}
	local function track(conn) table.insert(Connections, conn); return conn end

	local Springs = {}
	local function addSpring(id, stepFn) Springs[id] = stepFn end
	local function removeSpring(id) Springs[id] = nil end

	local frameCount, fpsAccum, currentFps = 0, 0, 60
	track(RunService.RenderStepped:Connect(function(dt)
		frameCount += 1
		fpsAccum += dt
		if fpsAccum >= 0.4 then
			currentFps = math.clamp(math.floor(frameCount / fpsAccum + 0.5), 1, 999)
			frameCount = 0
			fpsAccum = 0
		end
		if next(Springs) == nil then return end
		local clampedDt = math.min(dt, 0.033)
		for id, stepFn in pairs(Springs) do
			if stepFn(clampedDt) then Springs[id] = nil end
		end
	end))

	local Destroyed = false
	local ActiveDrag = nil
	local ActiveScrollLockRef = nil
	local HasUserDraggedWindow = false
	local IsWindowOpen = true
	local ActiveKeybindListener = nil
	local winFadeVal, winFadeSnap = 0, nil
	local ResizeUpdaters = {}

	local KeybindEntries = {}

	local Flags, FlagCounters = {}, {}
	local function registerFlag(preferredFlag, fallbackBase, entry)
		local key = preferredFlag
		if not key or key == "" then
			local count = (FlagCounters[fallbackBase] or 0) + 1
			FlagCounters[fallbackBase] = count
			key = (count == 1) and fallbackBase or (fallbackBase .. "_" .. count)
		end
		Flags[key] = entry
		return key
	end

	local guiParent = getSafeGuiParent()

	--// Full-Screen Dark Backdrop
	local BackdropGui = create("ScreenGui", {
		Name = "Octohook_Backdrop",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 998,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiParent)

	local BackdropFrame = create("Frame", {
		Name = "DarkBackdrop",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = Color3.fromRGB(3, 3, 5),
		BackgroundTransparency = BackdropEnabled and BackdropAlpha or 1,
		BorderSizePixel = 0,
		Active = false,
		Visible = BackdropEnabled and IsWindowOpen,
	}, BackdropGui)

	addGradient(BackdropFrame, { Color3.fromRGB(2, 2, 4), Color3.fromRGB(6, 6, 10), Color3.fromRGB(2, 2, 4) }, 90, { 0, 0.25, 0 })

	local function applyBackdropFade(fadeT)
		if not BackdropEnabled then BackdropFrame.Visible = false; return end
		BackdropFrame.Visible = (fadeT < 0.999)
		BackdropFrame.BackgroundTransparency = BackdropAlpha + (1 - BackdropAlpha) * math.clamp(fadeT, 0, 1)
	end

	local ScreenGui = create("ScreenGui", {
		Name = "Octohook_UILib",
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiParent)

	local function getBounds()
		if ScreenGui.AbsoluteSize.X > 0 and ScreenGui.AbsoluteSize.Y > 0 then return ScreenGui.AbsoluteSize end
		local cam = Workspace.CurrentCamera
		if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then return cam.ViewportSize end
		return Vector2.new(1280, 720)
	end

	local MainScale  = create("UIScale", { Scale = 1 })
	local PopupScale = create("UIScale", { Scale = 1 })
	local DropScale  = create("UIScale", { Scale = 1 })
	local FloatScale = create("UIScale", { Scale = 1 })
	local HudScale   = create("UIScale", { Scale = 1 })
	local KbScale    = create("UIScale", { Scale = 1 })

	local function computeScale()
		local b = getBounds()
		return math.clamp(math.min((b.X * 0.94) / BaseWidth, (b.Y * 0.92) / BaseHeight), 0.50, 1.0)
	end

	local CurrentScale   = computeScale()
	local FloatBaseScale = math.clamp(CurrentScale * 1.15, 0.78, 1.0)
	local HudBaseScale   = math.clamp(CurrentScale * 1.05, 0.74, 1.0)
	MainScale.Scale  = CurrentScale
	PopupScale.Scale = CurrentScale
	DropScale.Scale  = CurrentScale
	FloatScale.Scale = FloatBaseScale
	HudScale.Scale   = HudBaseScale
	KbScale.Scale    = HudBaseScale

	--// ============================================================
	--//  Smooth Spring-Driven Notification System (Anti-Stutter)
	--//  - Single RenderStepped loop drives all active toasts
	--//  - No UIListLayout thrashing, smooth X/Y glide + alpha fade
	--//  - Auto-evicts oldest toast when exceeding MAX_ACTIVE_NOTIFS
	--// ============================================================
	local NotifyLayer = create("Frame", {
		Name = "NotifyLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = 130,
	}, ScreenGui)

	local ActiveNotifs = {}

	local function getNotifThemeColors()
		return Theme.Background, Theme.Outline, Theme.Inline, Theme.TextBright, Theme.TextDim, Theme.AccentGradEnd, Theme.AccentGradMid, Theme.AccentGradStart
	end

	bindTheme(function(T)
		for _, n in ipairs(ActiveNotifs) do
			if n.Frame and n.Frame.Parent then
				n.Frame.BackgroundColor3 = T.Background
				n.Outer.Color = T.Outline
				n.Inline.Color = T.Inline
				n.TitleLbl.TextColor3 = T.TextBright
				n.BodyLbl.TextColor3 = T.TextDim
				setThreeStopGradient(n.TopGrad, T.AccentGradEnd, T.AccentGradMid, T.AccentGradStart)
				setThreeStopGradient(n.ProgGrad, T.AccentGradEnd, T.AccentGradMid, T.AccentGradStart)
			end
		end
	end)

	local function getNotifTargets(n, stackIdx, bounds, scale)
		local scaledW = n.W * scale
		local scaledH = n.H * scale
		local pad = 12
		local gap = 6 * scale
		local side = NotifySide

		local restX, outX, targetY
		if side == "Left" then
			restX = pad
			outX = -scaledW - 24
			targetY = bounds.Y - pad - scaledH - (stackIdx - 1) * (scaledH + gap)
		elseif side == "Center" then
			restX = (bounds.X - scaledW) * 0.5
			outX = restX
			targetY = pad + (stackIdx - 1) * (scaledH + gap)
		else -- Right
			restX = bounds.X - pad - scaledW
			outX = bounds.X + 24
			targetY = bounds.Y - pad - scaledH - (stackIdx - 1) * (scaledH + gap)
		end
		return restX, outX, targetY
	end

	local function applyNotifAlpha(n, vis)
		local fade = 1 - math.clamp(vis, 0, 1)
		n.Frame.BackgroundTransparency = 0.04 + 0.96 * fade
		n.Outer.Transparency = fade
		n.Inline.Transparency = fade
		n.TopBar.BackgroundTransparency = fade
		n.ProgBg.BackgroundTransparency = 0.35 + 0.65 * fade
		n.ProgFill.BackgroundTransparency = fade
		n.TitleLbl.TextTransparency = fade
		n.BodyLbl.TextTransparency = fade
	end

	local function notifySpringStep(dt)
		if #ActiveNotifs == 0 then return true end
		local b = getBounds()
		local scale = math.clamp(CurrentScale * 1.02, 0.72, 1.0)
		local posLerp = 1 - math.exp(-15 * dt)
		local slideInLerp = 1 - math.exp(-14 * dt)
		local slideOutLerp = 1 - math.exp(-12 * dt)
		local alphaInLerp = 1 - math.exp(-16 * dt)
		local alphaOutLerp = 1 - math.exp(-14 * dt)

		-- Assign stacking slots only for non-exiting notifications
		local stackIdx = 0
		for i = #ActiveNotifs, 1, -1 do
			local n = ActiveNotifs[i]
			if not n.Exiting then
				stackIdx += 1
				n.Slot = stackIdx
			end
		end

		local i = 1
		while i <= #ActiveNotifs do
			local n = ActiveNotifs[i]
			if not n.Frame or not n.Frame.Parent then
				table.remove(ActiveNotifs, i)
			else
				if math.abs(n.ScaleInst.Scale - scale) > 0.001 then
					n.ScaleInst.Scale = scale
				end

				local restX, outX, targetY = getNotifTargets(n, n.Slot or 1, b, scale)
				local sideChanged = (n.LastSide ~= NotifySide)
				if sideChanged then
					n.LastSide = NotifySide
				end

				if not n.Exiting then
					n.Elapsed += dt
					local prog = 1 - math.clamp(n.Elapsed / n.Duration, 0, 1)
					n.ProgFill.Size = UDim2.fromScale(prog, 1)

					if n.Elapsed >= n.Duration then
						n.Exiting = true
						n.ExitSide = NotifySide
					end
				end

				local done = false
				if n.Exiting then
					local exitSide = n.ExitSide or NotifySide
					local exitY = targetY
					local exitX = outX
					if exitSide == "Center" then
						exitX = restX
						exitY = -((n.H * scale) + 22)
					end
					n.CurX += (exitX - n.CurX) * slideOutLerp
					n.CurY += (exitY - n.CurY) * posLerp
					n.Alpha += (0 - n.Alpha) * alphaOutLerp

					if n.Alpha <= 0.02 or (exitSide ~= "Center" and math.abs(exitX - n.CurX) < 1.5) or (exitSide == "Center" and math.abs(exitY - n.CurY) < 1.5) then
						done = true
					end
				else
					n.CurX += (restX - n.CurX) * (sideChanged and (1 - math.exp(-10 * dt)) or slideInLerp)
					n.CurY += (targetY - n.CurY) * posLerp
					n.Alpha += (1 - n.Alpha) * alphaInLerp
				end

				if done then
					n.Frame:Destroy()
					table.remove(ActiveNotifs, i)
				else
					n.Frame.Position = UDim2.fromOffset(math.round(n.CurX), math.round(n.CurY))
					applyNotifAlpha(n, n.Alpha)
					i += 1
				end
			end
		end

		return (#ActiveNotifs == 0)
	end

	local function pushNotification(nCfg)
		if Destroyed then return nil end
		nCfg = nCfg or {}
		local title = tostring(nCfg.Title or TitleText)
		local body = tostring(nCfg.Content or nCfg.Description or nCfg.Text or "")
		local duration = math.clamp(tonumber(nCfg.Duration) or NotifyDuration, 1, 8)
		local side = (nCfg.Side == "Left" or nCfg.Side == "Center" or nCfg.Side == "Right") and nCfg.Side or NotifySide

		-- Evict oldest non-exiting toast smoothly when spamming past cap
		local living = 0
		for _, item in ipairs(ActiveNotifs) do
			if not item.Exiting then living += 1 end
		end
		if living >= MAX_ACTIVE_NOTIFS then
			for _, item in ipairs(ActiveNotifs) do
				if not item.Exiting then
					item.Exiting = true
					item.ExitSide = NotifySide
					living -= 1
					if living < MAX_ACTIVE_NOTIFS then break end
				end
			end
		end

		local textSz = CurrentTextSize
		local titleW = measureTextWidth(title, textSz, Theme.FontBold)
		local bodyW = (body ~= "") and measureTextWidth(body, textSz, Theme.FontBold) or 0
		local toastW = math.clamp(math.max(titleW, bodyW) + 24, 175, 290)
		local hasBody = (body ~= "")
		local toastH = hasBody and math.max(40, textSz * 2 + 18) or math.max(28, textSz + 16)

		local bgC, outC, inlC, txtC, dimC, gEnd, gMid, gStart = getNotifThemeColors()

		local frame = create("Frame", {
			Name = "Toast",
			Size = UDim2.fromOffset(toastW, toastH),
			BackgroundColor3 = bgC,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 131,
		}, NotifyLayer)
		local nScale = create("UIScale", { Scale = math.clamp(CurrentScale * 1.02, 0.72, 1.0) }, frame)
		addCorner(frame, 2)
		local outer, inline = applyDoubleBorder(frame, outC, inlC, 2, 1)
		outer.Transparency = 1

		local topBar = create("Frame", {
			Size = UDim2.new(1, -2, 0, 2),
			Position = UDim2.fromOffset(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 132,
		}, frame)
		addCorner(topBar, 1)
		local topGrad = addGradient(topBar, { gEnd, gMid, gStart }, 0)

		local titleLbl = create("TextLabel", {
			Size = UDim2.new(1, -16, 0, textSz + 3),
			Position = UDim2.fromOffset(8, hasBody and 6 or math.floor((toastH - (textSz + 3)) * 0.5)),
			BackgroundTransparency = 1,
			Text = title,
			TextColor3 = txtC,
			TextTransparency = 1,
			FontFace = Theme.FontBold,
			TextSize = textSz,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 132,
		}, frame)

		local bodyLbl = create("TextLabel", {
			Size = UDim2.new(1, -16, 0, textSz + 4),
			Position = UDim2.fromOffset(8, 6 + textSz + 4),
			BackgroundTransparency = 1,
			Text = body,
			TextColor3 = dimC,
			TextTransparency = 1,
			FontFace = Theme.FontBold,
			TextSize = textSz,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Visible = hasBody,
			ZIndex = 132,
		}, frame)

		local progBg = create("Frame", {
			Size = UDim2.new(1, -2, 0, 2),
			Position = UDim2.new(0, 1, 1, -3),
			BackgroundColor3 = inlC,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 132,
		}, frame)
		local progFill = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 133,
		}, progBg)
		local progGrad = addGradient(progFill, { gEnd, gMid, gStart }, 0)

		local b = getBounds()
		local sc = nScale.Scale
		local scaledW = toastW * sc
		local scaledH = toastH * sc
		local pad = 12
		local startX, startY
		if side == "Left" then
			startX = -scaledW - 24
			startY = b.Y - pad - scaledH
		elseif side == "Center" then
			startX = (b.X - scaledW) * 0.5
			startY = -scaledH - 22
		else
			startX = b.X + 24
			startY = b.Y - pad - scaledH
		end

		frame.Position = UDim2.fromOffset(math.round(startX), math.round(startY))

		local entry = {
			Frame = frame,
			ScaleInst = nScale,
			Outer = outer,
			Inline = inline,
			TopBar = topBar,
			TopGrad = topGrad,
			ProgBg = progBg,
			ProgFill = progFill,
			ProgGrad = progGrad,
			TitleLbl = titleLbl,
			BodyLbl = bodyLbl,
			W = toastW,
			H = toastH,
			CurX = startX,
			CurY = startY,
			Alpha = 0,
			Elapsed = 0,
			Duration = duration,
			Exiting = false,
			ExitSide = side,
			LastSide = side,
			Slot = 1,
		}

		table.insert(ActiveNotifs, entry)
		addSpring("NotifyLoop", notifySpringStep)
		return entry
	end

	local function setScrollLocked(locked)
		if ActiveScrollLockRef and ActiveScrollLockRef.Parent then ActiveScrollLockRef.ScrollingEnabled = not locked end
	end

	local function cancelActiveDrag()
		if ActiveDrag then
			local drag = ActiveDrag
			ActiveDrag = nil
			if drag.LockScroll then setScrollLocked(false) end
			if drag.OnEnd then safeCall(drag.OnEnd) end
		end
	end

	local function startDrag(input, onMove, onEnd, lockScroll)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return false end
		if ActiveDrag then return false end
		ActiveDrag = { Input = input, OnMove = onMove, OnEnd = onEnd, LockScroll = lockScroll == true }
		if lockScroll then setScrollLocked(true) end
		if onMove then safeCall(onMove, input.Position) end
		return true
	end

	track(UserInputService.InputChanged:Connect(function(input)
		if not ActiveDrag then return end
		local match = (input == ActiveDrag.Input) or (ActiveDrag.Input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		if match and ActiveDrag.OnMove then safeCall(ActiveDrag.OnMove, input.Position) end
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if not ActiveDrag then return end
		local match = (input == ActiveDrag.Input) or (ActiveDrag.Input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
		if match then cancelActiveDrag() end
	end))

	track(UserInputService.WindowFocusReleased:Connect(function() cancelActiveDrag() end))

	local Window = { Tabs = {}, ActiveTab = nil, _openPicker = nil, _openDropdown = nil, _openSubSettings = nil }

	function Window:Notify(nCfg)
		return pushNotification(nCfg)
	end
	function Window:SetNotifySide(side)
		if side == "Left" or side == "Right" or side == "Center" then
			NotifySide = side
			if #ActiveNotifs > 0 then
				addSpring("NotifyLoop", notifySpringStep)
			end
		end
	end
	function Window:SetNotifyDuration(sec)
		local n = tonumber(sec)
		if n then
			NotifyDuration = math.clamp(n, 1, 8)
		end
	end

	local function makeDraggableHUD(frame, onTap)
		track(frame.InputBegan:Connect(function(input)
			if ActiveDrag then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local startPos = input.Position
			local b = getBounds()
			local baseX = frame.Position.X.Scale * b.X + frame.Position.X.Offset
			local baseY = frame.Position.Y.Scale * b.Y + frame.Position.Y.Offset
			local moved = false
			startDrag(input, function(currPos)
				local d = currPos - startPos
				if d.Magnitude >= 6 then moved = true end
				if moved then
					local fw, fh, ap = frame.AbsoluteSize.X, frame.AbsoluteSize.Y, frame.AnchorPoint
					local minX = fw * ap.X + 4
					local maxX = math.max(minX, b.X - fw * (1 - ap.X) - 4)
					local minY = fh * ap.Y + 4
					local maxY = math.max(minY, b.Y - fh * (1 - ap.Y) - 4)
					frame.Position = UDim2.fromOffset(math.clamp(baseX + d.X, minX, maxX), math.clamp(baseY + d.Y, minY, maxY))
				end
			end, function()
				if not moved and onTap then safeCall(onTap) end
			end, false)
		end))
	end

	--// Live Watermark (Crisp 2px Corner)
	local WatermarkFrame = create("Frame", {
		Name = "Watermark",
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Active = true,
		Visible = WatermarkEnabled,
		ZIndex = 22,
	}, ScreenGui)
	HudScale.Parent = WatermarkFrame
	addCorner(WatermarkFrame, 2)
	local wmOuter, wmInline = applyDoubleBorder(WatermarkFrame, Theme.Outline, Theme.Inline, 2)

	local wmTopBar = create("Frame", {
		Name = "_AccentLine",
		Size = UDim2.new(1, -2, 0, 2),
		Position = UDim2.fromOffset(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 23,
	}, WatermarkFrame)
	addCorner(wmTopBar, 1)
	local wmGrad = addGradient(wmTopBar, { Theme.AccentGradEnd, Theme.AccentGradMid, Theme.AccentGradStart }, 0)

	local wmLabel = registerText(create("TextLabel", {
		Name = "WatermarkText",
		Size = UDim2.new(0, 0, 1, -2),
		Position = UDim2.fromOffset(0, 2),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		RichText = true,
		Text = "",
		TextColor3 = Theme.TextBright,
		FontFace = Theme.FontBold,
		TextSize = CurrentTextSize,
		ZIndex = 23,
	}, WatermarkFrame))
	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, wmLabel)

	local playerDisplay = (LocalPlayer and LocalPlayer.DisplayName ~= "" and LocalPlayer.DisplayName) or (LocalPlayer and LocalPlayer.Name) or "Player"
	local function updateWatermarkText()
		local ping = getRealPingMs()
		local sep = string.format(' <font color="%s">|</font> ', colorToHex(Theme.TextDim))
		wmLabel.Text = formatTitleRichText(TitleText, Theme.Accent)
			.. sep .. escapeRichText(playerDisplay)
			.. sep .. tostring(currentFps) .. " fps"
			.. sep .. tostring(ping) .. " ms"
	end

	bindTheme(function(T)
		WatermarkFrame.BackgroundColor3 = T.Background
		wmOuter.Color = T.Outline
		wmInline.Color = T.Inline
		setThreeStopGradient(wmGrad, T.AccentGradEnd, T.AccentGradMid, T.AccentGradStart)
		wmLabel.TextColor3 = T.TextBright
		updateWatermarkText()
	end)
	makeDraggableHUD(WatermarkFrame)

	task.spawn(function()
		while not Destroyed do
			if WatermarkEnabled and WatermarkFrame.Parent then updateWatermarkText() end
			task.wait(0.5)
		end
	end)

	--// Floating Keybind List (Crisp 2px Corner)
	local KeybindListFrame = create("Frame", {
		Name = "KeybindList",
		Size = UDim2.fromOffset(162, 24),
		Position = UDim2.fromOffset(12, 48),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Active = true,
		Visible = KeybindListEnabled,
		ZIndex = 21,
	}, ScreenGui)
	KbScale.Parent = KeybindListFrame
	addCorner(KeybindListFrame, 2)
	local kbOuter, kbInline = applyDoubleBorder(KeybindListFrame, Theme.Outline, Theme.Inline, 2)

	local kbTopBar = create("Frame", {
		Size = UDim2.new(1, -2, 0, 2),
		Position = UDim2.fromOffset(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 22,
	}, KeybindListFrame)
	addCorner(kbTopBar, 1)
	local kbGrad = addGradient(kbTopBar, { Theme.AccentGradEnd, Theme.AccentGradMid, Theme.AccentGradStart }, 0)

	local kbTitle = registerText(create("TextLabel", {
		Size = UDim2.new(1, -14, 0, 20),
		Position = UDim2.fromOffset(7, 3),
		BackgroundTransparency = 1,
		Text = "Keybinds",
		TextColor3 = Theme.TextBright,
		FontFace = Theme.FontBold,
		TextSize = CurrentTextSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 22,
	}, KeybindListFrame))

	local kbDivider = create("Frame", {
		Size = UDim2.new(1, -10, 0, 1),
		Position = UDim2.fromOffset(5, 23),
		BackgroundColor3 = Theme.Divider,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 22,
	}, KeybindListFrame)

	local kbBody = create("Frame", {
		Name = "ListBody",
		Size = UDim2.new(1, -12, 0, 0),
		Position = UDim2.fromOffset(6, 27),
		BackgroundTransparency = 1,
		ZIndex = 22,
	}, KeybindListFrame)
	create("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, kbBody)

	bindTheme(function(T)
		KeybindListFrame.BackgroundColor3 = T.Background
		kbOuter.Color = T.Outline
		kbInline.Color = T.Inline
		setThreeStopGradient(kbGrad, T.AccentGradEnd, T.AccentGradMid, T.AccentGradStart)
		kbTitle.TextColor3 = T.TextBright
		kbDivider.BackgroundColor3 = T.Divider
		if refreshKeybindListUI then refreshKeybindListUI() end
	end)
	makeDraggableHUD(KeybindListFrame)

	refreshKeybindListUI = function()
		for _, child in ipairs(kbBody:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		if not KeybindListEnabled then KeybindListFrame.Visible = false; return end
		local shown = 0
		local rowH = math.max(14, CurrentTextSize + 4)
		for _, info in ipairs(KeybindEntries) do
			local key = info.GetKey()
			if key ~= nil then
				local active = info.IsActive and info.IsActive() or false
				local keyStr = "[" .. formatKeyName(key) .. "]"
				local keyW = measureTextWidth(keyStr, CurrentTextSize, Theme.FontBold) + 4
				shown += 1
				local row = create("Frame", { Size = UDim2.new(1, 0, 0, rowH), BackgroundTransparency = 1, LayoutOrder = shown, ZIndex = 22 }, kbBody)
				create("TextLabel", {
					Size = UDim2.new(1, -(keyW + 4), 1, 0),
					BackgroundTransparency = 1,
					Text = info.Name,
					TextColor3 = active and Theme.TextBright or Theme.TextDim,
					FontFace = Theme.FontBold,
					TextSize = CurrentTextSize,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 22,
				}, row)
				create("TextLabel", {
					Size = UDim2.fromOffset(keyW, rowH),
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					BackgroundTransparency = 1,
					Text = keyStr,
					TextColor3 = active and Theme.Accent or Theme.TextDim,
					FontFace = Theme.FontBold,
					TextSize = CurrentTextSize,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 22,
				}, row)
			end
		end
		if shown == 0 then
			kbDivider.Visible = false
			kbBody.Size = UDim2.new(1, -12, 0, 0)
			KeybindListFrame.Size = UDim2.fromOffset(162, 24)
			KeybindListFrame.Visible = false
		else
			kbDivider.Visible = true
			local bh = shown * rowH + math.max(0, shown - 1) * 3
			kbBody.Size = UDim2.new(1, -12, 0, bh)
			KeybindListFrame.Size = UDim2.fromOffset(162, 32 + bh)
			KeybindListFrame.Visible = true
		end
	end

	--// Floating Mobile Toggle Button (No press animation)
	local FloatBtn = registerText(create("TextButton", {
		Name = "FloatingMenuBtn",
		Size = UDim2.fromOffset(74, 27),
		Position = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		RichText = true,
		Text = formatTitleRichText(TitleText, Theme.Accent),
		TextColor3 = Theme.TextBright,
		FontFace = Theme.FontBold,
		TextSize = CurrentTextSize,
		ZIndex = 24,
	}, ScreenGui))
	FloatScale.Parent = FloatBtn
	addCorner(FloatBtn, 6)
	local floatStroke = addStroke(FloatBtn, Theme.Inline, 1, 0.25)
	bindTheme(function(T)
		FloatBtn.BackgroundColor3 = T.Background
		FloatBtn.TextColor3 = T.TextBright
		FloatBtn.Text = formatTitleRichText(TitleText, T.Accent)
		floatStroke.Color = T.Inline
	end)

	local function clampFloatBtn()
		local b = getBounds()
		local fw, fh = FloatBtn.Size.X.Offset * FloatBaseScale, FloatBtn.Size.Y.Offset * FloatBaseScale
		FloatBtn.Position = UDim2.fromOffset(
			math.clamp(FloatBtn.Position.X.Offset, 4, math.max(4, b.X - fw - 4)),
			math.clamp(FloatBtn.Position.Y.Offset, 4, math.max(4, b.Y - fh - 4))
		)
	end

	--// MainFrame
	local MainFrame = create("Frame", {
		Name = "MainFrame",
		Size = UDim2.fromOffset(BaseWidth, BaseHeight),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 10,
	}, ScreenGui)
	MainScale.Parent = MainFrame
	addCorner(MainFrame, 4)
	local mainOuterStroke, mainInlineStroke = applyDoubleBorder(MainFrame, Theme.Outline, Theme.Inline, 4)
	bindTheme(function(T)
		MainFrame.BackgroundColor3 = T.Background
		mainOuterStroke.Color = T.Outline
		mainInlineStroke.Color = T.Inline
	end)

	--// ROW 1: Header Bar
	local HeaderBar = create("Frame", { Name = "HeaderBar", Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 4), BackgroundTransparency = 1, Active = true, ZIndex = 12 }, MainFrame)
	local TitleLabel = registerText(create("TextLabel", {
		Name = "WindowTitle",
		Size = UDim2.fromOffset(195, 30),
		BackgroundTransparency = 1,
		RichText = true,
		Text = formatTitleRichText(TitleText, Theme.Accent),
		TextColor3 = Theme.TextBright,
		FontFace = Theme.FontBoldItalic,
		TextSize = CurrentTextSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Active = true,
	}, HeaderBar))
	bindTheme(function(T)
		TitleLabel.TextColor3 = T.TextBright
		TitleLabel.Text = formatTitleRichText(TitleText, T.Accent)
	end)

	local TabScroll = create("ScrollingFrame", {
		Name = "MainTabs",
		Size = UDim2.new(1, -198, 1, 0),
		Position = UDim2.fromOffset(198, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.fromOffset(0, 0),
		Active = true,
	}, HeaderBar)

	local TabLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, TabScroll)

	local function bindSmartRightAlign(scrollFrame, listLayout)
		local function update()
			if scrollFrame.AbsoluteSize.X <= 0 then return end
			local s = math.max(0.01, MainScale.Scale)
			local contentW = listLayout.AbsoluteContentSize.X / s
			local viewW = scrollFrame.AbsoluteSize.X / s
			if contentW <= viewW then
				listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				scrollFrame.CanvasSize = UDim2.fromOffset(math.ceil(viewW), 0)
			else
				listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
				scrollFrame.CanvasSize = UDim2.fromOffset(math.ceil(contentW + 10), 0)
			end
		end
		track(listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update))
		track(scrollFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(update))
		table.insert(ResizeUpdaters, update)
		registerTextFit(update)
		task.defer(update)
	end
	bindSmartRightAlign(TabScroll, TabLayout)

	--// ROW 2: Search Bar
	local SearchBarRow = create("Frame", { Name = "SearchRow", Size = UDim2.new(1, -24, 0, 26), Position = UDim2.fromOffset(12, 34), BackgroundTransparency = 1, ZIndex = 12 }, MainFrame)
	local SearchFrame = create("Frame", { Name = "SearchBox", Size = UDim2.new(0.57, 0, 0, 24), BackgroundColor3 = Theme.Element, BorderSizePixel = 0 }, SearchBarRow)
	addCorner(SearchFrame, 3)
	local searchStroke = addStroke(SearchFrame, Theme.ControlBorder, 1, 0)
	local searchRingStroke, searchHandle = drawSearchIcon(SearchFrame, Theme.TextDim)

	local SearchInput = registerText(create("TextBox", {
		Name = "SearchInput",
		Size = UDim2.new(1, -44, 1, 0),
		Position = UDim2.fromOffset(26, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search in this tab",
		PlaceholderColor3 = Theme.TextDim,
		TextColor3 = Theme.TextMain,
		FontFace = Theme.FontBold,
		TextSize = CurrentTextSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	}, SearchFrame))

	local ClearSearchBtn = registerText(create("TextButton", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(1, -20, 0.5, -9),
		BackgroundTransparency = 1,
		Text = "×",
		TextColor3 = Theme.TextDim,
		FontFace = Theme.FontBold,
		TextSize = CurrentTextSize,
		Visible = false,
	}, SearchFrame))

	bindTheme(function(T)
		SearchFrame.BackgroundColor3 = T.Element
		searchStroke.Color = SearchInput:IsFocused() and T.Accent or T.ControlBorder
		searchRingStroke.Color = T.TextDim
		searchHandle.BackgroundColor3 = T.TextDim
		SearchInput.PlaceholderColor3 = T.TextDim
		SearchInput.TextColor3 = T.TextMain
		ClearSearchBtn.TextColor3 = T.TextDim
	end)
	track(SearchInput.Focused:Connect(function() playTween(searchStroke, "color", 0.16, { Color = Theme.Accent }) end))
	track(SearchInput.FocusLost:Connect(function() playTween(searchStroke, "color", 0.18, { Color = Theme.ControlBorder }) end))

	local Div1 = create("Frame", { Size = UDim2.new(1, -2, 0, 1), Position = UDim2.fromOffset(1, 67), BackgroundColor3 = Theme.Divider, BorderSizePixel = 0, ZIndex = 12 }, MainFrame)

	--// ROW 3: Breadcrumb & SubTabs
	local SubHeader = create("Frame", { Name = "SubHeader", Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 68), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 12 }, MainFrame)
	local BreadcrumbLabel = registerText(create("TextLabel", { Size = UDim2.fromOffset(220, 30), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextBright, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, SubHeader))
	local SubTabHolder = create("Frame", { Size = UDim2.new(1, -225, 1, 0), Position = UDim2.fromOffset(225, 0), BackgroundTransparency = 1 }, SubHeader)
	local Div2 = create("Frame", { Size = UDim2.new(1, -2, 0, 1), Position = UDim2.fromOffset(1, 98), BackgroundColor3 = Theme.Divider, BorderSizePixel = 0, ZIndex = 12 }, MainFrame)

	bindTheme(function(T)
		Div1.BackgroundColor3 = T.Divider
		Div2.BackgroundColor3 = T.Divider
		BreadcrumbLabel.TextColor3 = T.TextBright
	end)

	--// Body Area
	local PAGE_WIDTH = BaseWidth - 4
	local BodyArea = create("Frame", { Name = "BodyArea", Size = UDim2.new(1, -4, 1, -101), Position = UDim2.fromOffset(2, 99), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 11 }, MainFrame)
	local EmptySearchLabel = registerText(create("TextLabel", { Size = UDim2.new(1, -20, 0, 32), Position = UDim2.new(0, 10, 0.5, -16), BackgroundTransparency = 1, Text = "No matching options", TextColor3 = Theme.TextDim, FontFace = Theme.FontBold, TextSize = CurrentTextSize, Visible = false, ZIndex = 15 }, BodyArea))
	bindTheme(function(T) EmptySearchLabel.TextColor3 = T.TextDim end)

	--// Horizontal Page Carousel
	local ActivePageSlides = {}
	local skipFirstSlideStep = false
	local breadX, breadV, breadAlpha = 0, 0, 0

	local function flushPageSlides()
		removeSpring("PageSlide")
		removeSpring("BreadcrumbSlide")
		skipFirstSlideStep = false
		for scroll in pairs(ActivePageSlides) do
			if scroll and scroll.Parent then scroll.Position = UDim2.fromOffset(0, 0) end
		end
		table.clear(ActivePageSlides)
		breadX, breadV, breadAlpha = 0, 0, 0
		BreadcrumbLabel.Position = UDim2.fromOffset(0, 0)
		BreadcrumbLabel.TextTransparency = 0
		for _, t in ipairs(Window.Tabs) do
			local isTabActive = (t == Window.ActiveTab)
			for _, sub in ipairs(t.SubTabs) do
				local isPageActive = isTabActive and (sub == t.ActiveSubTab)
				sub.Scroll.Visible = isPageActive
				sub.Scroll.Position = UDim2.fromOffset(0, 0)
				if isPageActive then ActiveScrollLockRef = sub.Scroll end
			end
		end
	end

	local function startBreadcrumbSlide(dir)
		breadX, breadV, breadAlpha = dir * 12, 0, 0.60
		BreadcrumbLabel.Position = UDim2.fromOffset(math.round(breadX), 0)
		BreadcrumbLabel.TextTransparency = breadAlpha
		addSpring("BreadcrumbSlide", function(dt)
			breadX, breadV = stepCriticalSpring(breadX, breadV, 0, 22, dt)
			breadAlpha = math.max(0, breadAlpha - dt * 3.8)
			local done = math.abs(breadX) < 0.2 and math.abs(breadV) < 1 and breadAlpha <= 0.005
			if done then breadX, breadV, breadAlpha = 0, 0, 0 end
			BreadcrumbLabel.Position = UDim2.fromOffset(math.round(breadX), 0)
			BreadcrumbLabel.TextTransparency = breadAlpha
			return done
		end)
	end

	local function startPageSlide(oldScroll, newScroll, dir)
		if not newScroll then return end
		if not oldScroll or oldScroll == newScroll or dir == 0 then flushPageSlides(); return end
		local wasIdle = (next(ActivePageSlides) == nil)
		for s in pairs(ActivePageSlides) do
			if s ~= oldScroll and s ~= newScroll then
				if s and s.Parent then s.Visible = false; s.Position = UDim2.fromOffset(0, 0) end
				ActivePageSlides[s] = nil
			end
		end
		local oldState = ActivePageSlides[oldScroll]
		oldScroll.Visible = true
		oldScroll.Position = UDim2.fromOffset(math.round((oldState and oldState.curr or 0) * PAGE_WIDTH), 0)
		ActivePageSlides[oldScroll] = { curr = oldState and oldState.curr or 0, vel = oldState and oldState.vel or 0, target = -dir, hideOnDone = true }

		local newState = ActivePageSlides[newScroll]
		newScroll.Visible = true
		newScroll.Position = UDim2.fromOffset(math.round((newState and newState.curr or dir) * PAGE_WIDTH), 0)
		ActivePageSlides[newScroll] = { curr = newState and newState.curr or dir, vel = newState and newState.vel or 0, target = 0, hideOnDone = false }

		ActiveScrollLockRef = newScroll
		if wasIdle then skipFirstSlideStep = true end

		addSpring("PageSlide", function(dt)
			if skipFirstSlideStep then skipFirstSlideStep = false; return false end
			for scroll, st in pairs(ActivePageSlides) do
				if not scroll or not scroll.Parent then
					ActivePageSlides[scroll] = nil
				else
					st.curr, st.vel = stepCriticalSpring(st.curr, st.vel, st.target, 21, dt)
					local done = math.abs(st.target - st.curr) < 0.0018 and math.abs(st.vel) < 0.02
					if done then
						st.curr, st.vel = st.target, 0
						if st.hideOnDone then scroll.Visible = false end
						scroll.Position = UDim2.fromOffset(0, 0)
						ActivePageSlides[scroll] = nil
					else
						scroll.Position = UDim2.fromOffset(math.round(st.curr * PAGE_WIDTH), 0)
					end
				end
			end
			return next(ActivePageSlides) == nil
		end)
		startBreadcrumbSlide(dir)
	end

	--// Global Click Catcher
	local OverlayCatcher = create("TextButton", {
		Name = "OverlayCatcher",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 90,
	}, ScreenGui)

	--// ColorPicker Popup (ZIndex 115+)
	local POPUP_SIZE = Vector2.new(212, 207)
	local ColorPopup = create("Frame", {
		Name = "ColorPickerPopup",
		Size = UDim2.fromOffset(POPUP_SIZE.X, POPUP_SIZE.Y),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 115,
	}, ScreenGui)
	PopupScale.Parent = ColorPopup
	addCorner(ColorPopup, 4)
	local colorOuterStroke, colorInlineStroke = applyDoubleBorder(ColorPopup, Theme.Outline, Theme.Inline, 4, 1)
	colorOuterStroke.Transparency = 1

	local SVBox = create("Frame", { Size = UDim2.fromOffset(164, 140), Position = UDim2.fromOffset(9, 9), BackgroundColor3 = Color3.fromHSV(0, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, Active = true, ZIndex = 117 }, ColorPopup)
	addCorner(SVBox, 3)
	local svStroke = addStroke(SVBox, Theme.Inline, 1, 0)
	local SatOverlay = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 118 }, SVBox)
	local satGrad = addGradient(SatOverlay, { Color3.new(1, 1, 1), Color3.new(1, 1, 1) }, 0, { 0, 1 })
	local ValOverlay = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 119 }, SVBox)
	local valGrad = addGradient(ValOverlay, { Color3.new(0, 0, 0), Color3.new(0, 0, 0) }, 90, { 1, 0 })
	local SVCursor = create("Frame", { Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0), BackgroundTransparency = 1, ZIndex = 120 }, SVBox)
	addCorner(SVCursor, 99)
	local svCursorStroke = addStroke(SVCursor, Color3.new(1, 1, 1), 1.4, 0)

	local HueBar = create("Frame", { Size = UDim2.fromOffset(20, 140), Position = UDim2.fromOffset(182, 9), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, Active = true, ZIndex = 117 }, ColorPopup)
	addCorner(HueBar, 3)
	local hueStroke = addStroke(HueBar, Theme.Inline, 1, 0)
	addGradient(HueBar, {
		Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 255, 0), Color3.fromRGB(0, 255, 0),
		Color3.fromRGB(0, 255, 255), Color3.fromRGB(0, 0, 255), Color3.fromRGB(255, 0, 255), Color3.fromRGB(255, 0, 0),
	}, 90)
	local HueCursor = create("Frame", { Size = UDim2.new(1, 2, 0, 3), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 120 }, HueBar)
	addCorner(HueCursor, 1)
	local hueCursorStroke = addStroke(HueCursor, Color3.new(0, 0, 0), 1, 0)

	local AlphaBar = create("Frame", { Size = UDim2.fromOffset(193, 12), Position = UDim2.fromOffset(9, 157), BackgroundColor3 = Color3.fromRGB(40, 40, 46), BorderSizePixel = 0, ClipsDescendants = true, Active = true, ZIndex = 117 }, ColorPopup)
	addCorner(AlphaBar, 3)
	local alphaStroke = addStroke(AlphaBar, Theme.Inline, 1, 0)
	local alphaChecker = createCheckerboard(AlphaBar, CheckerImage, 3, 8, 117)
	local AlphaFill = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 118 }, AlphaBar)
	addCorner(AlphaFill, 3)
	local ALPHA_REST_STOPS = { { 0, 1 }, { 0.25, 0.72 }, { 0.5, 0.36 }, { 0.75, 0.10 }, { 1, 0 } }
	local alphaGrad = addGradient(AlphaFill, { Color3.new(1, 1, 1), Color3.new(1, 1, 1) }, 0)
	alphaGrad.Transparency = buildFadedNumberSeq(ALPHA_REST_STOPS, 0)
	local AlphaCursor = create("Frame", { Size = UDim2.fromOffset(4, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 120 }, AlphaBar)
	addCorner(AlphaCursor, 1)
	local alphaCursorStroke = addStroke(AlphaCursor, Color3.new(0, 0, 0), 1, 0)

	local HexBox = registerText(create("TextBox", {
		Size = UDim2.fromOffset(193, 22),
		Position = UDim2.fromOffset(9, 176),
		BackgroundColor3 = Theme.Element,
		Text = "#70729E",
		TextColor3 = Theme.TextMain,
		FontFace = Theme.FontBold,
		TextSize = CurrentTextSize,
		ClearTextOnFocus = false,
		ZIndex = 117,
	}, ColorPopup))
	addCorner(HexBox, 3)
	local hexStroke = addStroke(HexBox, Theme.ControlBorder, 1, 0)

	local COLOR_FADE_FRAMES = { ColorPopup, SVBox, HueBar, HueCursor, AlphaBar, AlphaCursor }
	local COLOR_FADE_STROKES = { colorOuterStroke, colorInlineStroke, svStroke, svCursorStroke, hueStroke, hueCursorStroke, alphaStroke, alphaCursorStroke, hexStroke }
	local COLOR_FADE_GRADS = {
		{ Grad = satGrad,   Stops = { { 0, 0 }, { 1, 1 } } },
		{ Grad = valGrad,   Stops = { { 0, 1 }, { 1, 0 } } },
		{ Grad = alphaGrad, Stops = ALPHA_REST_STOPS },
	}
	local colorFadeVal = 1
	local function applyColorFade(t)
		t = math.clamp(t, 0, 1)
		for _, fr in ipairs(COLOR_FADE_FRAMES) do fr.BackgroundTransparency = t end
		for _, st in ipairs(COLOR_FADE_STROKES) do st.Transparency = t end
		for _, entry in ipairs(COLOR_FADE_GRADS) do entry.Grad.Transparency = buildFadedNumberSeq(entry.Stops, t) end
		alphaChecker.BackgroundTransparency = t
		alphaChecker.ImageTransparency = 0.30 + (0.70 * t)
		HexBox.BackgroundTransparency = t
		HexBox.TextTransparency = t
	end
	applyColorFade(1)

	local lastSyncedHex = "#70729E"
	bindTheme(function(T)
		ColorPopup.BackgroundColor3 = T.Background
		colorOuterStroke.Color = T.Outline
		colorInlineStroke.Color = T.Inline
		svStroke.Color = T.Inline
		hueStroke.Color = T.Inline
		alphaStroke.Color = T.Inline
		HexBox.BackgroundColor3 = T.Element
		HexBox.TextColor3 = T.TextMain
		hexStroke.Color = HexBox:IsFocused() and T.Accent or T.ControlBorder
	end)
	track(HexBox.Focused:Connect(function() playTween(hexStroke, "color", 0.16, { Color = Theme.Accent }) end))
	track(HexBox.FocusLost:Connect(function() playTween(hexStroke, "color", 0.18, { Color = Theme.ControlBorder }) end))

	--// Dropdown Menu (ZIndex 115+)
	local DropPanel = create("Frame", {
		Name = "DropdownMenu",
		Size = UDim2.fromOffset(200, 0),
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = false,
		ZIndex = 115,
	}, ScreenGui)
	DropScale.Parent = DropPanel
	addCorner(DropPanel, 4)
	local dropOuterStroke, dropInlineStroke = applyDoubleBorder(DropPanel, Theme.Outline, Theme.Inline, 4, 1)
	dropOuterStroke.Transparency = 1

	local DropScroll = create("ScrollingFrame", {
		Size = UDim2.new(1, -4, 0, 80),
		Position = UDim2.fromOffset(2, 2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Accent,
		ScrollBarImageTransparency = 1,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		ZIndex = 117,
	}, DropPanel)
	create("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, DropScroll)

	local dropButtonRefs, dropProgress, dropTargetW, dropTargetH, dropOpenDown, dropLastObj = {}, 0, 200, 0, true, nil

	local function applyDropdownVisualFrame(eased)
		eased = math.clamp(eased, 0, 1)
		local h = math.max(0, math.round(dropTargetH * eased))
		DropPanel.Size = UDim2.fromOffset(dropTargetW, h)
		DropPanel.BackgroundTransparency = math.clamp(1 - eased * 1.15, 0, 1)
		local shift = math.round((1 - eased) * (dropOpenDown and -10 or 10))
		DropScroll.Position = UDim2.fromOffset(2, 2 + shift)
		DropScroll.ScrollBarImageTransparency = 1 - eased * 0.65
		dropOuterStroke.Transparency = 1 - eased
		dropInlineStroke.Transparency = 1 - eased
		local dd = dropLastObj
		for _, ref in ipairs(dropButtonRefs) do
			ref.Button.BackgroundTransparency = 1 - eased
			if ref.Label then ref.Label.TextTransparency = 1 - eased end
			local bar = ref.Bar
			if bar then
				local isSel = dd and dd:_isSelected(ref.Option) or false
				if isSel then
					bar.Visible = true
					bar.BackgroundTransparency = 1 - (eased * 0.8)
					bar.Size = UDim2.fromOffset(3, math.max(2, math.round(12 * eased)))
				else
					bar.BackgroundTransparency = 1
					bar.Size = UDim2.fromOffset(3, 0)
					bar.Visible = false
				end
			end
		end
	end

	local function styleDropdownButton(ref, isSel, animate)
		local btn, lbl, bar = ref.Button, ref.Label, ref.Bar
		-- Subtle faint fill on the selected dropdown option
		local targetBg = isSel and shiftValue(Theme.Element, 0.02) or Theme.Element
		local targetTxt = isSel and Theme.TextBright or Theme.TextValue
		local targetPos = isSel and UDim2.fromOffset(11, 0) or UDim2.fromOffset(7, 0)
		if lbl then lbl.FontFace = Theme.FontBold end
		if bar then setThreeStopGradient(ref.BarGrad, Theme.AccentGradStart, Theme.AccentGradMid, Theme.AccentGradEnd) end
		if animate then
			playTween(btn, "bg", 0.14, { BackgroundColor3 = targetBg }, Enum.EasingStyle.Quad)
			if lbl then
				playTween(lbl, "txt", 0.14, { TextColor3 = targetTxt }, Enum.EasingStyle.Quad)
				playTween(lbl, "pos", 0.16, { Position = targetPos }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
		else
			btn.BackgroundColor3 = targetBg
			if lbl then lbl.TextColor3 = targetTxt; lbl.Position = targetPos end
		end
		if bar and dropProgress >= 0.99 then
			if animate then
				bar.Visible = true
				playTween(bar, "alpha", 0.16, { BackgroundTransparency = isSel and 0.2 or 1, Size = isSel and UDim2.fromOffset(3, 12) or UDim2.fromOffset(3, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			else
				bar.Visible = isSel
				bar.BackgroundTransparency = isSel and 0.2 or 1
				bar.Size = isSel and UDim2.fromOffset(3, 12) or UDim2.fromOffset(3, 0)
			end
		end
	end

	bindTheme(function(T)
		DropPanel.BackgroundColor3 = T.Element
		dropOuterStroke.Color = T.Outline
		dropInlineStroke.Color = T.Inline
		DropScroll.ScrollBarImageColor3 = T.Accent
		local activeDD = Window._openDropdown or dropLastObj
		if activeDD then
			for _, ref in ipairs(dropButtonRefs) do styleDropdownButton(ref, activeDD:_isSelected(ref.Option), false) end
		end
	end)

	local curH, curS, curV, curA, tgtH, tgtS, tgtV, tgtA = 0, 1, 1, 1, 0, 1, 1, 1
	local function applyCursorVisuals(h, s, v, a)
		SVCursor.Position = UDim2.fromScale(s, 1 - v)
		HueCursor.Position = UDim2.fromScale(0.5, h)
		AlphaCursor.Position = UDim2.fromScale(a, 0.5)
	end

	local function startCursorSpring()
		addSpring("ColorCursors", function(dt)
			local alpha = 1 - math.exp(-30 * dt)
			curH += (tgtH - curH) * alpha
			curS += (tgtS - curS) * alpha
			curV += (tgtV - curV) * alpha
			curA += (tgtA - curA) * alpha
			local done = math.abs(tgtH - curH) < 0.001 and math.abs(tgtS - curS) < 0.001 and math.abs(tgtV - curV) < 0.001 and math.abs(tgtA - curA) < 0.001
			if done then curH, curS, curV, curA = tgtH, tgtS, tgtV, tgtA end
			applyCursorVisuals(curH, curS, curV, curA)
			return done
		end)
	end

	local function animateColorFadeTo(opening, instant)
		if instant then
			removeSpring("ColorFade")
			colorFadeVal = opening and 0 or 1
			applyColorFade(colorFadeVal)
			ColorPopup.Visible = opening
			return
		end
		if opening then ColorPopup.Visible = true; applyColorFade(colorFadeVal) end
		local duration = opening and 0.20 or 0.17
		addSpring("ColorFade", function(dt)
			if opening then
				colorFadeVal = math.max(0, colorFadeVal - dt / duration)
				applyColorFade(1 - easeOutSine(1 - colorFadeVal))
				if colorFadeVal <= 0.001 then colorFadeVal = 0; applyColorFade(0); return true end
			else
				colorFadeVal = math.min(1, colorFadeVal + dt / duration)
				applyColorFade(easeOutSine(colorFadeVal))
				if colorFadeVal >= 0.999 then colorFadeVal = 1; applyColorFade(1); ColorPopup.Visible = false; return true end
			end
			return false
		end)
	end

	local function animateDropdownTo(opening, instant)
		if instant then
			removeSpring("Dropdown")
			dropProgress = opening and 1 or 0
			applyDropdownVisualFrame(dropProgress)
			DropPanel.Visible = opening
			return
		end
		if opening then DropPanel.Visible = true; applyDropdownVisualFrame(easeOutQuart(dropProgress)) end
		local duration = opening and 0.24 or 0.19
		addSpring("Dropdown", function(dt)
			if opening then
				dropProgress = math.min(1, dropProgress + dt / duration)
				applyDropdownVisualFrame(easeOutQuart(dropProgress))
				if dropProgress >= 0.999 then dropProgress = 1; applyDropdownVisualFrame(1); return true end
			else
				dropProgress = math.max(0, dropProgress - dt / duration)
				applyDropdownVisualFrame(1 - easeOutCubic(1 - dropProgress))
				if dropProgress <= 0.001 then dropProgress = 0; applyDropdownVisualFrame(0); DropPanel.Visible = false; return true end
			end
			return false
		end)
	end

	local function closeColorPopup(instant)
		if not Window._openPicker and not ColorPopup.Visible then return end
		Window._openPicker = nil
		if HexBox:IsFocused() then HexBox:ReleaseFocus() end
		playTween(hexStroke, "color", 0.14, { Color = Theme.ControlBorder })
		removeSpring("ColorCursors")
		animateColorFadeTo(false, instant)
	end

	local function closeDropdown(instant)
		local prev = Window._openDropdown
		Window._openDropdown = nil
		if prev then
			if prev._stroke then playTween(prev._stroke, "color", 0.18, { Color = Theme.ControlBorder }) end
			if prev._arrow then playTween(prev._arrow, "rot", 0.22, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end
		end
		if not DropPanel.Visible and dropProgress <= 0 then return end
		animateDropdownTo(false, instant)
	end

	local function closeSubSettings(instant)
		local prev = Window._openSubSettings
		if not prev then return end
		Window._openSubSettings = nil
		if prev.Close then prev:Close(instant) end
	end

	local function syncOverlayCatcher()
		OverlayCatcher.Visible = (Window._openPicker ~= nil) or (Window._openDropdown ~= nil) or (Window._openSubSettings ~= nil)
	end

	local function closeOverlays(instant)
		closeColorPopup(instant)
		closeDropdown(instant)
		closeSubSettings(instant)
		OverlayCatcher.Visible = false
	end

	track(OverlayCatcher.Activated:Connect(function()
		if Window._openPicker or Window._openDropdown then
			closeColorPopup(false)
			closeDropdown(false)
			syncOverlayCatcher()
		else
			closeOverlays(false)
		end
	end))

	local function syncPopupUI(picker, snapCursors)
		if not picker then return end
		local h, s, v, a = picker._h, picker._s, picker._v, picker._alpha
		local col = Color3.fromHSV(h, s, v)
		SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		AlphaFill.BackgroundColor3 = col
		tgtH, tgtS, tgtV, tgtA = h, s, v, a
		if snapCursors then
			curH, curS, curV, curA = h, s, v, a
			applyCursorVisuals(h, s, v, a)
			removeSpring("ColorCursors")
		else
			startCursorSpring()
		end
		if not HexBox:IsFocused() then
			local hx = colorToHex(col)
			HexBox.Text = hx
			lastSyncedHex = hx
		end
	end

	local function openColorPicker(picker, swatch)
		if Window._openPicker == picker then closeColorPopup(false); syncOverlayCatcher(); return end
		closeDropdown(false)
		Window._openPicker = picker
		syncPopupUI(picker, true)
		local b = getBounds()
		local ap, as = swatch.AbsolutePosition, swatch.AbsoluteSize
		local pref = Vector2.new(ap.X + as.X + 6, ap.Y - 8)
		if pref.X + POPUP_SIZE.X * CurrentScale > b.X - 6 then
			pref = Vector2.new(ap.X - POPUP_SIZE.X * CurrentScale - 6, ap.Y - 8)
		end
		local pos = clampPopupPos(pref, POPUP_SIZE, CurrentScale, b)
		PopupScale.Scale = CurrentScale
		ColorPopup.Position = UDim2.fromOffset(pos.X, pos.Y)
		syncOverlayCatcher()
		animateColorFadeTo(true, false)
	end

	local function rebuildDropdownButtons(ddObj, menuH)
		for _, child in ipairs(DropScroll:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		table.clear(dropButtonRefs)
		local itemH, count = 22, #ddObj.Options
		DropScroll.Size = UDim2.new(1, -4, 0, math.max(1, menuH - 4))
		DropScroll.CanvasPosition = Vector2.new(0, 0)

		if count == 0 then
			DropScroll.CanvasSize = UDim2.fromOffset(0, itemH + 2)
			registerText(create("TextLabel", { Size = UDim2.new(1, -4, 0, itemH), BackgroundTransparency = 1, Text = "  No items", TextColor3 = Theme.TextDim, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 118 }, DropScroll))
			return
		end

		DropScroll.CanvasSize = UDim2.fromOffset(0, count * (itemH + 1) + 2)
		for idx, opt in ipairs(ddObj.Options) do
			local optBtn = create("TextButton", { Size = UDim2.new(1, -4, 0, itemH), BackgroundColor3 = Theme.Element, Text = "", AutoButtonColor = false, LayoutOrder = idx, ZIndex = 118 }, DropScroll)
			addCorner(optBtn, 3)
			local selBar = create("Frame", { Name = "_SelBar", Size = UDim2.fromOffset(3, 0), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 119 }, optBtn)
			addCorner(selBar, 99)
			local barGrad = addGradient(selBar, { Theme.AccentGradStart, Theme.AccentGradMid, Theme.AccentGradEnd }, 90)
			local optLbl = registerText(create("TextLabel", { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(7, 0), BackgroundTransparency = 1, Text = tostring(opt), TextColor3 = Theme.TextValue, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 119 }, optBtn))

			local ref = { Button = optBtn, Label = optLbl, Option = opt, Bar = selBar, BarGrad = barGrad }
			styleDropdownButton(ref, ddObj:_isSelected(opt), false)
			table.insert(dropButtonRefs, ref)

			optBtn.MouseEnter:Connect(function() if not ddObj:_isSelected(opt) then playTween(optBtn, "bg", 0.12, { BackgroundColor3 = shiftValue(Theme.Element, 0.015) }, Enum.EasingStyle.Quad) end end)
			optBtn.MouseLeave:Connect(function() if not ddObj:_isSelected(opt) then playTween(optBtn, "bg", 0.14, { BackgroundColor3 = Theme.Element }, Enum.EasingStyle.Quad) end end)
			optBtn.Activated:Connect(function()
				ddObj:_toggleOption(opt)
				if ddObj.Multi then
					for _, r in ipairs(dropButtonRefs) do styleDropdownButton(r, ddObj:_isSelected(r.Option), true) end
				else
					closeDropdown(false)
					syncOverlayCatcher()
				end
			end)
		end
	end

	local function openDropdown(ddObj, boxFrame)
		if Window._openDropdown == ddObj then closeDropdown(false); syncOverlayCatcher(); return end
		closeColorPopup(false)
		if Window._openDropdown then
			local prev = Window._openDropdown
			if prev._stroke then playTween(prev._stroke, "color", 0.16, { Color = Theme.ControlBorder }) end
			if prev._arrow then playTween(prev._arrow, "rot", 0.18, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end
		end
		Window._openDropdown = ddObj

		if dropLastObj == ddObj and DropPanel.Visible and dropProgress > 0 then
			syncOverlayCatcher()
			if ddObj._stroke then playTween(ddObj._stroke, "color", 0.14, { Color = Theme.Accent }, Enum.EasingStyle.Quad) end
			if ddObj._arrow then playTween(ddObj._arrow, "rot", 0.22, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end
			animateDropdownTo(true, false)
			return
		end

		dropLastObj = ddObj
		local itemH, visibleCount = 22, math.min(math.max(#ddObj.Options, 1), 6)
		local fullH = (visibleCount * itemH) + math.max(0, visibleCount - 1) + 6
		local b, ap, as = getBounds(), boxFrame.AbsolutePosition, boxFrame.AbsoluteSize
		local safeScale = math.max(0.01, CurrentScale)
		local menuW = math.max(110, as.X / safeScale)
		local maxFitDown = math.max(28, (b.Y - (ap.Y + as.Y + 9)) / safeScale)
		local maxFitUp = math.max(28, (ap.Y - 9) / safeScale)
		local openDown = (maxFitDown >= fullH) or (maxFitDown >= maxFitUp)
		local menuH = math.min(fullH, openDown and maxFitDown or maxFitUp)

		dropTargetW, dropTargetH, dropOpenDown, dropProgress = menuW, menuH, openDown, 0
		rebuildDropdownButtons(ddObj, menuH)

		local clampedX = math.clamp(ap.X, 6, math.max(6, b.X - menuW * CurrentScale - 6))
		if openDown then
			DropPanel.AnchorPoint = Vector2.new(0, 0)
			DropPanel.Position = UDim2.fromOffset(clampedX, ap.Y + as.Y + 3)
		else
			DropPanel.AnchorPoint = Vector2.new(0, 1)
			DropPanel.Position = UDim2.fromOffset(clampedX, ap.Y - 3)
		end

		syncOverlayCatcher()
		if ddObj._stroke then playTween(ddObj._stroke, "color", 0.14, { Color = Theme.Accent }, Enum.EasingStyle.Quad) end
		if ddObj._arrow then playTween(ddObj._arrow, "rot", 0.24, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end
		animateDropdownTo(true, false)
	end

	local function releaseHexSafely() if HexBox:IsFocused() then HexBox:ReleaseFocus() end end

	track(SVBox.InputBegan:Connect(function(input)
		if ActiveDrag then return end
		releaseHexSafely()
		startDrag(input, function(pos)
			local p = Window._openPicker
			if not p or SVBox.AbsoluteSize.X <= 0 or SVBox.AbsoluteSize.Y <= 0 then return end
			p:_setHSVA(p._h, math.clamp((pos.X - SVBox.AbsolutePosition.X) / SVBox.AbsoluteSize.X, 0, 1), 1 - math.clamp((pos.Y - SVBox.AbsolutePosition.Y) / SVBox.AbsoluteSize.Y, 0, 1), p._alpha, false)
		end, nil, true)
	end))
	track(HueBar.InputBegan:Connect(function(input)
		if ActiveDrag then return end
		releaseHexSafely()
		startDrag(input, function(pos)
			local p = Window._openPicker
			if not p or HueBar.AbsoluteSize.Y <= 0 then return end
			p:_setHSVA(math.clamp((pos.Y - HueBar.AbsolutePosition.Y) / HueBar.AbsoluteSize.Y, 0, 1), p._s, p._v, p._alpha, false)
		end, nil, true)
	end))
	track(AlphaBar.InputBegan:Connect(function(input)
		if ActiveDrag then return end
		releaseHexSafely()
		startDrag(input, function(pos)
			local p = Window._openPicker
			if not p or AlphaBar.AbsoluteSize.X <= 0 then return end
			p:_setHSVA(p._h, p._s, p._v, math.clamp((pos.X - AlphaBar.AbsolutePosition.X) / AlphaBar.AbsoluteSize.X, 0, 1), false)
		end, nil, true)
	end))
	track(HexBox.FocusLost:Connect(function(enterPressed)
		local p = Window._openPicker
		if not p then return end
		local raw = HexBox.Text
		if not enterPressed and raw == lastSyncedHex then return end
		local parsed = parseHex(raw)
		if parsed then
			local h, s, v = parsed:ToHSV()
			p:_setHSVA(h, s, v, p._alpha, false)
			lastSyncedHex = colorToHex(parsed)
		else
			HexBox.Text = lastSyncedHex
		end
	end))

	--// Color Swatch
	local function createColorSwatch(parent, pickerCfg, orderIndex, zIndexBase)
		pickerCfg = pickerCfg or {}
		local defColor = pickerCfg.Default or Color3.fromRGB(160, 162, 174)
		local defAlpha = math.clamp((pickerCfg.Alpha ~= nil) and pickerCfg.Alpha or 1, 0, 1)
		local h, s, v = defColor:ToHSV()

		local Swatch = create("TextButton", { Name = "Swatch_" .. tostring(orderIndex or 1), Size = UDim2.fromOffset(22, 12), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = orderIndex or 1, ZIndex = zIndexBase }, parent)
		addCorner(Swatch, 3)
		local CheckerBg = createCheckerboard(Swatch, CheckerImage, 3, 6, zIndexBase)
		CheckerBg.Visible = (defAlpha < 0.999)
		local Fill = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = defColor, BackgroundTransparency = 1 - defAlpha, BorderSizePixel = 0, Active = false, ZIndex = zIndexBase + 1 }, Swatch)
		addCorner(Fill, 3)
		local fillGrad = addGradient(Fill, { defColor, defColor, defColor }, 90)

		local function applyFillVisual(col, alpha)
			local topC, midC, botC = getSwatchGradientColors(col)
			CheckerBg.Visible = (alpha < 0.999)
			Fill.BackgroundTransparency = 1 - alpha
			if topC then
				fillGrad.Enabled = true
				Fill.BackgroundColor3 = Color3.new(1, 1, 1)
				setThreeStopGradient(fillGrad, topC, midC, botC)
			else
				fillGrad.Enabled = false
				Fill.BackgroundColor3 = col
			end
		end
		applyFillVisual(defColor, defAlpha)

		local PickerObj = { DefaultColor = defColor, DefaultAlpha = defAlpha, _h = h, _s = s, _v = v, _alpha = defAlpha }
		function PickerObj:_setHSVA(nh, ns, nv, na, silent)
			self._h, self._s, self._v, self._alpha = math.clamp(nh, 0, 1), math.clamp(ns, 0, 1), math.clamp(nv, 0, 1), math.clamp(na, 0, 1)
			local col = Color3.fromHSV(self._h, self._s, self._v)
			applyFillVisual(col, self._alpha)
			if Window._openPicker == self then syncPopupUI(self, false) end
			if not silent then safeCall(pickerCfg.Callback, col, self._alpha) end
		end
		function PickerObj:SetColor(col, alpha, silent)
			if typeof(col) ~= "Color3" then return end
			local ch, cs, cv = col:ToHSV()
			self:_setHSVA(ch, cs, cv, (alpha ~= nil) and alpha or self._alpha, silent)
		end
		function PickerObj:GetColor() return Color3.fromHSV(self._h, self._s, self._v), self._alpha end

		track(Swatch.Activated:Connect(function() openColorPicker(PickerObj, Swatch) end))
		return PickerObj, Swatch
	end

	--// Tight Auto-Fitted Keybind Button
	local function createCompactKeybind(parent, displayName, kCfg, orderIndex, zIndexBase, onActivate, getActiveState, onWidthChanged)
		kCfg = kCfg or {}
		local currentKey = resolveKeyCode(kCfg.Default)
		local listening, listenToken, listenConn = false, 0, nil

		local KeyBtn = registerText(create("TextButton", {
			Name = "KeyBtn_" .. tostring(orderIndex or 1),
			Size = UDim2.fromOffset(20, 15),
			BackgroundColor3 = Theme.Element,
			Text = formatKeyName(currentKey),
			TextColor3 = Theme.TextValue,
			FontFace = Theme.FontBold,
			TextSize = CurrentTextSize,
			AutoButtonColor = false,
			LayoutOrder = orderIndex or 1,
			ZIndex = zIndexBase,
		}, parent))
		addCorner(KeyBtn, 2)
		local kbStroke = addStroke(KeyBtn, Theme.ControlBorder, 1, 0)

		local function fitKeyWidth(textOverride)
			local tw = measureTextWidth(textOverride or KeyBtn.Text, CurrentTextSize, Theme.FontBold)
			KeyBtn.Size = UDim2.fromOffset(math.clamp(tw + 9, 18, 72), math.max(15, CurrentTextSize + 4))
			if onWidthChanged then safeCall(onWidthChanged) end
		end
		fitKeyWidth()
		registerTextFit(function() fitKeyWidth() end)

		bindTheme(function(T)
			KeyBtn.BackgroundColor3 = T.Element
			kbStroke.Color = listening and T.Accent or T.ControlBorder
			KeyBtn.TextColor3 = listening and T.Accent or T.TextValue
		end)

		local KeyObj = { Value = currentKey }
		local function stopListening(fadeBack, nextKey, silent)
			if not listening then return end
			listening = false
			listenToken += 1
			if listenConn then listenConn:Disconnect(); listenConn = nil end
			if ActiveKeybindListener == KeyObj then ActiveKeybindListener = nil end
			if nextKey ~= nil then
				currentKey = (nextKey == "None") and nil or nextKey
				KeyObj.Value = currentKey
			end
			if fadeBack then
				playTween(KeyBtn, "txtAlpha", 0.14, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
				playTween(kbStroke, "color", 0.22, { Color = Theme.ControlBorder }, Enum.EasingStyle.Quad)
				task.delay(0.14, function()
					if Destroyed or listening then return end
					KeyBtn.Text = formatKeyName(currentKey)
					fitKeyWidth()
					KeyBtn.TextColor3 = Theme.TextValue
					playTween(KeyBtn, "txtAlpha", 0.18, { TextTransparency = 0 }, Enum.EasingStyle.Sine)
				end)
			else
				KeyBtn.Text = formatKeyName(currentKey)
				fitKeyWidth()
				KeyBtn.TextTransparency = 0
				playTween(KeyBtn, "txtColor", 0.16, { TextColor3 = Theme.TextValue }, Enum.EasingStyle.Quad)
				playTween(kbStroke, "color", 0.18, { Color = Theme.ControlBorder }, Enum.EasingStyle.Quad)
			end
			if refreshKeybindListUI then refreshKeybindListUI() end
			if not silent and nextKey ~= nil then safeCall(kCfg.ChangedCallback, currentKey) end
		end

		function KeyObj:Cancel() stopListening(true, nil, true) end
		function KeyObj:Get() return currentKey end
		function KeyObj:Set(key, silent)
			local resolved = resolveKeyCode(key)
			currentKey = resolved
			self.Value = resolved
			if listening then
				stopListening(false, resolved or "None", silent)
			else
				KeyBtn.Text = formatKeyName(resolved)
				fitKeyWidth()
				if refreshKeybindListUI then refreshKeybindListUI() end
				if not silent then safeCall(kCfg.ChangedCallback, resolved) end
			end
		end

		track(KeyBtn.Activated:Connect(function()
			if listening then stopListening(true, nil, true); return end
			if ActiveKeybindListener and ActiveKeybindListener ~= KeyObj then ActiveKeybindListener:Cancel() end
			listening = true
			ActiveKeybindListener = KeyObj
			listenToken += 1
			local myTok = listenToken
			KeyBtn.Text = "..."
			fitKeyWidth("...")
			KeyBtn.TextTransparency = 0
			playTween(KeyBtn, "txtColor", 0.12, { TextColor3 = Theme.Accent }, Enum.EasingStyle.Quad)
			playTween(kbStroke, "color", 0.12, { Color = Theme.Accent }, Enum.EasingStyle.Quad)
			listenConn = UserInputService.InputBegan:Connect(function(input)
				if not listening or listenToken ~= myTok then return end
				if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then return end
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Escape then stopListening(true, nil, true)
					elseif input.KeyCode == Enum.KeyCode.Backspace then stopListening(false, "None", false)
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then stopListening(false, input.KeyCode, false) end
				end
			end)
			track(listenConn)
			task.delay(3, function()
				if not Destroyed and listening and listenToken == myTok then stopListening(true, nil, true) end
			end)
		end))

		track(UserInputService.InputBegan:Connect(function(input, gp)
			if gp or listening or ActiveKeybindListener then return end
			if currentKey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == currentKey then
				if onActivate then safeCall(onActivate, currentKey) end
				safeCall(kCfg.Callback, currentKey)
			end
		end))

		KeyBtn.MouseEnter:Connect(function() if not listening then playTween(KeyBtn, "bg", 0.14, { BackgroundColor3 = Theme.ControlHover }, Enum.EasingStyle.Quad) end end)
		KeyBtn.MouseLeave:Connect(function() playTween(KeyBtn, "bg", 0.16, { BackgroundColor3 = Theme.Element }, Enum.EasingStyle.Quad) end)

		if not kCfg.HideInList then
			table.insert(KeybindEntries, { Name = tostring(kCfg.ListName or displayName or "Keybind"), GetKey = function() return currentKey end, IsActive = getActiveState })
			task.defer(refreshKeybindListUI)
		end
		return KeyObj, KeyBtn
	end

	--// Shared Control Builders
	local function attachControlBuilders(TargetObj, Body, getFlagBase, onLayoutRefresh, zBase, allowSubSettings)
		TargetObj.Elements = TargetObj.Elements or {}
		local function addEl(frame, height, searchKey)
			table.insert(TargetObj.Elements, { Frame = frame, Height = height, SearchKey = string.lower(tostring(searchKey or "")) })
			if onLayoutRefresh then onLayoutRefresh() end
		end

		function TargetObj:AddLabel(text)
			local row = registerText(create("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = tostring(text or ""), TextColor3 = Theme.TextDim, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body))
			bindTheme(function(T) row.TextColor3 = T.TextDim end)
			local entry = { Frame = row, Height = 16, SearchKey = string.lower(row.Text) }
			table.insert(TargetObj.Elements, entry)
			local function measureLabelHeight()
				local s = math.max(0.01, MainScale.Scale)
				local w = (row.AbsoluteSize.X > 10) and (row.AbsoluteSize.X / s) or 190
				local ok, sz = pcall(function()
					local params = Instance.new("GetTextBoundsParams")
					params.Text = row.Text
					params.Font = row.FontFace
					params.Size = row.TextSize
					params.Width = math.max(60, w)
					return TextService:GetTextBoundsAsync(params)
				end)
				local h = (ok and sz) and math.max(16, math.ceil(sz.Y + 2)) or 16
				if h ~= entry.Height then entry.Height = h; row.Size = UDim2.new(1, 0, 0, h); if onLayoutRefresh then onLayoutRefresh() end end
			end
			table.insert(ResizeUpdaters, measureLabelHeight)
			registerTextFit(measureLabelHeight)
			task.defer(measureLabelHeight)
			if onLayoutRefresh then onLayoutRefresh() end
			return { SetText = function(_, t) row.Text = tostring(t or ""); entry.SearchKey = string.lower(row.Text); measureLabelHeight() end }
		end

		function TargetObj:AddKeybind(kCfg)
			kCfg = kCfg or {}
			local name = kCfg.Name or kCfg.Title or "Keybind"
			local Row = create("Frame", { Name = "Keybind_" .. name, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body)
			local lbl = registerText(create("TextLabel", { Size = UDim2.new(1, -66, 1, 0), BackgroundTransparency = 1, Text = name, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = zBase }, Row))
			bindTheme(function(T) lbl.TextColor3 = T.TextMain end)
			local holder = create("Frame", { Size = UDim2.fromOffset(72, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundTransparency = 1, ZIndex = zBase + 1 }, Row)
			create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center }, holder)
			local KeyObj = createCompactKeybind(holder, name, kCfg, 1, zBase + 2, nil, nil, nil)
			if not kCfg.NoConfig then
				registerFlag(kCfg.Flag, getFlagBase(name, "keybind"), { Type = "Keybind", Get = function() return KeyObj:Get() end, Set = function(v) KeyObj:Set(v, false) end })
			end
			addEl(Row, 18, name)
			return KeyObj
		end

		function TargetObj:AddButton(bCfg)
			bCfg = bCfg or {}
			local name = bCfg.Name or bCfg.Title or "Button"
			local btn = registerText(create("TextButton", { Name = "Btn_" .. name, Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = Theme.Element, Text = name, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, AutoButtonColor = false, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body))
			addCorner(btn, 3)
			local bs = addStroke(btn, Theme.ControlBorder, 1, 0)
			local bScale = create("UIScale", { Scale = 1 }, btn)
			bindTheme(function(T) btn.BackgroundColor3 = T.Element; btn.TextColor3 = T.TextMain; bs.Color = T.ControlBorder end)
			local flashToken = 0
			btn.MouseEnter:Connect(function() playTween(btn, "bg", 0.14, { BackgroundColor3 = Theme.ControlHover }, Enum.EasingStyle.Quad) end)
			btn.MouseLeave:Connect(function() playTween(btn, "bg", 0.16, { BackgroundColor3 = Theme.Element }, Enum.EasingStyle.Quad) end)
			track(btn.Activated:Connect(function()
				flashToken += 1
				local myTok = flashToken
				bScale.Scale = 0.96
				playTween(bScale, "scale", 0.18, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				playTween(bs, "color", 0.08, { Color = Theme.Accent }, Enum.EasingStyle.Quad)
				task.delay(0.15, function() if not Destroyed and flashToken == myTok then playTween(bs, "color", 0.18, { Color = Theme.ControlBorder }, Enum.EasingStyle.Quad) end end)
				safeCall(bCfg.Callback)
			end))
			addEl(btn, 24, name)
			return btn
		end

		function TargetObj:AddButtonRow(buttonsList)
			buttonsList = buttonsList or {}
			local count = #buttonsList
			if count == 0 then return nil end
			local row = create("Frame", { Name = "ButtonRow", Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body)
			local gap, searchParts = 5, {}
			local reduce = (gap * (count - 1)) / count
			for i, bCfg in ipairs(buttonsList) do
				local nm = bCfg.Name or "Btn"
				table.insert(searchParts, string.lower(nm))
				local accentCol = bCfg.Danger and Color3.fromRGB(210, 108, 120) or Theme.Accent
				local btn = registerText(create("TextButton", { Name = "RowBtn_" .. nm, Size = UDim2.new(1 / count, -reduce, 1, 0), Position = UDim2.new((i - 1) / count, (i - 1) * (gap / count), 0, 0), BackgroundColor3 = Theme.Element, Text = nm, TextColor3 = bCfg.Danger and Color3.fromRGB(210, 108, 120) or Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, AutoButtonColor = false, ZIndex = zBase }, row))
				addCorner(btn, 3)
				local bs = addStroke(btn, Theme.ControlBorder, 1, 0)
				local bScale = create("UIScale", { Scale = 1 }, btn)
				bindTheme(function(T) btn.BackgroundColor3 = T.Element; bs.Color = T.ControlBorder; if not bCfg.Danger then btn.TextColor3 = T.TextMain; accentCol = T.Accent end end)
				btn.MouseEnter:Connect(function() playTween(btn, "bg", 0.14, { BackgroundColor3 = Theme.ControlHover }, Enum.EasingStyle.Quad) end)
				btn.MouseLeave:Connect(function() playTween(btn, "bg", 0.16, { BackgroundColor3 = Theme.Element }, Enum.EasingStyle.Quad) end)
				local flashToken = 0
				track(btn.Activated:Connect(function()
					flashToken += 1
					local tok = flashToken
					bScale.Scale = 0.95
					playTween(bScale, "scale", 0.18, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					playTween(bs, "color", 0.08, { Color = accentCol }, Enum.EasingStyle.Quad)
					task.delay(0.15, function() if not Destroyed and flashToken == tok then playTween(bs, "color", 0.18, { Color = Theme.ControlBorder }, Enum.EasingStyle.Quad) end end)
					safeCall(bCfg.Callback)
				end))
			end
			addEl(row, 24, table.concat(searchParts, " "))
			return row
		end

		function TargetObj:AddColorPicker(pCfg)
			pCfg = pCfg or {}
			local name = pCfg.Name or pCfg.Title or "Color"
			local Row = create("Frame", { Name = "ColorRow_" .. name, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body)
			local lbl = registerText(create("TextLabel", { Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, Text = name, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = zBase }, Row))
			bindTheme(function(T) lbl.TextColor3 = T.TextMain end)
			local holder = create("Frame", { Size = UDim2.fromOffset(22, 12), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundTransparency = 1, ZIndex = zBase + 1 }, Row)
			local PickerObj = createColorSwatch(holder, pCfg, 1, zBase + 2)
			if not pCfg.NoConfig then
				registerFlag(pCfg.Flag, getFlagBase(name, "color"), { Type = "ColorPicker", Get = function() return PickerObj:GetColor() end, Set = function(col, alpha) PickerObj:SetColor(col, alpha, false) end })
			end
			addEl(Row, 18, name)
			return PickerObj
		end

		function TargetObj:AddTextbox(tbCfg)
			tbCfg = tbCfg or {}
			local name = tbCfg.Name or tbCfg.Title or "Input"
			local defText = tostring(tbCfg.Default or "")
			local Row = create("Frame", { Name = "Textbox_" .. name, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body)
			local lbl = registerText(create("TextLabel", { Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Text = name, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = zBase }, Row))
			local BoxFrame = create("Frame", { Size = UDim2.new(1, 0, 0, 23), Position = UDim2.fromOffset(0, 18), BackgroundColor3 = Theme.Element, BorderSizePixel = 0, ZIndex = zBase }, Row)
			addCorner(BoxFrame, 3)
			local boxStroke = addStroke(BoxFrame, Theme.ControlBorder, 1, 0)
			local Input = registerText(create("TextBox", { Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(7, 0), BackgroundTransparency = 1, Text = defText, PlaceholderText = tbCfg.Placeholder or "", PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = tbCfg.ClearOnFocus == true, ClipsDescendants = true, ZIndex = zBase + 1 }, BoxFrame))
			bindTheme(function(T)
				lbl.TextColor3 = T.TextMain
				BoxFrame.BackgroundColor3 = T.Element
				boxStroke.Color = Input:IsFocused() and T.Accent or T.ControlBorder
				Input.PlaceholderColor3 = T.TextDim
				Input.TextColor3 = T.TextMain
			end)
			track(Input.Focused:Connect(function() playTween(boxStroke, "color", 0.16, { Color = Theme.Accent }, Enum.EasingStyle.Quad) end))
			track(Input.FocusLost:Connect(function(enterPressed) playTween(boxStroke, "color", 0.18, { Color = Theme.ControlBorder }, Enum.EasingStyle.Quad); safeCall(tbCfg.Callback, Input.Text, enterPressed) end))
			local Obj = {}
			function Obj:Get() return Input.Text end
			function Obj:Set(val, silent) Input.Text = tostring(val or ""); if not silent then safeCall(tbCfg.Callback, Input.Text, false) end end
			if not tbCfg.NoConfig then
				registerFlag(tbCfg.Flag, getFlagBase(name, "text"), { Type = "Textbox", Get = function() return Obj:Get() end, Set = function(v) Obj:Set(v, false) end })
			end
			addEl(Row, 42, name)
			return Obj
		end

		function TargetObj:AddDropdown(dCfg)
			dCfg = dCfg or {}
			local name = dCfg.Name or dCfg.Title or "Dropdown"
			local options = shallowCopyArray(dCfg.Options)
			local multi = dCfg.Multi == true
			local selectedSingle = dCfg.Default
			if not multi and selectedSingle == nil then selectedSingle = options[1] or "" end
			local selectedMulti = {}
			if multi and type(dCfg.Default) == "table" then for _, v in ipairs(dCfg.Default) do selectedMulti[v] = true end end

			local Row = create("Frame", { Name = "Dropdown_" .. name, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body)
			local lbl = registerText(create("TextLabel", { Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Text = name, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = zBase }, Row))
			local BoxBtn = create("TextButton", { Size = UDim2.new(1, 0, 0, 23), Position = UDim2.fromOffset(0, 18), BackgroundColor3 = Theme.Element, Text = "", AutoButtonColor = false, ZIndex = zBase }, Row)
			addCorner(BoxBtn, 3)
			local boxStroke = addStroke(BoxBtn, Theme.ControlBorder, 1, 0)
			local ValueLbl = registerText(create("TextLabel", { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextBright, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = zBase + 1 }, BoxBtn))
			local arrowIcon, arrowBars = drawDownTriangle(BoxBtn, Theme.TextValue)
			arrowIcon.ZIndex = zBase + 1
			for _, b in ipairs(arrowBars) do b.ZIndex = zBase + 1 end

			local DropObj = { Options = options, Multi = multi, _stroke = boxStroke, _arrow = arrowIcon }
			bindTheme(function(T)
				lbl.TextColor3 = T.TextMain
				BoxBtn.BackgroundColor3 = T.Element
				boxStroke.Color = (Window._openDropdown == DropObj) and T.Accent or T.ControlBorder
				ValueLbl.TextColor3 = T.TextBright
				for _, bar in ipairs(arrowBars) do bar.BackgroundColor3 = T.TextValue end
			end)
			BoxBtn.MouseEnter:Connect(function() if Window._openDropdown ~= DropObj then playTween(BoxBtn, "bg", 0.14, { BackgroundColor3 = Theme.ControlHover }, Enum.EasingStyle.Quad) end end)
			BoxBtn.MouseLeave:Connect(function() playTween(BoxBtn, "bg", 0.16, { BackgroundColor3 = Theme.Element }, Enum.EasingStyle.Quad) end)

			local function formatDisplay()
				if multi then
					local picked = {}
					for _, o in ipairs(DropObj.Options) do if selectedMulti[o] then table.insert(picked, tostring(o)) end end
					ValueLbl.Text = (#picked > 0) and table.concat(picked, ", ") or "None"
				else
					ValueLbl.Text = (selectedSingle ~= nil and selectedSingle ~= "") and tostring(selectedSingle) or "None"
				end
			end
			function DropObj:_isSelected(opt) return multi and (selectedMulti[opt] == true) or (selectedSingle == opt) end
			function DropObj:Get()
				if multi then
					local list = {}
					for _, o in ipairs(self.Options) do if selectedMulti[o] then table.insert(list, o) end end
					return list
				end
				return selectedSingle
			end
			function DropObj:_toggleOption(opt)
				if multi then
					selectedMulti[opt] = not selectedMulti[opt]
					formatDisplay()
					safeCall(dCfg.Callback, self:Get())
				else
					selectedSingle = opt
					formatDisplay()
					safeCall(dCfg.Callback, selectedSingle)
				end
			end
			function DropObj:Set(val, silent)
				if multi then
					table.clear(selectedMulti)
					if type(val) == "table" then for _, v in ipairs(val) do selectedMulti[v] = true end end
					formatDisplay()
					if Window._openDropdown == self then for _, ref in ipairs(dropButtonRefs) do styleDropdownButton(ref, self:_isSelected(ref.Option), true) end end
					if not silent then safeCall(dCfg.Callback, self:Get()) end
				else
					selectedSingle = val
					formatDisplay()
					if Window._openDropdown == self then for _, ref in ipairs(dropButtonRefs) do styleDropdownButton(ref, self:_isSelected(ref.Option), true) end end
					if not silent then safeCall(dCfg.Callback, selectedSingle) end
				end
			end
			function DropObj:SetOptions(newOpts, keepSelection)
				self.Options = shallowCopyArray(newOpts)
				if multi then
					local valid = {}
					for _, o in ipairs(self.Options) do valid[o] = true end
					for k in pairs(selectedMulti) do if not valid[k] then selectedMulti[k] = nil end end
				else
					local found = false
					if keepSelection ~= false then for _, o in ipairs(self.Options) do if o == selectedSingle then found = true break end end end
					if not found then selectedSingle = self.Options[1] or "" end
				end
				formatDisplay()
				if Window._openDropdown == self then closeDropdown(true); syncOverlayCatcher() end
			end
			formatDisplay()
			track(BoxBtn.Activated:Connect(function() openDropdown(DropObj, BoxBtn) end))
			if not dCfg.NoConfig then
				registerFlag(dCfg.Flag, getFlagBase(name, multi and "mdrop" or "drop"), { Type = multi and "MultiDropdown" or "Dropdown", Get = function() return DropObj:Get() end, Set = function(v) DropObj:Set(v, false) end })
			end
			addEl(Row, 42, name)
			return DropObj
		end

		function TargetObj:AddMultiDropdown(dCfg)
			dCfg = dCfg or {}
			dCfg.Multi = true
			return self:AddDropdown(dCfg)
		end

		function TargetObj:AddSlider(sCfg)
			sCfg = sCfg or {}
			local name = sCfg.Name or sCfg.Title or "Slider"
			local minVal = (sCfg.Min ~= nil) and sCfg.Min or 0
			local maxVal = (sCfg.Max ~= nil) and sCfg.Max or 100
			if maxVal < minVal then minVal, maxVal = maxVal, minVal end
			local step = (sCfg.Step and sCfg.Step > 0) and sCfg.Step or 1
			local suffix = sCfg.Suffix or ""
			local defVal = math.clamp((sCfg.Default ~= nil) and sCfg.Default or minVal, minVal, maxVal)
			local currVal = math.clamp(roundToStep(defVal, minVal, step), minVal, maxVal)
			local isDraggingThis = false

			local Row = create("Frame", { Name = "Slider_" .. name, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = #TargetObj.Elements + 1, ZIndex = zBase }, Body)
			local lbl = registerText(create("TextLabel", { Size = UDim2.new(1, -46, 0, 16), BackgroundTransparency = 1, Text = name, TextColor3 = Theme.TextMain, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = zBase }, Row))

			local ValueBox = registerText(create("TextBox", {
				Name = "ValueBox",
				Size = UDim2.fromOffset(30, 16),
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				BackgroundColor3 = Theme.Element,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = formatNumber(currVal, step) .. suffix,
				TextColor3 = Theme.TextValue,
				FontFace = Theme.FontBold,
				TextSize = CurrentTextSize,
				TextXAlignment = Enum.TextXAlignment.Center,
				ClearTextOnFocus = false,
				TextEditable = true,
				Active = true,
				Selectable = true,
				ZIndex = zBase + 2,
			}, Row))
			addCorner(ValueBox, 2)
			local vbStroke = addStroke(ValueBox, Theme.Inline, 1, 1)

			local function fitValueBoxWidth(txt)
				local tw = measureTextWidth(txt or ValueBox.Text, CurrentTextSize, Theme.FontBold)
				local w = math.clamp(tw + 10, 22, 92)
				ValueBox.Size = UDim2.fromOffset(w, math.max(16, CurrentTextSize + 4))
				lbl.Size = UDim2.new(1, -(w + 6), 0, 16)
			end
			fitValueBoxWidth()
			registerTextFit(function() fitValueBoxWidth() end)
			track(ValueBox:GetPropertyChangedSignal("Text"):Connect(function() fitValueBoxWidth(ValueBox.Text) end))

			local Track = create("Frame", { Name = "SliderTrack", Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 20), BackgroundColor3 = Theme.Element, BorderSizePixel = 0, ZIndex = zBase }, Row)
			addCorner(Track, 1)
			local trackStroke = addStroke(Track, Theme.ControlBorder, 1, 0.25)
			local FillClip = create("Frame", { Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = zBase + 1 }, Track)
			addCorner(FillClip, 1)
			local Fill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = zBase + 1 }, FillClip)
			addCorner(Fill, 1)
			local fillGrad = addGradient(Fill, { Theme.AccentGradEnd, Theme.AccentGradMid, Theme.AccentGradStart }, 0)
			setThreeStopGradient(fillGrad, Theme.AccentGradEnd, Theme.AccentGradMid, Theme.AccentGradStart)

			local Knob = create("Frame", { Name = "Knob", Size = UDim2.fromOffset(6, 10), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.fromRGB(196, 198, 208), BorderSizePixel = 0, ZIndex = zBase + 3 }, Track)
			addCorner(Knob, 1)
			addStroke(Knob, Color3.fromRGB(14, 14, 18), 1, 0)
			create("Frame", { Size = UDim2.fromOffset(1, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(64, 66, 76), BorderSizePixel = 0, ZIndex = zBase + 4 }, Knob)

			bindTheme(function(T)
				lbl.TextColor3 = T.TextMain
				ValueBox.BackgroundColor3 = T.Element
				ValueBox.TextColor3 = (isDraggingThis or ValueBox:IsFocused()) and T.TextBright or T.TextValue
				vbStroke.Color = T.Inline
				Track.BackgroundColor3 = T.Element
				trackStroke.Color = T.ControlBorder
				setThreeStopGradient(fillGrad, T.AccentGradEnd, T.AccentGradMid, T.AccentGradStart)
			end)

			local HitZone = create("TextButton", { Size = UDim2.new(1, 4, 1, 8), Position = UDim2.fromOffset(-2, -4), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = zBase + 5 }, Track)
			local function getPct(val) return (maxVal == minVal) and 0 or math.clamp((val - minVal) / (maxVal - minVal), 0, 1) end
			local SliderObj = { Value = currVal }
			local displayPct, targetPct, springSpeed, springId = getPct(currVal), getPct(currVal), 16, "Slider_" .. tostring(Row)

			local function paintSlider(pct)
				Fill.Visible = (pct > 0.002)
				Fill.Size = UDim2.fromScale(pct, 1)
				Knob.Position = UDim2.new(pct, 0, 0.5, 0)
			end
			paintSlider(displayPct)

			local function driveSliderSpring()
				addSpring(springId, function(dt)
					if not Row.Parent then return true end
					displayPct += (targetPct - displayPct) * (1 - math.exp(-springSpeed * dt))
					local done = math.abs(targetPct - displayPct) < 0.0008
					if done then displayPct = targetPct end
					paintSlider(displayPct)
					return done
				end)
			end

			function SliderObj:Set(val, silent, dragMode)
				local num = tonumber(val)
				if not num then return end
				local snapped = math.clamp(roundToStep(num, minVal, step), minVal, maxVal)
				local changed = (snapped ~= self.Value)
				self.Value = snapped
				targetPct = getPct(snapped)
				springSpeed = dragMode and 28 or 15
				driveSliderSpring()
				if not ValueBox:IsFocused() then ValueBox.Text = formatNumber(snapped, step) .. suffix end
				if changed and not silent then safeCall(sCfg.Callback, snapped) end
			end
			function SliderObj:Get() return self.Value end

			ValueBox.MouseEnter:Connect(function() if not ValueBox:IsFocused() and not ActiveDrag then playTween(ValueBox, "color", 0.14, { TextColor3 = Theme.TextBright }, Enum.EasingStyle.Quad) end end)
			ValueBox.MouseLeave:Connect(function() if not ValueBox:IsFocused() and not isDraggingThis then playTween(ValueBox, "color", 0.16, { TextColor3 = Theme.TextValue }, Enum.EasingStyle.Quad) end end)
			track(ValueBox.Focused:Connect(function()
				ValueBox.Text = formatNumber(SliderObj.Value, step)
				playTween(ValueBox, "bg", 0.14, { BackgroundTransparency = 0, TextColor3 = Theme.TextBright }, Enum.EasingStyle.Quad)
				playTween(vbStroke, "stroke", 0.14, { Transparency = 0 }, Enum.EasingStyle.Quad)
			end))
			track(ValueBox.FocusLost:Connect(function()
				local parsed = parseSliderNumber(ValueBox.Text, suffix)
				if parsed then SliderObj:Set(parsed, false, false) end
				ValueBox.Text = formatNumber(SliderObj.Value, step) .. suffix
				playTween(ValueBox, "bg", 0.16, { BackgroundTransparency = 1, TextColor3 = Theme.TextValue }, Enum.EasingStyle.Quad)
				playTween(vbStroke, "stroke", 0.16, { Transparency = 1 }, Enum.EasingStyle.Quad)
			end))
			track(HitZone.InputBegan:Connect(function(input)
				if ActiveDrag then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if ValueBox:IsFocused() then ValueBox:ReleaseFocus() end
					local started = startDrag(input, function(pos)
						if Track.AbsoluteSize.X > 0 then
							SliderObj:Set(minVal + (maxVal - minVal) * math.clamp((pos.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1), false, true)
						end
					end, function()
						isDraggingThis = false
						playTween(Knob, "size", 0.18, { Size = UDim2.fromOffset(6, 10), BackgroundColor3 = Color3.fromRGB(196, 198, 208) }, Enum.EasingStyle.Quint)
						if not ValueBox:IsFocused() then playTween(ValueBox, "color", 0.18, { TextColor3 = Theme.TextValue }, Enum.EasingStyle.Quad) end
					end, true)
					if started then
						isDraggingThis = true
						playTween(Knob, "size", 0.16, { Size = UDim2.fromOffset(7, 12), BackgroundColor3 = Theme.TextBright }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						playTween(ValueBox, "color", 0.12, { TextColor3 = Theme.TextBright }, Enum.EasingStyle.Quad)
					end
				end
			end))

			if not sCfg.NoConfig then
				registerFlag(sCfg.Flag, getFlagBase(name, "slider"), { Type = "Slider", Get = function() return SliderObj:Get() end, Set = function(v) SliderObj:Set(v, false, false) end })
			end
			addEl(Row, 32, name)
			return SliderObj
		end

		--// Compact 12x12 Toggle + Smooth Fade Sub-Settings (no topbar, no X button, fixed scale)
		function TargetObj:AddToggle(tCfg)
			tCfg = tCfg or {}
			local name = tCfg.Name or tCfg.Title or "Toggle"
			local state = tCfg.Default == true

			local Row = create("Frame", {
				Name = "Toggle_" .. name,
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				LayoutOrder = #TargetObj.Elements + 1,
				ZIndex = zBase,
			}, Body)

			local Box = create("Frame", {
				Name = "ToggleBox",
				Size = UDim2.fromOffset(12, 12),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(6, 9),
				BackgroundColor3 = Theme.ToggleOffBg,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = zBase,
			}, Row)
			addCorner(Box, 2)
			local boxStroke = addStroke(Box, state and Theme.AccentGradEnd or Theme.ToggleOffEdge, 1, state and 0.40 or 0)

			local FillLayer = create("Frame", {
				Name = "FillLayer",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = state and 0 or 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = zBase + 1,
			}, Box)
			addCorner(FillLayer, 2)
			local fillGrad = addGradient(FillLayer, { Theme.AccentGradStart, Theme.AccentGradMid, Theme.AccentGradEnd }, 90)
			setThreeStopGradient(fillGrad, Theme.AccentGradStart, Theme.AccentGradMid, Theme.AccentGradEnd)

			local Label = registerText(create("TextLabel", {
				Size = UDim2.new(1, -20, 1, 0),
				Position = UDim2.fromOffset(18, 0),
				BackgroundTransparency = 1,
				Text = name,
				TextColor3 = state and Theme.TextMain or Theme.TextDim,
				FontFace = Theme.FontBold,
				TextSize = CurrentTextSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = zBase,
			}, Row))

			local AddonHolder = create("Frame", {
				Name = "AddonHolder",
				Size = UDim2.fromOffset(0, 16),
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundTransparency = 1,
				ZIndex = zBase + 2,
			}, Row)

			local AddonLayout = create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, AddonHolder)

			local HitBtn = create("TextButton", {
				Size = UDim2.new(1, 0, 1, 4),
				Position = UDim2.fromOffset(0, -2),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = zBase + 1,
			}, Row)

			local ToggleObj = { Value = state, Pickers = {}, Keybind = nil, SubSettings = nil }

			bindTheme(function(T)
				Box.BackgroundColor3 = T.ToggleOffBg
				setThreeStopGradient(fillGrad, T.AccentGradStart, T.AccentGradMid, T.AccentGradEnd)
				boxStroke.Color = ToggleObj.Value and T.AccentGradEnd or T.ToggleOffEdge
				boxStroke.Transparency = ToggleObj.Value and 0.40 or 0
				Label.TextColor3 = ToggleObj.Value and T.TextMain or T.TextDim
			end)

			HitBtn.MouseEnter:Connect(function()
				if not ToggleObj.Value then playTween(boxStroke, "stroke", 0.14, { Color = Theme.Accent, Transparency = 0.5 }, Enum.EasingStyle.Sine) end
			end)
			HitBtn.MouseLeave:Connect(function()
				if not ToggleObj.Value then playTween(boxStroke, "stroke", 0.18, { Color = Theme.ToggleOffEdge, Transparency = 0 }, Enum.EasingStyle.Sine) end
			end)

			local function refreshAddonReserve()
				local s = math.max(0.01, MainScale.Scale)
				local w = AddonLayout.AbsoluteContentSize.X / s
				local res = (w > 0) and (math.ceil(w) + 6) or 2
				Label.Size = UDim2.new(1, -(18 + res), 1, 0)
				HitBtn.Size = UDim2.new(1, -res, 1, 4)
			end
			track(AddonLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshAddonReserve))

			local function applyVisual(on, animate)
				if not animate then
					FillLayer.BackgroundTransparency = on and 0 or 1
					boxStroke.Color = on and Theme.AccentGradEnd or Theme.ToggleOffEdge
					boxStroke.Transparency = on and 0.40 or 0
					Label.TextColor3 = on and Theme.TextMain or Theme.TextDim
					return
				end
				local dur = on and 0.22 or 0.20
				playTween(FillLayer, "alpha", dur, { BackgroundTransparency = on and 0 or 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
				playTween(boxStroke, "stroke", dur, { Color = on and Theme.AccentGradEnd or Theme.ToggleOffEdge, Transparency = on and 0.40 or 0 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
				playTween(Label, "color", dur, { TextColor3 = on and Theme.TextMain or Theme.TextDim }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			end

			function ToggleObj:Set(val, silent)
				local b = (val == true)
				local changed = (self.Value ~= b)
				self.Value = b
				applyVisual(b, changed)
				if refreshKeybindListUI then refreshKeybindListUI() end
				if not silent then safeCall(tCfg.Callback, b) end
			end
			function ToggleObj:Get() return self.Value end
			track(HitBtn.Activated:Connect(function() ToggleObj:Set(not ToggleObj.Value, false) end))

			function ToggleObj:AddColorPicker(pCfg)
				if #self.Pickers >= 3 then warn("[UI] Max 3 color pickers per toggle ('" .. name .. "')."); return nil end
				local idx = #self.Pickers + 1
				local PickerObj = createColorSwatch(AddonHolder, pCfg, idx, zBase + 3)
				table.insert(self.Pickers, PickerObj)
				task.defer(refreshAddonReserve)
				if not (pCfg and pCfg.NoConfig) then
					registerFlag(pCfg and pCfg.Flag, getFlagBase(name, "cp" .. idx), { Type = "ColorPicker", Get = function() return PickerObj:GetColor() end, Set = function(col, alpha) PickerObj:SetColor(col, alpha, false) end })
				end
				return PickerObj
			end

			function ToggleObj:AddKeybind(kCfg)
				kCfg = kCfg or {}
				local KeyObj = createCompactKeybind(AddonHolder, name, kCfg, 10, zBase + 3, function() ToggleObj:Set(not ToggleObj.Value, false) end, function() return ToggleObj.Value end, refreshAddonReserve)
				self.Keybind = KeyObj
				task.defer(refreshAddonReserve)
				if not kCfg.NoConfig then
					registerFlag(kCfg.Flag, getFlagBase(name, "key"), { Type = "Keybind", Get = function() return KeyObj:Get() end, Set = function(v) KeyObj:Set(v, false) end })
				end
				return KeyObj
			end

			--// Clean Sub-Settings Popup (No Topbar, No Close X Button, Pure Smooth Fade)
			if allowSubSettings then
				function ToggleObj:AddSubSettings(subCfg)
					subCfg = subCfg or {}
					local iconAsset = subCfg.Icon or DefaultSettingsIcon
					local popW = subCfg.Width or 216
					local maxPopH = subCfg.MaxHeight or 270
					local popTitle = subCfg.Title or (name .. " Settings")

					local GearBtn = create("ImageButton", {
						Name = "SubSettingsBtn",
						Size = UDim2.fromOffset(14, 14),
						BackgroundTransparency = 1,
						Image = iconAsset,
						ImageColor3 = Theme.TextDim,
						AutoButtonColor = false,
						LayoutOrder = 20,
						ZIndex = zBase + 3,
					}, AddonHolder)

					local PopScale = create("UIScale", { Scale = CurrentScale })
					local Popup = create("Frame", {
						Name = "SubSettingsPopup_" .. name,
						Size = UDim2.fromOffset(popW, 120),
						BackgroundColor3 = Theme.Background,
						BorderSizePixel = 0,
						Active = true,
						Visible = false,
						ZIndex = 96,
					}, ScreenGui)
					PopScale.Parent = Popup
					addCorner(Popup, 3)
					local pOuter, pInline = applyDoubleBorder(Popup, Theme.Outline, Theme.Inline, 3)

					local pTitleLbl = registerText(create("TextLabel", {
						Size = UDim2.new(1, -16, 0, 20),
						Position = UDim2.fromOffset(8, 2),
						BackgroundTransparency = 1,
						Text = popTitle,
						TextColor3 = Theme.TextBright,
						FontFace = Theme.FontBold,
						TextSize = CurrentTextSize,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 97,
					}, Popup))

					local pDiv = create("Frame", {
						Size = UDim2.new(1, -12, 0, 1),
						Position = UDim2.fromOffset(6, 23),
						BackgroundColor3 = Theme.Divider,
						BorderSizePixel = 0,
						ZIndex = 97,
					}, Popup)

					local pScroll = create("ScrollingFrame", {
						Size = UDim2.new(1, -10, 1, -30),
						Position = UDim2.fromOffset(5, 27),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 2,
						ScrollBarImageColor3 = Theme.Accent,
						ScrollBarImageTransparency = 0.35,
						ScrollingDirection = Enum.ScrollingDirection.Y,
						CanvasSize = UDim2.fromOffset(0, 0),
						ZIndex = 97,
					}, Popup)

					local pBody = create("Frame", {
						Size = UDim2.new(1, -6, 0, 0),
						Position = UDim2.fromOffset(3, 2),
						BackgroundTransparency = 1,
						ZIndex = 97,
					}, pScroll)

					create("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 7),
					}, pBody)

					local SubObj = { Elements = {}, _isOpen = false, _fadeVal = 1, _fadeSnap = nil }

					local function refreshSubSize()
						local total, count = 0, 0
						for _, el in ipairs(SubObj.Elements) do
							if el.Frame.Visible then total += el.Height; count += 1 end
						end
						if count > 1 then total += (count - 1) * 7 end
						local contentH = total + 8
						Popup.Size = UDim2.fromOffset(popW, math.min(maxPopH, 32 + contentH))
						pBody.Size = UDim2.new(1, -6, 0, total)
						pScroll.CanvasSize = UDim2.fromOffset(0, contentH)
					end

					bindTheme(function(T)
						GearBtn.ImageColor3 = SubObj._isOpen and T.Accent or T.TextDim
						Popup.BackgroundColor3 = T.Background
						pOuter.Color = T.Outline
						pInline.Color = T.Inline
						pTitleLbl.TextColor3 = T.TextBright
						pDiv.BackgroundColor3 = T.Divider
						pScroll.ScrollBarImageColor3 = T.Accent
					end)

					local springId = "SubSetFade_" .. tostring(Popup)

					function SubObj:Open()
						if self._isOpen then return end
						if Window._openSubSettings and Window._openSubSettings ~= self then
							closeSubSettings(true)
						end
						Window._openSubSettings = self
						self._isOpen = true
						refreshSubSize()

						local b = getBounds()
						local ap, as = GearBtn.AbsolutePosition, GearBtn.AbsoluteSize
						local pref = Vector2.new(ap.X + as.X + 8, ap.Y - 6)
						if pref.X + popW * CurrentScale > b.X - 6 then
							pref = Vector2.new(ap.X - popW * CurrentScale - 8, ap.Y - 6)
						end
						local pos = clampPopupPos(pref, Vector2.new(popW, Popup.Size.Y.Offset), CurrentScale, b)
						Popup.Position = UDim2.fromOffset(pos.X, pos.Y)
						PopScale.Scale = CurrentScale

						playTween(GearBtn, "tint", 0.16, { ImageColor3 = Theme.Accent }, Enum.EasingStyle.Sine)

						if not self._fadeSnap then
							self._fadeSnap = captureFadeSnapshot(Popup)
							self._fadeVal = 1
						end
						Popup.Visible = true
						applyFadeSnapshot(self._fadeSnap, self._fadeVal)
						syncOverlayCatcher()

						addSpring(springId, function(dt)
							if not self._isOpen then return true end
							self._fadeVal = math.max(0, self._fadeVal - dt / 0.20)
							local eased = 1 - easeOutSine(1 - self._fadeVal)
							if self._fadeSnap then applyFadeSnapshot(self._fadeSnap, eased) end
							if self._fadeVal <= 0.001 then
								self._fadeVal = 0
								if self._fadeSnap then
									applyFadeSnapshot(self._fadeSnap, 0)
									self._fadeSnap = nil
								end
								return true
							end
							return false
						end)
					end

					function SubObj:Close(instant)
						if not self._isOpen and not Popup.Visible then return end
						self._isOpen = false
						removeSpring(springId)
						playTween(GearBtn, "tint", 0.16, { ImageColor3 = Theme.TextDim }, Enum.EasingStyle.Sine)
						if Window._openSubSettings == self then Window._openSubSettings = nil end
						PopScale.Scale = CurrentScale
						if instant then
							Popup.Visible = false
							if self._fadeSnap then applyFadeSnapshot(self._fadeSnap, 0); self._fadeSnap = nil end
							self._fadeVal = 1
							return
						end
						closeColorPopup(true)
						closeDropdown(true)
						if not self._fadeSnap then
							self._fadeSnap = captureFadeSnapshot(Popup)
							self._fadeVal = 0
						end
						addSpring(springId, function(dt)
							if self._isOpen then return true end
							self._fadeVal = math.min(1, self._fadeVal + dt / 0.16)
							local eased = easeOutSine(self._fadeVal)
							if self._fadeSnap then applyFadeSnapshot(self._fadeSnap, eased) end
							if self._fadeVal >= 0.999 then
								self._fadeVal = 1
								Popup.Visible = false
								if self._fadeSnap then
									applyFadeSnapshot(self._fadeSnap, 0)
									self._fadeSnap = nil
								end
								return true
							end
							return false
						end)
					end

					table.insert(ResizeUpdaters, function()
						PopScale.Scale = CurrentScale
						if SubObj._isOpen then SubObj:Close(true) end
					end)

					GearBtn.MouseEnter:Connect(function() if not SubObj._isOpen then playTween(GearBtn, "tint", 0.12, { ImageColor3 = Theme.TextBright }, Enum.EasingStyle.Quad) end end)
					GearBtn.MouseLeave:Connect(function() if not SubObj._isOpen then playTween(GearBtn, "tint", 0.14, { ImageColor3 = Theme.TextDim }, Enum.EasingStyle.Quad) end end)

					track(GearBtn.Activated:Connect(function()
						if SubObj._isOpen then
							SubObj:Close(false)
							syncOverlayCatcher()
						else
							SubObj:Open()
						end
					end))

					attachControlBuilders(
						SubObj,
						pBody,
						function(eName, suffix) return getFlagBase(name .. "_sub_" .. tostring(eName), suffix) end,
						refreshSubSize,
						98,
						false
					)

					task.defer(refreshAddonReserve)
					self.SubSettings = SubObj
					return SubObj
				end
			end

			if not tCfg.NoConfig then
				registerFlag(tCfg.Flag, getFlagBase(name, "toggle"), { Type = "Toggle", Get = function() return ToggleObj:Get() end, Set = function(v) ToggleObj:Set(v, false) end })
			end

			addEl(Row, 18, name)
			return ToggleObj
		end
	end

	--// Window Clamping & Dragging
	local function clampFrameToBounds(frame, scale)
		local b = getBounds()
		local fullW, fullH = frame.Size.X.Offset * scale, frame.Size.Y.Offset * scale
		local halfW, halfH = fullW * frame.AnchorPoint.X, fullH * frame.AnchorPoint.Y
		local absX = frame.Position.X.Scale * b.X + frame.Position.X.Offset
		local absY = frame.Position.Y.Scale * b.Y + frame.Position.Y.Offset
		local minX, maxX = halfW + 2, math.max(halfW + 2, b.X - (fullW - halfW) - 2)
		local minY, maxY = halfH + 2, math.max(halfH + 2, b.Y - (fullH - halfH) - 2)
		frame.Position = UDim2.fromOffset(math.clamp(absX, minX, maxX), math.clamp(absY, minY, maxY))
	end

	local function bindWindowDrag(target)
		track(target.InputBegan:Connect(function(input)
			if not IsWindowOpen or ActiveDrag then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local startPos, b = input.Position, getBounds()
			local baseX = MainFrame.Position.X.Scale * b.X + MainFrame.Position.X.Offset
			local baseY = MainFrame.Position.Y.Scale * b.Y + MainFrame.Position.Y.Offset
			local closedOnDrag = false
			startDrag(input, function(currPos)
				local d = currPos - startPos
				if d.Magnitude > 3 then
					HasUserDraggedWindow = true
					if not closedOnDrag then closedOnDrag = true; closeOverlays(false) end
				end
				MainFrame.Position = UDim2.fromOffset(baseX + d.X, baseY + d.Y)
				clampFrameToBounds(MainFrame, CurrentScale)
			end, nil, false)
		end))
	end
	bindWindowDrag(TitleLabel)
	bindWindowDrag(HeaderBar)

	makeDraggableHUD(FloatBtn, function()
		Window:Toggle()
	end)

	--// Public HUD, TextSize & Theme API
	function Window:SetBackdropEnabled(state)
		BackdropEnabled = (state == true)
		if IsWindowOpen then applyBackdropFade(winFadeVal) else BackdropFrame.Visible = false end
	end
	function Window:SetWatermarkEnabled(state)
		WatermarkEnabled = (state == true)
		WatermarkFrame.Visible = WatermarkEnabled
		if WatermarkEnabled then updateWatermarkText() end
	end
	function Window:SetKeybindListEnabled(state)
		KeybindListEnabled = (state == true)
		refreshKeybindListUI()
	end
	function Window:SetCustomTextSizeEnabled(state)
		CustomTextSizeEnabled = (state == true)
		applyAllTextSizes()
	end
	function Window:SetTextSize(size)
		local num = tonumber(size)
		if not num then return end
		CustomTextSizeValue = math.clamp(math.floor(num + 0.5), 8, 18)
		if CustomTextSizeEnabled then
			applyAllTextSizes()
		end
	end
	function Window:GetTextSize()
		return CurrentTextSize
	end
	function Window:SetThemeColor(key, color, fromPicker)
		if CoreTheme[key] == nil or typeof(color) ~= "Color3" then return end
		CoreTheme[key] = color
		refreshAllThemeBindings()
		if not fromPicker and ThemePickers[key] then ThemePickers[key]:SetColor(color, 1, true) end
	end
	function Window:ApplyThemePreset(presetName)
		local preset = THEME_PRESETS[presetName]
		if not preset then return false end
		for k, col in pairs(preset) do CoreTheme[k] = col end
		refreshAllThemeBindings()
		for k, picker in pairs(ThemePickers) do if preset[k] then picker:SetColor(preset[k], 1, true) end end
		return true
	end
	function Window:GetCoreTheme()
		local copy = {}
		for k, v in pairs(CoreTheme) do copy[k] = v end
		return copy
	end

	function Window:ExportConfigData()
		local flagsData = {}
		for key, entry in pairs(Flags) do
			local ok, val = pcall(entry.Get)
			if ok then
				if entry.Type == "ColorPicker" then
					local col, alpha = entry.Get()
					flagsData[key] = { r = col.R, g = col.G, b = col.B, a = alpha }
				elseif entry.Type == "MultiDropdown" then flagsData[key] = shallowCopyArray(val)
				elseif entry.Type == "Keybind" then flagsData[key] = (typeof(val) == "EnumItem") and val.Name or "None"
				else flagsData[key] = val end
			end
		end
		local themeData = {}
		for k, c in pairs(CoreTheme) do themeData[k] = colorToHex(c) end
		return { version = 1, theme = themeData, flags = flagsData }
	end

	function Window:ApplyConfigData(data)
		if type(data) ~= "table" then return end
		if type(data.theme) == "table" then
			for k, hex in pairs(data.theme) do
				local col = parseHex(hex)
				if col and CoreTheme[k] ~= nil then self:SetThemeColor(k, col, false) end
			end
		end
		if type(data.flags) == "table" then
			for key, val in pairs(data.flags) do
				local entry = Flags[key]
				if entry and entry.Set then
					if entry.Type == "ColorPicker" and type(val) == "table" then
						pcall(entry.Set, Color3.new(math.clamp(tonumber(val.r) or 1, 0, 1), math.clamp(tonumber(val.g) or 1, 0, 1), math.clamp(tonumber(val.b) or 1, 0, 1)), math.clamp(tonumber(val.a) or 1, 0, 1))
					elseif entry.Type == "Keybind" then pcall(entry.Set, resolveKeyCode(val))
					else pcall(entry.Set, val) end
				end
			end
		end
		applyAllTextSizes()
		refreshKeybindListUI()
	end

	local function updateBreadcrumb()
		local t = Window.ActiveTab
		if not t then BreadcrumbLabel.Text = ""; return end
		BreadcrumbLabel.Text = (#t.SubTabs > 1 and t.ActiveSubTab) and (t.Name .. "  >  " .. t.ActiveSubTab.Name) or t.Name
	end
	local function updateSubBarVisibility()
		for _, t in ipairs(Window.Tabs) do t.SubScroll.Visible = (t == Window.ActiveTab) and (#t.SubTabs > 1) end
		updateBreadcrumb()
	end
	local function enforcePageVisibility() updateSubBarVisibility(); flushPageSlides() end

	local function applySearchFilter(resetScroll, force)
		local raw = SearchInput.Text or ""
		ClearSearchBtn.Visible = (#raw > 0)
		local query = string.lower(raw:match("^%s*(.-)%s*$") or "")
		local t = Window.ActiveTab
		if not t or not t.ActiveSubTab then EmptySearchLabel.Visible = false; return end
		local sub = t.ActiveSubTab
		if not force and sub._lastQuery == query then EmptySearchLabel.Visible = (query ~= "" and sub._lastVisibleCount == 0); return end
		local visibleTotal = 0
		for _, sec in ipairs(sub.Sections) do
			local match = 0
			for _, el in ipairs(sec.Elements) do
				local show = (query == "") or (string.find(el.SearchKey, query, 1, true) ~= nil)
				el.Frame.Visible = show
				if show then match += 1 end
			end
			sec.Frame.Visible = (match > 0) or (query == "")
			sec:_refreshHeight(true)
			visibleTotal += match
		end
		sub:_refreshCanvas()
		sub._lastQuery, sub._lastVisibleCount = query, visibleTotal
		if resetScroll then sub.Scroll.CanvasPosition = Vector2.new(0, 0) end
		EmptySearchLabel.Visible = (query ~= "" and visibleTotal == 0)
	end

	track(SearchInput:GetPropertyChangedSignal("Text"):Connect(function() applySearchFilter(true, false) end))
	track(ClearSearchBtn.Activated:Connect(function() SearchInput.Text = "" end))

	local function onResize()
		CurrentScale   = computeScale()
		FloatBaseScale = math.clamp(CurrentScale * 1.15, 0.78, 1.0)
		HudBaseScale   = math.clamp(CurrentScale * 1.05, 0.74, 1.0)
		MainScale.Scale = CurrentScale
		PopupScale.Scale, DropScale.Scale, FloatScale.Scale, HudScale.Scale, KbScale.Scale = CurrentScale, CurrentScale, FloatBaseScale, HudBaseScale, HudBaseScale
		clampFloatBtn()
		if HasUserDraggedWindow then clampFrameToBounds(MainFrame, CurrentScale) else MainFrame.Position = UDim2.fromScale(0.5, 0.5) end
		for _, fn in ipairs(ResizeUpdaters) do safeCall(fn) end
		if ColorPopup.Visible or DropPanel.Visible then closeOverlays(true) end
	end

	track(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(onResize))
	local camConn
	local function hookCam()
		if camConn then camConn:Disconnect() end
		local cam = Workspace.CurrentCamera
		if cam then camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(onResize); track(camConn) end
	end
	hookCam()
	track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() hookCam(); onResize() end))

	track(UserInputService.InputBegan:Connect(function(input, gp)
		if ActiveKeybindListener or gp then return end
		if ToggleKey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == ToggleKey then Window:Toggle() end
	end))

	function Window:SetVisible(state)
		local targetOpen = (state == true)
		if targetOpen == IsWindowOpen then return end
		IsWindowOpen = targetOpen
		if ActiveKeybindListener and not targetOpen then ActiveKeybindListener:Cancel() end
		MainScale.Scale = CurrentScale
		if targetOpen then
			if not winFadeSnap then winFadeSnap = captureFadeSnapshot(MainFrame); winFadeVal = 1 end
			MainFrame.Visible = true
			applyFadeSnapshot(winFadeSnap, winFadeVal)
			applyBackdropFade(winFadeVal)
			addSpring("WindowFade", function(dt)
				winFadeVal = math.max(0, winFadeVal - dt / 0.20)
				local eased = 1 - easeOutQuart(1 - winFadeVal)
				if winFadeSnap then applyFadeSnapshot(winFadeSnap, eased) end
				applyBackdropFade(eased)
				if winFadeVal <= 0.001 then
					winFadeVal = 0; applyBackdropFade(0)
					if winFadeSnap then applyFadeSnapshot(winFadeSnap, 0); winFadeSnap = nil end
					return true
				end
				return false
			end)
		else
			cancelActiveDrag(); closeOverlays(true); flushPageSlides()
			if SearchInput:IsFocused() then SearchInput:ReleaseFocus() end
			playTween(searchStroke, "color", 0.12, { Color = Theme.ControlBorder })
			if not winFadeSnap then winFadeSnap = captureFadeSnapshot(MainFrame); winFadeVal = 0 end
			addSpring("WindowFade", function(dt)
				winFadeVal = math.min(1, winFadeVal + dt / 0.16)
				local eased = easeOutCubic(winFadeVal)
				if winFadeSnap then applyFadeSnapshot(winFadeSnap, eased) end
				applyBackdropFade(eased)
				if winFadeVal >= 0.999 then
					winFadeVal = 1; MainFrame.Visible = false; applyBackdropFade(1)
					if winFadeSnap then applyFadeSnapshot(winFadeSnap, 0); winFadeSnap = nil end
					return true
				end
				return false
			end)
		end
	end
	function Window:Toggle() self:SetVisible(not IsWindowOpen) end

	--// Tabs & SubTabs
	function Window:AddTab(name)
		local Tab = { Name = name or "Tab", SubTabs = {}, ActiveSubTab = nil }
		local TabBtn = registerText(create("TextButton", { Name = "Tab_" .. Tab.Name, Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = Tab.Name, TextColor3 = Theme.TextDim, FontFace = Theme.FontBold, TextSize = CurrentTextSize, AutoButtonColor = false, LayoutOrder = #Window.Tabs + 1 }, TabScroll))
		bindTheme(function(T) TabBtn.TextColor3 = (Window.ActiveTab == Tab) and T.TextBright or T.TextDim end)
		TabBtn.MouseEnter:Connect(function() if Window.ActiveTab ~= Tab then playTween(TabBtn, "color", 0.14, { TextColor3 = Theme.TextMain }, Enum.EasingStyle.Quad) end end)
		TabBtn.MouseLeave:Connect(function() if Window.ActiveTab ~= Tab then playTween(TabBtn, "color", 0.16, { TextColor3 = Theme.TextDim }, Enum.EasingStyle.Quad) end end)

		local SubTabScroll = create("ScrollingFrame", { Name = "SubTabs_" .. Tab.Name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.fromOffset(0, 0), Visible = false }, SubTabHolder)
		local SubTabLayout = create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, SubTabScroll)
		bindSmartRightAlign(SubTabScroll, SubTabLayout)

		local function selectSubTab(sub, userInitiated)
			if Tab.ActiveSubTab == sub then return end
			local isTabActive = (Window.ActiveTab == Tab)
			local oldSub = Tab.ActiveSubTab
			local dir = ((findIndex(Tab.SubTabs, sub) or 1) >= (oldSub and findIndex(Tab.SubTabs, oldSub) or 1)) and 1 or -1
			if oldSub then
				if userInitiated and isTabActive then playTween(oldSub.Button, "color", 0.16, { TextColor3 = Theme.TextDim }, Enum.EasingStyle.Quad) else oldSub.Button.TextColor3 = Theme.TextDim end
			end
			Tab.ActiveSubTab = sub
			if userInitiated and isTabActive then closeOverlays(false); playTween(sub.Button, "color", 0.16, { TextColor3 = Theme.TextBright }, Enum.EasingStyle.Quad) else sub.Button.TextColor3 = Theme.TextBright end
			if isTabActive then
				updateSubBarVisibility()
				if userInitiated and oldSub then
					if SearchInput.Text ~= "" then SearchInput.Text = "" else applySearchFilter(false, false) end
					startPageSlide(oldSub.Scroll, sub.Scroll, dir)
				else
					enforcePageVisibility()
				end
			end
		end

		function Tab:AddSubTab(subName)
			local SubTab = { Name = subName or "General", Sections = {}, _lastQuery = "", _lastVisibleCount = 0 }
			local SubBtn = registerText(create("TextButton", { Name = "Sub_" .. SubTab.Name, Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = SubTab.Name, TextColor3 = Theme.TextDim, FontFace = Theme.FontBold, TextSize = CurrentTextSize, AutoButtonColor = false, LayoutOrder = #Tab.SubTabs + 1 }, SubTabScroll))
			bindTheme(function(T) SubBtn.TextColor3 = (Tab.ActiveSubTab == SubTab) and T.TextBright or T.TextDim end)
			SubBtn.MouseEnter:Connect(function() if Tab.ActiveSubTab ~= SubTab then playTween(SubBtn, "color", 0.14, { TextColor3 = Theme.TextMain }, Enum.EasingStyle.Quad) end end)
			SubBtn.MouseLeave:Connect(function() if Tab.ActiveSubTab ~= SubTab then playTween(SubBtn, "color", 0.16, { TextColor3 = Theme.TextDim }, Enum.EasingStyle.Quad) end end)

			local Scroll = create("ScrollingFrame", { Name = "Page_" .. Tab.Name .. "_" .. SubTab.Name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Accent, ScrollBarImageTransparency = 0.35, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.fromOffset(0, 0), Visible = false }, BodyArea)
			bindTheme(function(T) Scroll.ScrollBarImageColor3 = T.Accent end)

			local LeftCol = create("Frame", { Name = "LeftColumn", Size = UDim2.new(0.5, -15, 0, 0), Position = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, Scroll)
			local LeftLayout = create("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, LeftCol)
			local RightCol = create("Frame", { Name = "RightColumn", Size = UDim2.new(0.5, -15, 0, 0), Position = UDim2.new(0.5, 5, 0, 10), BackgroundTransparency = 1 }, Scroll)
			local RightLayout = create("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, RightCol)

			function SubTab:_refreshCanvas()
				local lh, lc, rh, rc = 0, 0, 0, 0
				for _, s in ipairs(self.Sections) do
					if s.Frame.Visible then
						if s.Side == "Right" then rh += s.Frame.Size.Y.Offset; rc += 1 else lh += s.Frame.Size.Y.Offset; lc += 1 end
					end
				end
				if lc > 1 then lh += (lc - 1) * 10 end
				if rc > 1 then rh += (rc - 1) * 10 end
				LeftCol.Size = UDim2.new(0.5, -15, 0, lh)
				RightCol.Size = UDim2.new(0.5, -15, 0, rh)
				Scroll.CanvasSize = UDim2.fromOffset(0, math.max(lh, rh) + 22)
			end
			track(LeftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() SubTab:_refreshCanvas() end))
			track(RightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() SubTab:_refreshCanvas() end))

			SubTab.Button, SubTab.Scroll, SubTab.LeftCol, SubTab.RightCol = SubBtn, Scroll, LeftCol, RightCol

			function SubTab:AddSection(secTitle, side)
				local targetSide = (side == "Right" or side == "right" or side == 2) and "Right" or "Left"
				local colParent = (targetSide == "Right") and RightCol or LeftCol
				local Section = { Title = secTitle or "Section", Side = targetSide, Elements = {} }
				local SecFrame = create("Frame", { Name = "Section_" .. Section.Title, Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.SectionBg, BorderSizePixel = 0, LayoutOrder = #SubTab.Sections + 1 }, colParent)
				addCorner(SecFrame, 3)
				local secStroke = addStroke(SecFrame, Theme.SectionBorder, 1, 0)
				local secHeaderLbl = registerText(create("TextLabel", { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 1), BackgroundTransparency = 1, Text = Section.Title, TextColor3 = Theme.TextBright, FontFace = Theme.FontBold, TextSize = CurrentTextSize, TextXAlignment = Enum.TextXAlignment.Left }, SecFrame))
				local secDiv = create("Frame", { Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 27), BackgroundColor3 = Theme.Divider, BorderSizePixel = 0 }, SecFrame)
				bindTheme(function(T) SecFrame.BackgroundColor3 = T.SectionBg; secStroke.Color = T.SectionBorder; secHeaderLbl.TextColor3 = T.TextBright; secDiv.BackgroundColor3 = T.Divider end)

				local Body = create("Frame", { Name = "Body", Size = UDim2.new(1, -20, 1, -36), Position = UDim2.fromOffset(10, 34), BackgroundTransparency = 1 }, SecFrame)
				create("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, Body)

				function Section:_refreshHeight(skipCanvas)
					local total, count = 0, 0
					for _, el in ipairs(self.Elements) do if el.Frame.Visible then total += el.Height; count += 1 end end
					if count > 1 then total += (count - 1) * 7 end
					SecFrame.Size = UDim2.new(1, 0, 0, 34 + total + 10)
					if not skipCanvas then SubTab:_refreshCanvas() end
				end
				Section.Frame = SecFrame
				attachControlBuilders(Section, Body, function(elemName, suffix) return string.format("%s/%s/%s/%s_%s", Tab.Name, SubTab.Name, Section.Title, tostring(elemName), suffix) end, function() Section:_refreshHeight() end, 12, true)
				table.insert(SubTab.Sections, Section)
				return Section
			end

			track(SubBtn.Activated:Connect(function() selectSubTab(SubTab, true) end))
			table.insert(Tab.SubTabs, SubTab)
			if #Tab.SubTabs == 1 then selectSubTab(SubTab, false) elseif Window.ActiveTab == Tab then updateSubBarVisibility() end
			return SubTab
		end

		function Tab:AddSection(secTitle, side)
			if #self.SubTabs == 0 then self:AddSubTab("General") end
			return (self.ActiveSubTab or self.SubTabs[1]):AddSection(secTitle, side)
		end

		local function selectTab(userInitiated)
			if Window.ActiveTab == Tab then return end
			local oldTab = Window.ActiveTab
			local dir = ((findIndex(Window.Tabs, Tab) or 1) >= (oldTab and findIndex(Window.Tabs, oldTab) or 1)) and 1 or -1
			local oldScroll = oldTab and oldTab.ActiveSubTab and oldTab.ActiveSubTab.Scroll or nil
			if userInitiated then closeOverlays(false) end
			if oldTab then
				if userInitiated then playTween(oldTab.Button, "color", 0.16, { TextColor3 = Theme.TextDim }, Enum.EasingStyle.Quad) else oldTab.Button.TextColor3 = Theme.TextDim end
			end
			Window.ActiveTab = Tab
			if userInitiated then playTween(TabBtn, "color", 0.16, { TextColor3 = Theme.TextBright }, Enum.EasingStyle.Quad) else TabBtn.TextColor3 = Theme.TextBright end
			if not Tab.ActiveSubTab and Tab.SubTabs[1] then Tab.ActiveSubTab = Tab.SubTabs[1]; Tab.SubTabs[1].Button.TextColor3 = Theme.TextBright end
			local newScroll = Tab.ActiveSubTab and Tab.ActiveSubTab.Scroll or nil
			if userInitiated and oldScroll and newScroll then
				updateSubBarVisibility()
				if SearchInput.Text ~= "" then SearchInput.Text = "" else applySearchFilter(false, false) end
				startPageSlide(oldScroll, newScroll, dir)
			else
				enforcePageVisibility()
			end
		end

		Tab.Button, Tab.SubScroll = TabBtn, SubTabScroll
		track(TabBtn.Activated:Connect(function() selectTab(true) end))
		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then selectTab(false) end
		return Tab
	end

	function Window:AddSettingsSections(settingsTab)
		local sub = settingsTab:AddSubTab("General")
		local themeSec = sub:AddSection("Theming", "Left")
		themeSec:AddDropdown({
			Name = "Theme Preset",
			Options = THEME_PRESET_ORDER,
			Default = (config.Preset and THEME_PRESETS[config.Preset]) and config.Preset or "Octohook",
			NoConfig = true,
			Callback = function(presetName) Window:ApplyThemePreset(presetName) end,
		})
		for _, item in ipairs({
			{ Key = "Outline", Label = "Outline" }, { Key = "Inline", Label = "Inline" },
			{ Key = "Element", Label = "Element" }, { Key = "Text", Label = "Text" },
			{ Key = "TextDim", Label = "Text Dim" }, { Key = "Background", Label = "Background" },
			{ Key = "Accent", Label = "Accent" },
		}) do
			ThemePickers[item.Key] = themeSec:AddColorPicker({ Name = item.Label, Default = CoreTheme[item.Key], Alpha = 1, NoConfig = true, Callback = function(col) Window:SetThemeColor(item.Key, col, true) end })
		end

		local notifySec = sub:AddSection("Notifications", "Left")
		notifySec:AddDropdown({
			Name = "Side",
			Options = { "Left", "Right", "Center" },
			Default = NotifySide,
			Flag = "ui_notify_side",
			Callback = function(side) Window:SetNotifySide(side) end,
		})
		notifySec:AddSlider({
			Name = "Time",
			Min = 1,
			Max = 8,
			Step = 0.5,
			Default = NotifyDuration,
			Suffix = "s",
			Flag = "ui_notify_time",
			Callback = function(val) Window:SetNotifyDuration(val) end,
		})
		notifySec:AddButton({
			Name = "Send Now",
			Callback = function()
				Window:Notify({
					Title = TitleText,
					Content = string.format("Notification test (%s • %.1fs)", NotifySide, NotifyDuration),
					Duration = NotifyDuration,
				})
			end,
		})

		local cfgSec = sub:AddSection("Config", "Right")
		local initialList = ConfigStore:List()
		local cfgDrop = cfgSec:AddDropdown({ Name = "Saved Configs", Options = initialList, Default = initialList[1] or "", NoConfig = true })
		local cfgNameBox = cfgSec:AddTextbox({ Name = "Config Name", Placeholder = "Enter config name...", Default = "", NoConfig = true })
		local statusLbl
		local function setStatus(msg) if statusLbl then statusLbl:SetText("Status: " .. msg) end end
		local function refreshList(selectName) cfgDrop:SetOptions(ConfigStore:List(), true); if selectName then cfgDrop:Set(selectName, true) end end
		cfgSec:AddButton({
			Name = "Create",
			Callback = function()
				local nm = sanitizeConfigName(cfgNameBox:Get())
				if nm == "" then setStatus("Enter a config name"); return end
				local ok, msg = ConfigStore:Save(nm, Window:ExportConfigData())
				if ok then refreshList(nm); cfgNameBox:Set("", true); setStatus("Created '" .. nm .. "'") else setStatus(tostring(msg or "Create failed")) end
			end,
		})
		cfgSec:AddButtonRow({
			{ Name = "Load", Callback = function() local sel = cfgDrop:Get(); if not sel or sel == "" then setStatus("No config selected"); return end; local data, err = ConfigStore:Load(sel); if data then Window:ApplyConfigData(data); setStatus("Loaded '" .. sel .. "'") else setStatus(tostring(err or "Load failed")) end end },
			{ Name = "Delete", Danger = true, Callback = function() local sel = cfgDrop:Get(); if not sel or sel == "" then setStatus("No config selected"); return end; if ConfigStore:Delete(sel) then refreshList(nil); setStatus("Deleted '" .. sel .. "'") else setStatus("Not found") end end },
			{ Name = "Update", Callback = function() local sel = cfgDrop:Get(); if not sel or sel == "" then setStatus("No config selected"); return end; local ok, msg = ConfigStore:Save(sel, Window:ExportConfigData()); if ok then setStatus("Updated '" .. sel .. "'") else setStatus(tostring(msg or "Update failed")) end end },
		})
		statusLbl = cfgSec:AddLabel("Status: Ready (" .. (ConfigStore.IsFileMode and "file" or "memory") .. ")")

		local menuSec = sub:AddSection("Menu", "Right")
		menuSec:AddToggle({ Name = "Dark Backdrop", Default = BackdropEnabled, Flag = "ui_backdrop", Callback = function(v) Window:SetBackdropEnabled(v) end })
		menuSec:AddToggle({ Name = "Show Watermark", Default = WatermarkEnabled, Flag = "ui_watermark", Callback = function(v) Window:SetWatermarkEnabled(v) end })
		menuSec:AddToggle({ Name = "Show Keybind List", Default = KeybindListEnabled, Flag = "ui_keybindlist", Callback = function(v) Window:SetKeybindListEnabled(v) end })
		menuSec:AddToggle({ Name = "Custom Text Size", Default = CustomTextSizeEnabled, Flag = "ui_custom_text_size", Callback = function(v) Window:SetCustomTextSizeEnabled(v) end })
		menuSec:AddSlider({ Name = "Text Size", Min = 8, Max = 18, Step = 1, Default = CustomTextSizeValue, Suffix = "px", Flag = "ui_text_size", Callback = function(v) Window:SetTextSize(v) end })
		menuSec:AddKeybind({ Name = "Toggle Key", Default = ToggleKey, Flag = "menu_toggle_key", HideInList = true, ChangedCallback = function(newKey) ToggleKey = newKey end })
		menuSec:AddButtonRow({
			{ Name = "Hide UI", Callback = function() Window:SetVisible(false) end },
			{ Name = "Destroy UI", Danger = true, Callback = function() Library:Destroy() end },
		})
		return sub
	end

	function Library:Destroy()
		if Destroyed then return end
		Destroyed = true
		if ActiveKeybindListener then ActiveKeybindListener:Cancel() end
		cancelActiveDrag(); closeOverlays(true); flushPageSlides()
		winFadeSnap = nil
		table.clear(ActiveNotifs)
		table.clear(Springs)
		for _, conn in ipairs(Connections) do pcall(function() conn:Disconnect() end) end
		table.clear(Connections); table.clear(ThemeBindings); table.clear(ResizeUpdaters); table.clear(TextFitUpdaters); table.clear(Flags); table.clear(KeybindEntries)
		if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
		if BackdropGui and BackdropGui.Parent then BackdropGui:Destroy() end
		ENV.__MOTH_UILIB_CLEANUP__ = nil
	end

	ENV.__MOTH_UILIB_CLEANUP__ = function() Library:Destroy() end
	return Window
end

return Library
