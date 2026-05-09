local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Constants = require(ReplicatedStorage.Shared.Constants)

local UIController = {}

local player = Players.LocalPlayer
local actionRequest = nil
local screenGui = nil
local statusList = nil
local logList = nil
local logScroller = nil
local logPanel = nil
local choicePanel = nil
local choiceList = nil
local inventoryList = nil
local actionsPanel = nil
local buttonsByAction = {}
local currentLocks = {}
local latestState = nil
local activeMenu = nil
local activeMenuName = nil
local menus = {}
local tooltip = nil
local refinementPanel = nil
local refinementNeedle = nil
local refinementTarget = nil
local refinementTween = nil
local refinementActive = false
local lastNewestLogText = nil
local inventoryTab = "Gu"
local cultivationTab = "Overview"
local shopTab = "MaterialShop"
local currentActionContext = "Main"

local palette = {
	Background = Color3.fromRGB(9, 9, 11),
	Panel = Color3.fromRGB(22, 22, 26),
	PanelDark = Color3.fromRGB(15, 15, 18),
	Stroke = Color3.fromRGB(120, 92, 36),
	Gold = Color3.fromRGB(224, 186, 86),
	GoldSoft = Color3.fromRGB(181, 150, 76),
	Text = Color3.fromRGB(232, 226, 214),
	Muted = Color3.fromRGB(148, 142, 132),
	Disabled = Color3.fromRGB(74, 70, 64),
	Button = Color3.fromRGB(42, 39, 34),
	ButtonHover = Color3.fromRGB(66, 54, 36),
	Cultivation = Color3.fromRGB(173, 200, 255),
	Exploration = Color3.fromRGB(148, 207, 139),
	Gathering = Color3.fromRGB(139, 214, 172),
	Combat = Color3.fromRGB(238, 130, 96),
	Danger = Color3.fromRGB(232, 91, 76),
	Reward = Color3.fromRGB(238, 202, 96),
	System = Color3.fromRGB(206, 190, 158),
}

local categoryColors = {
	system = palette.System,
	cultivation = palette.Cultivation,
	exploration = palette.Exploration,
	gathering = palette.Gathering,
	combat = palette.Combat,
	danger = palette.Danger,
	reward = palette.Reward,
}

local contextualButtons = {
	Main = {
		{ Action = Constants.Actions.Train, Label = "Train" },
		{ Action = Constants.Actions.Work, Label = "Work" },
		{ Menu = "Cultivation", UiState = Constants.UiStates.Cultivation, Label = "Cultivate" },
		{ Context = "Explore", UiState = Constants.UiStates.Exploring, Label = "Explore" },
		{ Menu = "Village", UiState = Constants.UiStates.Village, Label = "Village" },
		{ Action = Constants.Actions.CheckStatus, Label = "Check Status" },
	},
	Explore = {
		{ Action = Constants.Actions.ExploreNorth, Label = "Explore North" },
		{ Action = Constants.Actions.ExploreEast, Label = "Explore East" },
		{ Action = Constants.Actions.ExploreSouth, Label = "Explore South" },
		{ Action = Constants.Actions.ExploreWest, Label = "Explore West" },
		{ Menu = "Village", UiState = Constants.UiStates.Village, Label = "Head Back to Village" },
	},
	Cultivate = {
		{ Action = Constants.Actions.Cultivate, LockKey = "Cultivate:Short", Label = "Short Cultivation", Request = { Action = Constants.Actions.Cultivate, Mode = "Short" } },
		{ Action = Constants.Actions.Cultivate, LockKey = "Cultivate:Long", Label = "Long Cultivation", Request = { Action = Constants.Actions.Cultivate, Mode = "Long" } },
		{ Action = Constants.Actions.Cultivate, LockKey = "Cultivate:Forced", Label = "Forced Cultivation", Request = { Action = Constants.Actions.Cultivate, Mode = "Forced" } },
		{ Action = Constants.Actions.AttemptAwakening, Label = "Breakthrough" },
		{ Action = Constants.Actions.Refinement, Label = "Refine Gu", Request = { Action = Constants.Actions.Refinement, Mode = "Start" } },
		{ Context = "Main", Label = "Back" },
	},
	Village = {
		{ Menu = "Shop", ShopTab = "MaterialShop", Label = "Material Shop" },
		{ Menu = "Shop", ShopTab = "GuShop", Label = "Gu Shop" },
		{ Menu = "Shop", ShopTab = "EquipmentShop", Label = "Equipment Shop" },
		{ Menu = "Shop", ShopTab = "FoodShop", Label = "Food Shop" },
		{ Context = "Inn", Label = "Inn" },
		{ Context = "Main", Label = "Leave Village" },
	},
	Inn = {
		{ Action = Constants.Actions.InnRest, LockKey = "InnRest:StreetRest", Label = "Rest Outside", Request = { Action = Constants.Actions.InnRest, Mode = "StreetRest" } },
		{ Action = Constants.Actions.InnRest, LockKey = "InnRest:CheapRoom", Label = "Cheap Room", Request = { Action = Constants.Actions.InnRest, Mode = "CheapRoom" } },
		{ Action = Constants.Actions.InnRest, LockKey = "InnRest:StandardRoom", Label = "Standard Room", Request = { Action = Constants.Actions.InnRest, Mode = "StandardRoom" } },
		{ Action = Constants.Actions.InnRest, LockKey = "InnRest:PrivateRoom", Label = "Private Room", Request = { Action = Constants.Actions.InnRest, Mode = "PrivateRoom" } },
		{ Context = "Village", Label = "Back to Village" },
	},
}

local function getDefinitionLockKey(definition)
	return definition.LockKey or definition.Action
end

local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 6)
	corner.Parent = instance
end

local function addStroke(instance, color, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or palette.Stroke
	stroke.Transparency = transparency or 0.35
	stroke.Thickness = 1
	stroke.Parent = instance
	return stroke
end

local function addPadding(instance, padding)
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingTop = UDim.new(0, padding)
	uiPadding.PaddingBottom = UDim.new(0, padding)
	uiPadding.PaddingLeft = UDim.new(0, padding)
	uiPadding.PaddingRight = UDim.new(0, padding)
	uiPadding.Parent = instance
end

local function createLabel(parent, text, size, color, font)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, size + 8)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.Font = font or Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = color or palette.Text
	label.TextSize = size + 1
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.Parent = parent

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 14
	constraint.MaxTextSize = size + 1
	constraint.Parent = label

	return label
end

local function createPanel(parent, name)
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.BackgroundColor3 = palette.Panel
	panel.BorderSizePixel = 0
	panel.Active = false
	panel.Parent = parent
	addCorner(panel, 6)
	addStroke(panel)
	addPadding(panel, 14)

	-- Subtle layered texture so the menu feels less flat without adding assets.
	for index = 1, 3 do
		local stripe = Instance.new("Frame")
		stripe.Name = `Texture{index}`
		stripe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		stripe.BackgroundTransparency = 0.975
		stripe.BorderSizePixel = 0
		stripe.Active = false
		stripe.Position = UDim2.fromScale(0, index / 4)
		stripe.Size = UDim2.new(1, 0, 0, 1)
		stripe.ZIndex = panel.ZIndex
		stripe.Parent = panel
	end

	return panel
end

local function createScrollingList(parent, name)
	local scroller = Instance.new("ScrollingFrame")
	scroller.Name = name
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.Active = false
	scroller.CanvasSize = UDim2.fromOffset(0, 0)
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.ScrollBarImageColor3 = palette.Stroke
	scroller.ScrollBarThickness = 4
	scroller.Size = UDim2.fromScale(1, 1)
	scroller.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = scroller

	return scroller
end

local function clearList(list)
	for _, child in ipairs(list:GetChildren()) do
		if not child:IsA("UILayout") and not child:IsA("UIPadding") and not child:IsA("UICorner") and not child:IsA("UIStroke") then
			child:Destroy()
		end
	end
end

local function formatValue(value)
	if type(value) == "number" then
		return tostring(math.floor(value))
	end

	return tostring(value)
end

