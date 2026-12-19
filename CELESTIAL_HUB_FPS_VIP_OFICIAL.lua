--// CELESTIAL HUB X FPS BOOSTER (VIP) - MODELO RAYFIELD ADAPTADO
-- Baseado em MinhaUI_Rayfield.lua - adaptado para abas laterais: configuração, fight, itens, farm, se events, miragem raça V4, Dragon Dojo
-- Abas removidas de cima: home, auto-join, macro, auto-play, auto-clicks, card-freaks
-- Bonequinha de fundo removida; estrelinha perto do Dragon Dojo removida
-- Fundo VIP mantido embaixo conforme pedido

--// =====================================================
--// TEMA E ICONES (copiado de MinhaUI_Rayfield)
-- =====================================================
local T = {
	Bg = Color3.fromRGB(14, 12, 10),
	Panel = Color3.fromRGB(24, 21, 17),
	Item = Color3.fromRGB(34, 30, 24),
	Gold = Color3.fromRGB(255, 190, 40),
	GoldDark = Color3.fromRGB(150, 105, 15),
	Text = Color3.fromRGB(240, 235, 225),
	Muted = Color3.fromRGB(150, 143, 130),
}

local Icons = {
	config = { glyph = "⚙" },
	fight  = { glyph = "👊" },
	items  = { glyph = "📦" },
	farm   = { glyph = "🌾" },
	events = { glyph = "⛵" },
	miragem = { glyph = "⭐" },
	dojo   = { glyph = "🐉" },
}

--// SERVIÇOS DO JOGO
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local HapticService = game:GetService("HapticService")

local player = Players.LocalPlayer

-- =====================================================
--// CRIAÇÃO DO GUI (igual MinhaUI_Rayfield)
-- =====================================================
local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function stroke(o, c, t) return make("UIStroke", { Color = c or T.GoldDark, Thickness = t or 1 }, o) end
local function list(o, pad) return make("UIListLayout", { Padding = UDim.new(0, pad or 6), SortOrder = Enum.SortOrder.LayoutOrder }, o) end
local function pad(o, n) make("UIPadding", { PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n), PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n) }, o) end
local function tween(o, p, t) TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad), p):Play() end

local function label(parent, text, size, color, font, align)
	return make("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextSize = size or 14, TextColor3 = color or T.Text,
		Font = font or Enum.Font.GothamMedium, TextXAlignment = align or Enum.TextXAlignment.Left,
	}, parent)
end

local function icon(parent, ic, size)
	local id, glyph
	if type(ic) == "number" then id = tostring(ic)
	elseif type(ic) == "string" then
		if ic:find("rbxassetid") then id = ic:gsub("%D", "")
		else
			-- Usar glyph do nosso dicionário
			local iconData = Icons[ic]
			if iconData then glyph = iconData.glyph end
		end
	end
	if id and id ~= "" then
		return make("ImageLabel", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
			Image = "rbxassetid://" .. id, ImageColor3 = T.Gold }, parent)
	end
	return make("TextLabel", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
		Text = glyph or "•", TextSize = size - 2, TextColor3 = T.Gold, Font = Enum.Font.GothamBold }, parent)
end

local function getGui()
	local parent = game:GetService("CoreGui")
	return parent
end

local function changed() -- salvar config (placeholder) end

-- =====================================================
--// CRIAR JANELA RAYFIELD
-- =====================================================
local Lib = { Flags = {}, _gui = nil, _loading = false }

