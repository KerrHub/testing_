-- Kerr Hub Glassmorphism UI Framework (Desktop + Mobile Responsive)
-- Includes: Custom Logo, Live Search Bar, Frosted Glass Transparency,
-- Fullscreen & Phone Support, Live Glass Transparency Slider, and Accent Theme Switcher

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local function getParentGui()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local Theme = {
	GlassMain = Color3.fromRGB(16, 18, 26),
	GlassMainTrans = 0.22,

	GlassSidebar = Color3.fromRGB(12, 14, 20),
	GlassSidebarTrans = 0.18,

	GlassCard = Color3.fromRGB(28, 32, 46),
	GlassCardTrans = 0.34,

	GlassInput = Color3.fromRGB(20, 23, 34),
	GlassInputTrans = 0.25,

	Accent = Color3.fromRGB(99, 102, 241),
	AccentBright = Color3.fromRGB(139, 92, 246),
	AccentSoft = Color3.fromRGB(67, 56, 202),

	TextPrimary = Color3.fromRGB(245, 247, 255),
	TextMuted = Color3.fromRGB(162, 170, 192),

	GlassBorder = Color3.fromRGB(255, 255, 255),
	GlassBorderTrans = 0.84,

	On = Color3.fromRGB(52, 211, 153),
	Off = Color3.fromRGB(60, 66, 86),
}

local AccentPresets = {
	{
		Name = "Indigo",
		Accent = Color3.fromRGB(99, 102, 241),
		AccentBright = Color3.fromRGB(139, 92, 246),
		AccentSoft = Color3.fromRGB(67, 56, 202),
	},
	{
		Name = "Emerald",
		Accent = Color3.fromRGB(16, 185, 129),
		AccentBright = Color3.fromRGB(52, 211, 153),
		AccentSoft = Color3.fromRGB(6, 95, 70),
	},
	{
		Name = "Rose",
		Accent = Color3.fromRGB(244, 63, 94),
		AccentBright = Color3.fromRGB(251, 113, 133),
		AccentSoft = Color3.fromRGB(159, 18, 57),
	},
	{
		Name = "Amber",
		Accent = Color3.fromRGB(245, 158, 11),
		AccentBright = Color3.fromRGB(251, 191, 36),
		AccentSoft = Color3.fromRGB(146, 64, 14),
	},
	{
		Name = "Cyan",
		Accent = Color3.fromRGB(6, 182, 212),
		AccentBright = Color3.fromRGB(34, 211, 238),
		AccentSoft = Color3.fromRGB(21, 94, 117),
	},
}

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function makeCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = parent
	return c
end

local function makeGlassStroke(parent, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = Theme.GlassBorder
	s.Transparency = transparency or Theme.GlassBorderTrans
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function buildCustomLogo(parent, customImageId)
	local logoBox = Instance.new("Frame")
	logoBox.Name = "KerrLogo"
	logoBox.Size = UDim2.new(0, 32, 0, 32)
	logoBox.BackgroundColor3 = Theme.Accent
	logoBox.BackgroundTransparency = 0.1
	logoBox.BorderSizePixel = 0
	logoBox.Parent = parent
	makeCorner(logoBox, 8)
	makeGlassStroke(logoBox, 0.55, 1)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Accent),
		ColorSequenceKeypoint.new(1, Theme.AccentBright),
	})
	grad.Rotation = 45
	grad.Parent = logoBox

	if customImageId and customImageId ~= "" then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(1, -4, 1, -4)
		img.Position = UDim2.new(0, 2, 0, 2)
		img.BackgroundTransparency = 1
		img.Image = customImageId
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = logoBox
		return logoBox, grad
	end

	local diamond = Instance.new("Frame")
	diamond.Size = UDim2.new(0, 16, 0, 16)
	diamond.Position = UDim2.new(0.5, -8, 0.5, -8)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	diamond.BackgroundTransparency = 0.82
	diamond.BorderSizePixel = 0
	diamond.Parent = logoBox
	makeCorner(diamond, 3)

	local kText = Instance.new("TextLabel")
	kText.Size = UDim2.new(1, 0, 1, 0)
	kText.BackgroundTransparency = 1
	kText.Text = "K"
	kText.Font = Enum.Font.GothamBlack
	kText.TextSize = 17
	kText.TextColor3 = Color3.fromRGB(255, 255, 255)
	kText.Parent = logoBox

	return logoBox, grad
end

local function makeDraggable(dragHandle, targetFrame, canDragFn)
	local dragging = false
	local dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if canDragFn and not canDragFn() then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local KerrGlassUI = {}
KerrGlassUI.__index = KerrGlassUI