local function formatStat(state, statName)
	local baseValue = state.Stats[statName] or 0
	local effectiveValue = state.EffectiveStats and state.EffectiveStats[statName] or baseValue

	if effectiveValue > baseValue then
		return `{statName}: {formatValue(effectiveValue)} (+{formatValue(effectiveValue - baseValue)})`
	end

	return `{statName}: {formatValue(baseValue)}`
end

local function getRarityColor(rarity)
	if rarity == Constants.ItemRarity.Rare then
		return palette.Reward
	elseif rarity == Constants.ItemRarity.Uncommon then
		return Color3.fromRGB(166, 205, 178)
	end

	return palette.Text
end

local function setTooltip(text, position)
	if not tooltip then
		return
	end

	tooltip.Text = text
	local rootSize = screenGui and screenGui.AbsoluteSize or Vector2.new(1280, 720)
	local tooltipSize = tooltip.AbsoluteSize
	if tooltipSize.X <= 0 or tooltipSize.Y <= 0 then
		tooltipSize = Vector2.new(300, 96)
	end

	local x = math.clamp(position.X + 14, 8, math.max(8, rootSize.X - tooltipSize.X - 8))
	local y = math.clamp(position.Y + 14, 8, math.max(8, rootSize.Y - tooltipSize.Y - 8))
	tooltip.Position = UDim2.fromOffset(x, y)
	tooltip.Visible = true
end

local function hideTooltip()
	if tooltip then
		tooltip.Visible = false
	end
end

local function createInventoryLine(parent, itemName, amount, definitions)
	local definition = definitions and definitions[itemName]
	local displayName = definition and definition.DisplayName or itemName
	local rarity = definition and definition.Rarity or "Common"
	local category = definition and definition.Category or "Materials"
	local tooltipText = definition and definition.Tooltip or "No notes yet."
	local guId = definition and definition.GuId
	local guDefinition = guId and latestState and latestState.GuDefinitions and latestState.GuDefinitions[guId]
	local cooldown = guId and latestState and latestState.GuCooldowns and latestState.GuCooldowns[guId] or 0
	if guDefinition then
		local tags = guDefinition.Tags and table.concat(guDefinition.Tags, ", ") or "None"
		local essenceCost = latestState and latestState.GuEssenceCosts and latestState.GuEssenceCosts[guId] or guDefinition.PrimevalEssenceCost
		tooltipText =
			`{guDefinition.Description}\nRank {guDefinition.Rank or 1} | {tags}\nEssence: {essenceCost} | Cooldown: {guDefinition.Cooldown}s`
	end

	local line = Instance.new("Frame")
	line.BackgroundColor3 = palette.PanelDark
	line.BackgroundTransparency = 0.1
	line.BorderSizePixel = 0
	line.Size = UDim2.new(1, 0, 0, guId and 62 or 52)
	line.Parent = parent
	addCorner(line, 5)
	addPadding(line, 8)

	local rarityColor = getRarityColor(rarity)
	local strokeColor = rarity == Constants.ItemRarity.Rare and palette.Gold or rarityColor
	local stroke = addStroke(line, strokeColor, rarity == Constants.ItemRarity.Common and 0.72 or 0.4)

	local icon = Instance.new("TextLabel")
	icon.BackgroundColor3 = Color3.fromRGB(31, 28, 22)
	icon.BorderSizePixel = 0
	icon.Position = UDim2.fromOffset(0, 0)
	icon.Size = UDim2.fromOffset(34, 34)
	icon.Font = Enum.Font.GothamBold
	icon.Text = definition and definition.Icon or "IT"
	icon.TextColor3 = palette.Gold
	icon.TextSize = 13
	icon.Parent = line
	addCorner(icon, 5)
	addStroke(icon, strokeColor, 0.45)

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(44, 0)
	title.Size = UDim2.new(1, guId and -126 or -112, 0, 20)
	title.Font = Enum.Font.GothamMedium
	title.Text = `{displayName} x{formatValue(amount)}`
	title.TextColor3 = rarityColor
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = line

	local meta = Instance.new("TextLabel")
	meta.BackgroundTransparency = 1
	meta.Position = UDim2.fromOffset(44, 22)
	meta.Size = UDim2.new(1, guId and -126 or -112, 0, 18)
	meta.Font = Enum.Font.Gotham
	meta.Text = guDefinition and `Rank {guDefinition.Rank or 1} {guDefinition.GuType}` or `{category} - {rarity}`
	meta.TextColor3 = palette.Muted
	meta.TextSize = 12
	meta.TextXAlignment = Enum.TextXAlignment.Left
	meta.TextTruncate = Enum.TextTruncate.AtEnd
	meta.Parent = line

	if guId then
		local useButton = Instance.new("TextButton")
		useButton.BackgroundColor3 = cooldown > 0 and palette.Panel or palette.Button
		useButton.BorderSizePixel = 0
		useButton.Position = UDim2.new(1, -72, 0, 9)
		useButton.Size = UDim2.fromOffset(64, 28)
		useButton.Font = Enum.Font.GothamMedium
		useButton.Text = cooldown > 0 and `{math.ceil(cooldown)}s` or "Use"
		useButton.TextColor3 = cooldown > 0 and palette.Disabled or palette.Gold
		useButton.TextSize = 13
		useButton.AutoButtonColor = cooldown <= 0
		useButton.Parent = line
		addCorner(useButton, 5)
		addStroke(useButton, palette.Stroke, 0.5)

		useButton.MouseButton1Click:Connect(function()
			if cooldown > 0 or not actionRequest then
				return
			end

			actionRequest:FireServer({
				Action = Constants.Actions.UseGu,
				GuId = guId,
			})
		end)
	elseif amount > 0 then
		local dropButton = Instance.new("TextButton")
		dropButton.BackgroundColor3 = palette.Button
		dropButton.BorderSizePixel = 0
		dropButton.Position = UDim2.new(1, -62, 0, 8)
		dropButton.Size = UDim2.fromOffset(54, 28)
		dropButton.Font = Enum.Font.GothamMedium
		dropButton.Text = "Drop"
		dropButton.TextColor3 = palette.Gold
		dropButton.TextSize = 12
		dropButton.Parent = line
		addCorner(dropButton, 5)
		addStroke(dropButton, palette.Stroke, 0.5)

		dropButton.MouseButton1Click:Connect(function()
			if not actionRequest then
				return
			end

			actionRequest:FireServer({
				Action = Constants.Actions.DropItem,
				ItemName = itemName,
				Amount = 1,
			})
		end)
	end

	line.MouseEnter:Connect(function(x, y)
		stroke.Transparency = 0.1
		setTooltip(`{displayName} [{category} - {rarity}]\n{tooltipText}`, Vector2.new(x or 0, y or 0))
	end)

	line.MouseMoved:Connect(function(x, y)
		setTooltip(`{displayName} [{category} - {rarity}]\n{tooltipText}`, Vector2.new(x or 0, y or 0))
	end)

	line.MouseLeave:Connect(function()
		stroke.Transparency = rarity == Constants.ItemRarity.Common and 0.72 or 0.4
		hideTooltip()
	end)

	return line
end

local openMenu
local closeMenu
local renderButtons
local updateMenuContent