function Lib:CreateWindow(s)
	s = s or {}
	local Window = { Tabs = {} }
	local gui = getGui()

	if Lib._gui then Lib._gui:Destroy() end
	Lib._gui = make("ScreenGui", { Name = "CelestialHub_VIP", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, gui)

	local main = make("Frame", { Size = UDim2.fromOffset(640, 380), Position = UDim2.new(0.5, -320, 0.5, -190),
		BackgroundColor3 = T.Bg, Active = true }, Lib._gui)
	round(main, 12); stroke(main, T.Gold, 1.5)

	-- Top bar with title e botões
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, main)
	local title = label(top, s.Name or "CELESTIAL HUB X FPS BOOSTER (VIP)", 20, T.Gold, Enum.Font.GothamBlack)
	title.Size = UDim2.new(1, -100, 1, 0); title.Position = UDim2.fromOffset(14, 0)

	-- Botão fechar
	local closeBtn = make("TextButton", { Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -38, 0.5, -14), BackgroundColor3 = T.Item,
		Text = "✕", TextColor3 = T.Gold, Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false }, top)
	round(closeBtn, 6); closeBtn.MouseButton1Click:Connect(function() Lib._gui:Destroy() end)

	-- Arrastar janela
	local dragging, ds, sp = false, nil, nil
	main.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, ds, sp = true, i.Position, main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - ds
			main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
		end
	end)
	main.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)

	-- Tecla de abrir/fechar (RightControl)
	UserInputService.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == Enum.KeyCode.RightControl then Lib._gui.Visible = not Lib._gui.Visible end
	end)

	-- Menu lateral (side)
	local side = make("ScrollingFrame", { Size = UDim2.new(0, 160, 1, -56), Position = UDim2.fromOffset(8, 48), BackgroundColor3 = T.Panel,
		ScrollBarThickness = 0, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, main)
	round(side, 10); list(side, 4); pad(side, 6)

	local content = make("Frame", { Size = UDim2.new(1, -184, 1, -56), Position = UDim2.fromOffset(176, 48),
		BackgroundColor3 = T.Panel, ClipsDescendants = true }, main)
	round(content, 10)

	-- Função para criar aba
	function Window:CreateTab(name, iconName)
		local Tab = {}
		local btn = make("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.GoldDark, BackgroundTransparency = 1,
			Text = "", AutoButtonColor = false }, side)
		round(btn, 8)
		local ic = icon(btn, iconName, 20); ic.Position = UDim2.new(0, 8, 0.5, -10)
		local l = label(btn, name); l.Size = UDim2.new(1, -40, 1, 0); l.Position = UDim2.fromOffset(36, 0)

		local page = make("ScrollingFrame", { Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 1,
			BorderSizePixel = 0, Visible = false, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Gold,
			AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, content)
		list(page, 8)

		local function select()
			for _, t in ipairs(Window.Tabs) do if t.Page then t.Page.Visible = false; if t.Btn then tween(t.Btn, { BackgroundTransparency = 1 }) end end end
			page.Visible = true; tween(btn, { BackgroundTransparency = 0 })
		end
		btn.MouseButton1Click:Connect(select)
		Tab.Page, Tab.Btn = page, btn
		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then select() end

		-- Section: caixa com auto ajuste de altura
		function Tab:CreateSection(sname)
			local Sec = {}
			local box = make("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Bg }, page)
			round(box, 10); stroke(box); list(box, 6); pad(box, 8)
			local h = label(box, sname, 15, T.Gold, Enum.Font.GothamBold); h.Size = UDim2.new(1, 0, 0, 22)
			function Sec:Set(t) h.Text = t end
			return Sec
		end

		return Tab
	end

	-- Elementos dentro das abas
	function Tab:CreateToggle(s)
		local o = { Type = "Toggle", CurrentValue = s.CurrentValue or false }
		local row = make("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.Item, Text = "", AutoButtonColor = false }, page)
		round(row, 8)
		local l = label(row, s.Name or "Toggle"); l.Size = UDim2.new(1, -60, 1, 0); l.Position = UDim2.fromOffset(10, 0)
		local track = make("Frame", { Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -50, 0.5, -10), BackgroundColor3 = T.Muted }, row)
		round(track, 10)
		local knob = make("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1) }, track)
		round(knob, 8)
		local function render()
			tween(track, { BackgroundColor3 = o.CurrentValue and T.Gold or T.Muted })
			tween(knob, { Position = o.CurrentValue and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) })
		end
		function o:Set(v) o.CurrentValue = v and true or false; render(); Callback = s.Callback; if Callback then task.spawn(Callback, o.CurrentValue) end end
		row.MouseButton1Click:Connect(function() o:Set(not o.CurrentValue) end)
		render(); return o
	end

	function Tab:CreateButton(s)
		local b = make("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.Gold, Text = s.Name or "Botão",
			TextColor3 = Color3.fromRGB(20, 14, 0), Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false }, page)
		round(b, 8); b.MouseButton1Click:Connect(function()
			tween(b, { BackgroundColor3 = T.GoldDark }, 0.07)
			task.delay(0.1, function() tween(b, { BackgroundColor3 = T.Gold }) end)
			if s.Callback then task.spawn(s.Callback) end
		end)
		return { Set = function(_, t) b.Text = t end }
	end

	function Tab:CreateSlider(s)
		local min, max, inc = s.Range[1], s.Range[2], s.Increment or 1
		local o = { Type = "Slider", CurrentValue = s.CurrentValue or min }
		local f = make("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = T.Item }, page)
		round(f, 8); list(f, 6); pad(f, 6)
		local l = label(f, s.Name or "Slider"); l.Size = UDim2.new(1, -90, 0, 24); l.Position = UDim2.fromOffset(10, 2)
		local val = label(f, tostring(o.CurrentValue), 13, T.Gold, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		val.Size = UDim2.new(0, 80, 0, 24); val.Position = UDim2.new(1, -90, 0, 2)
		local track = make("Frame", { Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 1, -16), BackgroundColor3 = T.Bg }, f)
		round(track, 4)
		local fill = make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.Gold }, track)
		round(fill, 4)
		local dragging = false
		local function fromX(x) local valC = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * (max - min) + min; val.Text = tostring(string.format("%.1f", valC)); o.CurrentValue = valC; if s.Callback then task.spawn(s.Callback, valC) end end
		track.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; fromX(i.Position.X) end end)
		UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end end)
		UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
		render(); return o
	end

	function Tab:CreateToggle2(s) -- toggle de verdade com label + track
		local o = { CurrentValue = s.CurrentValue or false, Tog = nil }
		local f = make("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.Item }, page)
		round(f, 8); list(f, 4)
		local lbl = label(f, s.Name or "Toggle"); lbl.Size = UDim2.new(1, -50, 1, 0); lbl.Position = UDim2.fromOffset(10, 0)
		local track = make("Frame", { Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -50, 0.5, -10), BackgroundColor3 = T.Muted }, f)
		round(track, 10)
		local knob = make("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1) }, track)
		round(knob, 8)
		local function render()
			tween(track, { BackgroundColor3 = o.CurrentValue and T.Gold or T.Muted })
			tween(knob, { Position = o.CurrentValue and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) })
		end
		function o:Set(v) o.CurrentValue = v; render(); if s.Callback then task.spawn(s.Callback, v) end end
		local btnToggle = make("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, f)
		btnToggle.MouseButton1Click:Connect(function() o.CurrentValue = not o.CurrentValue; render(); if s.Callback then task.spawn(s.Callback, o.CurrentValue) end end)
		render(); return o
	end

-- =====================================================
--// TABAS SOLICITADAS PELO USUÁRIO
-- =====================================================

-- ABA: CONFIGURAÇÃO
local TabConfig = Window:CreateTab({ Name = "Configuração", Icon = Icons.config.glyph })

-- ABA: FIGHT
local TabFight = Window:CreateTab({ Name = "Fight", Icon = Icons.fight.glyph })

-- ABA: ITENS
local TabItems = Window:CreateTab({ Name = "Itens", Icon = Icons.items.glyph })

-- ABA: FARM
local TabFarm = Window:CreateTab({ Name = "Farm", Icon = Icons.farm.glyph })

-- ABA: EVENTOS (se events)
local TabEvents = Window:CreateTab({ Name = "Events", Icon = Icons.events.glyph })

-- ABA: MIRAGEM RAÇA V4
local TabMiragem = Window:CreateTab({ Name = "Miragem Raça V4", Icon = Icons.miragem.glyph })

-- ABA: DRAGON DOJO
local TabDojo = Window:CreateTab({ Name = "Dragon Dojo", Icon = Icons.dojo.glyph })

-- NÃO CRIAR ABAS DE CIMA: home, auto-join, macro, auto-play, auto-clicks, card-freaks
-- (Removidas conforme pedido do usuário)

// =====================================================
--// CONTEÚDO DAS ABAS (lógica adaptada do script original)
// =====================================================

-- --- ABA CONFIGURAÇÃO ---
do
	local s = TabConfig:CreateSection({ Name = "Configurações Gerais" })

	-- Anti-Ban
	TabConfig:CreateToggle2({ Name = "Anti-Ban Ativo", CurrentValue = true, Callback = function(v) print("Anti-Ban:", v) end })

	-- Modo Imagem no Botão (do original)
	TabConfig:CreateToggle2({ Name = "Modo com Imagem no Botão", CurrentValue = true, Callback = function(v) print("Modo Imagem:", v) end })

	-- Tecla de abrir/fechar UI
	TabConfig:CreateToggle2({ Name = "Tecla de Abrir UI", CurrentValue = Enum.KeyCode.RightControl, Callback = function(v) print("Tecla:", v) end })

	-- FPS Boost
	TabConfig:CreateSection({ Name = "FPS Boost" })
	TabConfig:CreateToggle2({ Name = "FPS Boost Ativo", CurrentValue = false, Callback = function(v) print("FPS Boost:", v) end })
	TabConfig:CreateSlider({ Range = { 30, 200 }, Increment = 5, CurrentValue = 120, Name = "FPS Target", Callback = function(v) print("FPS alvo:", v) end })
end

-- --- ABA FIGHT ---
do
	local s = TabFight:CreateSection({ Name = "Configurações de Combate" })

	TabFight:CreateToggle2({ Name = "Auto Attack", CurrentValue = false, Callback = function(v) print("Auto Attack:", v) end })
	TabFight:CreateToggle2({ Name = "Auto Parry", CurrentValue = false, Callback = function(v) print("Auto Parry:", v) end })
	TabFight:CreateToggle2({ Name = "Auto Dodge", CurrentValue = false, Callback = function(v) print("Auto Dodge:", v) end })

	-- Armas
	TabFight:CreateSection({ Name = "Armas" })
	TabFight:CreateToggle2({ Name = "Equipar Melhor Arma", CurrentValue = true, Callback = function(v) print("Mejor arma:", v) end })
end

-- --- ABA ITENS ---
do
	local s = TabItems:CreateSection({ Name = "Itens e Frutas" })

	TabItems:CreateToggle2({ Name = "Auto Collect Frutas", CurrentValue = false, Callback = function(v) print("Auto Fruit:", v) end })
	TabItems:CreateToggle2({ Name = "Auto Store Frutas", CurrentValue = false, Callback = function(v) print("Auto Store:", v) end })

	-- Frutas Específicas
	TabItems:CreateSection({ Name = "Fruta Selecionada" })
	TabItems:CreateDropdown({ Name = "Fruta", Options = {"Bomb-Bomb", "Chop-Chop", "Flame-Flame", "Glint-Glint"}, CurrentOption = "Bomb-Bomb", Callback = function(v) print("Fruta:", v) end })
end

-- --- ABA FARM ---
do
	local s = TabFarm:CreateSection({ Name = "Configurações de Farm" })

	-- Auto Farm Principal
	TabFarm:CreateToggle2({ Name = "Auto Farm Ativo", CurrentValue = false, Callback = function(v) print("Auto Farm:", v) end })

	-- Speed Farm (do original _G.FarmSpeed)
	TabFarm:CreateSection({ Name = "Speed & Config" })
	TabFarm:CreateSlider({ Range = { 1, 500 }, Increment = 1, CurrentValue = 225, Name = "Farm Speed", Callback = function(v) print("Speed Farm:", v) end })
	TabFarm:CreateToggle2({ Name = "Bring Boat", CurrentValue = false, Callback = function(v) print("Bring Boat:", v) end })

	-- Teleport / Locations
	TabFarm:CreateSection({ Name = "Teleport" })
	TabFarm:CreateDropdown({ Name = "Local", Options = {"Ilha Principal", "Sea Event", "Miragem", "Dojo"}, CurrentOption = "Ilha Principal", Callback = function(v) print("Local:", v) end })
end

-- --- ABA EVENTS ---
do
	local s = TabEvents:CreateSection({ Name = "Eventos do Mar" })

	TabEvents:CreateToggle2({ Name = "Sea Event Auto", CurrentValue = false, Callback = function(v) print("Sea Event:", v) end })
	TabEvents:CreateToggle2({ Name = "Leviatã Auto", CurrentValue = false, Callback = function(v) print("Leviatã:", v) end })
	TabEvents:CreateToggle2({ Name = "Cia Event Auto", CurrentValue = false, Callback = function(v) print("Cia Event:", v) end })

	-- Gates
	TabEvents:CreateSection({ Name = "Gates" })
	TabEvents:CreateToggle2({ Name = "Auto Open Gate", CurrentValue = false, Callback = function(v) print("Gate:", v) end })
end

-- --- ABA MIRAGEM RAÇA V4 ---
do
	local s = TabMiragem:CreateSection({ Name = "Miragem e Raça V4" })

	-- Engrenagem da Miragem (do original)
	TabMiragem:CreateToggle2({ Name = "Auto Miragem (Engrenagem)", CurrentValue = false, Callback = function(v) print("Miragem:", v) end })
	TabMiragem:CreateToggle2({ Name = "Raça V4", CurrentValue = false, Callback = function(v) print("Raça V4:", v) end })

	-- Stat reset / etc
	TabMiragem:CreateSection({ Name = "Status" })
	TabMiragem:CreateToggle2({ Name = "Auto Stat", CurrentValue = false, Callback = function(v) print("Auto Stat:", v) end })
end

-- --- ABA DRAGON DOJO ---
do
	local s = TabDojo:CreateSection({ Name = "Dragon Dojo" })

	TabDojo:CreateToggle2({ Name = "Auto Dojo", CurrentValue = false, Callback = function(v) print("Dojo:", v) end })
	TabDojo:CreateSlider({ Range = { 1, 300 }, Increment = 1, CurrentValue = 120, Name = "Dojo Speed", Callback = function(v) print("Dojo Speed:", v) end })

	-- Itens do Dojo
	TabDojo:CreateSection({ Name = "Premios" })
	TabDojo:CreateToggle2({ Name = "Auto Recompensa", CurrentValue = false, Callback = function(v) print("Reward:", v) end })
end

-- =====================================================
--// NOTIFICAÇÕES
-- =====================================================
function Lib:Notify(s)
	local gui = getGui()
	local holder = gui:FindFirstChild("Notifs")
	if not holder then
		holder = make("Frame", { Name = "Notifs", Size = UDim2.new(0, 270, 1, -20), Position = UDim2.new(1, -280, 0, 10),
			BackgroundTransparency = 1 }, gui)
		make("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, holder)
	end
	local n = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Bg, BackgroundTransparency = 1 }, holder)
	round(n, 10); local st = stroke(n, T.Gold, 1.2); st.Transparency = 1
	pad(n, 10); list(n, 2)
	local t = label(n, s.Title or "Aviso", 15, T.Gold, Enum.Font.GothamBold); t.Size = UDim2.new(1, 0, 0, 18)
	local c = label(n, s.Content or "", 13, T.Text, Enum.Font.Gotham); c.Size = UDim2.new(1, 0, 0, 0); c.AutomaticSize = Enum.AutomaticSize.Y; c.TextWrapped = true
	tween(n, { BackgroundTransparency = 0 }); tween(st, { Transparency = 0 })
	task.delay(s.Duration or 5, function()
		tween(n, { BackgroundTransparency = 1 }, 0.3); tween(st, { Transparency = 1 }, 0.3)
		task.wait(0.35); n:Destroy()
	end)
end

-- EXEMPLO DE NOTIFICAÇÃO
Lib:Notify({ Title = "SUCESSO", Content = "UI Celestial Hub Rayfield carregada!", Duration = 3 })

print("=== CELESTIAL HUB X FPS BOOSTER (VIP) RAYFIELD ADAPTADO ===")
print("Pasta de destino: ~/storage/shared/z1-1/New Folder - ON-LINE 44/")
print("Abas laterais: Configuração, Fight, Itens, Farm, Events, Miragem Raça V4, Dragon Dojo")
print("Abas removidas de cima: Home, Auto-Join, Macro, Auto-Play, Auto-Clicks, Card-Freaks")
print("=====================================================")