function KerrGlassUI.new(config)
	config = config or {}
	local titleText = config.Title or "KERR HUB"
	local subText = config.Subtitle or "wtf.biyxznd"
	local logoImage = config.LogoId or ""
	local glassOpacity = math.clamp(config.Transparency or Theme.GlassMainTrans, 0, 0.85)

	Theme.GlassMainTrans = glassOpacity

	local gui = Instance.new("ScreenGui")
	gui.Name = "KerrHubGlassUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = getParentGui()

	local isMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

	local defaultWidth = 650
	local defaultHeight = 420

	local main = Instance.new("Frame")
	main.Name = "GlassWindow"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Size = UDim2.new(0, defaultWidth, 0, defaultHeight)
	main.Position = UDim2.new(0.5, 0, 0.5, 0)
	main.BackgroundColor3 = Theme.GlassMain
	main.BackgroundTransparency = Theme.GlassMainTrans
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = gui
	makeCorner(main, 14)
	makeGlassStroke(main, 0.78, 1.2)

	local glassSheen = Instance.new("UIGradient")
	glassSheen.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(215, 222, 245)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 195, 225)),
	})
	glassSheen.Rotation = 125
	glassSheen.Parent = main

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = main

	local isFullscreen = false
	local isMinimized = false
	local savedPos = main.Position

	local function updateResponsiveScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		if isFullscreen then
			uiScale.Scale = 1
			main.Size = UDim2.new(1, -24, 1, -24)
			main.Position = UDim2.new(0.5, 0, 0.5, 0)
			return
		end

		local targetW = defaultWidth
		local targetH = isMinimized and 52 or defaultHeight
		main.Size = UDim2.new(0, targetW, 0, targetH)

		local scaleX = (vp.X - 24) / targetW
		local scaleY = (vp.Y - 24) / defaultHeight
		local fitScale = math.min(1, scaleX, scaleY)
		uiScale.Scale = math.max(0.55, fitScale)
	end

	updateResponsiveScale()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
	end

	-- Top Header
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 52)
	header.BackgroundColor3 = Theme.GlassSidebar
	header.BackgroundTransparency = math.clamp(Theme.GlassMainTrans - 0.04, 0, 0.85)
	header.BorderSizePixel = 0
	header.Parent = main

	local headerDivider = Instance.new("Frame")
	headerDivider.Size = UDim2.new(1, 0, 0, 1)
	headerDivider.Position = UDim2.new(0, 0, 1, -1)
	headerDivider.BackgroundColor3 = Theme.GlassBorder
	headerDivider.BackgroundTransparency = Theme.GlassBorderTrans
	headerDivider.BorderSizePixel = 0
	headerDivider.Parent = header

	local logo, logoGrad = buildCustomLogo(header, logoImage)
	logo.Position = UDim2.new(0, 12, 0.5, -16)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0, 125, 0, 20)
	titleLbl.Position = UDim2.new(0, 52, 0, 8)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = titleText
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 14
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = Theme.TextPrimary
	titleLbl.Parent = header

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(0, 125, 0, 14)
	subLbl.Position = UDim2.new(0, 52, 0, 28)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subText
	subLbl.Font = Enum.Font.Code
	subLbl.TextSize = 11
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.TextColor3 = Theme.TextMuted
	subLbl.Parent = header

	-- Custom Glass Search Bar
	local searchFrame = Instance.new("Frame")
	searchFrame.Name = "SearchBar"
	searchFrame.Size = UDim2.new(1, -295, 0, 32)
	searchFrame.Position = UDim2.new(0, 180, 0.5, -16)
	searchFrame.BackgroundColor3 = Theme.GlassInput
	searchFrame.BackgroundTransparency = math.clamp(Theme.GlassMainTrans + 0.04, 0, 0.9)
	searchFrame.BorderSizePixel = 0
	searchFrame.Parent = header
	makeCorner(searchFrame, 8)
	local searchStroke = makeGlassStroke(searchFrame, 0.82, 1)

	local searchIcon = Instance.new("TextLabel")
	searchIcon.Size = UDim2.new(0, 26, 1, 0)
	searchIcon.Position = UDim2.new(0, 4, 0, 0)
	searchIcon.BackgroundTransparency = 1
	searchIcon.Text = "🔍"
	searchIcon.TextSize = 12
	searchIcon.TextColor3 = Theme.TextMuted
	searchIcon.Parent = searchFrame

	local searchBox = Instance.new("TextBox")
	searchBox.Name = "SearchInput"
	searchBox.Size = UDim2.new(1, -56, 1, 0)
	searchBox.Position = UDim2.new(0, 28, 0, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.PlaceholderText = "Search features..."
	searchBox.PlaceholderColor3 = Theme.TextMuted
	searchBox.Text = ""
	searchBox.Font = Enum.Font.Gotham
	searchBox.TextSize = 12
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.TextColor3 = Theme.TextPrimary
	searchBox.ClearTextOnFocus = false
	searchBox.Parent = searchFrame

	local clearSearchBtn = Instance.new("TextButton")
	clearSearchBtn.Size = UDim2.new(0, 24, 1, 0)
	clearSearchBtn.Position = UDim2.new(1, -24, 0, 0)
	clearSearchBtn.BackgroundTransparency = 1
	clearSearchBtn.Text = "×"
	clearSearchBtn.Font = Enum.Font.GothamBold
	clearSearchBtn.TextSize = 16
	clearSearchBtn.TextColor3 = Theme.TextMuted
	clearSearchBtn.Visible = false
	clearSearchBtn.Parent = searchFrame

	local searchFocused = false
	searchBox.Focused:Connect(function()
		searchFocused = true
		searchStroke.Color = Theme.Accent
		searchStroke.Transparency = 0.25
	end)
	searchBox.FocusLost:Connect(function()
		searchFocused = false
		searchStroke.Color = Theme.GlassBorder
		searchStroke.Transparency = 0.82
	end)

	local function makeHeaderBtn(text, offsetRight)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 30, 0, 30)
		b.Position = UDim2.new(1, offsetRight, 0.5, -15)
		b.BackgroundColor3 = Theme.GlassCard
		b.BackgroundTransparency = 0.3
		b.Text = text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 13
		b.TextColor3 = Theme.TextPrimary
		b.BorderSizePixel = 0
		b.Parent = header
		makeCorner(b, 7)
		makeGlassStroke(b, 0.8, 1)
		return b
	end

	local fullBtn = makeHeaderBtn("⛶", -106)
	local minBtn = makeHeaderBtn("–", -72)
	local hideBtn = makeHeaderBtn("✕", -38)

	local floatingToggle = Instance.new("TextButton")
	floatingToggle.Name = "KerrFloatingPill"
	floatingToggle.Size = UDim2.new(0, 46, 0, 46)
	floatingToggle.Position = UDim2.new(0, 16, 0.5, -23)
	floatingToggle.BackgroundColor3 = Theme.GlassMain
	floatingToggle.BackgroundTransparency = 0.15
	floatingToggle.Text = "K"
	floatingToggle.Font = Enum.Font.GothamBlack
	floatingToggle.TextSize = 18
	floatingToggle.TextColor3 = Theme.TextPrimary
	floatingToggle.Visible = false
	floatingToggle.BorderSizePixel = 0
	floatingToggle.Parent = gui
	makeCorner(floatingToggle, 23)
	makeGlassStroke(floatingToggle, 0.45, 1.5)
	makeDraggable(floatingToggle, floatingToggle)

	floatingToggle.MouseButton1Click:Connect(function()
		main.Visible = true
		floatingToggle.Visible = false
	end)

	hideBtn.MouseButton1Click:Connect(function()
		main.Visible = false
		floatingToggle.Visible = true
	end)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, 0, 1, -52)
	body.Position = UDim2.new(0, 0, 0, 52)
	body.BackgroundTransparency = 1
	body.Parent = main

	local sidebarWidth = isMobile and 132 or 154
	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = Theme.GlassSidebar
	sidebar.BackgroundTransparency = math.clamp(Theme.GlassMainTrans - 0.04, 0, 0.85)
	sidebar.BorderSizePixel = 0
	sidebar.Parent = body

	local sideBorder = Instance.new("Frame")
	sideBorder.Size = UDim2.new(0, 1, 1, 0)
	sideBorder.Position = UDim2.new(1, -1, 0, 0)
	sideBorder.BackgroundColor3 = Theme.GlassBorder
	sideBorder.BackgroundTransparency = Theme.GlassBorderTrans
	sideBorder.BorderSizePixel = 0
	sideBorder.Parent = sidebar

	local sideScroll = Instance.new("ScrollingFrame")
	sideScroll.Size = UDim2.new(1, 0, 1, 0)
	sideScroll.BackgroundTransparency = 1
	sideScroll.ScrollBarThickness = 0
	sideScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sideScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	sideScroll.Parent = sidebar

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = sideScroll

	local tabPad = Instance.new("UIPadding")
	tabPad.PaddingTop = UDim.new(0, 10)
	tabPad.PaddingBottom = UDim.new(0, 10)
	tabPad.PaddingLeft = UDim.new(0, 8)
	tabPad.PaddingRight = UDim.new(0, 8)
	tabPad.Parent = sideScroll

	local contentArea = Instance.new("Frame")
	contentArea.Name = "ContentArea"
	contentArea.Size = UDim2.new(1, -sidebarWidth, 1, 0)
	contentArea.Position = UDim2.new(0, sidebarWidth, 0, 0)
	contentArea.BackgroundTransparency = 1
	contentArea.Parent = body

	fullBtn.MouseButton1Click:Connect(function()
		isFullscreen = not isFullscreen
		isMinimized = false
		minBtn.Text = "–"
		fullBtn.Text = isFullscreen and "❐" or "⛶"
		if isFullscreen then
			savedPos = main.Position
		else
			main.Position = savedPos
		end
		updateResponsiveScale()
	end)

	local function toggleMinimize()
		if isFullscreen then
			isFullscreen = false
			fullBtn.Text = "⛶"
		end
		isMinimized = not isMinimized
		minBtn.Text = isMinimized and "+" or "–"
		local targetH = isMinimized and 52 or defaultHeight
		tween(main, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, defaultWidth, 0, targetH),
		})
	end

	minBtn.MouseButton1Click:Connect(toggleMinimize)

	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.RightShift then
			if not main.Visible then
				main.Visible = true
				floatingToggle.Visible = false
			else
				toggleMinimize()
			end
		end
	end)

	local sliderDraggingActive = false
	makeDraggable(header, main, function()
		return (not isFullscreen) and (not sliderDraggingActive)
	end)

	local selfObj = setmetatable({
		Gui = gui,
		Main = main,
		Header = header,
		Sidebar = sidebar,
		SideScroll = sideScroll,
		ContentArea = contentArea,
		SearchFrame = searchFrame,
		SearchStroke = searchStroke,
		SearchFocusedRef = function()
			return searchFocused
		end,
		LogoBox = logo,
		LogoGrad = logoGrad,
		FloatingToggle = floatingToggle,
		Tabs = {},
		AllItems = {},
		CardFrames = {},
		ActionButtons = {},
		SectionLabels = {},
		SliderFills = {},
		SliderKnobs = {},
		ScrollBars = {},
		ActiveTab = nil,
		SetSliderDragLock = function(locked)
			sliderDraggingActive = locked
		end,
	}, KerrGlassUI)

	-- Live Glass Transparency Updater
	function KerrGlassUI:SetGlassTransparency(alpha)
		alpha = math.clamp(tonumber(alpha) or 0.22, 0, 0.85)
		Theme.GlassMainTrans = alpha
		Theme.GlassSidebarTrans = math.clamp(alpha - 0.04, 0, 0.85)
		Theme.GlassCardTrans = math.clamp(alpha + 0.12, 0.08, 0.9)
		Theme.GlassInputTrans = math.clamp(alpha + 0.04, 0.05, 0.88)

		main.BackgroundTransparency = Theme.GlassMainTrans
		header.BackgroundTransparency = Theme.GlassSidebarTrans
		sidebar.BackgroundTransparency = Theme.GlassSidebarTrans
		searchFrame.BackgroundTransparency = Theme.GlassInputTrans
		floatingToggle.BackgroundTransparency = math.clamp(alpha - 0.06, 0, 0.8)

		for _, card in ipairs(self.CardFrames) do
			if card and card.Parent then
				card.BackgroundTransparency = Theme.GlassCardTrans
			end
		end

		for _, t in ipairs(self.Tabs) do
			if t.Name ~= self.ActiveTab then
				t.Button.BackgroundTransparency = math.clamp(Theme.GlassCardTrans + 0.18, 0.15, 0.92)
			end
		end
	end

	-- Live Accent Color Theme Updater
	function KerrGlassUI:SetAccentTheme(presetOrAccent, brightColor, softColor)
		local accentCol, brightCol, softCol
		if type(presetOrAccent) == "table" then
			accentCol = presetOrAccent.Accent
			brightCol = presetOrAccent.AccentBright or presetOrAccent.Accent
			softCol = presetOrAccent.AccentSoft or presetOrAccent.Accent
		else
			accentCol = presetOrAccent
			brightCol = brightColor or presetOrAccent
			softCol = softColor or presetOrAccent
		end

		Theme.Accent = accentCol
		Theme.AccentBright = brightCol
		Theme.AccentSoft = softCol

		if self.LogoBox then
			self.LogoBox.BackgroundColor3 = Theme.Accent
		end
		if self.LogoGrad then
			self.LogoGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.Accent),
				ColorSequenceKeypoint.new(1, Theme.AccentBright),
			})
		end
		if self.SearchStroke and self.SearchFocusedRef() then
			self.SearchStroke.Color = Theme.Accent
		end

		for _, t in ipairs(self.Tabs) do
			if t.Name == self.ActiveTab then
				t.Button.BackgroundColor3 = Theme.Accent
			end
		end
		for _, btn in ipairs(self.ActionButtons) do
			if btn and btn.Parent then
				btn.BackgroundColor3 = Theme.Accent
			end
		end
		for _, secLbl in ipairs(self.SectionLabels) do
			if secLbl and secLbl.Parent then
				secLbl.TextColor3 = Theme.AccentBright
			end
		end
		for _, fill in ipairs(self.SliderFills) do
			if fill and fill.Parent then
				fill.BackgroundColor3 = Theme.Accent
			end
		end
		for _, knob in ipairs(self.SliderKnobs) do
			if knob and knob.Parent then
				knob.BorderColor3 = Theme.AccentBright
			end
		end
		for _, sb in ipairs(self.ScrollBars) do
			if sb and sb.Parent then
				sb.ScrollBarImageColor3 = Theme.Accent
			end
		end
	end

	-- Live Search Filtering
	local function applySearchFilter()
		local q = string.lower(searchBox.Text)
		clearSearchBtn.Visible = (#q > 0)

		if q == "" then
			for _, item in ipairs(selfObj.AllItems) do
				item.Frame.Visible = true
			end
			for _, t in ipairs(selfObj.Tabs) do
				t.Page.Visible = (t.Name == selfObj.ActiveTab)
			end
			return
		end

		local firstMatchedTab = nil
		for _, t in ipairs(selfObj.Tabs) do
			local tabHasMatch = false
			for _, item in ipairs(t.Items) do
				local matched = string.find(item.SearchKey, q, 1, true) ~= nil
				item.Frame.Visible = matched
				if matched then
					tabHasMatch = true
				end
			end
			if tabHasMatch and not firstMatchedTab then
				firstMatchedTab = t
			end
		end

		if firstMatchedTab then
			firstMatchedTab.Activate()
		end
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter)
	clearSearchBtn.MouseButton1Click:Connect(function()
		searchBox.Text = ""
	end)

	return selfObj