local function createButton(parent, definition)
	local button = Instance.new("TextButton")
	button.Name = definition.LockKey or definition.Action or definition.Menu or definition.Context or "ActionButton"
	button.BackgroundColor3 = palette.Button
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamMedium
	button.Size = UDim2.fromOffset(160, 44)
	button.Text = definition.Label
	button.TextColor3 = palette.Gold
	button.TextSize = 16
	button.TextWrapped = true
	button.AutoButtonColor = true
	button.Parent = parent
	addCorner(button, 6)
	local stroke = addStroke(button, palette.Stroke, 0.45)

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 12
	constraint.MaxTextSize = 16
	constraint.Parent = button

	button.MouseButton1Click:Connect(function()
		if definition.Context then
			closeMenu()
			currentActionContext = definition.Context
			sendUiState(definition.UiState)
			if latestState then
				if definition.UiState then
					latestState.UiState = definition.UiState
				end
				renderButtons(latestState)
			end
			return
		end

		if definition.Menu then
			if definition.ShopTab then
				shopTab = definition.ShopTab
			end
			sendUiState(definition.UiState)
			if latestState and definition.UiState then
				latestState.UiState = definition.UiState
			end
			openMenu(definition.Menu)
			return
		end

		local lockKey = getDefinitionLockKey(definition)
		if not actionRequest or (lockKey and currentLocks[lockKey]) then
			return
		end

		if definition.Request then
			actionRequest:FireServer(definition.Request)
		else
			actionRequest:FireServer(definition.Action)
		end
	end)

	button.MouseEnter:Connect(function(x, y)
		local lockKey = getDefinitionLockKey(definition)
		local lockedReason = lockKey and currentLocks[lockKey]
		if lockedReason then
			stroke.Transparency = 0.32
			setTooltip(lockedReason, Vector2.new(x or 0, y or 0))
			return
		end

		TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			BackgroundColor3 = palette.ButtonHover,
		}):Play()
		stroke.Transparency = 0.15
	end)

	button.MouseMoved:Connect(function(x, y)
		local lockKey = getDefinitionLockKey(definition)
		local lockedReason = lockKey and currentLocks[lockKey]
		if lockedReason then
			setTooltip(lockedReason, Vector2.new(x or 0, y or 0))
		end
	end)

	button.MouseLeave:Connect(function()
		hideTooltip()
		local lockKey = getDefinitionLockKey(definition)
		if lockKey and currentLocks[lockKey] then
			stroke.Transparency = 0.68
			return
		end

		TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			BackgroundColor3 = palette.Button,
		}):Play()
		stroke.Transparency = 0.45
	end)

	button.MouseButton1Down:Connect(function()
		local lockKey = getDefinitionLockKey(definition)
		if lockKey and currentLocks[lockKey] then
			return
		end

		TweenService:Create(button, TweenInfo.new(0.06, Enum.EasingStyle.Quad), {
			BackgroundColor3 = Color3.fromRGB(82, 64, 38),
		}):Play()
	end)

	button.MouseButton1Up:Connect(function()
		local lockKey = getDefinitionLockKey(definition)
		if lockKey and currentLocks[lockKey] then
			return
		end

		TweenService:Create(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
			BackgroundColor3 = palette.ButtonHover,
		}):Play()
	end)

	local lockKey = getDefinitionLockKey(definition)
	if lockKey then
		buttonsByAction[lockKey] = button
	end
	return button
end

local function createMenuButton(parent, label, enabled, onClick)
	local button = Instance.new("TextButton")
	button.BackgroundColor3 = enabled and palette.Button or palette.PanelDark
	button.BorderSizePixel = 0
	button.Size = UDim2.new(1, 0, 0, 38)
	button.Font = Enum.Font.GothamMedium
	button.Text = label
	button.TextColor3 = enabled and palette.Gold or palette.Disabled
	button.TextSize = 14
	button.AutoButtonColor = enabled
	button.Parent = parent
	addCorner(button, 6)
	local stroke = addStroke(button, palette.Stroke, enabled and 0.45 or 0.75)

	if enabled then
		button.MouseEnter:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				BackgroundColor3 = palette.ButtonHover,
			}):Play()
			stroke.Transparency = 0.2
		end)

		button.MouseLeave:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				BackgroundColor3 = palette.Button,
			}):Play()
			stroke.Transparency = 0.45
		end)

		button.MouseButton1Down:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.06, Enum.EasingStyle.Quad), {
				BackgroundColor3 = Color3.fromRGB(82, 64, 38),
			}):Play()
		end)

		button.MouseButton1Up:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
				BackgroundColor3 = palette.ButtonHover,
			}):Play()
		end)

		button.MouseButton1Click:Connect(onClick)
	end

	return button
end

local function createActionMenuButton(parent, label, lockKey, request)
	local lockedReason = lockKey and currentLocks[lockKey]
	local button = createMenuButton(parent, label, not lockedReason, function()
		if not actionRequest then
			return
		end

		actionRequest:FireServer(request)
	end)

	if lockedReason then
		createLabel(parent, lockedReason, 13, palette.Muted)
	end

	return button
end

local function getOwnedGuIds(state, maximum)
	local guIds = {}

	for guId, definition in pairs(state.GuDefinitions or {}) do
		if (state.Inventory[definition.InventoryItem] or 0) > 0 then
			table.insert(guIds, guId)
		end
	end

	table.sort(guIds)

	while #guIds > maximum do
		table.remove(guIds)
	end

	return guIds
end

local function createTabButton(parent, label, selected, onClick)
	local button = createMenuButton(parent, label, true, onClick)
	button.BackgroundColor3 = selected and palette.ButtonHover or palette.Button
	button.TextColor3 = selected and palette.Text or palette.Gold
	return button
end

local function sendEnhancement(enhancementType, enhancementId)
	if not actionRequest then
		return
	end

	actionRequest:FireServer({
		Action = Constants.Actions.SetEnhancement,
		EnhancementType = enhancementType,
		EnhancementId = enhancementId,
	})
end

local function sendUiState(uiState)
	if not actionRequest or not uiState then
		return
	end

	actionRequest:FireServer({
		Action = Constants.Actions.SetUiState,
		UiState = uiState,
	})
end

local function createApertureVisual(parent, apertureState)
	local container = Instance.new("Frame")
	container.BackgroundTransparency = 1
	container.Size = UDim2.new(1, 0, 0, 230)
	container.Active = false
	container.Parent = parent

	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
	ring.BorderSizePixel = 0
	ring.Position = UDim2.fromScale(0.5, 0.52)
	ring.Size = UDim2.fromOffset(184, 184)
	ring.Active = false
	ring.Parent = container
	addCorner(ring, 92)
	local ringStroke = addStroke(ring, palette.Gold, 0.15)
	ringStroke.Thickness = 2

	local reservoir = Instance.new("Frame")
	reservoir.AnchorPoint = Vector2.new(0.5, 0.5)
	reservoir.BackgroundColor3 = apertureState.EssenceColor or palette.Gold
	reservoir.BackgroundTransparency = 0.12
	reservoir.BorderSizePixel = 0
	reservoir.Position = UDim2.fromScale(0.5, 0.5)
	local fill = math.clamp(apertureState.EssenceFill or 0, 0.04, 1)
	reservoir.Size = UDim2.fromOffset(54 + math.floor(fill * 90), 54 + math.floor(fill * 90))
	reservoir.Active = false
	reservoir.Parent = ring
	addCorner(reservoir, 88)
	addStroke(reservoir, Color3.fromRGB(255, 244, 193), 0.45)

	TweenService:Create(reservoir, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		BackgroundTransparency = 0.34,
	}):Play()

	local crackCount = math.floor((apertureState.CrackIntensity or 0) * 7)
	for index = 1, crackCount do
		local crack = Instance.new("Frame")
		crack.AnchorPoint = Vector2.new(0.5, 0.5)
		crack.BackgroundColor3 = palette.Danger
		crack.BorderSizePixel = 0
		crack.Position = UDim2.fromScale(0.5 + math.cos(index * 1.7) * 0.29, 0.5 + math.sin(index * 1.7) * 0.29)
		crack.Rotation = index * 29
		crack.Size = UDim2.fromOffset(2, 28 + index * 3)
		crack.Active = false
		crack.Parent = ring
	end

	createLabel(container, apertureState.EssenceName or "No Primeval Essence", 15, palette.GoldSoft).Position = UDim2.fromOffset(0, 204)
	return container
end

local function createCultivationTabs(body)
	local tabRow = Instance.new("Frame")
	tabRow.BackgroundTransparency = 1
	tabRow.Size = UDim2.new(1, 0, 0, 38)
	tabRow.Active = false
	tabRow.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.Parent = tabRow

	for _, tabName in ipairs({ "Overview", "Aperture", "Gu", "Techniques", "Physique" }) do
		local tabButton = createTabButton(tabRow, tabName, cultivationTab == tabName, function()
			cultivationTab = tabName
			updateMenuContent("Cultivation", latestState)
		end)
		tabButton.Size = UDim2.new(0.2, -5, 1, 0)
	end
end

function closeMenu()
	if not activeMenu then
		if logScroller then
			logScroller.Visible = true
		end
		return
	end

	local panel = activeMenu
	activeMenu = nil
	activeMenuName = nil
	if logScroller then
		logScroller.Visible = true
	end

	TweenService:Create(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()

	task.delay(0.16, function()
		if panel ~= activeMenu then
			panel.Visible = false
		end
	end)
end

function openMenu(name)
	local panel = menus[name]
	if not panel then
		return
	end

	if activeMenu == panel then
		return
	end

	closeMenu()
	activeMenu = panel
	activeMenuName = name
	if latestState then
		updateMenuContent(name, latestState)
	end
	if logScroller then
		logScroller.Visible = false
	end
	panel.Visible = true
	panel.BackgroundTransparency = 1

	TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0,
	}):Play()
end

function updateMenuContent(name, state)
	local panel = menus[name]
	if not panel then
		return
	end

	local body = panel:FindFirstChild("Body")
	if not body then
		return
	end

	clearList(body)

	if name == "Cultivation" then
		local cultivationState = state.CultivationState or {}
		local currentStage = cultivationState.Current or {}
		local nextStage = cultivationState.Next
		local threshold = cultivationState.Threshold or 100
		local nextName = nextStage and nextStage.Name or "Prototype ceiling"
		createLabel(body, "Cultivation", 24, palette.Gold, Enum.Font.GothamBold)
		createActionMenuButton(body, "Short Cultivation", "Cultivate:Short", { Action = Constants.Actions.Cultivate, Mode = "Short" })
		createActionMenuButton(body, "Long Cultivation", "Cultivate:Long", { Action = Constants.Actions.Cultivate, Mode = "Long" })
		createActionMenuButton(body, "Forced Cultivation", "Cultivate:Forced", { Action = Constants.Actions.Cultivate, Mode = "Forced" })
		createActionMenuButton(body, cultivationState.Current and cultivationState.Current.Id == "Mortal" and "Awaken Aperture" or "Breakthrough", Constants.Actions.AttemptAwakening, Constants.Actions.AttemptAwakening)
		createActionMenuButton(body, "Refine Gu", Constants.Actions.Refinement, { Action = Constants.Actions.Refinement, Mode = "Start" })
		createMenuButton(body, "Back to Chronicle", true, function()
			sendUiState(Constants.UiStates.Main)
			closeMenu()
		end)
		createCultivationTabs(body)

		if cultivationTab == "Overview" then
			createLabel(body, `Name: {state.CultivationName}`, 16, palette.Text)
			createLabel(body, `Region: {state.Region}`, 15, palette.Exploration)
			createLabel(body, `Realm: {state.Realm}`, 16, palette.Text)
			createLabel(body, `Rank / Stage: {currentStage.Name or state.CultivationStageName or state.CultivationStage}`, 16, palette.Text)
			createLabel(body, `Foundation: {state.CultivationProgress}/{threshold}`, 16, palette.GoldSoft)
			createLabel(body, `Fatigue pressure: x{string.format("%.2f", state.Efficiency.Fatigue)}`, 15, palette.Text)
			createLabel(body, `Essence recovery: {state.EssenceRecovery or 0}`, 15, palette.Text)
			createLabel(body, `Next pressure: {nextName}`, 15, palette.Muted)
			createLabel(body, state.CultivationFlavor, 15, palette.Cultivation)
			if cultivationState.CanBreakthrough then
				createLabel(body, "Breakthrough pressure has gathered.", 15, palette.Reward)
			elseif cultivationState.BreakthroughReason then
				createLabel(body, `Breakthrough blocked: {cultivationState.BreakthroughReason}`, 14, palette.Muted)
			end
		elseif cultivationTab == "Aperture" then
			local apertureState = state.ApertureState or {}
			createApertureVisual(body, apertureState)
			createLabel(body, `Grade: {apertureState.Grade or state.ApertureGrade}`, 16, palette.Text)
			createLabel(body, `Wall state: {apertureState.WallState or "unknown"}`, 16, palette.Text)
			createLabel(body, apertureState.WallDescription or "", 14, palette.Muted)
			createLabel(body, `Primeval Essence: {state.PrimevalEssence}/{state.MaxPrimevalEssence}`, 16, palette.GoldSoft)
			createLabel(body, `Recovery rhythm: {apertureState.EssenceRecovery or 0}`, 15, palette.Text)
			createLabel(body, `Stability: {string.format("%.2f", apertureState.Stability or 0)}  |  Instability: {string.format("%.2f", apertureState.Instability or 0)}`, 14, palette.Danger)
		elseif cultivationTab == "Gu" then
			createLabel(body, "Aperture / Gu Inventory", 18, palette.Gold, Enum.Font.GothamBold)
			local itemNames = state.InventoryState and state.InventoryState.Tabs and state.InventoryState.Tabs.Gu or {}
			if #itemNames == 0 then
				createLabel(body, "No Gu are living with you yet.", 15, palette.Muted)
			end
			for _, itemName in ipairs(itemNames) do
				createInventoryLine(body, itemName, state.Inventory[itemName], state.ItemDefinitions)
			end
		elseif cultivationTab == "Techniques" then
			createLabel(body, "Primitive Killer Moves", 18, palette.Gold, Enum.Font.GothamBold)
		local discovered = state.CombinationState and state.CombinationState.Discovered or {}
		local discoveredCount = 0
		for moveName, move in pairs(discovered) do
			discoveredCount += 1
			createLabel(body, `{moveName}: {move.Text}`, 14, palette.Reward)
		end
		if discoveredCount == 0 then
			createLabel(body, "No crude resonance has stabilized yet.", 14, palette.Muted)
		end

		local guIds = getOwnedGuIds(state, 3)
		createMenuButton(body, "Test Crude Gu Resonance", #guIds >= 2, function()
			if not actionRequest then
				return
			end

			actionRequest:FireServer({
				Action = Constants.Actions.CombineGu,
				GuIds = guIds,
			})
		end)

		createLabel(body, "Field Enhancement", 18, palette.Gold, Enum.Font.GothamBold)
		local selected = state.EnhancementState and state.EnhancementState.Selected
		createLabel(body, selected and `Prepared: {selected.Name}` or "Prepared: none", 14, palette.Muted)
		createMenuButton(body, "No Enhancement", true, function()
			sendEnhancement("None")
		end)

		local ownedGu = getOwnedGuIds(state, 5)
		for _, guId in ipairs(ownedGu) do
			local gu = state.GuDefinitions[guId]
			createMenuButton(body, `Prepare {gu.DisplayName}`, true, function()
				sendEnhancement("Gu", guId)
			end)
		end

		for moveName in pairs(discovered) do
			createMenuButton(body, `Prepare {moveName}`, true, function()
				sendEnhancement("KillerMove", moveName)
			end)
		end
		elseif cultivationTab == "Physique" then
			local physique = state.PhysiqueState or {}
			createLabel(body, physique.Name or state.Physique or "Normal Physique", 19, palette.Gold, Enum.Font.GothamBold)
			createLabel(body, `Aperture grade: {physique.Grade or state.ApertureGrade}`, 16, palette.Text)
			createLabel(body, physique.GradeDescription or "", 14, palette.Muted)
			createLabel(body, physique.Description or state.PhysiqueDescription or "", 15, palette.Cultivation)
			if physique.Danger and physique.Danger ~= "" then
				createLabel(body, `Danger: {physique.Danger}`, 14, palette.Danger)
			end
			local modifiers = physique.Modifiers or {}
			createLabel(body, `Capacity x{string.format("%.2f", modifiers.Capacity or 1)}  Recovery x{string.format("%.2f", modifiers.Recovery or 1)}  Cultivation x{string.format("%.2f", modifiers.Cultivation or 1)}`, 14, palette.GoldSoft)
		end
	elseif name == "Village" then
		createLabel(body, "Village", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, "The road noise thins into bargaining, food smoke, and cautious rumor.", 15, palette.System)
		createMenuButton(body, "Material Shop", true, function()
			shopTab = "MaterialShop"
			sendUiState(Constants.UiStates.Shop)
			openMenu("Shop")
		end)
		createMenuButton(body, "Gu Shop", true, function()
			shopTab = "GuShop"
			sendUiState(Constants.UiStates.Shop)
			openMenu("Shop")
		end)
		createMenuButton(body, "Equipment Shop", true, function()
			shopTab = "EquipmentShop"
			sendUiState(Constants.UiStates.Shop)
			openMenu("Shop")
		end)
		createMenuButton(body, "Food Shop", true, function()
			shopTab = "FoodShop"
			sendUiState(Constants.UiStates.Shop)
			openMenu("Shop")
		end)
		createMenuButton(body, "Inn", true, function()
			sendUiState(Constants.UiStates.Inn)
			openMenu("Inn")
		end)
		createMenuButton(body, "Leave Village", true, function()
			sendUiState(Constants.UiStates.Main)
			closeMenu()
		end)
	elseif name == "Inventory" then
		createLabel(body, "Inventory", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, `Carry: {string.format("%.1f", state.CarryWeight or 0)}/{state.MaxCarryWeight or 0}`, 15, palette.GoldSoft)

		local tabRow = Instance.new("Frame")
		tabRow.BackgroundTransparency = 1
		tabRow.Size = UDim2.new(1, 0, 0, 38)
		tabRow.Active = false
		tabRow.Parent = body

		local tabLayout = Instance.new("UIListLayout")
		tabLayout.FillDirection = Enum.FillDirection.Horizontal
		tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
		tabLayout.Padding = UDim.new(0, 6)
		tabLayout.Parent = tabRow

		for _, tabName in ipairs({ "Gu", "Materials", "Other" }) do
			local label = tabName == "Gu" and "Aperture / Gu" or tabName
			createTabButton(tabRow, label, inventoryTab == tabName, function()
				inventoryTab = tabName
				updateMenuContent("Inventory", latestState)
			end).Size = UDim2.new(0.33, -4, 1, 0)
		end

		local itemNames = state.InventoryState and state.InventoryState.Tabs and state.InventoryState.Tabs[inventoryTab] or {}
		if #itemNames == 0 then
			createLabel(body, "Nothing useful yet.", 15, palette.Muted)
		end
		for _, itemName in ipairs(itemNames) do
			createInventoryLine(body, itemName, state.Inventory[itemName], state.ItemDefinitions)
		end
	elseif name == "Character" then
		createLabel(body, "Character", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, `Cultivation name: {state.CultivationName}`, 16, palette.Text)
		createLabel(body, `Race: {state.Race}`, 16, palette.Text)
		createLabel(body, `Background: {state.Background}`, 16, palette.Text)
		createLabel(body, `Health: {state.Health}/{state.MaxHealth}`, 16, palette.Text)
		createLabel(body, `Energy: {state.Energy}/{state.MaxEnergy}`, 16, palette.Text)
		createLabel(body, `Primeval Essence: {state.PrimevalEssence}/{state.MaxPrimevalEssence}`, 16, palette.Text)
		createLabel(body, `Fatigue: {state.Fatigue}/{state.MaxFatigue}`, 16, palette.Text)
		createLabel(body, `Morale: {state.Morale}/100`, 16, palette.Text)
		for _, statName in ipairs({ "Strength", "Agility", "Vitality", "Spirit", "Perception", "Luck" }) do
			createLabel(body, formatStat(state, statName), 15, palette.Text)
		end
		if state.InheritanceClues and #state.InheritanceClues > 0 then
			createLabel(body, "Inheritance Clues", 18, palette.Gold, Enum.Font.GothamBold)
			for _, clue in ipairs(state.InheritanceClues) do
				createLabel(body, clue, 14, palette.Exploration)
			end
		end
	elseif name == "Map" then
		createLabel(body, "Map", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, `Current region: {state.Region}`, 16, palette.Text)
		createLabel(body, state.RegionFlavor, 15, palette.Exploration)
		if state.RegionalPower then
			createLabel(body, `Local order: {state.RegionalPower.Structure}`, 15, palette.GoldSoft)
			createLabel(body, table.concat(state.RegionalPower.Names, "  |  "), 14, palette.Muted)
		end
		createLabel(body, "Regional travel is intentionally disabled for this prototype.", 14, palette.Muted)
	elseif name == "System" then
		createLabel(body, "System", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, "Rojo text prototype running.", 16, palette.Text)
		createLabel(body, "C Cultivation  |  I Inventory  |  K Character  |  M Map  |  B Shop  |  P System", 14, palette.Muted)
	elseif name == "Shop" then
		local catalog = state.ShopState and state.ShopState.Catalog or {}
		local activeCatalog = catalog[shopTab] or catalog.MaterialShop or {}
		createLabel(body, activeCatalog.Label or "Village Shop", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, `Copper: {state.Inventory.Copper or 0}  |  Spirit Stones: {state.Inventory.SpiritStones or 0}`, 15, palette.GoldSoft)
		createMenuButton(body, "Back to Village", true, function()
			sendUiState(Constants.UiStates.Village)
			openMenu("Village")
		end)

		local tabRow = Instance.new("Frame")
		tabRow.BackgroundTransparency = 1
		tabRow.Size = UDim2.new(1, 0, 0, 38)
		tabRow.Active = false
		tabRow.Parent = body

		local tabLayout = Instance.new("UIListLayout")
		tabLayout.FillDirection = Enum.FillDirection.Horizontal
		tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
		tabLayout.Padding = UDim.new(0, 6)
		tabLayout.Parent = tabRow

		for _, entry in ipairs({
			{ Id = "MaterialShop", Label = "Materials" },
			{ Id = "GuShop", Label = "Gu" },
			{ Id = "EquipmentShop", Label = "Equipment" },
			{ Id = "FoodShop", Label = "Food" },
		}) do
			createTabButton(tabRow, entry.Label, shopTab == entry.Id, function()
				shopTab = entry.Id
				updateMenuContent("Shop", latestState)
			end).Size = UDim2.new(0.25, -5, 1, 0)
		end

		for _, shopItem in ipairs(activeCatalog.Items or {}) do
			local costText = `{shopItem.Copper or 0} copper`
			if shopItem.SpiritStones then
				costText = `{costText}, {shopItem.SpiritStones} spirit stone`
			end
			local card = Instance.new("Frame")
			card.BackgroundColor3 = palette.PanelDark
			card.BackgroundTransparency = 0.05
			card.BorderSizePixel = 0
			card.Size = UDim2.new(1, 0, 0, 92)
			card.Active = false
			card.Parent = body
			addCorner(card, 6)
			addStroke(card, palette.Stroke, 0.5)
			addPadding(card, 10)

			local title = createLabel(card, `{shopItem.ItemName} x{shopItem.Amount or 1}`, 16, palette.Text, Enum.Font.GothamBold)
			title.Size = UDim2.new(1, -96, 0, 24)
			local price = createLabel(card, costText, 14, palette.GoldSoft)
			price.Position = UDim2.fromOffset(0, 26)
			price.Size = UDim2.new(1, -96, 0, 20)
			local description = createLabel(card, shopItem.Description or "", 13, palette.Muted)
			description.Position = UDim2.fromOffset(0, 50)
			description.Size = UDim2.new(1, -96, 0, 36)

			local buyButton = createMenuButton(card, "Buy", true, function()
				if not actionRequest then
					return
				end

				actionRequest:FireServer({
					Action = Constants.Actions.ShopPurchase,
					ShopId = shopTab,
					ItemId = shopItem.Id,
				})
			end)
			buyButton.Position = UDim2.new(1, -82, 0, 26)
			buyButton.Size = UDim2.fromOffset(72, 36)
		end
	elseif name == "Inn" then
		createLabel(body, "Inn", 24, palette.Gold, Enum.Font.GothamBold)
		createLabel(body, `Copper: {state.Inventory.Copper or 0}  |  Spirit Stones: {state.Inventory.SpiritStones or 0}`, 15, palette.GoldSoft)
		createLabel(body, "Rest becomes a choice between pride, safety, and a locked door.", 15, palette.System)
		createMenuButton(body, "Back to Village", true, function()
			sendUiState(Constants.UiStates.Village)
			openMenu("Village")
		end)

		local innState = state.InnState and state.InnState.Options or {}
		for _, optionId in ipairs({ "StreetRest", "CheapRoom", "StandardRoom", "PrivateRoom" }) do
			local option = innState[optionId]
			if option then
				local costText = option.Copper and option.Copper > 0 and `{option.Copper} copper` or "Free"
				if option.SpiritStones and option.SpiritStones > 0 then
					costText = `{costText}, {option.SpiritStones} spirit stone`
				end
				createLabel(body, `{option.Label} - {costText}`, 16, palette.Text, Enum.Font.GothamBold)
				createLabel(body, option.Description or "", 13, palette.Muted)
				createActionMenuButton(body, "Rest Here", `InnRest:{optionId}`, {
					Action = Constants.Actions.InnRest,
					Mode = optionId,
				})
			end
		end
	end