end

function KerrGlassUI:AddTab(name, iconText)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = name .. "TabBtn"
	tabBtn.Size = UDim2.new(1, 0, 0, 38)
	tabBtn.BackgroundColor3 = Theme.GlassCard
	tabBtn.BackgroundTransparency = 0.55
	tabBtn.Text = (iconText and (iconText .. "  ") or "  ") .. name
	tabBtn.Font = Enum.Font.GothamSemibold
	tabBtn.TextSize = 13
	tabBtn.TextXAlignment = Enum.TextXAlignment.Left
	tabBtn.TextColor3 = Theme.TextMuted
	tabBtn.BorderSizePixel = 0
	tabBtn.Parent = self.SideScroll
	makeCorner(tabBtn, 8)
	local tabStroke = makeGlassStroke(tabBtn, 0.9, 1)

	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = Theme.Accent
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = self.ContentArea
	table.insert(self.ScrollBars, page)

	local pageLayout = Instance.new("UIListLayout")
	pageLayout.Padding = UDim.new(0, 9)
	pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pageLayout.Parent = page

	local pagePad = Instance.new("UIPadding")
	pagePad.PaddingTop = UDim.new(0, 12)
	pagePad.PaddingBottom = UDim.new(0, 14)
	pagePad.PaddingLeft = UDim.new(0, 12)
	pagePad.PaddingRight = UDim.new(0, 12)
	pagePad.Parent = page

	local tabData = {
		Name = name,
		Button = tabBtn,
		Page = page,
		Items = {},
	}

	local function activate()
		for _, t in ipairs(self.Tabs) do
			t.Page.Visible = false
			t.Button.BackgroundColor3 = Theme.GlassCard
			t.Button.BackgroundTransparency = math.clamp(Theme.GlassCardTrans + 0.18, 0.15, 0.92)
			t.Button.TextColor3 = Theme.TextMuted
		end
		page.Visible = true
		tabBtn.BackgroundColor3 = Theme.Accent
		tabBtn.BackgroundTransparency = 0.25
		tabBtn.TextColor3 = Theme.TextPrimary
		tabStroke.Transparency = 0.5
		self.ActiveTab = name
	end

	tabData.Activate = activate
	tabBtn.MouseButton1Click:Connect(activate)

	local parentHub = self
	local tabApi = {}

	function tabApi:AddSection(labelText)
		local sec = Instance.new("TextLabel")
		sec.Size = UDim2.new(1, 0, 0, 20)
		sec.BackgroundTransparency = 1
		sec.Text = string.upper(labelText)
		sec.Font = Enum.Font.GothamBold
		sec.TextSize = 11
		sec.TextXAlignment = Enum.TextXAlignment.Left
		sec.TextColor3 = Theme.AccentBright
		sec.Parent = page
		table.insert(parentHub.SectionLabels, sec)

		local record = { Frame = sec, SearchKey = string.lower(labelText) }
		table.insert(tabData.Items, record)
		table.insert(parentHub.AllItems, record)
		return sec
	end

	function tabApi:AddToggle(labelText, descText, defaultVal, callback)
		local state = defaultVal and true or false

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 54)
		card.BackgroundColor3 = Theme.GlassCard
		card.BackgroundTransparency = Theme.GlassCardTrans
		card.BorderSizePixel = 0
		card.Parent = page
		makeCorner(card, 10)
		makeGlassStroke(card, 0.84, 1)
		table.insert(parentHub.CardFrames, card)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -78, 0, 20)
		title.Position = UDim2.new(0, 14, 0, 8)
		title.BackgroundTransparency = 1
		title.Text = labelText
		title.Font = Enum.Font.GothamSemibold
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = Theme.TextPrimary
		title.Parent = card

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(1, -78, 0, 16)
		desc.Position = UDim2.new(0, 14, 0, 28)
		desc.BackgroundTransparency = 1
		desc.Text = descText or ""
		desc.Font = Enum.Font.Gotham
		desc.TextSize = 11
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.TextColor3 = Theme.TextMuted
		desc.Parent = card

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 46, 0, 26)
		pill.Position = UDim2.new(1, -60, 0.5, -13)
		pill.BackgroundColor3 = state and Theme.On or Theme.Off
		pill.BackgroundTransparency = 0.1
		pill.Text = ""
		pill.BorderSizePixel = 0
		pill.Parent = card
		makeCorner(pill, 13)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 20, 0, 20)
		knob.Position = state and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		makeCorner(knob, 10)

		local function renderState()
			tween(pill, TweenInfo.new(0.14), { BackgroundColor3 = state and Theme.On or Theme.Off })
			tween(knob, TweenInfo.new(0.14), {
				Position = state and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10),
			})
		end

		pill.MouseButton1Click:Connect(function()
			state = not state
			renderState()
			if callback then
				task.spawn(callback, state)
			end
		end)

		local record = {
			Frame = card,
			SearchKey = string.lower(labelText .. " " .. (descText or "") .. " " .. name),
		}
		table.insert(tabData.Items, record)
		table.insert(parentHub.AllItems, record)

		return {
			Set = function(val)
				state = not not val
				renderState()
				if callback then
					task.spawn(callback, state)
				end
			end,
			Get = function()
				return state
			end,
		}
	end

	function tabApi:AddButton(labelText, btnText, callback)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 48)
		card.BackgroundColor3 = Theme.GlassCard
		card.BackgroundTransparency = Theme.GlassCardTrans
		card.BorderSizePixel = 0
		card.Parent = page
		makeCorner(card, 10)
		makeGlassStroke(card, 0.84, 1)
		table.insert(parentHub.CardFrames, card)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -132, 1, 0)
		lbl.Position = UDim2.new(0, 14, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.Font = Enum.Font.GothamSemibold
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Theme.TextPrimary
		lbl.Parent = card

		local actionBtn = Instance.new("TextButton")
		actionBtn.Size = UDim2.new(0, 104, 0, 32)
		actionBtn.Position = UDim2.new(1, -116, 0.5, -16)
		actionBtn.BackgroundColor3 = Theme.Accent
		actionBtn.BackgroundTransparency = 0.15
		actionBtn.Text = btnText or "Run"
		actionBtn.Font = Enum.Font.GothamBold
		actionBtn.TextSize = 12
		actionBtn.TextColor3 = Theme.TextPrimary
		actionBtn.BorderSizePixel = 0
		actionBtn.Parent = card
		makeCorner(actionBtn, 8)
		makeGlassStroke(actionBtn, 0.65, 1)
		table.insert(parentHub.ActionButtons, actionBtn)

		actionBtn.MouseButton1Click:Connect(function()
			tween(actionBtn, TweenInfo.new(0.08), { BackgroundColor3 = Theme.AccentBright })
			task.delay(0.12, function()
				if actionBtn and actionBtn.Parent then
					tween(actionBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Accent })
				end
			end)
			if callback then
				task.spawn(callback)
			end
		end)

		local record = {
			Frame = card,
			SearchKey = string.lower(labelText .. " " .. (btnText or "") .. " " .. name),
		}
		table.insert(tabData.Items, record)
		table.insert(parentHub.AllItems, record)

		return actionBtn
	end

	function tabApi:AddSlider(labelText, minVal, maxVal, defaultVal, decimals, suffix, callback)
		minVal = minVal or 0
		maxVal = maxVal or 1
		decimals = decimals or 2
		suffix = suffix or ""
		local mult = 10 ^ decimals

		local function roundVal(v)
			v = math.clamp(v, minVal, maxVal)
			return math.floor(v * mult + 0.5) / mult
		end

		local currentVal = roundVal(defaultVal ~= nil and defaultVal or minVal)

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 62)
		card.BackgroundColor3 = Theme.GlassCard
		card.BackgroundTransparency = Theme.GlassCardTrans
		card.BorderSizePixel = 0
		card.Parent = page
		makeCorner(card, 10)
		makeGlassStroke(card, 0.84, 1)
		table.insert(parentHub.CardFrames, card)

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -100, 0, 20)
		titleLbl.Position = UDim2.new(0, 14, 0, 8)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = labelText
		titleLbl.Font = Enum.Font.GothamSemibold
		titleLbl.TextSize = 13
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextColor3 = Theme.TextPrimary
		titleLbl.Parent = card

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0, 80, 0, 20)
		valLbl.Position = UDim2.new(1, -94, 0, 8)
		valLbl.BackgroundTransparency = 1
		valLbl.Text = tostring(currentVal) .. suffix
		valLbl.Font = Enum.Font.Code
		valLbl.TextSize = 12
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextColor3 = Theme.TextPrimary
		valLbl.Parent = card

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -28, 0, 8)
		track.Position = UDim2.new(0, 14, 0, 38)
		track.BackgroundColor3 = Theme.Off
		track.BackgroundTransparency = 0.25
		track.BorderSizePixel = 0
		track.Parent = card
		makeCorner(track, 4)

		local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		fill.BackgroundColor3 = Theme.Accent
		fill.BorderSizePixel = 0
		fill.Parent = track
		makeCorner(fill, 4)
		table.insert(parentHub.SliderFills, fill)

		local knob = Instance.new("TextButton")
		knob.Size = UDim2.new(0, 18, 0, 18)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.Text = ""
		knob.BorderSizePixel = 0
		knob.Parent = track
		makeCorner(knob, 9)
		local knobStroke = Instance.new("UIStroke")
		knobStroke.Color = Theme.AccentBright
		knobStroke.Thickness = 2
		knobStroke.Parent = knob
		table.insert(parentHub.SliderKnobs, knob)

		local function setValue(v, fireCb)
			currentVal = roundVal(v)
			local pct = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
			fill.Size = UDim2.new(pct, 0, 1, 0)
			knob.Position = UDim2.new(pct, 0, 0.5, 0)
			valLbl.Text = tostring(currentVal) .. suffix
			if fireCb and callback then
				task.spawn(callback, currentVal)
			end
		end

		local sliding = false
		local function updateFromX(posX)
			local absPos = track.AbsolutePosition.X
			local absSize = math.max(1, track.AbsoluteSize.X)
			local pct = math.clamp((posX - absPos) / absSize, 0, 1)
			setValue(minVal + pct * (maxVal - minVal), true)
		end

		local hitArea = Instance.new("TextButton")
		hitArea.Size = UDim2.new(1, 0, 0, 26)
		hitArea.Position = UDim2.new(0, 0, 0.5, -13)
		hitArea.BackgroundTransparency = 1
		hitArea.Text = ""
		hitArea.Parent = track

		local function beginSlide(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				parentHub.SetSliderDragLock(true)
				updateFromX(input.Position.X)
			end
		end

		hitArea.InputBegan:Connect(beginSlide)
		knob.InputBegan:Connect(beginSlide)

		UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				sliding = false
				parentHub.SetSliderDragLock(false)
			end
		end)

		local record = {
			Frame = card,
			SearchKey = string.lower(labelText .. " slider " .. name),
		}
		table.insert(tabData.Items, record)
		table.insert(parentHub.AllItems, record)

		return {
			Set = function(v)
				setValue(v, true)
			end,
			Get = function()
				return currentVal
			end,
		}
	end

	function tabApi:AddThemeSwitcher(labelText, presetsList, defaultIndex, callback)
		presetsList = presetsList or AccentPresets
		local activeIdx = math.clamp(defaultIndex or 1, 1, #presetsList)

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 74)
		card.BackgroundColor3 = Theme.GlassCard
		card.BackgroundTransparency = Theme.GlassCardTrans
		card.BorderSizePixel = 0
		card.Parent = page
		makeCorner(card, 10)
		makeGlassStroke(card, 0.84, 1)
		table.insert(parentHub.CardFrames, card)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -28, 0, 20)
		lbl.Position = UDim2.new(0, 14, 0, 8)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText or "Accent Theme"
		lbl.Font = Enum.Font.GothamSemibold
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Theme.TextPrimary
		lbl.Parent = card

		local swatchRow = Instance.new("Frame")
		swatchRow.Size = UDim2.new(1, -28, 0, 32)
		swatchRow.Position = UDim2.new(0, 14, 0, 34)
		swatchRow.BackgroundTransparency = 1
		swatchRow.Parent = card

		local swatchLayout = Instance.new("UIListLayout")
		swatchLayout.FillDirection = Enum.FillDirection.Horizontal
		swatchLayout.Padding = UDim.new(0, 8)
		swatchLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		swatchLayout.Parent = swatchRow

		local swatchBtns = {}

		local function selectPreset(idx, applyNow)
			activeIdx = idx
			local preset = presetsList[idx]
			for i, b in ipairs(swatchBtns) do
				local stroke = b:FindFirstChildOfClass("UIStroke")
				if stroke then
					stroke.Color = (i == idx) and Color3.fromRGB(255, 255, 255) or Theme.GlassBorder
					stroke.Thickness = (i == idx) and 2 or 1
					stroke.Transparency = (i == idx) and 0.15 or 0.75
				end
			end
			if applyNow and preset then
				parentHub:SetAccentTheme(preset)
				if callback then
					task.spawn(callback, preset)
				end
			end
		end

		for i, preset in ipairs(presetsList) do
			local chip = Instance.new("TextButton")
			chip.Name = preset.Name .. "ThemeBtn"
			chip.Size = UDim2.new(0, 76, 0, 28)
			chip.BackgroundColor3 = preset.Accent
			chip.BackgroundTransparency = 0.2
			chip.Text = preset.Name
			chip.Font = Enum.Font.GothamBold
			chip.TextSize = 11
			chip.TextColor3 = Color3.fromRGB(255, 255, 255)
			chip.BorderSizePixel = 0
			chip.Parent = swatchRow
			makeCorner(chip, 7)
			makeGlassStroke(chip, 0.75, 1)
			table.insert(swatchBtns, chip)

			chip.MouseButton1Click:Connect(function()
				selectPreset(i, true)
			end)
		end

		selectPreset(activeIdx, false)

		local record = {
			Frame = card,
			SearchKey = string.lower((labelText or "accent theme") .. " color theme swatch " .. name),
		}
		table.insert(tabData.Items, record)
		table.insert(parentHub.AllItems, record)

		return {
			SetIndex = function(idx)
				if presetsList[idx] then
					selectPreset(idx, true)
				end
			end,
		}
	end

	table.insert(self.Tabs, tabData)
	if #self.Tabs == 1 then
		activate()
	end

	return tabApi