end

local function renderStatus(state)
	clearList(statusList)

	local currentStage = state.CultivationState and state.CultivationState.Current
	createLabel(statusList, state.CultivationName or "Unnamed Cultivator", 22, palette.Gold, Enum.Font.GothamBold)
	createLabel(statusList, currentStage and currentStage.Name or state.Realm, 15, palette.Cultivation)
	createLabel(statusList, `Aperture: {state.ApertureGrade or "C Grade"}`, 14, palette.GoldSoft)
	createLabel(statusList, `Region: {state.Region}`, 13, palette.Muted)

	createLabel(statusList, "Condition", 16, palette.Gold, Enum.Font.GothamBold)
	createLabel(statusList, `Health    {state.Health}/{state.MaxHealth}`, 15, palette.Text)
	createLabel(statusList, `Energy    {state.Energy}/{state.MaxEnergy}`, 15, palette.Text)
	createLabel(statusList, `Essence   {state.PrimevalEssence}/{state.MaxPrimevalEssence}`, 15, palette.GoldSoft)
	createLabel(statusList, `Fatigue   {state.Fatigue}/{state.MaxFatigue}`, 15, state.Fatigue > 75 and palette.Danger or palette.Text)
	createLabel(statusList, `Morale    {state.Morale}/100`, 15, palette.Text)

	createLabel(statusList, "Stats", 16, palette.Gold, Enum.Font.GothamBold)
	for _, statName in ipairs({ "Strength", "Agility", "Vitality", "Spirit", "Perception", "Luck" }) do
		createLabel(statusList, formatStat(state, statName), 14, palette.Muted)
	end
end

local function getLogText(entry)
	if type(entry) == "table" then
		return tostring(entry.Text or "")
	end

	return tostring(entry)
end

local function getLogCategory(entry)
	if type(entry) == "table" then
		return tostring(entry.Category or Constants.MessageCategories.System)
	end

	return Constants.MessageCategories.System
end

local function renderLog(state)
	clearList(logList)

	local uiState = state.UiState or Constants.UiStates.Main
	if activeMenu or uiState == Constants.UiStates.Village or uiState == Constants.UiStates.Shop or uiState == Constants.UiStates.Inn or uiState == Constants.UiStates.Cultivation then
		logPanel.Size = UDim2.fromScale(1, 1)
	else
		local actionHeight = 172
		logPanel.Size = UDim2.new(1, 0, 1, -(actionHeight + 12))
	end

	createLabel(logList, uiState == Constants.UiStates.Exploring and "Explore Direction Select" or "Mortal Chronicle", 24, palette.Gold, Enum.Font.GothamBold)
	if uiState == Constants.UiStates.Exploring and not state.PendingEvent and not state.PendingCombat then
		createLabel(logList, "Choose a direction below. The road will answer with travel, danger, treasure, or old traces.", 16, palette.Exploration)
	end

	local newestText = state.Log[1] and getLogText(state.Log[1]) or nil

	for visualIndex = #state.Log, 1, -1 do
		local entry = state.Log[visualIndex]
		local category = getLogCategory(entry)
		local card = Instance.new("Frame")
		card.BackgroundColor3 = palette.PanelDark
		card.BackgroundTransparency = category == Constants.MessageCategories.Reward and 0.02 or 0.18
		card.BorderSizePixel = 0
		card.Size = UDim2.new(1, 0, 0, 54)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.Active = false
		card.LayoutOrder = (#state.Log - visualIndex) + 2
		card.Parent = logList
		addCorner(card, 5)
		local stroke = addStroke(card, categoryColors[category] or palette.Stroke, category == Constants.MessageCategories.Reward and 0.2 or 0.7)
		stroke.Thickness = category == Constants.MessageCategories.Reward and 2 or 1
		addPadding(card, 9)

		local tag = createLabel(card, string.upper(category), 11, categoryColors[category] or palette.Muted, Enum.Font.GothamBold)
		tag.Size = UDim2.new(1, 0, 0, 16)
		local label = createLabel(card, getLogText(entry), 16, categoryColors[category] or palette.Text)
		label.Position = UDim2.fromOffset(0, 18)
		label.Size = UDim2.new(1, 0, 0, 34)

		if visualIndex == 1 and newestText ~= lastNewestLogText then
			label.TextTransparency = 1
			card.BackgroundTransparency = 0.35
			TweenService:Create(label, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				TextTransparency = 0,
			}):Play()
			TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = category == Constants.MessageCategories.Reward and 0.02 or 0.18,
			}):Play()
		end
	end

	lastNewestLogText = newestText

	task.defer(function()
		logScroller.CanvasPosition = Vector2.new(0, 100000)
	end)
end

local function renderInventory(state)
	clearList(inventoryList)

	createLabel(inventoryList, "Inventory", 22, palette.Gold, Enum.Font.GothamBold)
	createLabel(inventoryList, `Carry {string.format("%.1f", state.CarryWeight or 0)}/{state.MaxCarryWeight or 0}`, 14, palette.GoldSoft)
	createLabel(inventoryList, "Gu live in the aperture and do not count toward carry weight.", 12, palette.Muted)

	local tabs = state.InventoryState and state.InventoryState.Tabs
	if not tabs then
		return
	end

	for _, tabName in ipairs({ "Gu", "Materials", "Other" }) do
		createLabel(inventoryList, tabName == "Gu" and "Aperture / Gu" or tabName, 16, palette.Gold, Enum.Font.GothamBold)
		local itemNames = tabs[tabName] or {}
		if #itemNames == 0 then
			createLabel(inventoryList, "None", 13, palette.Muted)
		end
		for _, itemName in ipairs(itemNames) do
			createInventoryLine(inventoryList, itemName, state.Inventory[itemName], state.ItemDefinitions)
		end
	end
end

function renderButtons(state)
	currentLocks = state.ActionLocks or {}
	if not actionsPanel then
		return
	end

	local uiState = state.UiState or Constants.UiStates.Main
	if state.PendingCombat or state.PendingEvent or activeMenu or (uiState ~= Constants.UiStates.Main and uiState ~= Constants.UiStates.Exploring) then
		actionsPanel.Visible = false
		actionsPanel.Size = UDim2.new(1, 0, 0, 0)
		clearList(actionsPanel)
		buttonsByAction = {}
		return
	end

	actionsPanel.Visible = true
	actionsPanel.Size = UDim2.new(1, 0, 0, 172)
	clearList(actionsPanel)
	buttonsByAction = {}

	currentActionContext = uiState == Constants.UiStates.Exploring and "Explore" or "Main"
	local definitions = contextualButtons[currentActionContext] or contextualButtons.Main
	for index, definition in ipairs(definitions) do
		local button = createButton(actionsPanel, definition)
		button.LayoutOrder = index

		if not definition.Action then
			continue
		end

		local lockKey = getDefinitionLockKey(definition)
		local lockedReason = lockKey and currentLocks[lockKey]

		if definition.Action == Constants.Actions.Refinement and lockedReason then
			button.Text = "Refinement Locked"
		elseif definition.Action == Constants.Actions.Refinement then
			button.Text = "Refine Mortal Gu"
		elseif definition.Action == Constants.Actions.AttemptAwakening then
			local currentStage = state.CultivationState and state.CultivationState.Current
			button.Text = currentStage and currentStage.Id == "Mortal" and "Awaken Aperture" or "Breakthrough"
		else
			button.Text = definition.Label
		end

		if lockedReason then
			button.Active = true
			button.AutoButtonColor = false
			button.BackgroundColor3 = Color3.fromRGB(29, 26, 22)
			button.TextColor3 = palette.Muted
			button:SetAttribute("LockedReason", lockedReason)
		else
			button.Active = true
			button.AutoButtonColor = true
			button.BackgroundColor3 = palette.Button
			button.TextColor3 = palette.Gold
			button:SetAttribute("LockedReason", nil)
		end
	end
end