end

-- Example Usage
local ui = KerrGlassUI.new({
	Title = "KERR HUB",
	Subtitle = "wtf.biyxznd",
	LogoId = "",
	Transparency = 0.22,
})

local visuals = ui:AddTab("Visuals", "👁")
visuals:AddSection("Highlights & ESP")
visuals:AddToggle("Role ESP", "Highlight key players through walls", false, function(v)
	print("Role ESP:", v)
end)
visuals:AddToggle("Item / Gun ESP", "Locate dropped items instantly", false, function(v)
	print("Item ESP:", v)
end)

local playerTab = ui:AddTab("Player", "⚡")
playerTab:AddSection("Movement & Utility")
playerTab:AddToggle("Auto Collect", "Fast loop pickup for coins & drops", false, function(v)
	print("Auto Collect:", v)
end)
playerTab:AddButton("Respawn Character", "Reset", function()
	if LocalPlayer.Character then
		LocalPlayer.Character:BreakJoints()
	end
end)

local themeTab = ui:AddTab("Theme", "🎨")
themeTab:AddSection("Glass & Accent Controls")
themeTab:AddSlider("Glass Transparency", 0.05, 0.75, 0.22, 2, "", function(val)
	ui:SetGlassTransparency(val)
end)
themeTab:AddThemeSwitcher("Accent Color Preset", AccentPresets, 1, function(preset)
	print("Switched theme to:", preset.Name)
end)

local serverTab = ui:AddTab("Server", "🌐")
serverTab:AddSection("Session Controls")
serverTab:AddButton("Rejoin Current Server", "Rejoin", function()
	game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

return KerrGlassUI