local function sendStabilize()
	if not refinementActive or not actionRequest then
		return
	end

	refinementActive = false
	refinementPanel.Visible = false
	if refinementTween then
		refinementTween:Cancel()
		refinementTween = nil
	end

	actionRequest:FireServer({
		Action = Constants.Actions.Refinement,
		Mode = "Stabilize",
	})
end

local function renderChoices(state)
	if not choicePanel or not choiceList or not logPanel then
		return
	end

	clearList(choiceList)
	choicePanel.Visible = false
	choicePanel.Size = UDim2.new(1, 0, 0, 0)

	local pendingCombat = state.PendingCombat
	if type(pendingCombat) == "table" then
		closeMenu()
		logPanel.Size = UDim2.fromScale(1, 1)
		clearList(logList)

		createLabel(logList, `Combat: {pendingCombat.EnemyName}`, 24, palette.Combat, Enum.Font.GothamBold)
		createLabel(logList, `Enemy Health: {pendingCombat.EnemyHealth}/{pendingCombat.MaxEnemyHealth}  |  Round {pendingCombat.Round}`, 16, palette.Text)

		for _, actionName in ipairs({ "Strike", "Defend", "Flee" }) do
			local label = actionName
			createMenuButton(logList, label, true, function()
				if not actionRequest then
					return
				end

				actionRequest:FireServer({
					Action = Constants.Actions.CombatAction,
					CombatAction = actionName,
				})
			end)
		end

		local readyGu = {}
		for _, guId in ipairs(getOwnedGuIds(state, 6)) do
			if (state.GuCooldowns and state.GuCooldowns[guId] or 0) <= 0 then
				table.insert(readyGu, guId)
			end
		end

		if #readyGu == 0 then
			createMenuButton(logList, "Use Gu: none ready", false, function() end)
		else
			for _, guId in ipairs(readyGu) do
				local gu = state.GuDefinitions[guId]
				createMenuButton(logList, `Use {gu.DisplayName}`, true, function()
					if not actionRequest then
						return
					end

					actionRequest:FireServer({
						Action = Constants.Actions.CombatAction,
						CombatAction = "UseGu",
						GuId = guId,
					})
				end)
			end
		end

		local discovered = state.CombinationState and state.CombinationState.Discovered or {}
		local moveCount = 0
		for moveName in pairs(discovered) do
			moveCount += 1
			local moveDefinition = state.CombinationState and state.CombinationState.Definitions and state.CombinationState.Definitions[moveName] or {}
			local essenceCost = moveDefinition.EssenceCost or 0
			local canUse = (state.PrimevalEssence or 0) >= essenceCost
			createMenuButton(logList, `Use {moveName}`, canUse, function()
				if not actionRequest then
					return
				end

				actionRequest:FireServer({
					Action = Constants.Actions.CombatAction,
					CombatAction = "UseKillerMove",
					MoveName = moveName,
				})
			end)
		end

		if moveCount == 0 then
			createMenuButton(logList, "Use Killer Move: none known", false, function() end)
		end
		return
	end

	local pendingEvent = state.PendingEvent
	if type(pendingEvent) ~= "table" then
		return
	end

	closeMenu()
	logPanel.Size = UDim2.fromScale(1, 1)
	clearList(logList)

	local eventCategory = pendingEvent.MessageCategory or Constants.MessageCategories.Exploration
	createLabel(logList, pendingEvent.Name or "Road Event", 24, categoryColors[eventCategory] or palette.Gold, Enum.Font.GothamBold)
	createLabel(logList, pendingEvent.Text or "", 17, palette.Text)

	for _, choice in ipairs(pendingEvent.Choices or {}) do
		createMenuButton(logList, choice.Label or "Respond", true, function()
			if not actionRequest then
				return
			end

			actionRequest:FireServer({
				Action = Constants.Actions.ResolveEvent,
				ChoiceId = choice.Id,
			})
		end)
	end
end

local function renderRefinement(state)
	local pending = state.PendingRefinement

	if not pending or not pending.Active then
		refinementActive = false
		refinementPanel.Visible = false
		if refinementTween then
			refinementTween:Cancel()
			refinementTween = nil
		end
		return
	end

	if refinementActive then
		return
	end

	refinementActive = true
	refinementPanel.Visible = true
	refinementNeedle.Position = UDim2.fromScale(0, 0.5)
	refinementTarget.Position = UDim2.fromScale(math.clamp(pending.TargetAlpha, 0.08, 0.92), 0.5)

	refinementTween = TweenService:Create(refinementNeedle, TweenInfo.new(pending.Duration, Enum.EasingStyle.Linear), {
		Position = UDim2.fromScale(1, 0.5),
	})
	refinementTween:Play()
	refinementTween.Completed:Connect(function()
		if refinementActive then
			sendStabilize()
		end
	end)
end

local function createOverlayMenu(parent, name)
	local panel = createPanel(parent, `{name}Menu`)
	panel.AnchorPoint = Vector2.new(0, 0)
	panel.Position = UDim2.fromScale(0, 0)
	panel.Size = UDim2.fromScale(1, 1)
	panel.Visible = false
	panel.ZIndex = 20

	local body = createScrollingList(panel, "Body")
	body.ZIndex = 21
	menus[name] = panel
	return panel
end

local function getCenterMenuForState(state)
	if state.PendingCombat or state.PendingEvent then
		return nil
	end

	local uiState = state.UiState
	if uiState == Constants.UiStates.Cultivation then
		return "Cultivation"
	elseif uiState == Constants.UiStates.Village then
		return "Village"
	elseif uiState == Constants.UiStates.Shop then
		return "Shop"
	elseif uiState == Constants.UiStates.Inn then
		return "Inn"
	end

	return nil
end

local function buildRefinementPanel(parent)
	refinementPanel = createPanel(parent, "RefinementMinigame")
	refinementPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	refinementPanel.Position = UDim2.fromScale(0.5, 0.5)
	refinementPanel.Size = UDim2.fromOffset(470, 142)
	refinementPanel.Visible = false
	refinementPanel.ZIndex = 30

	createLabel(refinementPanel, "Refinement Stabilization", 20, palette.Gold, Enum.Font.GothamBold).ZIndex = 31
	createLabel(refinementPanel, "Press Space or Stabilize as the needle crosses the gold mark.", 14, palette.Muted).ZIndex = 31

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.BackgroundColor3 = palette.PanelDark
	bar.BorderSizePixel = 0
	bar.Position = UDim2.fromOffset(16, 68)
	bar.Size = UDim2.new(1, -32, 0, 18)
	bar.ZIndex = 31
	bar.Parent = refinementPanel
	addCorner(bar, 6)
	addStroke(bar, palette.Stroke, 0.4)

	refinementTarget = Instance.new("Frame")
	refinementTarget.Name = "Target"
	refinementTarget.AnchorPoint = Vector2.new(0.5, 0.5)
	refinementTarget.BackgroundColor3 = palette.Gold
	refinementTarget.BorderSizePixel = 0
	refinementTarget.Position = UDim2.fromScale(0.5, 0.5)
	refinementTarget.Size = UDim2.fromOffset(16, 30)
	refinementTarget.ZIndex = 32
	refinementTarget.Parent = bar
	addCorner(refinementTarget, 4)

	refinementNeedle = Instance.new("Frame")
	refinementNeedle.Name = "Needle"
	refinementNeedle.AnchorPoint = Vector2.new(0.5, 0.5)
	refinementNeedle.BackgroundColor3 = palette.Text
	refinementNeedle.BorderSizePixel = 0
	refinementNeedle.Position = UDim2.fromScale(0, 0.5)
	refinementNeedle.Size = UDim2.fromOffset(6, 30)
	refinementNeedle.ZIndex = 33
	refinementNeedle.Parent = bar
	addCorner(refinementNeedle, 3)

	local stabilize = Instance.new("TextButton")
	stabilize.Name = "Stabilize"
	stabilize.BackgroundColor3 = palette.Button
	stabilize.BorderSizePixel = 0
	stabilize.Position = UDim2.new(0.5, -75, 1, -42)
	stabilize.Size = UDim2.fromOffset(150, 30)
	stabilize.Font = Enum.Font.GothamMedium
	stabilize.Text = "Stabilize"
	stabilize.TextColor3 = palette.Gold
	stabilize.TextSize = 15
	stabilize.ZIndex = 31
	stabilize.Parent = refinementPanel
	addCorner(stabilize, 6)
	addStroke(stabilize, palette.Stroke, 0.45)
	stabilize.MouseButton1Click:Connect(sendStabilize)
end

function UIController.Init(remote)
	actionRequest = remote

	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CultivationRPGGui"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.BackgroundColor3 = palette.Background
	background.BorderSizePixel = 0
	background.Active = false
	background.Size = UDim2.fromScale(1, 1)
	background.Parent = screenGui

	local shell = Instance.new("Frame")
	shell.Name = "Shell"
	shell.BackgroundTransparency = 1
	shell.Active = false
	shell.Position = UDim2.new(0.015, 0, 0.025, 0)
	shell.Size = UDim2.new(0.97, 0, 0.94, 0)
	shell.Parent = background

	local shellLayout = Instance.new("UIListLayout")
	shellLayout.FillDirection = Enum.FillDirection.Horizontal
	shellLayout.SortOrder = Enum.SortOrder.LayoutOrder
	shellLayout.Padding = UDim.new(0, 14)
	shellLayout.Parent = shell

	local statusPanel = createPanel(shell, "StatusPanel")
	statusPanel.LayoutOrder = 1
	statusPanel.Size = UDim2.new(0.21, -10, 1, 0)
	statusList = createScrollingList(statusPanel, "StatusList")

	local centerPanel = createPanel(shell, "NarrativePanel")
	centerPanel.LayoutOrder = 2
	centerPanel.Size = UDim2.new(0.54, -10, 1, 0)

	local centerLayout = Instance.new("UIListLayout")
	centerLayout.FillDirection = Enum.FillDirection.Vertical
	centerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	centerLayout.Padding = UDim.new(0, 12)
	centerLayout.Parent = centerPanel

	logPanel = Instance.new("Frame")
	logPanel.Name = "LogPanel"
	logPanel.BackgroundColor3 = palette.PanelDark
	logPanel.BorderSizePixel = 0
	logPanel.LayoutOrder = 1
	logPanel.Size = UDim2.new(1, 0, 1, -184)
	logPanel.Parent = centerPanel
	addCorner(logPanel, 6)
	addStroke(logPanel, palette.Stroke, 0.55)
	addPadding(logPanel, 12)
	logScroller = createScrollingList(logPanel, "LogList")
	logList = logScroller

	choicePanel = Instance.new("Frame")
	choicePanel.Name = "ChoicePanel"
	choicePanel.BackgroundColor3 = palette.PanelDark
	choicePanel.BorderSizePixel = 0
	choicePanel.LayoutOrder = 2
	choicePanel.Size = UDim2.new(1, 0, 0, 0)
	choicePanel.Visible = false
	choicePanel.Parent = centerPanel
	addCorner(choicePanel, 6)
	addStroke(choicePanel, palette.Stroke, 0.55)
	addPadding(choicePanel, 10)
	choiceList = createScrollingList(choicePanel, "ChoiceList")

	actionsPanel = Instance.new("Frame")
	actionsPanel.Name = "ActionsPanel"
	actionsPanel.BackgroundColor3 = palette.PanelDark
	actionsPanel.BorderSizePixel = 0
	actionsPanel.LayoutOrder = 3
	actionsPanel.Size = UDim2.new(1, 0, 0, 172)
	actionsPanel.Parent = centerPanel
	addCorner(actionsPanel, 6)
	addStroke(actionsPanel, palette.Stroke, 0.55)
	addPadding(actionsPanel, 10)

	local buttonGrid = Instance.new("UIGridLayout")
	buttonGrid.CellPadding = UDim2.fromOffset(8, 8)
	buttonGrid.CellSize = UDim2.new(0.5, -4, 0, 44)
	buttonGrid.SortOrder = Enum.SortOrder.LayoutOrder
	buttonGrid.Parent = actionsPanel

	local inventoryPanel = createPanel(shell, "InventoryPanel")
	inventoryPanel.LayoutOrder = 3
	inventoryPanel.Size = UDim2.new(0.25, -10, 1, 0)
	inventoryList = createScrollingList(inventoryPanel, "InventoryList")

	local overlayRoot = Instance.new("Frame")
	overlayRoot.Name = "OverlayRoot"
	overlayRoot.BackgroundTransparency = 1
	overlayRoot.Active = false
	overlayRoot.Size = UDim2.fromScale(1, 1)
	overlayRoot.ZIndex = 20
	overlayRoot.Parent = background

	createOverlayMenu(logPanel, "Cultivation")
	createOverlayMenu(logPanel, "Village")
	createOverlayMenu(logPanel, "Shop")
	createOverlayMenu(logPanel, "Inn")
	createOverlayMenu(logPanel, "Inventory")
	createOverlayMenu(logPanel, "Character")
	createOverlayMenu(logPanel, "Map")
	createOverlayMenu(logPanel, "System")
	buildRefinementPanel(overlayRoot)

	tooltip = Instance.new("TextLabel")
	tooltip.Name = "Tooltip"
	tooltip.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
	tooltip.BorderSizePixel = 0
	tooltip.Active = false
	tooltip.Size = UDim2.fromOffset(300, 96)
	tooltip.AutomaticSize = Enum.AutomaticSize.Y
	tooltip.Visible = false
	tooltip.Font = Enum.Font.Gotham
	tooltip.TextColor3 = palette.Text
	tooltip.TextSize = 13
	tooltip.TextWrapped = true
	tooltip.TextXAlignment = Enum.TextXAlignment.Left
	tooltip.TextYAlignment = Enum.TextYAlignment.Top
	tooltip.ZIndex = 40
	tooltip.Parent = background
	addCorner(tooltip, 6)
	addStroke(tooltip, palette.Stroke, 0.3)
	addPadding(tooltip, 8)

	createLabel(statusList, "Vitals", 22, palette.Gold, Enum.Font.GothamBold)
	createLabel(statusList, "Waiting for profile...", 15, palette.Muted)
	createLabel(logList, "Mortal Chronicle", 24, palette.Gold, Enum.Font.GothamBold)
	createLabel(logList, "Waiting for the server ledger...", 16, palette.Muted)
	createLabel(inventoryList, "Inventory", 22, palette.Gold, Enum.Font.GothamBold)
	createLabel(inventoryList, "Empty for now.", 15, palette.Muted)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Escape then
			if activeMenu then
				if activeMenuName == "Shop" or activeMenuName == "Inn" then
					sendUiState(Constants.UiStates.Village)
					openMenu("Village")
				elseif activeMenuName == "Cultivation" or activeMenuName == "Village" then
					sendUiState(Constants.UiStates.Main)
					closeMenu()
				else
					closeMenu()
				end
			else
				openMenu("System")
			end
			return
		end

		if gameProcessed then
			return
		end

		if input.KeyCode == Enum.KeyCode.C then
			sendUiState(Constants.UiStates.Cultivation)
			openMenu("Cultivation")
		elseif input.KeyCode == Enum.KeyCode.I then
			openMenu("Inventory")
		elseif input.KeyCode == Enum.KeyCode.K then
			openMenu("Character")
		elseif input.KeyCode == Enum.KeyCode.M then
			openMenu("Map")
		elseif input.KeyCode == Enum.KeyCode.B then
			sendUiState(Constants.UiStates.Village)
			openMenu("Village")
		elseif input.KeyCode == Enum.KeyCode.P then
			openMenu("System")
		elseif input.KeyCode == Enum.KeyCode.Space then
			sendStabilize()
		end
	end)
end

function UIController.Render(state)
	if not state or not screenGui then
		return
	end

	latestState = state
	local desiredMenu = getCenterMenuForState(state)
	if desiredMenu then
		openMenu(desiredMenu)
	elseif activeMenuName == "Cultivation" or activeMenuName == "Village" or activeMenuName == "Shop" or activeMenuName == "Inn" then
		closeMenu()
	end

	renderStatus(state)
	renderLog(state)
	renderChoices(state)
	renderInventory(state)
	renderButtons(state)
	renderRefinement(state)

	if activeMenuName then
		updateMenuContent(activeMenuName, state)
	end
end

return UIController
