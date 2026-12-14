local Players = game:GetService('Players')
local Run = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local TS = game:GetService('TweenService')
local Market = game:GetService('MarketplaceService')
local StatsService = game:GetService('Stats')
local player = Players.LocalPlayer
local E = Enum

local NzxLib = {Version = '1.0.0.0'}
NzxLib.Theme = {
	Bg = Color3.fromRGB(26, 26, 26),
	Panel = Color3.fromRGB(14, 14, 14),
	Card = Color3.fromRGB(255, 255, 255), CardAlpha = .955,
	Text = Color3.fromRGB(245, 245, 245),
	Muted = Color3.fromRGB(140, 140, 140),
	Off = Color3.fromRGB(58, 58, 58),
	Black = Color3.fromRGB(8, 8, 8),
	Good = Color3.fromRGB(80, 220, 130),
	Mid = Color3.fromRGB(245, 200, 70),
	Bad = Color3.fromRGB(240, 80, 80),
	Font = E.Font.Gotham, Bold = E.Font.GothamBold,
}
local T = NzxLib.Theme

NzxLib.Icons = {dashboard = 139929981863901, settings = 80758916183665, bell = 97392696311902, image = 112751259236831, next = 92473583511724,
	close = 110786993356448, minus = 118026365011536, expand = 73085922906397, refresh = 138133190015277, activity = 94212016861936,
	play = 135609604299893, sparkles = 138635884129147, check = 93898873302694, sliders = 85538382643347, arrow = 113692007244654,
	search = 121018724060431, copy = 78979572434545, code = 107380207681249, info = 124560466474914, lock = 134724289526879, star = 136141469398409,
	x = 110786993356448, user = 81589895647169, gauge = 110273524101447, eye = 100033680381365, plus = 111774323017047, list = 113179976918783,
	layers = 81973586053257, folder = 80846616596607, house = 98755624629571, trash = 109843431391323, zap = 130551565616516, shield = 110987169760162,
	clock = 121808839832144, loader = 78408734580845, circlecheck = 85262178816537, squarecheck = 134682053539509, square = 86304921356806}
local function iconId(n)
	if n == nil then return '' end
	if type(n) == 'number' then return 'rbxassetid://' .. n end
	if NzxLib.Icons[n] then return 'rbxassetid://' .. NzxLib.Icons[n] end
	return n
end

local function new(class, props, parent) local o = Instance.new(class); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = parent; return o end
local function pos(x, y) return UDim2.fromOffset(x, y) end
local function round(o, r) return new('UICorner', {CornerRadius = UDim.new(0, r)}, o) end
local function circle(o) return new('UICorner', {CornerRadius = UDim.new(.5, 0)}, o) end
local function stroke(o, t) return new('UIStroke', {Color = T.Text, Transparency = t or .88, Thickness = 1, ApplyStrokeMode = E.ApplyStrokeMode.Border}, o) end
local function pad(o, l, r, t, b) return new('UIPadding', {PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r or l), PaddingTop = UDim.new(0, t or l), PaddingBottom = UDim.new(0, b or t or l)}, o) end
local function vlist(o, gap) return new('UIListLayout', {Padding = UDim.new(0, gap or 8), SortOrder = E.SortOrder.LayoutOrder}, o) end
local function hlist(o, gap) return new('UIListLayout', {FillDirection = E.FillDirection.Horizontal, VerticalAlignment = E.VerticalAlignment.Center, Padding = UDim.new(0, gap or 8), SortOrder = E.SortOrder.LayoutOrder}, o) end
local Lite = false
local function tween(o, t, props, style, dir)
	if t <= 0 or Lite then for k, v in pairs(props) do o[k] = v end; return nil end
	local tw = TS:Create(o, TweenInfo.new(t, style or E.EasingStyle.Quint, dir or E.EasingDirection.Out), props); tw:Play(); return tw
end
local MouseMode = UIS.MouseEnabled and not UIS.TouchEnabled
local BACK = E.EasingStyle.Back
local function label(parent, txt, size, color, bold, props)
	local l = new('TextLabel', {BackgroundTransparency = 1, Text = txt or '', TextSize = size, TextColor3 = color or T.Text, Font = bold and T.Bold or T.Font,
		TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd}, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function img(parent, icon, size, color, props)
	local i = new('ImageLabel', {Size = pos(size, size), BackgroundTransparency = 1, Image = iconId(icon), ImageColor3 = color or T.Text, ScaleType = E.ScaleType.Fit}, parent)
	for k, v in pairs(props or {}) do i[k] = v end
	return i
end
local function safe(fn, ...) if fn then local ok, err = pcall(fn, ...); if not ok then warn('[NzxLib] ' .. tostring(err)) end end end
local function isClick(i) return i.UserInputType == E.UserInputType.MouseButton1 or i.UserInputType == E.UserInputType.Touch end
local function norm(o) if type(o) == 'string' then return {Title = o} end return o or {} end

local function liteVisual(d)
	if d:IsA('UIStroke') then
		if d.Name ~= 'NzxKeep' then d.Enabled = not Lite end
	elseif d:IsA('UIGradient') then
		if d.Name ~= 'NzxKeep' then d.Enabled = not Lite end
	elseif d.Name == 'NzxShine' or d.Name == 'NzxShadow' then
		d.Visible = not Lite
	end
end
local function ripple(btn, input)
	if Lite then return end
	local a, s = btn.AbsolutePosition, btn.AbsoluteSize
	local rx, ry = .5, .5
	if input and input.Position and s.X > 0 then
		rx = math.clamp((input.Position.X - a.X) / s.X, 0, 1); ry = math.clamp((input.Position.Y - a.Y) / s.Y, 0, 1)
	end
	local r = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(rx, ry), Size = UDim2.fromScale(0, 0), SizeConstraint = E.SizeConstraint.RelativeXX,
		BackgroundColor3 = T.Text, BackgroundTransparency = .82, BorderSizePixel = 0}, btn)
	circle(r)
	tween(r, .55, {Size = UDim2.fromScale(2.2, 2.2), BackgroundTransparency = 1}).Completed:Connect(function() r:Destroy() end)
end

local function level(v, good, mid, higherBetter)
	if higherBetter then
		if v >= good then return T.Good elseif v >= mid then return T.Mid end
		return T.Bad
	end
	if v <= good then return T.Good elseif v <= mid then return T.Mid end
	return T.Bad
end

local function parseDate(s)
	if type(s) ~= 'string' then return nil end
	local low = s:lower()
	if low == '' or low == 'lifetime' or low == 'never' or low == 'vitalicia' or low == 'vitalícia' or low == 'permanente' then return nil end
	local d, m, y = s:match('(%d+)/(%d+)/(%d+)')
	if not d then y, m, d = s:match('(%d+)%-(%d+)%-(%d+)') end
	if not d then return nil end
	return os.time({year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 23, min = 59, sec = 59})
end

NzxLib.CodeColors = {
	Keyword = '#F286C4', Builtin = '#7CC5FF', String = '#9EE493', Number = '#FFB86C',
	Comment = '#6E6E6E', Call = '#FFD866', Bool = '#C792EA', Text = '#F5F5F5',
}
local luaKeywords = {}
for w in ('and break do else elseif end for function goto if in local not or repeat return then until while continue'):gmatch('%a+') do luaKeywords[w] = true end
local luaBools = {['true'] = true, ['false'] = true, ['nil'] = true, self = true}
local luaBuiltins = {}
for w in ('game workspace script Enum Instance Vector2 Vector3 CFrame Color3 UDim UDim2 TweenInfo Ray Region3 BrickColor NumberSequence ColorSequence task wait spawn delay print warn error pairs ipairs next type typeof tostring tonumber require pcall xpcall select unpack setmetatable getmetatable rawget rawset math string table coroutine os utf8 bit32 debug loadstring getgenv setclipboard'):gmatch('%a+') do luaBuiltins[w] = true end

local function escapeRich(t)
	return (t:gsub('&', '&amp;'):gsub('<', '&lt;'):gsub('>', '&gt;'):gsub('"', '&quot;'))
end
local function paintToken(t, color)
	return '<font color="' .. color .. '">' .. escapeRich(t) .. '</font>'
end
local DASH2 = '\45\45'
local function highlightLua(src)
	local C = NzxLib.CodeColors
	local out, i, n = {}, 1, #src
	while i <= n do
		local ch = src:sub(i, i)
		if src:sub(i, i + 1) == DASH2 then
			local j
			local long = src:match('^\45\45%[(=*)%[', i)
			if long then
				local close = ']' .. long .. ']'
				local stop = src:find(close, i, true)
				j = stop and (stop + #close - 1) or n
			else
				j = (src:find('\n', i, true) or (n + 1)) - 1
			end
			table.insert(out, paintToken(src:sub(i, j), C.Comment)); i = j + 1
		elseif ch == '"' or ch == "'" then
			local j = i + 1
			while j <= n do
				local c2 = src:sub(j, j)
				if c2 == '\\' then j += 2
				elseif c2 == ch or c2 == '\n' then break
				else j += 1 end
			end
			table.insert(out, paintToken(src:sub(i, math.min(j, n)), C.String)); i = j + 1
		elseif src:match('^%[=*%[', i) then
			local eq = src:match('^%[(=*)%[', i)
			local close = ']' .. eq .. ']'
			local stop = src:find(close, i, true)
			local j = stop and (stop + #close - 1) or n
			table.insert(out, paintToken(src:sub(i, j), C.String)); i = j + 1
		elseif ch:match('%d') or (ch == '.' and src:sub(i + 1, i + 1):match('%d')) then
			local num = src:match('^0[xX]%x+', i) or src:match('^%d*%.?%d+[eE][%+%-]?%d+', i) or src:match('^%d*%.?%d*', i)
			if num == '' then num = ch end
			table.insert(out, paintToken(num, C.Number)); i += #num
		elseif ch:match('[%a\95]') then
			local word = src:match('^[%a\95][%w\95]*', i)
			local after = src:match('^%s*(.)', i + #word)
			local color
			if luaKeywords[word] then color = C.Keyword
			elseif luaBools[word] then color = C.Bool
			elseif after == '(' or after == '"' or after == "'" or after == '{' then color = C.Call
			elseif luaBuiltins[word] then color = C.Builtin end
			table.insert(out, color and paintToken(word, color) or escapeRich(word)); i += #word
		else
			local run = src:match('^[^%w\95"\'%-%[%.]+', i)
			if not run or run == '' then run = ch end
			table.insert(out, escapeRich(run)); i += #run
		end
	end
	return table.concat(out)
end
NzxLib.Highlight = highlightLua

local Container = {}
local function newContainer(window, holder)
	local obj = {Window = window, Holder = holder, Order = 0, Cards = {}}
	for k, v in pairs(Container) do obj[k] = v end
	return obj
end

function Container:Pop(entry, delay)
	entry.Token = (entry.Token or 0) + 1
	local token = entry.Token
	if Lite then entry.Scale.Scale = 1; return end
	entry.Scale.Scale = .96
	entry.Frame.BackgroundTransparency = entry.Alpha
	task.delay(delay, function()
		if entry.Frame.Parent and entry.Token == token then tween(entry.Scale, .35, {Scale = 1}) end
	end)
end
function Container:Replay()
	local shown = 0
	for i, entry in ipairs(self.Cards) do
		if entry.Frame.Parent and entry.Frame.Visible then
			shown += 1
			if shown <= 12 then self:Pop(entry, (shown - 1) * .035) else entry.Token = (entry.Token or 0) + 1; entry.Scale.Scale = 1 end
		end
	end
end
function Container:Filter(q)
	local any = false
	for i, entry in ipairs(self.Cards) do
		if entry.Frame.Parent then
			local show = true
			if q ~= '' then
				show = entry.Search ~= nil and entry.Search:find(q, 1, true) ~= nil
				if entry.Child then
					local childAny = entry.Child:Filter(show and '' or q)
					show = show or childAny
				end
			elseif entry.Child then
				entry.Child:Filter('')
			end
			local visible = show and not entry.Hidden
			if entry.Frame.Visible ~= visible then entry.Frame.Visible = visible end
			if visible then any = true end
		end
	end
	return any
end
function Container:AddItem(f, alpha)
	self.Order += 1; f.LayoutOrder = self.Order
	local entry = {Frame = f, Scale = new('UIScale', {}, f), Alpha = alpha}
	self.Entries = self.Entries or {}
	self.Entries[f] = entry
	table.insert(self.Cards, entry)
	if self.Empty then self.Empty.Visible = false end
	self:Pop(entry, 0)
	return f
end
function Container:MakeCard(h, auto)
	local c = new('Frame', {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.Card, BackgroundTransparency = T.CardAlpha, BorderSizePixel = 0, ClipsDescendants = true}, self.Holder)
	if auto then c.AutomaticSize = E.AutomaticSize.Y end
	round(c, 12); stroke(c, .91)
	return self:AddItem(c, T.CardAlpha)
end
function Container:Gate(o)
	if o.Premium and not self.Window.PremiumActive then self.Window:OpenKeySystem(); return false end
	return true
end
function Container:Finish(obj, c, o)
	local blocker = new('TextButton', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Black, BackgroundTransparency = 1, Text = '', AutoButtonColor = false, ZIndex = 8, Visible = false}, c)
	obj.Enabled = true
	local entry = self.Entries and self.Entries[c]
	if entry then
		local text = tostring(o.Title or '') .. ' ' .. tostring(o.Desc or o.Content or '')
		entry.Search = text:lower()
	end
	function obj:SetVisible(v)
		if entry then entry.Hidden = not v end
		c.Visible = v and true or false
	end
	function obj:SetEnabled(v)
		obj.Enabled = v and true or false
		blocker.Visible = not obj.Enabled
		blocker.BackgroundTransparency = obj.Enabled and 1 or .45
	end
	function obj:Destroy() c:Destroy() end
	if o.Visible == false then obj:SetVisible(false) end
	if o.Enabled == false then obj:SetEnabled(false) end
	if o.Flag then self.Window.Flags[o.Flag] = obj end
	return obj
end

local function head(c, title, desc, right, h)
	local t = label(c, title, 13, T.Text, true, {Position = pos(12, desc and 8 or 0), Size = UDim2.new(1, -(24 + right), 0, desc and 18 or h)})
	local d
	if desc then d = label(c, desc, 10, T.Muted, false, {Position = pos(12, 27), Size = UDim2.new(1, -(24 + right), 0, 16)}) end
	return t, d
end
local function hover(c, hit)
	if not MouseMode then return end
	hit.MouseEnter:Connect(function() tween(c, .2, {BackgroundTransparency = T.CardAlpha - .035}) end)
	hit.MouseLeave:Connect(function() tween(c, .2, {BackgroundTransparency = T.CardAlpha}) end)
end
local function hitbox(c, h)
	return new('TextButton', {Size = h and UDim2.new(1, 0, 0, h) or UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = '', AutoButtonColor = false, ZIndex = 2}, c)
end
local function baseObj(t, d)
	local o = {TitleLabel = t}
	function o:SetTitle(s) t.Text = s end
	function o:SetDesc(s) if d then d.Text = s end end
	return o
end

function Container:Section(o)
	o = norm(o)
	local f = new('Frame', {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1}, self.Holder)
	local l = label(f, tostring(o.Title or ''):upper(), 10, T.Muted, true, {Position = pos(4, 9), Size = UDim2.new(0, 0, 0, 14), AutomaticSize = E.AutomaticSize.X, TextTruncate = E.TextTruncate.None})
	local line = new('Frame', {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 0, 0, 16), Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = T.Text, BackgroundTransparency = .92, BorderSizePixel = 0}, f)
	local function place()
		local scale = f.AbsoluteSize.X > 0 and (l.AbsoluteSize.X / f.AbsoluteSize.X) or 0
		line.Position = UDim2.new(scale, 14, 0, 16); line.Size = UDim2.new(1 - scale, -18, 0, 1)
	end
	l:GetPropertyChangedSignal('AbsoluteSize'):Connect(place)
	f:GetPropertyChangedSignal('AbsoluteSize'):Connect(place)
	task.defer(place)
	self:AddItem(f, 1)
	local obj = {SetTitle = function(me, s) l.Text = s:upper() end}
	return self:Finish(obj, f, o)
end

function Container:Divider(o)
	o = norm(o)
	local f = new('Frame', {Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1}, self.Holder)
	new('Frame', {Position = pos(4, 4), Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = T.Text, BackgroundTransparency = .9, BorderSizePixel = 0}, f)
	self:AddItem(f, 1)
	return self:Finish({}, f, o)
end

function Container:Paragraph(o)
	o = norm(o)
	local c = self:MakeCard(0, true)
	local body = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	pad(body, 12, 12, 10, 11); vlist(body, 3)
	local t = label(body, o.Title or '', 13, T.Text, true, {Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1})
	local d = label(body, o.Desc or o.Content or '', 11, T.Muted, false, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, TextWrapped = true, TextTruncate = E.TextTruncate.None, LayoutOrder = 2})
	local obj = baseObj(t, d); obj.TitleLabel = nil
	return self:Finish(obj, c, o)
end

function Container:Button(o)
	o = norm(o)
	local h = o.Desc and 52 or 40
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Button', o.Desc, 30, h)
	local ic = img(c, o.Icon or 'arrow', 16, T.Muted, {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0)})
	local hit = hitbox(c); hover(c, hit)
	hit.Activated:Connect(function(input)
		ripple(c, input)
		if not self:Gate(o) then return end
		tween(ic, .12, {Position = UDim2.new(1, -7, .5, 0), ImageColor3 = T.Text})
		task.delay(.12, function() tween(ic, .4, {Position = UDim2.new(1, -12, .5, 0), ImageColor3 = T.Muted}, BACK) end)
		safe(o.Callback)
	end)
	return self:Finish(baseObj(t, d), c, o)
end

function Container:Toggle(o)
	o = norm(o)
	local h = o.Desc and 52 or 40
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Toggle', o.Desc, 60, h)
	local track = new('Frame', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), Size = pos(44, 24), BackgroundColor3 = T.Off, BorderSizePixel = 0}, c)
	round(track, 12); stroke(track, .85)
	local knob = new('Frame', {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 3, .5, 0), Size = pos(18, 18), BackgroundColor3 = T.Text, BorderSizePixel = 0}, track)
	circle(knob)
	local hit = hitbox(c); hover(c, hit)
	local obj = baseObj(t, d); obj.Value = o.Default == true
	local function render(fast)
		local v = obj.Value
		tween(track, fast and 0 or .3, {BackgroundColor3 = v and T.Text or T.Off})
		tween(knob, fast and 0 or .35, {AnchorPoint = Vector2.new(v and 1 or 0, .5), Position = v and UDim2.new(1, -3, .5, 0) or UDim2.new(0, 3, .5, 0), BackgroundColor3 = v and T.Black or T.Text})
	end
	function obj:Set(v, silent) obj.Value = v and true or false; render(); if not silent then safe(o.Callback, obj.Value) end end
	function obj:Get() return obj.Value end
	hit.InputBegan:Connect(function(i) if isClick(i) then tween(knob, .15, {Size = pos(23, 18)}) end end)
	hit.InputEnded:Connect(function() tween(knob, .25, {Size = pos(18, 18)}) end)
	hit.Activated:Connect(function() if self:Gate(o) then obj:Set(not obj.Value) end end)
	render(true)
	return self:Finish(obj, c, o)
end

function Container:Slider(o)
	o = norm(o)
	local min, max, stp = o.Min or 0, o.Max or 100, o.Step or 1
	local h = o.Desc and 66 or 54
	local c = self:MakeCard(h)
	local t = label(c, o.Title or 'Slider', 13, T.Text, true, {Position = pos(12, 8), Size = UDim2.new(1, -100, 0, 18)})
	local d; if o.Desc then d = label(c, o.Desc, 10, T.Muted, false, {Position = pos(12, 26), Size = UDim2.new(1, -100, 0, 16)}) end
	local val = label(c, '', 12, T.Text, true, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = pos(80, 18), TextXAlignment = E.TextXAlignment.Right})
	local bar = new('Frame', {Position = UDim2.new(0, 12, 1, -18), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = T.Off, BorderSizePixel = 0}, c); round(bar, 3)
	local fill = new('Frame', {Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Text, BorderSizePixel = 0}, bar); round(fill, 3)
	local knob = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(0, .5), Size = pos(14, 14), BackgroundColor3 = T.Text, BorderSizePixel = 0}, bar)
	circle(knob); new('UIStroke', {Color = T.Black, Thickness = 2}, knob)
	local hit = new('TextButton', {Position = UDim2.new(0, 4, 1, -32), Size = UDim2.new(1, -8, 0, 30), BackgroundTransparency = 1, Text = '', ZIndex = 2}, c)
	local dec = stp < 1 and math.max(0, math.ceil(-math.log10(stp))) or 0
	local obj = baseObj(t, d)
	local function render(fast)
		local a = (obj.Value - min) / math.max(max - min, 1e-9)
		tween(fill, fast and 0 or .18, {Size = UDim2.fromScale(a, 1)}); tween(knob, fast and 0 or .18, {Position = UDim2.fromScale(a, .5)})
		val.Text = string.format('%.' .. dec .. 'f', obj.Value) .. (o.Suffix or '')
	end
	function obj:Set(v, silent, fast)
		v = math.clamp(math.floor((v - min) / stp + .5) * stp + min, min, max)
		if v == obj.Value then return end
		obj.Value = v; render(fast); if not silent then safe(o.Callback, v) end
	end
	function obj:Get() return obj.Value end
	obj.Value = math.clamp(o.Default or min, min, max); render(true)
	local dragging
	local function update(x) local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1); obj:Set(min + a * (max - min), false, true) end
	hit.InputBegan:Connect(function(i)
		if isClick(i) and not dragging then
			if not self:Gate(o) then return end
			dragging = i; if self.Holder:IsA('ScrollingFrame') then self.Holder.ScrollingEnabled = false end
			tween(knob, .2, {Size = pos(18, 18)}, BACK); update(i.Position.X)
		end
	end)
	self.Window:Bind(UIS.InputChanged, function(i)
		if dragging and (i == dragging or (dragging.UserInputType == E.UserInputType.MouseButton1 and i.UserInputType == E.UserInputType.MouseMovement)) then update(i.Position.X) end
	end)
	self.Window:Bind(UIS.InputEnded, function(i)
		if i == dragging then
			dragging = nil; if self.Holder:IsA('ScrollingFrame') then self.Holder.ScrollingEnabled = true end
			tween(knob, .2, {Size = pos(14, 14)})
		end
	end)
	return self:Finish(obj, c, o)
end

function Container:Input(o)
	o = norm(o)
	local h = o.Desc and 52 or 40
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Input', o.Desc, 160, h)
	local box = new('Frame', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -10, .5, 0), Size = pos(150, 28), BackgroundColor3 = T.Black, BackgroundTransparency = .3, BorderSizePixel = 0}, c)
	round(box, 8); local st = stroke(box, .85)
	local tb = new('TextBox', {Position = pos(9, 0), Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1, Text = tostring(o.Default or ''), PlaceholderText = o.Placeholder or 'Digite...',
		PlaceholderColor3 = T.Muted, TextColor3 = T.Text, Font = T.Font, TextSize = 12, TextXAlignment = E.TextXAlignment.Left, ClearTextOnFocus = o.ClearOnFocus or false, ClipsDescendants = true}, box)
	local obj = baseObj(t, d); obj.Value = tb.Text
	if o.Numeric then tb:GetPropertyChangedSignal('Text'):Connect(function() local s = tb.Text:gsub('[^%d%.%-]', ''); if s ~= tb.Text then tb.Text = s end end) end
	tb.Focused:Connect(function()
		if not self:Gate(o) then tb:ReleaseFocus(); return end
		tween(st, .2, {Transparency = .35}); tween(box, .2, {BackgroundTransparency = .1})
	end)
	tb.FocusLost:Connect(function(enter)
		tween(st, .2, {Transparency = .85}); tween(box, .2, {BackgroundTransparency = .3})
		if o.Premium and not self.Window.PremiumActive then return end
		obj.Value = tb.Text
		safe(o.Callback, o.Numeric and tonumber(tb.Text) or tb.Text, enter)
	end)
	function obj:Set(v) tb.Text = tostring(v); obj.Value = tb.Text end
	function obj:Get() return obj.Value end
	return self:Finish(obj, c, o)
end

function Container:Dropdown(o)
	o = norm(o)
	local H = o.Desc and 52 or 40
	local c = self:MakeCard(H)
	local t, d = head(c, o.Title or 'Dropdown', o.Desc, 160, H)
	local multi = o.Multi
	local values = o.Values or {}
	local obj = baseObj(t, d)
	obj.Value = multi and {} or o.Default
	if multi and type(o.Default) == 'table' then for i, v in ipairs(o.Default) do obj.Value[v] = true end end
	local sel = label(c, '', 11, T.Muted, false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -34, 0, 0), Size = UDim2.new(0, 130, 0, H), TextXAlignment = E.TextXAlignment.Right})
	local chev = img(c, 'next', 14, T.Muted, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -19, 0, H / 2), Rotation = 90})
	local hit = hitbox(c, H); hover(c, hit)
	local list = new('ScrollingFrame', {Position = pos(8, H), Size = UDim2.new(1, -16, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
		ScrollBarImageColor3 = T.Muted, CanvasSize = UDim2.new(), AutomaticCanvasSize = E.AutomaticSize.Y}, c)
	vlist(list, 4)
	local open, items = false, {}
	local function result()
		if not multi then return obj.Value end
		local r = {}; for i, v in ipairs(values) do if obj.Value[v] then table.insert(r, v) end end; return r
	end
	local function paint()
		if multi then
			local s = {}; for i, v in ipairs(result()) do table.insert(s, tostring(v)) end
			sel.Text = #s > 0 and table.concat(s, ', ') or 'Nenhum'
		else sel.Text = obj.Value ~= nil and tostring(obj.Value) or 'Selecionar...' end
		for v, it in pairs(items) do
			local on = (multi and obj.Value[v]) or (not multi and obj.Value == v)
			tween(it.Button, .2, {BackgroundTransparency = on and .9 or 1}); tween(it.Check, .25, {ImageTransparency = on and 0 or 1}); tween(it.Label, .2, {TextColor3 = on and T.Text or T.Muted})
		end
	end
	local function listHeight() return math.min(#values, 5) * 32 + 4 end
	function obj:Open()
		open = true; local lh = listHeight()
		tween(c, .4, {Size = UDim2.new(1, 0, 0, H + lh + 6)}); tween(list, .4, {Size = UDim2.new(1, -16, 0, lh)}); tween(chev, .35, {Rotation = -90})
	end
	function obj:Close()
		open = false
		tween(c, .3, {Size = UDim2.new(1, 0, 0, H)}); tween(list, .3, {Size = UDim2.new(1, -16, 0, 0)}); tween(chev, .35, {Rotation = 90})
	end
	local function build()
		for v, it in pairs(items) do it.Button:Destroy() end; items = {}
		for i, v in ipairs(values) do
			local b = new('TextButton', {Size = UDim2.new(1, -4, 0, 28), BackgroundColor3 = T.Text, BackgroundTransparency = 1, Text = '', AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true}, list); round(b, 7)
			local l = label(b, tostring(v), 12, T.Muted, false, {Position = pos(10, 0), Size = UDim2.new(1, -40, 1, 0)})
			local ck = img(b, 'check', 14, T.Text, {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -8, .5, 0), ImageTransparency = 1})
			items[v] = {Button = b, Label = l, Check = ck}
			b.Activated:Connect(function(input)
				ripple(b, input)
				if multi then obj.Value[v] = not obj.Value[v] or nil else obj.Value = v end
				paint(); safe(o.Callback, result())
				if not multi then task.delay(.12, function() obj:Close() end) end
			end)
		end
		paint()
	end
	hit.Activated:Connect(function()
		if not self:Gate(o) then return end
		if open then obj:Close() else obj:Open() end
	end)
	function obj:Refresh(nv)
		values = nv or {}
		if not multi and obj.Value ~= nil and not table.find(values, obj.Value) then obj.Value = nil end
		build(); if open then obj:Open() end
	end
	function obj:Select(v, silent)
		if multi then obj.Value = {}; for i, x in ipairs(type(v) == 'table' and v or {v}) do obj.Value[x] = true end else obj.Value = v end
		paint(); if not silent then safe(o.Callback, result()) end
	end
	function obj:Get() return result() end
	build()
	return self:Finish(obj, c, o)
end

function Container:Keybind(o)
	o = norm(o)
	local h = o.Desc and 52 or 40
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Keybind', o.Desc, 100, h)
	local obj = baseObj(t, d); obj.Value = o.Default or E.KeyCode.F
	local box = new('TextButton', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -10, .5, 0), Size = pos(92, 28), BackgroundColor3 = T.Black, BackgroundTransparency = .3,
		Text = obj.Value.Name, TextColor3 = T.Text, Font = T.Bold, TextSize = 11, AutoButtonColor = false, ZIndex = 3}, c)
	round(box, 8); local st = stroke(box, .85)
	local listening = false
	box.Activated:Connect(function()
		if not self:Gate(o) then return end
		listening = true; self.Window.Listening = true; box.Text = '...'; tween(st, .2, {Transparency = .3})
	end)
	self.Window:Bind(UIS.InputBegan, function(i, gp)
		if listening and i.UserInputType == E.UserInputType.Keyboard then
			listening = false; task.defer(function() self.Window.Listening = false end); obj.Value = i.KeyCode; box.Text = i.KeyCode.Name; tween(st, .2, {Transparency = .85}); safe(o.Changed, i.KeyCode); return
		end
		if not gp and not listening and i.KeyCode == obj.Value and obj.Enabled and not (o.Premium and not self.Window.PremiumActive) then safe(o.Callback, obj.Value) end
	end)
	function obj:Set(k) obj.Value = k; box.Text = k.Name end
	return self:Finish(obj, c, o)
end

function Container:Colorpicker(o)
	o = norm(o)
	local H = o.Desc and 52 or 40
	local c = self:MakeCard(H)
	local t, d = head(c, o.Title or 'Color', o.Desc, 90, H)
	local obj = baseObj(t, d)
	local start = typeof(o.Default) == 'Color3' and o.Default or Color3.new(1, 1, 1)
	local hue, sat, val = start:ToHSV()
	obj.Value = start

	local preview = new('Frame', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -34, 0, H / 2), Size = pos(44, 24), BackgroundColor3 = start, BorderSizePixel = 0}, c)
	round(preview, 7); stroke(preview, .7)
	local chev = img(c, 'next', 14, T.Muted, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -19, 0, H / 2), Rotation = 90})
	local hit = hitbox(c, H); hover(c, hit)

	local area = new('Frame', {Position = pos(12, H + 6), Size = UDim2.new(1, -24, 0, 150), BackgroundTransparency = 1}, c)
	local sv = new('Frame', {Size = UDim2.new(1, -30, 0, 110), BackgroundColor3 = Color3.fromHSV(hue, 1, 1), BorderSizePixel = 0}, area)
	round(sv, 8)
	local whiteLayer = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, sv)
	round(whiteLayer, 8)
	new('UIGradient', {Name = 'NzxKeep', Transparency = NumberSequence.new(0, 1)}, whiteLayer)
	local blackLayer = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0}, sv)
	round(blackLayer, 8)
	new('UIGradient', {Name = 'NzxKeep', Rotation = 90, Transparency = NumberSequence.new(1, 0)}, blackLayer)
	local svCursor = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Size = pos(14, 14), BackgroundTransparency = 1, ZIndex = 3}, sv)
	circle(svCursor); new('UIStroke', {Color = Color3.new(1, 1, 1), Thickness = 2}, svCursor)

	local hueBar = new('Frame', {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 18, 0, 110), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, area)
	round(hueBar, 9)
	local keys = {}
	for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1))) end
	keys[#keys] = ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1))
	new('UIGradient', {Name = 'NzxKeep', Rotation = 90, Color = ColorSequence.new(keys)}, hueBar)
	local hueCursor = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, 0), Size = UDim2.new(1, 6, 0, 6), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3}, hueBar)
	round(hueCursor, 3); new('UIStroke', {Color = T.Black, Thickness = 1}, hueCursor)

	local hexBox = new('Frame', {Position = pos(0, 120), Size = pos(110, 28), BackgroundColor3 = T.Black, BackgroundTransparency = .3, BorderSizePixel = 0}, area)
	round(hexBox, 8); local hexStroke = stroke(hexBox, .85)
	local hex = new('TextBox', {Position = pos(9, 0), Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1, Text = '', PlaceholderText = '#FFFFFF', PlaceholderColor3 = T.Muted,
		TextColor3 = T.Text, Font = T.Bold, TextSize = 12, TextXAlignment = E.TextXAlignment.Left, ClearTextOnFocus = false}, hexBox)
	local rgb = label(area, '', 11, T.Muted, false, {Position = pos(120, 120), Size = UDim2.new(1, -120, 0, 28)})

	local open = false
	local function render(fast)
		local color = Color3.fromHSV(hue, sat, val)
		obj.Value = color
		tween(preview, fast and 0 or .15, {BackgroundColor3 = color})
		sv.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		svCursor.Position = UDim2.fromScale(sat, 1 - val)
		hueCursor.Position = UDim2.fromScale(.5, hue)
		hex.Text = '#' .. color:ToHex():upper()
		rgb.Text = string.format('RGB  %d, %d, %d', math.floor(color.R * 255 + .5), math.floor(color.G * 255 + .5), math.floor(color.B * 255 + .5))
	end
	local function fire() safe(o.Callback, obj.Value) end

	function obj:Set(color, silent)
		if typeof(color) ~= 'Color3' then return end
		hue, sat, val = color:ToHSV()
		render()
		if not silent then fire() end
	end
	function obj:Get() return obj.Value end
	function obj:Open()
		open = true
		tween(c, .4, {Size = UDim2.new(1, 0, 0, H + 168)}); tween(chev, .35, {Rotation = -90})
	end
	function obj:Close()
		open = false
		tween(c, .3, {Size = UDim2.new(1, 0, 0, H)}); tween(chev, .35, {Rotation = 90})
	end
	hit.Activated:Connect(function()
		if not self:Gate(o) then return end
		if open then obj:Close() else obj:Open() end
	end)

	local dragging, mode
	local function update(p)
		if mode == 'SV' then
			sat = math.clamp((p.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
			val = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
		else
			hue = math.clamp((p.Y - hueBar.AbsolutePosition.Y) / math.max(hueBar.AbsoluteSize.Y, 1), 0, .999)
		end
		render(true); fire()
	end
	local function begin(i, m)
		if dragging or not isClick(i) then return end
		dragging, mode = i, m
		if self.Holder:IsA('ScrollingFrame') then self.Holder.ScrollingEnabled = false end
		tween(m == 'SV' and svCursor or hueCursor, .15, {Size = m == 'SV' and pos(18, 18) or UDim2.new(1, 8, 0, 8)})
		update(Vector2.new(i.Position.X, i.Position.Y))
	end
	local svHit = new('TextButton', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = '', AutoButtonColor = false, ZIndex = 4}, sv)
	local hueHit = new('TextButton', {Size = UDim2.new(1, 10, 1, 0), Position = pos(-5, 0), BackgroundTransparency = 1, Text = '', AutoButtonColor = false, ZIndex = 4}, hueBar)
	svHit.InputBegan:Connect(function(i) begin(i, 'SV') end)
	hueHit.InputBegan:Connect(function(i) begin(i, 'Hue') end)
	self.Window:Bind(UIS.InputChanged, function(i)
		if dragging and (i == dragging or (dragging.UserInputType == E.UserInputType.MouseButton1 and i.UserInputType == E.UserInputType.MouseMovement)) then
			update(Vector2.new(i.Position.X, i.Position.Y))
		end
	end)
	self.Window:Bind(UIS.InputEnded, function(i)
		if i == dragging then
			tween(mode == 'SV' and svCursor or hueCursor, .2, {Size = mode == 'SV' and pos(14, 14) or UDim2.new(1, 6, 0, 6)})
			dragging, mode = nil, nil
			if self.Holder:IsA('ScrollingFrame') then self.Holder.ScrollingEnabled = true end
		end
	end)

	hex.Focused:Connect(function() tween(hexStroke, .2, {Transparency = .35}) end)
	hex.FocusLost:Connect(function()
		tween(hexStroke, .2, {Transparency = .85})
		local text = hex.Text:gsub('[^%x]', '')
		local ok, color = pcall(function() return Color3.fromHex(text) end)
		if ok and #text == 6 then obj:Set(color) else render(true) end
	end)

	render(true)
	return self:Finish(obj, c, o)
end

function Container:ItemPreview(o)
	o = norm(o)
	local grid = self.Grid
	local size = o.ImageSize or (grid and 64 or 76)
	local h = grid and self.CellHeight or size + 20
	local c = self:MakeCard(h)
	local box = new('Frame', {Position = pos(10, 10), Size = pos(size, size), BackgroundColor3 = T.Text, BackgroundTransparency = .95, BorderSizePixel = 0, ClipsDescendants = true}, c)
	round(box, 10); stroke(box, .86)
	if grid then box.AnchorPoint = Vector2.new(.5, 0); box.Position = UDim2.new(.5, 0, 0, 8) end
	local tx = size + 22
	local t = label(c, o.Title or 'Item', 14, T.Text, true, {Position = pos(tx, 12), Size = UDim2.new(1, -(tx + 12), 0, 18)})
	local d = label(c, o.Desc or '', 11, T.Muted, false, {Position = pos(tx, 32), Size = UDim2.new(1, -(tx + 12), 0, h - 62), TextWrapped = true,
		TextTruncate = E.TextTruncate.AtEnd, TextYAlignment = E.TextYAlignment.Top})
	if grid then
		t.Position = pos(8, size + 14); t.Size = UDim2.new(1, -16, 0, 16); t.TextSize = 12; t.TextXAlignment = E.TextXAlignment.Center
		d.Position = pos(8, size + 31); d.Size = UDim2.new(1, -16, 0, math.max(h - size - 59, 12)); d.TextSize = 10; d.TextXAlignment = E.TextXAlignment.Center
	end
	local tag = new('Frame', {Position = pos(tx, h - 30), Size = pos(0, 18), AutomaticSize = E.AutomaticSize.X, BackgroundColor3 = T.Text, BackgroundTransparency = 0, BorderSizePixel = 0,
		Visible = o.Tag ~= nil}, c)
	round(tag, 9); pad(tag, 8, 8, 0, 0)
	if grid then tag.AnchorPoint = Vector2.new(.5, 1); tag.Position = UDim2.new(.5, 0, 1, -8) end
	local tagLabel = label(tag, o.Tag and tostring(o.Tag) or '', 9, T.Black, true, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, TextTruncate = E.TextTruncate.None})

	local obj = baseObj(t, d)
	obj.Rotate = o.Rotate == true
	obj.Speed = o.Speed or 45
	local angle = 0
	local image, viewport, camera, center, dist, height

	local function clearVisual()
		if image then image:Destroy(); image = nil end
		if viewport then viewport:Destroy(); viewport = nil; camera = nil end
	end
	function obj:SetImage(src)
		clearVisual()
		image = new('ImageLabel', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(.82, .82), BackgroundTransparency = 1,
			Image = iconId(src), ScaleType = E.ScaleType.Fit, ImageTransparency = 1}, box)
		tween(image, .35, {ImageTransparency = 0})
	end
	function obj:SetModel(model)
		clearVisual()
		if typeof(model) ~= 'Instance' then return end
		local ok, copy = pcall(function()
			local archivable = model.Archivable
			model.Archivable = true
			local cl = model:Clone()
			model.Archivable = archivable
			return cl
		end)
		if not ok or not copy then return end
		viewport = new('ViewportFrame', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1)}, box)
		local world = copy
		if not copy:IsA('Model') then
			world = Instance.new('Model'); copy.Parent = world
		end
		for i, part in ipairs(world:GetDescendants()) do
			if part:IsA('BasePart') then part.Anchored = true end
			if part:IsA('Script') or part:IsA('LocalScript') then part:Destroy() end
		end
		world.Parent = viewport
		local cf, ext = world:GetBoundingBox()
		center = cf.Position
		dist = math.max(ext.Magnitude, 1) * (o.Zoom or .95)
		height = ext.Y * .15
		camera = new('Camera', {FieldOfView = 40}, viewport)
		viewport.CurrentCamera = camera
		angle = math.rad(o.Angle or 30)
		camera.CFrame = CFrame.lookAt(center + Vector3.new(math.sin(angle) * dist, height, math.cos(angle) * dist), center)
	end
	function obj:SetRotate(v) obj.Rotate = v and true or false end
	function obj:SetSpeed(n) obj.Speed = n end
	function obj:SetTag(s)
		tag.Visible = s ~= nil and s ~= ''
		tagLabel.Text = s and tostring(s) or ''
	end

	if o.Model then obj:SetModel(o.Model) else obj:SetImage(o.Image or 'image') end

	local window = self.Window
	local page
	local acc = 0
	table.insert(window.Tickers, function(dt)
		if Lite or not obj.Rotate or not c.Parent or not c.Visible or not window.Visible then return end
		page = page or c:FindFirstAncestorOfClass('ScrollingFrame')
		if page then
			if not page.Visible then return end
			local top, bottom = page.AbsolutePosition.Y, page.AbsolutePosition.Y + page.AbsoluteSize.Y
			local y1 = c.AbsolutePosition.Y
			if y1 > bottom or y1 + c.AbsoluteSize.Y < top then return end
		end
		angle += math.rad(obj.Speed) * dt
		if image then
			image.Rotation = math.deg(angle) % 360
		elseif camera and center then
			acc += dt
			if acc < 1 / 30 then return end
			acc = 0
			camera.CFrame = CFrame.lookAt(center + Vector3.new(math.sin(angle) * dist, height, math.cos(angle) * dist), center)
		end
	end)

	if o.Callback then
		local hit = hitbox(c); hover(c, hit)
		hit.Activated:Connect(function(input)
			ripple(c, input)
			if not self:Gate(o) then return end
			safe(o.Callback)
		end)
	end
	return self:Finish(obj, c, o)
end

function Container:PreviewSection(o)
	o = norm(o)
	local fixed = type(o.Columns) == 'number'
	local columns = fixed and o.Columns or 3
	local minWidth = o.MinWidth or 120
	local maxColumns = o.MaxColumns or 4
	local wrap = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1}, self.Holder)
	local body = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1}, wrap)
	vlist(body, 6)
	local title
	if o.Title then
		local top = new('Frame', {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1}, body)
		title = label(top, tostring(o.Title):upper(), 10, T.Muted, true, {Position = pos(4, 4), Size = UDim2.new(1, -8, 0, 14)})
	end
	local gridFrame = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2}, body)
	local layout = new('UIGridLayout', {CellSize = UDim2.new(1 / columns, -8 * (columns - 1) / columns - 1, 0, o.CellHeight or 150), CellPadding = UDim2.fromOffset(8, 8), FillDirectionMaxCells = columns,
		SortOrder = E.SortOrder.LayoutOrder}, gridFrame)
	self:AddItem(wrap, 1)
	local section = newContainer(self.Window, gridFrame)
	self.Entries[wrap].Child = section
	section.Grid = true
	section.CellHeight = o.CellHeight or 150
	section.Holder = gridFrame
	function section:SetTitle(s) if title then title.Text = s:upper() end end
	local function apply(n)
		if n == columns and layout.CellSize.Y.Offset == section.CellHeight then return end
		columns = n
		layout.CellSize = UDim2.new(1 / n, -8 * (n - 1) / n - 1, 0, section.CellHeight); layout.FillDirectionMaxCells = n
	end
	local function autoFit()
		if fixed then return end
		local scale = math.max(self.Window.Fit.Scale * self.Window.Zoom.Scale, .01)
		local width = gridFrame.AbsoluteSize.X / scale
		if width < 1 then return end
		apply(math.clamp(math.floor((width + 8) / (minWidth + 8)), 1, maxColumns))
	end
	function section:SetColumns(n)
		if n == nil or n == 'Auto' then fixed = false; autoFit(); return end
		fixed = true
		apply(n)
	end
	gridFrame:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
		if self.Window.Zoom.Scale == 1 then autoFit() end
	end)
	task.defer(autoFit)
	return self:Finish(section, wrap, o)
end

function Container:Space(o)
	o = norm(o)
	local f = new('Frame', {Size = UDim2.new(1, 0, 0, o.Height or 8), BackgroundTransparency = 1}, self.Holder)
	self:AddItem(f, 1)
	return self:Finish({}, f, o)
end

function Container:Checkbox(o)
	o = norm(o)
	local h = o.Desc and 52 or 40
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Checkbox', o.Desc, 40, h)
	local box = new('Frame', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), Size = pos(22, 22), BackgroundColor3 = T.Text, BackgroundTransparency = .92, BorderSizePixel = 0}, c)
	round(box, 6); local bs = stroke(box, .7)
	local ck = img(box, 'check', 14, T.Black, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), ImageTransparency = 1})
	local cs = new('UIScale', {Scale = .5}, ck)
	local hit = hitbox(c); hover(c, hit)
	local obj = baseObj(t, d); obj.Value = o.Default == true
	local function render(fast)
		local v = obj.Value; local tt = fast and 0 or .25
		tween(box, tt, {BackgroundTransparency = v and 0 or .92})
		tween(bs, tt, {Transparency = v and 1 or .7})
		tween(ck, tt, {ImageTransparency = v and 0 or 1})
		tween(cs, fast and 0 or .35, {Scale = v and 1 or .5}, v and BACK or nil)
	end
	function obj:Set(v, silent) obj.Value = v and true or false; render(); if not silent then safe(o.Callback, obj.Value) end end
	function obj:Get() return obj.Value end
	hit.Activated:Connect(function() if self:Gate(o) then obj:Set(not obj.Value) end end)
	render(true)
	return self:Finish(obj, c, o)
end

function Container:Progress(o)
	o = norm(o)
	local max = o.Max or 100
	local h = o.Desc and 64 or 50
	local c = self:MakeCard(h)
	local t = label(c, o.Title or 'Progresso', 13, T.Text, true, {Position = pos(12, 8), Size = UDim2.new(1, -90, 0, 18)})
	local d; if o.Desc then d = label(c, o.Desc, 10, T.Muted, false, {Position = pos(12, 26), Size = UDim2.new(1, -90, 0, 16)}) end
	local val = label(c, '', 12, T.Text, true, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = pos(70, 18), TextXAlignment = E.TextXAlignment.Right})
	local bar = new('Frame', {Position = UDim2.new(0, 12, 1, -16), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = T.Off, BorderSizePixel = 0}, c); round(bar, 3)
	local fill = new('Frame', {Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Text, BorderSizePixel = 0}, bar); round(fill, 3)
	local obj = baseObj(t, d)
	function obj:Set(v, fast)
		obj.Value = math.clamp(tonumber(v) or 0, 0, max)
		local a = obj.Value / math.max(max, 1e-9)
		tween(fill, fast and 0 or .4, {Size = UDim2.fromScale(a, 1)})
		val.Text = o.Suffix and (tostring(math.floor(obj.Value * 100 + .5) / 100) .. o.Suffix) or (math.floor(a * 100 + .5) .. '%')
	end
	function obj:Get() return obj.Value end
	function obj:SetMax(m) max = m; obj:Set(obj.Value) end
	obj:Set(o.Default or 0, true)
	return self:Finish(obj, c, o)
end

function Container:Textarea(o)
	o = norm(o)
	local altura = o.Height or 100
	local topo = o.Desc and 46 or 34
	local c = self:MakeCard(topo + altura + 10)
	local t, d = head(c, o.Title or 'Texto', o.Desc, 0, 34)
	local box = new('Frame', {Position = UDim2.new(0, 10, 0, topo), Size = UDim2.new(1, -20, 0, altura), BackgroundColor3 = T.Black, BackgroundTransparency = .3, BorderSizePixel = 0}, c)
	round(box, 8); local st = stroke(box, .85)
	local tb = new('TextBox', {Position = pos(9, 7), Size = UDim2.new(1, -18, 1, -14), BackgroundTransparency = 1, Text = tostring(o.Default or ''), PlaceholderText = o.Placeholder or 'Digite...',
		PlaceholderColor3 = T.Muted, TextColor3 = T.Text, Font = T.Font, TextSize = 12, TextXAlignment = E.TextXAlignment.Left, TextYAlignment = E.TextYAlignment.Top,
		MultiLine = true, TextWrapped = true, ClearTextOnFocus = false, ClipsDescendants = true}, box)
	local obj = baseObj(t, d); obj.Value = tb.Text
	if o.MaxLength then
		tb:GetPropertyChangedSignal('Text'):Connect(function()
			if #tb.Text > o.MaxLength then tb.Text = tb.Text:sub(1, o.MaxLength) end
		end)
	end
	tb.Focused:Connect(function()
		if not self:Gate(o) then tb:ReleaseFocus(); return end
		tween(st, .2, {Transparency = .35}); tween(box, .2, {BackgroundTransparency = .1})
	end)
	tb.FocusLost:Connect(function()
		tween(st, .2, {Transparency = .85}); tween(box, .2, {BackgroundTransparency = .3})
		if o.Premium and not self.Window.PremiumActive then return end
		obj.Value = tb.Text
		safe(o.Callback, tb.Text)
	end)
	function obj:Set(v, silent) tb.Text = tostring(v or ''); obj.Value = tb.Text; if not silent then safe(o.Callback, obj.Value) end end
	function obj:Get() return obj.Value end
	return self:Finish(obj, c, o)
end

function Container:Segmented(o)
	o = norm(o)
	local valores = o.Values or {}
	local h = o.Desc and 86 or 72
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Modo', o.Desc, 0, 34)
	local bar = new('Frame', {Position = UDim2.new(0, 10, 1, -40), Size = UDim2.new(1, -20, 0, 30), BackgroundColor3 = T.Black, BackgroundTransparency = .3, BorderSizePixel = 0}, c)
	round(bar, 8); stroke(bar, .88)
	local pill = new('Frame', {Position = UDim2.new(0, 3, 0, 3), Size = UDim2.new(1 / math.max(#valores, 1), -6, 1, -6), BackgroundColor3 = T.Text, BorderSizePixel = 0}, bar)
	round(pill, 6)
	local botoes = {}
	local obj = baseObj(t, d)
	local function indice(v)
		for i, x in ipairs(valores) do if x == v then return i end end
		return nil
	end
	local function render(rapido)
		local n = math.max(#valores, 1)
		local i = indice(obj.Value) or 1
		pill.Size = UDim2.new(1 / n, -6, 1, -6)
		tween(pill, rapido and 0 or .3, {Position = UDim2.new((i - 1) / n, 3, 0, 3)})
		for j, b in ipairs(botoes) do tween(b, rapido and 0 or .2, {TextColor3 = j == i and T.Black or T.Muted}) end
	end
	local function montar()
		for _, b in ipairs(botoes) do b:Destroy() end
		botoes = {}
		local n = math.max(#valores, 1)
		for i, v in ipairs(valores) do
			local b = new('TextButton', {Position = UDim2.new((i - 1) / n, 0, 0, 0), Size = UDim2.new(1 / n, 0, 1, 0), BackgroundTransparency = 1, Text = tostring(v),
				Font = T.Bold, TextSize = 11, TextColor3 = T.Muted, AutoButtonColor = false, ZIndex = 2, TextTruncate = E.TextTruncate.AtEnd}, bar)
			b.Activated:Connect(function() if self:Gate(o) then obj:Set(v) end end)
			botoes[i] = b
		end
	end
	function obj:Set(v, silent)
		if not indice(v) then return end
		local mudou = obj.Value ~= v
		obj.Value = v
		render()
		if mudou and not silent then safe(o.Callback, v) end
	end
	function obj:Get() return obj.Value end
	function obj:SetValues(lista, manter)
		valores = lista or {}
		montar()
		if not (manter and indice(obj.Value)) then obj.Value = valores[1] end
		render(true)
	end
	montar()
	obj.Value = indice(o.Default) and o.Default or valores[1]
	render(true)
	return self:Finish(obj, c, o)
end

function Container:Stepper(o)
	o = norm(o)
	local min, max, passo = o.Min or 0, o.Max or 100, o.Step or 1
	local h = o.Desc and 52 or 40
	local c = self:MakeCard(h)
	local t, d = head(c, o.Title or 'Quantidade', o.Desc, 124, h)
	local box = new('Frame', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -10, .5, 0), Size = pos(112, 28), BackgroundColor3 = T.Black, BackgroundTransparency = .3, BorderSizePixel = 0}, c)
	round(box, 8); stroke(box, .85)
	local function botao(txt, direita)
		local b = new('TextButton', {AnchorPoint = Vector2.new(direita and 1 or 0, 0), Position = direita and UDim2.new(1, 0, 0, 0) or pos(0, 0), Size = pos(28, 28),
			BackgroundColor3 = T.Text, BackgroundTransparency = 1, Text = txt, Font = T.Bold, TextSize = 16, TextColor3 = T.Text, AutoButtonColor = false, ZIndex = 2}, box)
		round(b, 8)
		b.InputBegan:Connect(function(i) if isClick(i) then tween(b, .15, {BackgroundTransparency = .9}) end end)
		b.InputEnded:Connect(function() tween(b, .25, {BackgroundTransparency = 1}) end)
		return b
	end
	local menos = botao('-', false)
	local mais = botao('+', true)
	local val = new('TextBox', {Position = pos(28, 0), Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1, Text = '', Font = T.Bold, TextSize = 12, TextColor3 = T.Text,
		ClearTextOnFocus = false, TextXAlignment = E.TextXAlignment.Center}, box)
	local casas = passo < 1 and math.max(0, math.ceil(-math.log10(passo))) or 0
	local obj = baseObj(t, d)
	local function texto(v) return string.format('%.' .. casas .. 'f', v) .. (o.Suffix or '') end
	function obj:Set(v, silent)
		v = tonumber(v) or obj.Value or min
		v = math.clamp(math.floor((v - min) / passo + .5) * passo + min, min, max)
		local mudou = v ~= obj.Value
		obj.Value = v
		val.Text = texto(v)
		if mudou and not silent then safe(o.Callback, v) end
	end
	function obj:Get() return obj.Value end
	function obj:SetRange(a, b) min, max = a or min, b or max; obj:Set(obj.Value, true) end
	local function repetir(delta)
		if not self:Gate(o) then return end
		obj:Set(obj.Value + delta)
	end
	local segurando = 0
	for _, par in ipairs({{menos, -passo}, {mais, passo}}) do
		local b, delta = par[1], par[2]
		b.Activated:Connect(function() repetir(delta) end)
		b.InputBegan:Connect(function(i)
			if not isClick(i) then return end
			segurando += 1
			local meu = segurando
			task.delay(.45, function()
				while segurando == meu do
					repetir(delta)
					task.wait(.07)
				end
			end)
		end)
		b.InputEnded:Connect(function() segurando += 1 end)
	end
	val.Focused:Connect(function() if not self:Gate(o) then val:ReleaseFocus() end end)
	val.FocusLost:Connect(function()
		local limpo = (val.Text:gsub('[^%d%.%-]', ''))
		obj:Set(tonumber(limpo) or obj.Value)
		val.Text = texto(obj.Value)
	end)
	obj:Set(o.Default or min, true)
	return self:Finish(obj, c, o)
end

local TIPOS_ALERTA = {
	Info = {'info', Color3.fromRGB(90, 160, 255)},
	Success = {'circlecheck', T.Good},
	Warning = {'info', T.Mid},
	Error = {'x', T.Bad},
}
function Container:Alert(o)
	o = norm(o)
	local tipo = TIPOS_ALERTA[o.Type or 'Info'] or TIPOS_ALERTA.Info
	local cor = o.Color or tipo[2]
	local c = self:MakeCard(0, true)
	local barra = new('Frame', {Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = cor, BorderSizePixel = 0}, c)
	local fundo = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = cor, BackgroundTransparency = .9, BorderSizePixel = 0, ZIndex = 0}, c)
	round(fundo, 12)
	local corpo = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	pad(corpo, 14, 12, 10, 10)
	local icone = img(corpo, o.Icon or tipo[1], 16, cor, {Position = pos(0, 1)})
	local t = label(corpo, o.Title or '', 13, cor, true, {Position = pos(24, 0), Size = UDim2.new(1, -24, 0, 18)})
	local d = label(corpo, o.Content or o.Desc or '', 11, T.Text, false, {Position = pos(24, 20), Size = UDim2.new(1, -24, 0, 0), AutomaticSize = E.AutomaticSize.Y,
		TextWrapped = true, TextTruncate = E.TextTruncate.None, TextYAlignment = E.TextYAlignment.Top})
	local obj = baseObj(t, d)
	function obj:SetContent(s) d.Text = s end
	function obj:SetType(nome)
		local tp = TIPOS_ALERTA[nome] or TIPOS_ALERTA.Info
		local nova = tp[2]
		barra.BackgroundColor3 = nova; fundo.BackgroundColor3 = nova; t.TextColor3 = nova
		icone.ImageColor3 = nova; icone.Image = iconId(tp[1])
	end
	return self:Finish(obj, c, o)
end

function Container:Stats(o)
	o = norm(o)
	local itens = o.Items or o
	local n = math.max(#itens, 1)
	local c = self:MakeCard(66)
	local linha = new('Frame', {Position = pos(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1}, c)
	new('UIGridLayout', {CellSize = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0), CellPadding = pos(6, 0), SortOrder = E.SortOrder.LayoutOrder}, linha)
	local valores, rotulos = {}, {}
	local titulos = {}
	local function formatar(v)
		if o.Format then local ok, r = pcall(o.Format, v); if ok and r ~= nil then return tostring(r) end end
		return tostring(v)
	end
	for i, it in ipairs(itens) do
		local cel = new('Frame', {BackgroundColor3 = T.Black, BackgroundTransparency = .55, BorderSizePixel = 0, LayoutOrder = i}, linha)
		round(cel, 8)
		local tx = 8
		if it.Icon then img(cel, it.Icon, 13, T.Muted, {Position = pos(8, 7)}); tx = 25 end
		label(cel, it.Title or '', 10, T.Muted, true, {Position = pos(tx, 5), Size = UDim2.new(1, -(tx + 6), 0, 16)})
		rotulos[it.Title] = label(cel, formatar(it.Value or 0), 16, T.Text, true, {Position = pos(8, 24), Size = UDim2.new(1, -16, 0, 22)})
		valores[it.Title] = it.Value or 0
		table.insert(titulos, tostring(it.Title))
	end
	local obj = {}
	function obj:Set(nome, v)
		if not rotulos[nome] then return end
		valores[nome] = v
		rotulos[nome].Text = formatar(v)
	end
	function obj:Get(nome) return valores[nome] end
	return self:Finish(obj, c, {Title = table.concat(titulos, ' '), Flag = o.Flag})
end

function Container:Collapsible(o)
	o = norm(o)
	local c = self:MakeCard(42)
	local t, d = head(c, o.Title or 'Avançado', o.Desc, 40, 42)
	local seta = img(c, 'next', 14, T.Muted, {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -14, 0, 21)})
	local hit = hitbox(c, 42); hover(c, hit)
	local dentro = new('Frame', {Position = pos(8, 44), Size = UDim2.new(1, -16, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false}, c)
	vlist(dentro, 8); pad(dentro, 0, 0, 0, 8)
	local filho = newContainer(self.Window, dentro)
	if self.Entries and self.Entries[c] then self.Entries[c].Child = filho end
	filho.Opened = false
	function filho:SetOpened(v)
		filho.Opened = v and true or false
		dentro.Visible = filho.Opened
		c.AutomaticSize = filho.Opened and E.AutomaticSize.Y or E.AutomaticSize.None
		c.Size = UDim2.new(1, 0, 0, 42)
		tween(seta, .25, {Rotation = filho.Opened and 90 or 0})
		if filho.Opened then filho:Replay() end
		safe(o.Callback, filho.Opened)
	end
	function filho:Toggle() filho:SetOpened(not filho.Opened) end
	function filho:SetTitle(s) t.Text = s end
	function filho:SetDesc(s) if d then d.Text = s end end
	hit.Activated:Connect(function() if self:Gate(o) then filho:Toggle() end end)
	if o.Opened then
		filho.Opened = true
		dentro.Visible = true
		c.AutomaticSize = E.AutomaticSize.Y
		seta.Rotation = 90
	end
	return self:Finish(filho, c, o)
end

function Container:Image(o)
	o = norm(o)
	local h = o.Height or 140
	local c = self:MakeCard(h)
	local pic = new('ImageLabel', {Position = pos(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1, Image = iconId(o.Image),
		ScaleType = o.Fill and E.ScaleType.Crop or E.ScaleType.Fit}, c)
	round(pic, 8)
	local t
	if o.Title then
		local shade = new('Frame', {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6), Size = UDim2.new(1, -12, 0, 30), BackgroundColor3 = T.Black, BackgroundTransparency = .35, BorderSizePixel = 0}, c)
		round(shade, 8)
		t = label(shade, o.Title, 12, T.Text, true, {Position = pos(10, 0), Size = UDim2.new(1, -20, 1, 0)})
	end
	local obj = {TitleLabel = t}
	function obj:SetImage(src) pic.Image = iconId(src) end
	function obj:SetTitle(s) if t then t.Text = s end end
	if o.Callback then
		local hit = hitbox(c)
		hit.Activated:Connect(function(input) ripple(c, input); if self:Gate(o) then safe(o.Callback) end end)
	end
	return self:Finish(obj, c, o)
end

function Container:Code(o)
	o = norm(o)
	local c = self:MakeCard(0, true)
	local body = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	pad(body, 12, 12, 10, 12); vlist(body, 8)
	local top = new('Frame', {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 1}, body)
	img(top, 'code', 14, T.Muted, {Position = pos(0, 5)})
	local t = label(top, o.Title or 'Código', 13, T.Text, true, {Position = pos(22, 0), Size = UDim2.new(1, -80, 1, 0)})
	local copy = new('TextButton', {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = pos(52, 24), BackgroundColor3 = T.Text, BackgroundTransparency = .92,
		Text = '', AutoButtonColor = false, ClipsDescendants = true}, top)
	round(copy, 7); stroke(copy, .85)
	local copyIcon = img(copy, 'copy', 12, T.Text, {Position = pos(8, 6)})
	local copyText = label(copy, 'Copiar', 9, T.Text, true, {Position = pos(23, 0), Size = pos(28, 24)})
	local box = new('Frame', {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, BackgroundColor3 = T.Black, BackgroundTransparency = .35, BorderSizePixel = 0, LayoutOrder = 2}, body)
	round(box, 8); stroke(box, .9); pad(box, 10, 10, 8, 8)
	local code = label(box, '', 11, T.Text, false, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, Font = E.Font.Code,
		TextWrapped = true, TextTruncate = E.TextTruncate.None, TextYAlignment = E.TextYAlignment.Top, RichText = true})
	local language = tostring(o.Language or 'Lua'):lower()
	local function render(src)
		if language == 'lua' or language == 'luau' then
			local ok, rich = pcall(highlightLua, src)
			code.Text = ok and rich or escapeRich(src)
		else
			code.Text = escapeRich(src)
		end
	end
	render(tostring(o.Code or ''))
	local obj = {TitleLabel = t, Value = tostring(o.Code or '')}
	function obj:SetCode(s) obj.Value = tostring(s); render(obj.Value) end
	function obj:SetLanguage(l) language = tostring(l or 'Lua'):lower(); render(obj.Value) end
	function obj:SetTitle(s) t.Text = s end
	copy.Activated:Connect(function(input)
		ripple(copy, input)
		if not self:Gate(o) then return end
		local ok = setclipboard and pcall(setclipboard, obj.Value)
		copyText.Text = ok and 'Ok!' or 'Erro'
		copyIcon.Image = iconId(ok and 'check' or 'x')
		if not ok then self.Window:Notify({Title = 'Código', Content = 'Seu executor não permite copiar.', Icon = 'info'}) end
		task.delay(1.2, function() copyText.Text = 'Copiar'; copyIcon.Image = iconId('copy') end)
		safe(o.Callback, obj.Value)
	end)
	return self:Finish(obj, c, o)
end

function Container:Buttons(o)
	o = norm(o)
	local list = o.Buttons or o
	local c = self:MakeCard(48)
	local row = new('Frame', {Position = pos(8, 8), Size = UDim2.new(1, -16, 1, -16), BackgroundTransparency = 1}, c)
	hlist(row, 8)
	local count = math.max(#list, 1)
	for i, b in ipairs(list) do
		local primary = b.Primary or b.Variant == 'Primary'
		local btn = new('TextButton', {Size = UDim2.new(1 / count, -8 * (count - 1) / count, 1, 0), BackgroundColor3 = T.Text, BackgroundTransparency = primary and 0 or .92,
			Text = '', AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true}, row)
		round(btn, 8)
		if not primary then stroke(btn, .85) end
		local color = primary and T.Black or T.Text
		local inner = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, BackgroundTransparency = 1}, btn)
		hlist(inner, 6); inner:FindFirstChildOfClass('UIListLayout').HorizontalAlignment = E.HorizontalAlignment.Center
		if b.Icon then img(inner, b.Icon, 14, color, {LayoutOrder = 1}) end
		label(inner, b.Title or 'Botão', 12, color, true, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, TextTruncate = E.TextTruncate.None, LayoutOrder = 2})
		local sc = new('UIScale', {}, btn)
		btn.InputBegan:Connect(function(inp) if isClick(inp) then tween(sc, .12, {Scale = .95}) end end)
		btn.InputEnded:Connect(function() tween(sc, .25, {Scale = 1}) end)
		btn.Activated:Connect(function(input)
			ripple(btn, input)
			if not self:Gate(b.Premium ~= nil and b or o) then return end
			safe(b.Callback)
		end)
	end
	local titles = {}
	for i, b in ipairs(list) do table.insert(titles, tostring(b.Title or '')) end
	return self:Finish({}, c, {Title = table.concat(titles, ' '), Visible = o.Visible, Enabled = o.Enabled, Flag = o.Flag})
end

local Window = {}

function Window:Bind(signal, fn) local c = signal:Connect(fn); table.insert(self.Conns, c); return c end

local defaultFeatures = {Settings = true, Notifications = true, Status = true, FloatButton = true, StatsBar = true, Resize = true, Drag = true, User = true, Search = true}

function NzxLib:CreateWindow(o)
	o = o or {}
	local self = {
		Tabs = {}, Flags = {}, Conns = {}, Queue = {}, Tickers = {}, Slow = {}, Badges = {},
		Clock = 0, Acc = 0, FPS = 60, Offset = Vector2.zero, ScaleValue = o.Scale or 1,
		W = o.Size and o.Size.X or 640, H = o.Size and o.Size.Y or 380,
		MinSize = o.MinSize or Vector2.new(520, 320),
		NotifyEnabled = o.Notifications ~= false, Visible = true, Online = o.Online ~= false, LockOffline = o.LockOffline ~= false,
		ToggleKey = o.ToggleKey or E.KeyCode.RightControl, TitleText = o.Title or 'NzxLib', SubText = o.SubTitle or 'Control Center',
		Thresholds = o.Thresholds or {FPS = {50, 30}, Ping = {100, 200}, Memory = {1000, 2000}},
		Features = {}, Parts = {}, PremiumActive = false,
	}
	for k, v in pairs(Window) do self[k] = v end
	for k, v in pairs(defaultFeatures) do self.Features[k] = v end
	for k, v in pairs(o.Features or {}) do self.Features[k] = v end
	local P = self.Parts
	Lite = o.Lite == true; self.Lite = Lite

	local pg = player:WaitForChild('PlayerGui')
	local old = pg:FindFirstChild('NzxLib'); if old then old:Destroy() end
	local gui = new('ScreenGui', {Name = 'NzxLib', ResetOnSpawn = false, DisplayOrder = 100, ZIndexBehavior = E.ZIndexBehavior.Sibling, IgnoreGuiInset = false}, pg)
	local root = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, gui)
	self.Gui, self.Root = gui, root

	local holder = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = pos(self.W, self.H), BackgroundTransparency = 1}, root)
	local fit = new('UIScale', {}, holder)
	local shadow = new('Frame', {Name = 'NzxShadow', AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, holder)
	for i, layer in ipairs({{6, .82}, {14, .9}, {26, .95}}) do
		local f = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, layer[1] / 3), Size = UDim2.new(1, layer[1] * 2, 1, layer[1] * 2),
			BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = layer[2], BorderSizePixel = 0}, shadow)
		round(f, 16 + layer[1])
	end
	local win = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true}, holder)
	round(win, 16)
	local zoom = new('UIScale', {Scale = .88}, win)
	local shadowScale = new('UIScale', {Scale = .88}, shadow)
	P.Shadow, P.ShadowScale = shadow, shadowScale
	local bg = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Bg, BackgroundTransparency = .04, BorderSizePixel = 0}, win); round(bg, 16)
	local bgStroke = stroke(bg, .78)
	new('UIGradient', {Rotation = 90, Transparency = NumberSequence.new(0, .7)}, bgStroke)
	new('UIGradient', {Rotation = 125, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(80, 80, 80))}, bg)
	P.BgImage = new('ImageLabel', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = o.Background and iconId(o.Background) or '',
		ImageTransparency = o.BackgroundTransparency or .55, ScaleType = E.ScaleType.Crop, Visible = o.Background ~= nil}, bg)
	round(P.BgImage, 16)
	new('ImageLabel', {Name = 'NzxShine', Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = 'rbxassetid://131126436897551', ImageTransparency = .93,
		ScaleType = E.ScaleType.Slice, SliceCenter = Rect.new(512, 512, 512, 512), SliceScale = 16 / 310}, bg)
	self.Holder, self.Win, self.Zoom, self.Fit = holder, win, zoom, fit

	local tx = 20
	if o.Icon then img(win, o.Icon, 24, T.Text, {Position = pos(20, 17)}); tx = 54 end
	P.TitleRow = new('Frame', {Position = pos(tx, 12), Size = UDim2.new(1, -(tx + 200), 0, 22), BackgroundTransparency = 1}, win)
	hlist(P.TitleRow, 10)
	P.Title = label(P.TitleRow, self.TitleText, 17, T.Text, true, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, LayoutOrder = 1})
	new('UISizeConstraint', {MaxSize = Vector2.new(260, 22)}, P.Title)
	P.Sub = label(win, self.SubText, 10, T.Muted, false, {Position = pos(tx, 35), Size = UDim2.new(1, -(tx + 200), 0, 14)})
	local drag = new('TextButton', {Text = '', BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.new(1, -200, 0, 58)}, win)
	local headerLine = new('Frame', {Position = UDim2.new(0, 14, 0, 58), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = T.Text, BackgroundTransparency = .86, BorderSizePixel = 0}, win)
	new('UIGradient', {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.5, 0), NumberSequenceKeypoint.new(1, 1)})}, headerLine)

	local function headerButton(icon)
		local b = new('TextButton', {AnchorPoint = Vector2.new(1, 0), Size = pos(34, 32), BackgroundColor3 = T.Text, BackgroundTransparency = .94, Text = '', AutoButtonColor = false}, win)
		round(b, 9); stroke(b, .88)
		local ic = img(b, icon, 16, T.Text, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5)})
		local sc = new('UIScale', {}, b)
		b.MouseEnter:Connect(function() tween(b, .2, {BackgroundTransparency = .86}) end)
		b.MouseLeave:Connect(function() tween(b, .2, {BackgroundTransparency = (b == P.Gear and self.SettingsOpen) and .82 or .94}) end)
		b.InputBegan:Connect(function(inp) if isClick(inp) then tween(sc, .12, {Scale = .86}) end end)
		b.InputEnded:Connect(function() tween(sc, .35, {Scale = 1}, BACK) end)
		return b, ic
	end
	P.Close = headerButton('close')
	P.Min = headerButton('minus')
	P.Gear, P.GearIcon = headerButton('settings')
	P.Bell, P.BellIcon = headerButton('bell')
	P.Slash = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = pos(self.NotifyEnabled and 0 or 22, 2), Rotation = -45,
		BackgroundColor3 = T.Text, BorderSizePixel = 0, ZIndex = 2}, P.Bell)
	P.BellIcon.ImageTransparency = self.NotifyEnabled and 0 or .5

	P.Status = new('Frame', {Size = pos(70, 20), BackgroundColor3 = T.Good, BackgroundTransparency = .88, LayoutOrder = 2}, P.TitleRow)
	round(P.Status, 10); P.StatusStroke = new('UIStroke', {Color = T.Good, Transparency = .6, Thickness = 1}, P.Status)
	P.StatusDot = new('Frame', {Position = pos(9, 7), Size = pos(6, 6), BackgroundColor3 = T.Good, BorderSizePixel = 0}, P.Status); circle(P.StatusDot)
	P.StatusText = label(P.Status, 'ONLINE', 9, T.Good, true, {Position = pos(20, 0), Size = pos(48, 20)})

	P.Close.Activated:Connect(function()
		local cd = o.CloseDialog
		if cd == false then self:Destroy(true); return end
		cd = type(cd) == 'table' and cd or {}
		if self.CloseDialogOpen then return end
		self.CloseDialogOpen = true
		local function done() self.CloseDialogOpen = false end
		self:Dialog({
			Title = cd.Title or ('Deseja fechar o ' .. self.TitleText .. '?'),
			Content = cd.Content or 'A interface será fechada e as funções vão parar.',
			Icon = cd.Icon or 'info',
			Buttons = {
				{Title = cd.Cancel or 'Cancelar', Callback = done},
				{Title = cd.Confirm or 'Fechar', Primary = true, Callback = function() done(); self:Destroy(true) end},
			},
		})
	end)
	P.Min.Activated:Connect(function() self:SetVisible(false) end)
	P.Gear.Activated:Connect(function() self:ToggleSettings() end)
	P.Bell.Activated:Connect(function()
		task.spawn(function() for i, r in ipairs({18, -14, 8, 0}) do tween(P.BellIcon, .08, {Rotation = r}); task.wait(.08) end end)
		self:SetNotifications(not self.NotifyEnabled)
	end)

	P.Side = new('Frame', {Position = pos(12, 68), Size = UDim2.new(0, 152, 1, -80), BackgroundColor3 = T.Text, BackgroundTransparency = .965, BorderSizePixel = 0}, win)
	round(P.Side, 12); stroke(P.Side, .9)
	self.TabList = new('ScrollingFrame', {Size = UDim2.new(1, 0, 1, -54), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = E.AutomaticSize.Y}, P.Side)
	pad(self.TabList, 6, 6, 6, 6); vlist(self.TabList, 3)
	P.User = new('Frame', {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6), Size = UDim2.new(1, -12, 0, 42), BackgroundColor3 = T.Text, BackgroundTransparency = .95, BorderSizePixel = 0}, P.Side)
	round(P.User, 10)
	local av = new('ImageLabel', {Position = pos(7, 6), Size = pos(30, 30), BackgroundColor3 = T.Text, BackgroundTransparency = .9,
		Image = 'rbxthumb://type=AvatarHeadShot&id=' .. player.UserId .. '&w=48&h=48'}, P.User)
	circle(av)
	label(P.User, player.DisplayName, 12, T.Text, true, {Position = pos(44, 6), Size = UDim2.new(1, -50, 0, 16)})
	label(P.User, '@' .. player.Name, 10, T.Muted, false, {Position = pos(44, 22), Size = UDim2.new(1, -50, 0, 14)})

	P.Search = new('Frame', {Position = pos(174, 68), Size = UDim2.new(1, -186, 0, 32), BackgroundColor3 = T.Black, BackgroundTransparency = .35, BorderSizePixel = 0, ZIndex = 3}, win)
	round(P.Search, 9); local searchStroke = new('UIStroke', {Name = 'NzxKeep', Color = T.Text, Transparency = .78, Thickness = 1, ApplyStrokeMode = E.ApplyStrokeMode.Border}, P.Search)
	img(P.Search, 'search', 14, Color3.fromRGB(190, 190, 190), {Position = pos(11, 9)})
	P.SearchBox = new('TextBox', {Position = pos(32, 0), Size = UDim2.new(1, -64, 1, 0), BackgroundTransparency = 1, Text = '', PlaceholderText = o.SearchPlaceholder or 'Pesquisar...',
		PlaceholderColor3 = Color3.fromRGB(170, 170, 170), TextColor3 = T.Text, Font = T.Font, TextSize = 12, TextXAlignment = E.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, P.Search)
	local clearSearch = new('TextButton', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -6, .5, 0), Size = pos(22, 22), BackgroundTransparency = 1, Text = '', AutoButtonColor = false, Visible = false}, P.Search)
	img(clearSearch, 'x', 12, T.Muted, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5)})
	clearSearch.Activated:Connect(function() P.SearchBox.Text = '' end)
	P.SearchBox.Focused:Connect(function() tween(searchStroke, .2, {Transparency = .45}) end)
	P.SearchBox.FocusLost:Connect(function() tween(searchStroke, .2, {Transparency = .78}) end)
	P.SearchBox:GetPropertyChangedSignal('Text'):Connect(function()
		clearSearch.Visible = P.SearchBox.Text ~= ''
		self:ApplySearch()
	end)

	self.Content = new('Frame', {Position = pos(174, 108), Size = UDim2.new(1, -186, 1, -120), BackgroundTransparency = 1, ClipsDescendants = true}, win)

	local sp = new('Frame', {Position = UDim2.new(1, 10, 0, 68), Size = UDim2.new(1, -186, 1, -80), BackgroundColor3 = T.Panel, BackgroundTransparency = .02, BorderSizePixel = 0, ZIndex = 5}, win)
	round(sp, 12); stroke(sp, .84)
	img(sp, 'settings', 16, T.Text, {Position = pos(14, 13)})
	label(sp, 'Configurações', 14, T.Text, true, {Position = pos(38, 8), Size = UDim2.new(1, -90, 0, 26)})
	local spClose = new('TextButton', {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 7), Size = pos(28, 28), BackgroundColor3 = T.Text, BackgroundTransparency = .94,
		Text = '', AutoButtonColor = false}, sp)
	round(spClose, 8); img(spClose, 'close', 14, T.Text, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5)})
	spClose.Activated:Connect(function() self:ToggleSettings(false) end)
	new('Frame', {Position = pos(10, 42), Size = UDim2.new(1, -20, 0, 1), BackgroundColor3 = T.Text, BackgroundTransparency = .9, BorderSizePixel = 0}, sp)
	local spScroll = new('ScrollingFrame', {Position = pos(0, 48), Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
		ScrollBarImageColor3 = T.Muted, CanvasSize = UDim2.new(), AutomaticCanvasSize = E.AutomaticSize.Y}, sp)
	pad(spScroll, 10, 12, 2, 10); vlist(spScroll, 8)
	P.Settings = sp
	self.Settings = newContainer(self, spScroll)
	self.Settings.Empty = label(spScroll, 'Nenhuma configuração adicionada ainda.', 11, T.Muted, false, {Size = UDim2.new(1, 0, 0, 60), TextXAlignment = E.TextXAlignment.Center, LayoutOrder = 0})

	P.Offline = new('Frame', {Position = pos(0, 59), Size = UDim2.new(1, 0, 1, -59), BackgroundColor3 = T.Bg, BackgroundTransparency = .03, BorderSizePixel = 0, ZIndex = 25, Visible = false}, win)
	round(P.Offline, 16)
	new('TextButton', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = '', AutoButtonColor = false}, P.Offline)
	img(P.Offline, 'activity', 30, T.Bad, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, -40)})
	label(P.Offline, 'Sistema offline', 18, T.Text, true, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, -8), Size = UDim2.new(.8, 0, 0, 24), TextXAlignment = E.TextXAlignment.Center})
	P.OfflineMsg = label(P.Offline, 'Tente novamente mais tarde.', 11, T.Muted, false, {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, .5, 10), Size = UDim2.new(.8, 0, 0, 40),
		TextXAlignment = E.TextXAlignment.Center, TextYAlignment = E.TextYAlignment.Top, TextWrapped = true, TextTruncate = E.TextTruncate.None})

	local zones = {
		{Mode = 'R', Pos = UDim2.new(1, -6, 0, 20), Size = UDim2.new(0, 14, 1, -40)},
		{Mode = 'L', Pos = UDim2.new(0, -8, 0, 20), Size = UDim2.new(0, 14, 1, -40)},
		{Mode = 'B', Pos = UDim2.new(0, 20, 1, -6), Size = UDim2.new(1, -40, 0, 14)},
		{Mode = 'RB', Pos = UDim2.new(1, -12, 1, -12), Size = UDim2.new(0, 22, 0, 22)},
		{Mode = 'LB', Pos = UDim2.new(0, -10, 1, -12), Size = UDim2.new(0, 22, 0, 22)},
	}
	local rz
	for i, z in ipairs(zones) do
		local b = new('TextButton', {Position = z.Pos, Size = z.Size, BackgroundTransparency = 1, Text = '', AutoButtonColor = false, ZIndex = 10}, holder)
		b.InputBegan:Connect(function(inp)
			if rz or not isClick(inp) or not self.Features.Resize then return end
			rz = {Input = inp, Mode = z.Mode, Start = Vector2.new(inp.Position.X, inp.Position.Y), W = self.W, H = self.H, Offset = self.Offset, Scale = fit.Scale}
			tween(bgStroke, .2, {Transparency = .45})
		end)
	end

	local pill = new('TextButton', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, 0, 25), Size = pos(0, 34), AutomaticSize = E.AutomaticSize.X, BackgroundColor3 = T.Black,
		BackgroundTransparency = .06, Text = '', AutoButtonColor = false, ZIndex = 40}, root)
	round(pill, 17); P.PillStroke = stroke(pill, .55); pad(pill, 12, 12, 0, 0); hlist(pill, 10)
	P.PillScale = new('UIScale', {}, pill)
	local brand = new('Frame', {Size = pos(0, 34), AutomaticSize = E.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 1}, pill)
	img(brand, o.Icon or 'sparkles', 14, T.Text, {Position = pos(0, 10)})
	P.PillTitle = label(brand, self.TitleText, 12, T.Text, true, {Position = pos(20, 0), Size = pos(0, 34), AutomaticSize = E.AutomaticSize.X, TextTruncate = E.TextTruncate.None})
	P.Stats = new('Frame', {Size = pos(0, 34), AutomaticSize = E.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 2}, pill)
	hlist(P.Stats, 10)
	new('Frame', {Size = pos(1, 16), BackgroundColor3 = T.Text, BackgroundTransparency = .8, BorderSizePixel = 0, LayoutOrder = 0}, P.Stats)
	local function statItem(order, width)
		local f = new('Frame', {Size = pos(12 + width, 34), BackgroundTransparency = 1, LayoutOrder = order}, P.Stats)
		local dot = new('Frame', {Position = UDim2.new(0, 0, .5, -3), Size = pos(7, 7), BackgroundColor3 = T.Good, BorderSizePixel = 0}, f); circle(dot)
		local l = label(f, '...', 11, T.Text, true, {Position = pos(12, 0), Size = pos(width, 34), TextTruncate = E.TextTruncate.None})
		return {Dot = dot, Label = l}
	end
	P.StatFPS = statItem(1, 46); P.StatPing = statItem(2, 46); P.StatMem = statItem(3, 58)
	P.Chevron = img(pill, 'next', 12, T.Muted, {Rotation = -90, LayoutOrder = 3})
	P.Pill = pill
	if MouseMode then
		pill.MouseEnter:Connect(function() tween(pill, .2, {BackgroundTransparency = 0}) end)
		pill.MouseLeave:Connect(function() tween(pill, .2, {BackgroundTransparency = .06}) end)
	end
	self.PillPress, self.PillTarget, self.PillFit = 1, 1, 1
	pill.InputBegan:Connect(function(i) if isClick(i) then self.PillTarget = .93 end end)
	pill.InputEnded:Connect(function() self.PillTarget = 1 end)
	pill.MouseLeave:Connect(function() self.PillTarget = 1 end)
	pill.Activated:Connect(function() self.PillTarget = 1; self:SetVisible(not self.Visible) end)
	pill.ClipsDescendants = true

	local isl = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, 0, -40), Size = pos(32, 32), BackgroundColor3 = T.Black, BackgroundTransparency = .02,
		BorderSizePixel = 0, Visible = false, ZIndex = 50, ClipsDescendants = true}, root)
	local islCorner = round(isl, 999); stroke(isl, .75)
	self.Island = {
		Frame = isl,
		Corner = islCorner,
		Icon = img(isl, 'bell', 18, T.Text, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(0, 16, .5, 0)}),
		Title = label(isl, '', 13, T.Text, true, {Position = pos(52, 12), Size = UDim2.new(1, -66, 0, 20), TextTransparency = 1}),
		Desc = label(isl, '', 11, T.Muted, false, {Position = pos(52, 33), Size = UDim2.new(1, -66, 0, 18), TextTransparency = 1}),
	}

	local pointer, origin, base
	drag.InputBegan:Connect(function(i)
		if not pointer and isClick(i) and self.Features.Drag then pointer = i; origin = Vector2.new(i.Position.X, i.Position.Y); base = self.Offset end
	end)
	self:Bind(UIS.InputChanged, function(i)
		if pointer and (i == pointer or (pointer.UserInputType == E.UserInputType.MouseButton1 and i.UserInputType == E.UserInputType.MouseMovement)) then
			self.Offset = base + Vector2.new(i.Position.X, i.Position.Y) - origin
		end
		if rz and (i == rz.Input or (rz.Input.UserInputType == E.UserInputType.MouseButton1 and i.UserInputType == E.UserInputType.MouseMovement)) then
			local delta = (Vector2.new(i.Position.X, i.Position.Y) - rz.Start) / rz.Scale
			local vp = root.AbsoluteSize
			local maxW = math.max(self.MinSize.X, (vp.X - 20) / self.ScaleValue)
			local maxH = math.max(self.MinSize.Y, (vp.Y - 20) / self.ScaleValue)
			local w, h, ox, oy = rz.W, rz.H, rz.Offset.X, rz.Offset.Y
			if rz.Mode:find('R') then w = math.clamp(rz.W + delta.X, self.MinSize.X, maxW); ox = rz.Offset.X + (w - rz.W) * rz.Scale / 2 end
			if rz.Mode:find('L') then w = math.clamp(rz.W - delta.X, self.MinSize.X, maxW); ox = rz.Offset.X - (w - rz.W) * rz.Scale / 2 end
			if rz.Mode:find('B') then h = math.clamp(rz.H + delta.Y, self.MinSize.Y, maxH); oy = rz.Offset.Y + (h - rz.H) * rz.Scale / 2 end
			self:SetSize(w, h); self.Offset = Vector2.new(ox, oy)
		end
	end)
	self:Bind(UIS.InputEnded, function(i)
		if i == pointer then pointer = nil end
		if rz and i == rz.Input then rz = nil; tween(bgStroke, .3, {Transparency = .82}) end
	end)
	self:Bind(UIS.WindowFocusReleased, function() pointer = nil; rz = nil end)
	self:Bind(UIS.InputBegan, function(i, gp) if not gp and not self.Listening and i.KeyCode == self.ToggleKey then self:SetVisible(not self.Visible) end end)

	table.insert(self.Slow, function()
		if not (self.Features.FloatButton and self.Features.StatsBar) then return end
		local th = self.Thresholds
		local fps = math.floor(self.FPS + .5)
		local ok, ping = pcall(function() return player:GetNetworkPing() * 1000 end); ping = ok and math.floor(ping) or 0
		local okm, mem = pcall(function() return StatsService:GetTotalMemoryUsageMb() end); mem = okm and math.floor(mem) or 0
		local function set(item, text, color) item.Label.Text = text; tween(item.Dot, .3, {BackgroundColor3 = color}); tween(item.Label, .3, {TextColor3 = color:Lerp(T.Text, .35)}) end
		set(P.StatFPS, fps .. ' FPS', level(fps, th.FPS[1], th.FPS[2], true))
		set(P.StatPing, ping .. ' ms', level(ping, th.Ping[1], th.Ping[2], false))
		set(P.StatMem, mem .. ' MB', level(mem, th.Memory[1], th.Memory[2], false))
	end)

	self:Bind(Run.Heartbeat, function(dt)
		self.Clock += dt
		self.FPS = self.FPS * .9 + (1 / math.max(dt, 1e-3)) * .1
		local vp = root.AbsoluteSize; if vp.X < 1 or vp.Y < 1 then return end
		if self.Holder.Visible then
			if P.ShadowScale.Scale ~= self.Zoom.Scale then P.ShadowScale.Scale = self.Zoom.Scale end
			if P.Shadow.Position ~= self.Win.Position then P.Shadow.Position = self.Win.Position end
			local s = math.max(.3, math.min(self.ScaleValue, (vp.X - 20) / self.W, (vp.Y - 20) / self.H))
			if s ~= fit.Scale then fit.Scale = s end
			local mx, my = math.max(0, vp.X / 2 - self.W * s / 2 - 4), math.max(0, vp.Y / 2 - self.H * s / 2 - 4)
			local ox, oy = math.clamp(self.Offset.X, -mx, mx), math.clamp(self.Offset.Y, -my, my)
			if ox ~= self.Offset.X or oy ~= self.Offset.Y then self.Offset = Vector2.new(ox, oy) end
			if ox ~= self.LastOffsetX or oy ~= self.LastOffsetY then
				self.LastOffsetX, self.LastOffsetY = ox, oy
				holder.Position = UDim2.new(.5, ox, .5, oy)
			end
		end
		if pill.Visible then
			local pw = pill.AbsoluteSize.X / math.max(P.PillScale.Scale, .01)
			if pw > 0 then self.PillFit = math.min(1, (vp.X - 16) / pw) end
			if Lite then
				self.PillPress = 1
			elseif math.abs(self.PillTarget - self.PillPress) > .001 then
				self.PillPress += (self.PillTarget - self.PillPress) * math.min(1, dt * 14)
			else
				self.PillPress = self.PillTarget
			end
			local ps = self.PillFit * self.PillPress
			if math.abs(ps - P.PillScale.Scale) > .0005 then P.PillScale.Scale = ps end
		end
		if not Lite then for i, f in ipairs(self.Tickers) do f(dt, self.Clock) end end
		self.Acc += dt
		if self.Acc >= (Lite and 2 or 1) then self.Acc = 0; for i, f in ipairs(self.Slow) do f() end end
	end)

	self:ApplyFeatures()
	self:SetOnline(self.Online, o.OfflineMessage)
	self:Bind(gui.DescendantAdded, function(d) if Lite then liteVisual(d) end end)
	if Lite then self:SetLite(true) end
	local intro = o.Intro
	if intro == nil or intro == true then intro = {} end
	if type(intro) == 'table' and intro.Enabled ~= false then
		self:PlayIntro(intro, o)
	else
		tween(zoom, .5, {Scale = 1}, E.EasingStyle.Quint)
	end
	return self
end

function Window:PlayIntro(intro, o)
	local P = self.Parts
	self.InIntro = true
	self.Holder.Visible = false
	P.Pill.Visible = false

	local oldIntro = self.Gui.Parent:FindFirstChild('NzxLibIntro'); if oldIntro then oldIntro:Destroy() end
	local introGui = new('ScreenGui', {Name = 'NzxLibIntro', ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000, ZIndexBehavior = E.ZIndexBehavior.Sibling}, self.Gui.Parent)
	pcall(function() introGui.ScreenInsets = E.ScreenInsets.None end)
	local screen = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0}, introGui)
	new('UIGradient', {Rotation = 90, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(6, 6, 6)),
		ColorSequenceKeypoint.new(.5, Color3.fromRGB(22, 22, 22)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 6, 6)),
	})}, screen)
	new('TextButton', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = '', AutoButtonColor = false}, screen)
	local modeSelect = intro.ModeSelect ~= false
	local box = new('CanvasGroup', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, 10), Size = pos(280, modeSelect and 272 or 220), BackgroundTransparency = 1, GroupTransparency = 1}, screen)
	local sc = new('UIScale', {Scale = .9}, box)

	local ring = new('Frame', {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 40), Size = pos(64, 64), BackgroundColor3 = T.Text, BackgroundTransparency = .92, BorderSizePixel = 0}, box)
	circle(ring); stroke(ring, .7)
	local overlay
	if intro.Overlay then
		local size = intro.OverlaySize or 64
		overlay = new('ImageLabel', {AnchorPoint = Vector2.new(.5, .5), Size = pos(size, size), BackgroundTransparency = 1, Image = iconId(intro.Overlay),
			ImageColor3 = intro.OverlayColor or Color3.new(1, 1, 1), ImageTransparency = 1, ScaleType = E.ScaleType.Fit, ZIndex = 6}, screen)
		new('UIScale', {}, overlay)
	end
	local logo = img(ring, intro.Icon or (o and o.Icon) or 'sparkles', 30, T.Text, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5)})
	if overlay then logo.Visible = false end
	local title = label(box, intro.Title or self.TitleText, 22, T.Text, true, {Position = pos(0, 124), Size = UDim2.new(1, 0, 0, 28), TextXAlignment = E.TextXAlignment.Center, TextTransparency = 1})
	local sub = label(box, intro.SubTitle or self.SubText, 11, T.Muted, false, {Position = pos(0, 152), Size = UDim2.new(1, 0, 0, 16), TextXAlignment = E.TextXAlignment.Center, TextTransparency = 1})
	local track = new('Frame', {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 184), Size = pos(180, 4), BackgroundColor3 = T.Off, BorderSizePixel = 0}, box)
	round(track, 2)
	local fill = new('Frame', {Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Text, BorderSizePixel = 0}, track)
	round(fill, 2)
	local shine = new('Frame', {AnchorPoint = Vector2.new(1, .5), Position = UDim2.fromScale(1, .5), Size = pos(10, 10), BackgroundColor3 = T.Text, BackgroundTransparency = .6, BorderSizePixel = 0}, fill)
	circle(shine)
	local loadingText = intro.Text or 'Carregando...'
	local status = label(box, loadingText .. ' 0%', 10, T.Muted, false, {Position = pos(0, 198), Size = UDim2.new(1, 0, 0, 14), TextXAlignment = E.TextXAlignment.Center})

	local modeFile = intro.ModeFile or 'NzxLibMode.txt'
	local chosen = false
	local paintModes
	if modeSelect then
		local saved
		if readfile and isfile then
			local ok, txt = pcall(function() if isfile(modeFile) then return readfile(modeFile) end end)
			if ok and (txt == 'Lite' or txt == 'Normal') then saved = txt end
		end
		if saved then
			chosen = true
			if (saved == 'Lite') ~= Lite then self:SetLite(saved == 'Lite') end
		end
		local row = new('Frame', {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 226), Size = pos(232, 34), BackgroundTransparency = 1}, box)
		hlist(row, 12)
		local buttons = {}
		local function modeButton(mode, icon, order)
			local b = new('TextButton', {Size = pos(110, 34), BackgroundColor3 = T.Text, BackgroundTransparency = .92, Text = '', AutoButtonColor = false, LayoutOrder = order}, row)
			round(b, 10)
			local st = stroke(b, .75)
			local inner = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, BackgroundTransparency = 1}, b)
			hlist(inner, 6)
			local ic = img(inner, icon, 14, T.Text, {LayoutOrder = 1})
			local tl = label(inner, mode, 12, T.Text, true, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, TextTruncate = E.TextTruncate.None, LayoutOrder = 2})
			local bsc = new('UIScale', {}, b)
			b.InputBegan:Connect(function(i) if isClick(i) then tween(bsc, .12, {Scale = .94}) end end)
			b.InputEnded:Connect(function() tween(bsc, .25, {Scale = 1}) end)
			b.Activated:Connect(function()
				chosen = true
				self:SetLite(mode == 'Lite')
				if writefile then pcall(writefile, modeFile, mode) end
				paintModes()
			end)
			buttons[mode] = {Button = b, Stroke = st, Icon = ic, Label = tl}
		end
		modeButton('Normal', intro.NormalIcon or 'sparkles', 1)
		modeButton('Lite', intro.LiteIcon or 'zap', 2)
		paintModes = function()
			for mode, it in pairs(buttons) do
				local on = (mode == 'Lite') == Lite
				local color = on and T.Black or T.Text
				tween(it.Button, .2, {BackgroundTransparency = on and 0 or .92})
				tween(it.Stroke, .2, {Transparency = on and 1 or .75})
				tween(it.Icon, .2, {ImageColor3 = color}); tween(it.Label, .2, {TextColor3 = color})
			end
		end
		paintModes()
	end

	task.spawn(function()
		local duration = intro.Duration or 1.8
		tween(screen, .4, {BackgroundTransparency = 0})
		tween(box, .5, {GroupTransparency = 0, Position = UDim2.fromScale(.5, .5)})
		tween(sc, .6, {Scale = 1})
		task.delay(.15, function() tween(title, .4, {TextTransparency = 0}) end)
		task.delay(.3, function() tween(sub, .4, {TextTransparency = 0}) end)
		task.spawn(function()
			while introGui.Parent do
				Run.RenderStepped:Wait()
				local center = ring.AbsolutePosition + ring.AbsoluteSize / 2 - screen.AbsolutePosition
				if overlay then
					overlay.Position = UDim2.fromOffset(center.X, center.Y)
					overlay.UIScale.Scale = sc.Scale
					overlay.ImageTransparency = box.GroupTransparency
				end
			end
		end)
		task.wait(.35)
		local begin = os.clock()
		while true do
			local a = math.clamp((os.clock() - begin) / duration, 0, 1)
			local eased = TS:GetValue(a, E.EasingStyle.Quad, E.EasingDirection.InOut)
			fill.Size = UDim2.fromScale(eased, 1)
			status.Text = loadingText .. ' ' .. math.floor(eased * 100 + .5) .. '%'
			if a >= 1 then break end
			Run.RenderStepped:Wait()
		end
		fill.Size = UDim2.fromScale(1, 1)
		status.Text = loadingText .. ' 100%'
		task.wait(.25)
		if modeSelect and not chosen then
			local limit = intro.ModeTimeout or 8
			local start = os.clock()
			while not chosen and not self.Dead and introGui.Parent do
				local left = math.ceil(limit - (os.clock() - start))
				if limit > 0 and left <= 0 then break end
				status.Text = limit > 0 and ('Escolha um modo  /  continuando em ' .. left .. 's') or 'Escolha um modo'
				task.wait(.1)
			end
		end
		status.Text = intro.DoneText or 'Pronto!'
		task.wait(.3)
		if self.Dead then introGui:Destroy(); return end
		tween(box, .35, {GroupTransparency = 1, Position = UDim2.new(.5, 0, .5, -10)}, E.EasingStyle.Quint, E.EasingDirection.In)
		tween(sc, .35, {Scale = 1.05}, E.EasingStyle.Quint, E.EasingDirection.In)
		tween(screen, .4, {BackgroundTransparency = 1})
		task.wait(.3)
		self.InIntro = false
		self:ApplyFeatures()
		if self.Visible then
			self.Holder.Visible = true
			self.Zoom.Scale = .94
			tween(self.Zoom, .5, {Scale = 1}, E.EasingStyle.Quint)
			if self.Current then self.Current:Replay() end
		end
		task.wait(.15)
		introGui:Destroy()
		safe(intro.Callback)
	end)
end

function Window:ApplyFeatures()
	local P, F = self.Parts, self.Features
	P.Gear.Visible = F.Settings and true or false
	P.Bell.Visible = F.Notifications and true or false
	P.Status.Visible = F.Status and true or false
	P.Pill.Visible = F.FloatButton and true or false
	P.Stats.Visible = F.StatsBar and true or false
	P.User.Visible = F.User and true or false
	P.Search.Visible = F.Search and true or false
	self.Content.Position = pos(174, F.Search and 108 or 68)
	self.Content.Size = UDim2.new(1, -186, 1, F.Search and -120 or -80)
	if not F.Search and P.SearchBox.Text ~= '' then P.SearchBox.Text = '' end
	self.TabList.Size = UDim2.new(1, 0, 1, F.User and -54 or 0)
	if not F.Settings and self.SettingsOpen then self:ToggleSettings(false) end
	local x = 14
	for i, b in ipairs({P.Close, P.Min, P.Gear, P.Bell}) do
		if b.Visible then b.Position = UDim2.new(1, -x, 0, 13); x += 44 end
	end
end

function Window:ApplySearch()
	local tab = self.Current
	if not tab then return end
	local q = self.Features.Search and self.Parts.SearchBox.Text:lower():gsub('^%s+', ''):gsub('%s+$', '') or ''
	local any = tab:Filter(q)
	if tab.NoResult then tab.NoResult.Visible = q ~= '' and not any end
	tab.Page.CanvasPosition = Vector2.zero
end
function Window:SetFeature(name, value)
	self.Features[name] = value and true or false
	self:ApplyFeatures()
end

function Window:SetTitle(s) self.TitleText = s; self.Parts.Title.Text = s; self.Parts.PillTitle.Text = s end
function Window:SetSubTitle(s) self.SubText = s; self.Parts.Sub.Text = s end
function Window:SetSize(w, h) self.W, self.H = w, h; self.Holder.Size = pos(w, h) end
function Window:SetScale(s) self.ScaleValue = s end
function Window:SetBackground(image, transparency)
	local b = self.Parts.BgImage
	b.Visible = image ~= nil and image ~= ''
	b.Image = b.Visible and iconId(image) or ''
	if transparency then b.ImageTransparency = transparency end
end
function Window:SetLite(v)
	Lite = v and true or false
	self.Lite = Lite
	for i, d in ipairs(self.Gui:GetDescendants()) do liteVisual(d) end
	if Lite then
		self.Zoom.Scale = 1
		for i, tab in ipairs(self.Tabs) do for j, entry in ipairs(tab.Cards) do entry.Scale.Scale = 1 end end
		for i, entry in ipairs(self.Settings.Cards) do entry.Scale.Scale = 1 end
	end
	safe(self.OnLiteChanged, Lite)
end
function Window:SetToggleKey(k) self.ToggleKey = k end

function Window:SetOnline(v, message)
	local P = self.Parts
	self.Online = v and true or false
	P.StatusText.Text = self.Online and 'ONLINE' or 'OFFLINE'
	local color = self.Online and T.Good or T.Bad
	tween(P.StatusDot, .3, {BackgroundColor3 = color}); tween(P.Status, .3, {BackgroundColor3 = color})
	tween(P.StatusStroke, .3, {Color = color}); tween(P.StatusText, .3, {TextColor3 = color})
	if message then P.OfflineMsg.Text = message end
	local lock = not self.Online and self.LockOffline
	if lock and not P.Offline.Visible then
		P.Offline.Visible = true; P.Offline.BackgroundTransparency = 1; tween(P.Offline, .35, {BackgroundTransparency = .03})
		if self.SettingsOpen then self:ToggleSettings(false) end
	elseif not lock then P.Offline.Visible = false end
end

function Window:Tab(o, group)
	o = norm(o)
	local idx = #self.Tabs + 1
	local order = o.Order or idx * 10
	if group then group.Count += 1; order = o.Order or group.Count * 10 end
	local btn = new('TextButton', {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.Text, BackgroundTransparency = 1, Text = '', AutoButtonColor = false,
		LayoutOrder = order, Visible = o.Visible ~= false}, group and group.List or self.TabList)
	round(btn, 9)
	local tabStroke = new('UIStroke', {Color = T.Text, Transparency = 1, Thickness = 1, ApplyStrokeMode = E.ApplyStrokeMode.Border}, btn)
	local ic = img(btn, o.Icon or 'sparkles', 16, T.Muted, {Position = pos(12, 9)})
	local tl = label(btn, o.Title or 'Tab', 12, T.Muted, true, {Position = pos(36, 0), Size = UDim2.new(1, -42, 1, 0), TextTransparency = 1})
	tween(tl, .4, {TextTransparency = 0})
	local page = new('ScrollingFrame', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.Muted,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = E.AutomaticSize.Y, ScrollingDirection = E.ScrollingDirection.Y, Visible = false}, self.Content)
	vlist(page, 8); pad(page, 2, 10, 2, 10)
	local tab = newContainer(self, page)
	tab.TabButton, tab.Icon, tab.Label, tab.Page, tab.Title, tab.Stroke = btn, ic, tl, page, o.Title, tabStroke
	tab.NoResult = label(page, 'Nenhum resultado encontrado.', 11, T.Muted, false, {Size = UDim2.new(1, 0, 0, 60), TextXAlignment = E.TextXAlignment.Center, LayoutOrder = 999999, Visible = false})
	if MouseMode then
		btn.MouseEnter:Connect(function() if self.Current ~= tab then tween(btn, .2, {BackgroundTransparency = .96}) end end)
		btn.MouseLeave:Connect(function() if self.Current ~= tab then tween(btn, .2, {BackgroundTransparency = 1}) end end)
	end
	btn.Activated:Connect(function() self:SelectTab(tab) end)
	function tab:Select() self.Window:SelectTab(self) end
	function tab:SetTitle(s) tl.Text = s end
	function tab:SetVisible(v)
		btn.Visible = v and true or false
		if self.Group then self.Group:Update() end
		if not v and self.Window.Current == self then
			for i, other in ipairs(self.Window.Tabs) do if other.TabButton.Visible then self.Window:SelectTab(other); break end end
		end
	end
	tab.Group = group
	table.insert(self.Tabs, tab)
	if group then group:Update(true) end
	if not self.Current and btn.Visible then self:SelectTab(tab) end
	return tab
end

function Window:Section(o)
	o = norm(o)
	local frame = new('Frame', {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, ClipsDescendants = true,
		LayoutOrder = o.Order or (#self.Tabs + 1) * 10 - 5, Visible = o.Visible ~= false}, self.TabList)
	local header = new('TextButton', {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = T.Text, BackgroundTransparency = 1, Text = '', AutoButtonColor = false}, frame)
	round(header, 8)
	local tx = 10
	if o.Icon then img(header, o.Icon, 12, T.Muted, {Position = pos(10, 7)}); tx = 28 end
	local title = label(header, (o.Title or 'Grupo'):upper(), 10, T.Muted, true, {Position = pos(tx, 0), Size = UDim2.new(1, -tx - 28, 1, 0)})
	local chev = img(header, 'next', 12, T.Muted, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -14, .5, 0), Rotation = 90})
	local list = new('Frame', {Position = pos(0, 29), Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1}, frame)
	vlist(list, 3)

	local group = {Window = self, Frame = frame, List = list, Count = 0, Opened = o.Opened ~= false}
	function group:Update(fast)
		local n = 0
		for i, child in ipairs(list:GetChildren()) do if child:IsA('TextButton') and child.Visible then n += 1 end end
		local listH = n > 0 and n * 37 - 3 or 0
		list.Size = UDim2.new(1, 0, 0, listH)
		local h = (group.Opened and n > 0) and (29 + listH + 2) or 28
		if fast then frame.Size = UDim2.new(1, 0, 0, h); chev.Rotation = group.Opened and 90 or 0
		else
			tween(frame, .35, {Size = UDim2.new(1, 0, 0, h)})
			tween(chev, .3, {Rotation = group.Opened and 90 or 0})
		end
	end
	function group:SetOpened(v) group.Opened = v and true or false; group:Update() end
	function group:SetTitle(s) title.Text = s:upper() end
	function group:SetVisible(v) frame.Visible = v and true or false end
	function group:Tab(t) return self.Window:Tab(t, group) end
	if MouseMode then
		header.MouseEnter:Connect(function() tween(header, .2, {BackgroundTransparency = .96}) end)
		header.MouseLeave:Connect(function() tween(header, .2, {BackgroundTransparency = 1}) end)
	end
	header.Activated:Connect(function() group:SetOpened(not group.Opened) end)
	group:Update(true)
	return group
end

function Window:SelectTab(tab)
	if self.SettingsOpen then self:ToggleSettings(false) end
	if self.Current == tab then return end
	local prev = self.Current; self.Current = tab
	for i, t in ipairs(self.Tabs) do
		local on = t == tab
		tween(t.TabButton, .25, {BackgroundTransparency = on and .91 or 1})
		tween(t.Stroke, .25, {Transparency = on and .86 or 1})
		tween(t.Icon, .25, {ImageColor3 = on and T.Text or T.Muted})
		tween(t.Label, .25, {TextColor3 = on and T.Text or T.Muted})
	end
	if prev then
		prev.Page.Visible = false
		prev:Filter('')
		if prev.NoResult then prev.NoResult.Visible = false end
	end
	tab.Page.Visible = true; tab.Page.CanvasPosition = Vector2.zero
	self:ApplySearch()
	tab.Page.Position = pos(0, 16); tween(tab.Page, .4, {Position = pos(0, 0)})
	tab:Replay()
end

function Window:ToggleSettings(v)
	if v == nil then v = not self.SettingsOpen end
	if v and not self.Features.Settings then return end
	self.SettingsOpen = v
	local P = self.Parts
	if v then tween(P.Settings, .45, {Position = UDim2.new(0, 174, 0, 68)}); self.Settings:Replay()
	else tween(P.Settings, .35, {Position = UDim2.new(1, 10, 0, 68)}) end
	tween(P.GearIcon, .6, {Rotation = v and 90 or 0}, BACK)
	tween(P.Gear, .25, {BackgroundTransparency = v and .82 or .94})
end

function Window:SetNotifications(v)
	v = v and true or false
	if v == self.NotifyEnabled then return end
	self.NotifyEnabled = v
	tween(self.Parts.Slash, .35, {Size = pos(v and 0 or 22, 2)}, BACK)
	tween(self.Parts.BellIcon, .25, {ImageTransparency = v and 0 or .5})
	if v then self:Notify({Title = 'Notificações ativadas', Content = 'Você vai receber os avisos.', Duration = 2})
	else table.clear(self.Queue) end
	safe(self.OnNotificationsChanged, v)
end

function Window:Notify(o)
	o = norm(o)
	if self.Dead or not self.NotifyEnabled or not self.Features.Notifications or #self.Queue >= 5 then return end
	table.insert(self.Queue, o)
	if self.Notifying then return end
	self.Notifying = true
	task.spawn(function()
		local isl = self.Island; local f = isl.Frame
		while self.InIntro and not self.Dead do task.wait(.1) end
		local function content(a, t) tween(isl.Title, t, {TextTransparency = a}); tween(isl.Desc, t, {TextTransparency = a}) end
		while #self.Queue > 0 and not self.Dead do
			local n = table.remove(self.Queue, 1)
			local y = self.Features.FloatButton and 92 or 46
			isl.Title.Text = n.Title or self.TitleText; isl.Desc.Text = n.Content or n.Desc or ''; isl.Icon.Image = iconId(n.Icon or 'bell')
			local w = math.min(n.Width or 330, self.Root.AbsoluteSize.X - 24)
			local buttons = type(n.Buttons) == 'table' and #n.Buttons > 0 and n.Buttons or nil
			if isl.Row then isl.Row:Destroy(); isl.Row = nil end
			local done = false
			if buttons then
				local count = #buttons
				local row = new('Frame', {Position = pos(14, 66), Size = UDim2.new(1, -28, 0, 30), BackgroundTransparency = 1, Visible = false}, f)
				hlist(row, 8)
				for i, b in ipairs(buttons) do
					local primary = b.Primary or b.Variant == 'Primary'
					local btn = new('TextButton', {Size = UDim2.new(1 / count, -8 * (count - 1) / count, 1, 0), BackgroundColor3 = T.Text, BackgroundTransparency = primary and 0 or .92,
						Text = b.Title or 'OK', TextColor3 = primary and T.Black or T.Text, Font = T.Bold, TextSize = 12, AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true}, row)
					round(btn, 9)
					if not primary then stroke(btn, .85) end
					local sc = new('UIScale', {}, btn)
					btn.InputBegan:Connect(function(inp) if isClick(inp) then tween(sc, .12, {Scale = .94}) end end)
					btn.InputEnded:Connect(function() tween(sc, .25, {Scale = 1}) end)
					btn.Activated:Connect(function(input)
						if done then return end
						ripple(btn, input)
						done = true
						if b.Callback then task.spawn(safe, b.Callback) end
					end)
				end
				isl.Row = row
			end
			local h = buttons and 108 or 64
			f.Visible = true; f.Size = pos(28, 38); f.Position = UDim2.new(.5, 0, 0, -40)
			isl.Icon.Position = UDim2.new(0, 14, .5, 0); isl.Title.TextTransparency = 1; isl.Desc.TextTransparency = 1
			tween(f, .5, {Position = UDim2.new(.5, 0, 0, y)}, BACK); tween(f, .5, {Size = pos(32, 32)}, BACK); task.wait(.4)
			if buttons then
				isl.Corner.CornerRadius = UDim.new(0, 22)
				tween(f, .5, {Size = pos(w, h), Position = UDim2.new(.5, 0, 0, y + (h - 32) / 2)}); tween(isl.Icon, .5, {Position = UDim2.new(0, 28, 0, 32)}); task.wait(.25)
				isl.Row.Visible = true
			else
				tween(f, .5, {Size = pos(w, 64)}); tween(isl.Icon, .5, {Position = UDim2.new(0, 28, .5, 0)}); task.wait(.25)
			end
			content(0, .25)
			if buttons then
				local start = os.clock()
				while not done and not self.Dead and os.clock() - start < (n.Duration or 8) do task.wait(.05) end
			else
				task.wait(n.Duration or 3)
			end
			content(1, .15); task.wait(.12)
			if isl.Row then isl.Row.Visible = false end
			tween(f, .35, {Size = pos(32, 32), Position = UDim2.new(.5, 0, 0, y)}); tween(isl.Icon, .35, {Position = UDim2.new(0, 16, .5, 0)}); task.wait(.3)
			isl.Corner.CornerRadius = UDim.new(0, 999)
			tween(f, .35, {Position = UDim2.new(.5, 0, 0, -50), Size = pos(26, 40)}, E.EasingStyle.Quint, E.EasingDirection.In); task.wait(.36)
			f.Visible = false
			if isl.Row then isl.Row:Destroy(); isl.Row = nil end
		end
		self.Notifying = false
	end)
end

local function keyFile(kc) return kc.FileName or 'NzxLibKey.txt' end

function Window:SaveKey(key)
	local kc = self.KeyConfig
	if not kc or kc.SaveKey == false or not writefile then return false end
	return (pcall(writefile, keyFile(kc), key))
end

function Window:ClearSavedKey()
	local kc = self.KeyConfig
	if not kc then return end
	if delfile and isfile then
		pcall(function() if isfile(keyFile(kc)) then delfile(keyFile(kc)) end end)
	elseif writefile then
		pcall(writefile, keyFile(kc), '')
	end
end

function Window:LoadSavedKey()
	local kc = self.KeyConfig
	if not kc or kc.SaveKey == false or not readfile or not isfile then return false end
	local ok, saved = pcall(function() if isfile(keyFile(kc)) then return readfile(keyFile(kc)) end end)
	if not ok or type(saved) ~= 'string' or saved == '' then return false end
	local valid, res = self:CheckKey(saved)
	if valid then
		self:SetPremium(true, res)
		return true
	end
	self:ClearSavedKey()
	self:Notify({Title = 'Key salva inválida', Content = res, Icon = 'bell'})
	return false
end

function Window:KeySystem(o)
	self.KeyConfig = o or {}
	task.defer(function() if not self.Dead then self:LoadSavedKey() end end)
	return self
end

function Window:CheckKey(text)
	local kc = self.KeyConfig
	if not kc then return false, 'Sistema de key não configurado.' end
	text = tostring(text or ''):gsub('%s', '')
	if text == '' then return false, 'Digite uma key.' end
	for name, k in pairs(kc.Keys or {}) do
		local key = k[1] or k.Key
		local expires = k[2] or k.Expires
		local user = k[3] or k.User
		if key == text then
			if user and user ~= '' and user ~= '*' and user:lower() ~= player.Name:lower() then return false, 'Essa key pertence a outro jogador.' end
			local limit = parseDate(expires)
			if limit and os.time() > limit then return false, 'Key expirada em ' .. tostring(expires) .. '.' end
			return true, {Name = tostring(name), Key = key, Expires = limit and tostring(expires) or 'Vitalícia', User = user or '*'}
		end
	end
	return false, 'Key inválida.'
end

function Window:SetPremium(v, info)
	self.PremiumActive = v and true or false
	self.PremiumInfo = info
	for i, b in ipairs(self.Badges) do
		tween(b.Frame, .3, {BackgroundTransparency = self.PremiumActive and 1 or 0})
		tween(b.Label, .3, {TextColor3 = self.PremiumActive and T.Text or T.Black})
	end
	if self.PremiumActive then
		self:Notify({Title = 'Premium liberado', Content = 'Validade: ' .. (info and info.Expires or 'Vitalícia'), Icon = 'sparkles'})
		if self.KeyConfig then safe(self.KeyConfig.Callback, info) end
	end
	safe(self.OnPremium, self.PremiumActive, info)
end

function Window:BuildKeyModal()
	local kc = self.KeyConfig or {}
	local ov = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Black, BackgroundTransparency = 1, ZIndex = 30, Visible = false}, self.Win)
	round(ov, 16)
	new('TextButton', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = '', AutoButtonColor = false}, ov)
	local card = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = pos(340, 214), BackgroundColor3 = T.Panel, BorderSizePixel = 0}, ov)
	round(card, 14); stroke(card, .8)
	local sc = new('UIScale', {Scale = .9}, card)
	img(card, 'sparkles', 20, T.Text, {Position = pos(18, 18)})
	label(card, kc.Title or 'Premium', 15, T.Text, true, {Position = pos(46, 14), Size = UDim2.new(1, -64, 0, 26)})
	label(card, kc.Desc or 'Esta função é premium. Digite sua key para liberar.', 11, T.Muted, false, {Position = pos(18, 46), Size = UDim2.new(1, -36, 0, 30),
		TextWrapped = true, TextTruncate = E.TextTruncate.None, TextYAlignment = E.TextYAlignment.Top})
	local box = new('Frame', {Position = pos(18, 84), Size = UDim2.new(1, -36, 0, 36), BackgroundColor3 = T.Black, BackgroundTransparency = .3, BorderSizePixel = 0}, card)
	round(box, 9); local bs = stroke(box, .82)
	local tb = new('TextBox', {Position = pos(12, 0), Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1, Text = '', PlaceholderText = kc.Placeholder or 'Cole sua key aqui',
		PlaceholderColor3 = T.Muted, TextColor3 = T.Text, Font = T.Font, TextSize = 13, TextXAlignment = E.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, box)
	tb.Focused:Connect(function() tween(bs, .2, {Transparency = .35}) end)
	tb.FocusLost:Connect(function() tween(bs, .2, {Transparency = .82}) end)
	local status = label(card, '', 10, T.Muted, false, {Position = pos(18, 124), Size = UDim2.new(1, -36, 0, 18)})
	local closeB = new('TextButton', {Position = pos(18, 156), Size = pos(147, 40), BackgroundColor3 = T.Text, BackgroundTransparency = .93, Text = 'Close', TextColor3 = T.Text,
		Font = T.Bold, TextSize = 13, AutoButtonColor = false, ClipsDescendants = true}, card)
	round(closeB, 10); stroke(closeB, .85)
	local redeemB = new('TextButton', {Position = pos(175, 156), Size = pos(147, 40), BackgroundColor3 = T.Text, Text = 'Redeem', TextColor3 = T.Black,
		Font = T.Bold, TextSize = 13, AutoButtonColor = false, ClipsDescendants = true}, card)
	round(redeemB, 10)

	local function shake()
		task.spawn(function()
			for i, x in ipairs({10, -8, 6, -4, 0}) do tween(card, .05, {Position = UDim2.new(.5, x, .5, 0)}); task.wait(.05) end
		end)
	end
	closeB.Activated:Connect(function(input) ripple(closeB, input); self:CloseKeySystem() end)
	redeemB.Activated:Connect(function(input)
		ripple(redeemB, input)
		local ok, res = self:CheckKey(tb.Text)
		if ok then
			status.TextColor3 = T.Good; status.Text = 'Key aceita! Validade: ' .. res.Expires
			tween(bs, .2, {Color = T.Good, Transparency = .3})
			self:SaveKey(res.Key)
			self:SetPremium(true, res)
			task.delay(.8, function() self:CloseKeySystem() end)
		else
			status.TextColor3 = T.Bad; status.Text = res
			tween(bs, .2, {Color = T.Bad, Transparency = .3}); shake()
			task.delay(1.2, function() tween(bs, .3, {Color = T.Text, Transparency = .82}) end)
		end
	end)
	self.KeyModal = {Overlay = ov, Card = card, Scale = sc, Box = tb, Status = status}
end

function Window:OpenKeySystem()
	if not self.KeyConfig then self:Notify({Title = 'Premium', Content = 'Sistema de key não configurado.'}); return end
	if self.PremiumActive then return end
	if not self.KeyModal then self:BuildKeyModal() end
	local m = self.KeyModal
	if not self.Visible then self:SetVisible(true) end
	m.Status.Text = ''; m.Box.Text = ''
	m.Overlay.Visible = true; m.Overlay.BackgroundTransparency = 1
	tween(m.Overlay, .3, {BackgroundTransparency = .35})
	m.Scale.Scale = .85; tween(m.Scale, .45, {Scale = 1}, BACK)
end

function Window:CloseKeySystem()
	local m = self.KeyModal; if not m then return end
	tween(m.Overlay, .25, {BackgroundTransparency = 1}); tween(m.Scale, .25, {Scale = .9}, E.EasingStyle.Quint, E.EasingDirection.In)
	task.delay(.25, function() m.Overlay.Visible = false end)
end

function Window:Dialog(o)
	o = norm(o)
	if self.Dead then return end
	if not self.Visible then self:SetVisible(true) end
	local ov = new('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Black, BackgroundTransparency = 1, ZIndex = 35}, self.Win)
	round(ov, 16)
	new('TextButton', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = '', AutoButtonColor = false}, ov)
	local card = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = pos(o.Width or 340, 0), AutomaticSize = E.AutomaticSize.Y,
		BackgroundColor3 = T.Panel, BorderSizePixel = 0}, ov)
	round(card, 14); stroke(card, .8); pad(card, 18, 18, 16, 18); vlist(card, 10)
	local sc = new('UIScale', {Scale = .85}, card)

	local top = new('Frame', {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 1}, card)
	local tx = 0
	if o.Icon then img(top, o.Icon, 20, T.Text, {Position = pos(0, 3)}); tx = 30 end
	label(top, o.Title or 'Aviso', 15, T.Text, true, {Position = pos(tx, 0), Size = UDim2.new(1, -tx, 1, 0)})
	if o.Content or o.Desc then
		label(card, o.Content or o.Desc, 12, T.Muted, false, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = E.AutomaticSize.Y, TextWrapped = true,
			TextTruncate = E.TextTruncate.None, TextYAlignment = E.TextYAlignment.Top, LayoutOrder = 2})
	end

	local dialog = {Closed = false}
	function dialog:Close()
		if dialog.Closed then return end
		dialog.Closed = true
		tween(ov, .25, {BackgroundTransparency = 1}); tween(sc, .25, {Scale = .9}, E.EasingStyle.Quint, E.EasingDirection.In)
		tween(card, .2, {BackgroundTransparency = 1})
		task.delay(.26, function() ov:Destroy() end)
	end

	local buttons = type(o.Buttons) == 'table' and #o.Buttons > 0 and o.Buttons or {{Title = 'OK', Primary = true}}
	local count = #buttons
	local row = new('Frame', {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 3}, card)
	hlist(row, 10)
	for i, b in ipairs(buttons) do
		local primary = b.Primary or b.Variant == 'Primary'
		local btn = new('TextButton', {Size = UDim2.new(1 / count, -10 * (count - 1) / count, 1, 0), BackgroundColor3 = T.Text, BackgroundTransparency = primary and 0 or .93,
			Text = b.Title or 'OK', TextColor3 = primary and T.Black or T.Text, Font = T.Bold, TextSize = 13, AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true}, row)
		round(btn, 10)
		if not primary then stroke(btn, .85) end
		local bs = new('UIScale', {}, btn)
		btn.InputBegan:Connect(function(inp) if isClick(inp) then tween(bs, .12, {Scale = .95}) end end)
		btn.InputEnded:Connect(function() tween(bs, .25, {Scale = 1}) end)
		btn.Activated:Connect(function(input)
			if dialog.Closed then return end
			ripple(btn, input)
			dialog:Close()
			if b.Callback then task.spawn(safe, b.Callback) end
		end)
	end

	tween(ov, .3, {BackgroundTransparency = .35})
	tween(sc, .4, {Scale = 1})
	return dialog
end

function Window:SetVisible(v)
	if self.Dead then return end
	if self.InIntro then self.Visible = v; return end
	if self.Visible == v and self.Holder.Visible == v then return end
	self.Visible = v
	self.ToggleToken = (self.ToggleToken or 0) + 1
	local token = self.ToggleToken
	local P = self.Parts
	tween(P.Chevron, .3, {Rotation = v and -90 or 90})
	tween(P.PillStroke, .3, {Transparency = v and .55 or .78})
	if v then
		self.Holder.Visible = true
		self.Win.Position = UDim2.new(.5, 0, .5, 14)
		self.Zoom.Scale = .9
		tween(self.Win, .4, {Position = UDim2.fromScale(.5, .5)})
		tween(self.Zoom, .4, {Scale = 1})
		if self.Current then self.Current:Replay() end
	else
		if self.SettingsOpen then self:ToggleSettings(false) end
		if Lite then
			self.Holder.Visible = false
			self.Win.Position = UDim2.fromScale(.5, .5)
			self.Zoom.Scale = 1
			return
		end
		tween(self.Win, .22, {Position = UDim2.new(.5, 0, .5, 10)}, E.EasingStyle.Quad, E.EasingDirection.In)
		tween(self.Zoom, .22, {Scale = .88}, E.EasingStyle.Quad, E.EasingDirection.In)
		task.delay(.23, function()
			if self.ToggleToken == token and not self.Dead then
				self.Holder.Visible = false
				self.Win.Position = UDim2.fromScale(.5, .5)
			end
		end)
	end
end

function Window:Destroy(animated)
	if self.Dead then return end
	local function kill()
		self.Dead = true
		for i, c in ipairs(self.Conns) do c:Disconnect() end; table.clear(self.Conns)
		self.Gui:Destroy()
	end
	if animated then
		self.Visible = false
		tween(self.Zoom, .3, {Scale = .8}, E.EasingStyle.Quint, E.EasingDirection.In)
		tween(self.Parts.Pill, .3, {BackgroundTransparency = 1})
		task.delay(.32, kill)
	else kill() end
end

local builtin = {
	UserId = function() return 'USER ID', tostring(player.UserId) end,
	Name = function() return 'USUÁRIO', '@' .. player.Name end,
	DisplayName = function() return 'NOME', player.DisplayName end,
	AccountAge = function() return 'IDADE DA CONTA', player.AccountAge .. ' dias' end,
	Membership = function() return 'ASSINATURA', player.MembershipType == E.MembershipType.Premium and 'Roblox Premium' or 'Padrão' end,
	Key = function(w) return 'KEY', function() return w.PremiumActive and ('Ativa / ' .. (w.PremiumInfo and w.PremiumInfo.Expires or 'Vitalícia')) or 'Sem key' end end,
	Game = function() return 'JOGO', '...' end,
	Server = function() return 'SERVIDOR', game.JobId ~= '' and game.JobId:sub(1, 8) or 'Studio' end,
	FPS = function(w) return 'FPS', function() return tostring(math.floor(w.FPS + .5)) end end,
	Ping = function() return 'PING', function() local ok, p = pcall(function() return player:GetNetworkPing() end); return (ok and math.floor(p * 1000) or 0) .. ' ms' end end,
	Memory = function() return 'MEMÓRIA', function() local ok, m = pcall(function() return StatsService:GetTotalMemoryUsageMb() end); return (ok and math.floor(m) or 0) .. ' MB' end end,
	Players = function() return 'JOGADORES', function() return #Players:GetPlayers() .. ' / ' .. Players.MaxPlayers end end,
	Time = function() return 'HORA', function() return os.date('%H:%M:%S') end end,
}

function Window:Dashboard(o)
	o = o or {}
	local tab = self:Tab({Title = o.Title or 'Dashboard', Icon = o.Icon or 'dashboard', Order = o.Order or 0, Visible = o.Visible})
	local m = o.Mascot or {}
	local mascotOn = m.Enabled ~= false
	local animated = m.Animated ~= false

	local pc = tab:MakeCard(130)
	local ringStroke = new('Frame', {AnchorPoint = Vector2.new(.5, .5), Position = pos(66, 65), Size = pos(104, 104), BackgroundColor3 = T.Text, BackgroundTransparency = .9, BorderSizePixel = 0}, pc)
	circle(ringStroke)
	local glow = new('CanvasGroup', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = pos(100, 100), BackgroundColor3 = T.Black, BackgroundTransparency = .2, BorderSizePixel = 0}, ringStroke)
	circle(glow)
	local mi = new('ImageLabel', {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = E.ScaleType.Crop}, glow)
	local info = new('Frame', {Position = pos(mascotOn and 132 or 16, 0), Size = UDim2.new(1, mascotOn and -144 or -28, 1, 0), BackgroundTransparency = 1}, pc)
	local greet = label(info, o.Greeting or 'Bem-vindo de volta,', 11, T.Muted, false, {Position = pos(0, 20), Size = UDim2.new(1, 0, 0, 16)})
	label(info, player.DisplayName, 20, T.Text, true, {Position = pos(0, 37), Size = UDim2.new(1, 0, 0, 26)})
	label(info, '@' .. player.Name, 11, T.Muted, false, {Position = pos(0, 63), Size = UDim2.new(1, 0, 0, 16)})
	local chips = new('Frame', {Position = pos(0, 88), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, info)
	hlist(chips, 6)
	local function chip(text, filled, order)
		local ch = new('Frame', {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, BackgroundColor3 = T.Text, BackgroundTransparency = filled and 0 or .93, LayoutOrder = order}, chips)
		round(ch, 11); stroke(ch, .85); pad(ch, 9, 9, 0, 0)
		local l = label(ch, text, 9, filled and T.Black or T.Text, true, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = E.AutomaticSize.X, TextTruncate = E.TextTruncate.None})
		return ch, l
	end
	for i, b in ipairs(o.Badges or {'ONLINE'}) do chip(b, i == 1, i) end
	local proChip, proLabel = chip('PREMIUM', false, 99); proChip.Visible = self.PremiumActive

	local sprite, lastFrame = nil, -1
	function tab:SetMascot(src)
		sprite = nil; mi.ImageRectSize = Vector2.zero; mi.ImageRectOffset = Vector2.zero
		if src == 'Avatar' or src == 'AvatarBust' or src == 'AvatarHeadShot' then
			mi.Image = 'rbxthumb://type=' .. src .. '&id=' .. player.UserId .. '&w=420&h=420'
		elseif type(src) == 'table' then
			sprite = src; mi.Image = src.Image; mi.ImageRectSize = src.FrameSize or Vector2.new(192, 214)
		else mi.Image = iconId(src) end
		mi.ImageTransparency = 1; tween(mi, .4, {ImageTransparency = 0})
	end
	function tab:SetMascotVisible(v)
		mascotOn = v
		tween(glow, .3, {GroupTransparency = v and 0 or 1}); tween(ringStroke, .3, {BackgroundTransparency = v and .9 or 1})
		tween(info, .45, {Position = pos(v and 132 or 16, 0), Size = UDim2.new(1, v and -144 or -28, 1, 0)})
	end
	function tab:SetMascotAnimated(v) animated = v; if not v then ringStroke.Position = pos(66, 65); mi.Rotation = 0 end end
	function tab:SetGreeting(s) greet.Text = s end
	tab:SetMascot(m.Sprite or m.Image or m.Type or 'AvatarBust')
	if not mascotOn then glow.GroupTransparency = 1; ringStroke.BackgroundTransparency = 1 end

	table.insert(self.Slow, function() proChip.Visible = self.PremiumActive end)
	table.insert(self.Tickers, function(dt, t)
		if not (self.Visible and tab.Page.Visible and mascotOn) then return end
		if animated and not Lite then ringStroke.Position = pos(66, 65 + math.sin(t * 2.4) * 3) end
		if sprite then
			local cols = sprite.Columns or 4; local fs = sprite.FrameSize or Vector2.new(192, 214)
			local f = animated and math.floor(t * (sprite.FPS or 7)) % (sprite.Frames or 12) or 0
			if f ~= lastFrame then lastFrame = f; mi.ImageRectOffset = Vector2.new(f % cols * fs.X, math.floor(f / cols) * fs.Y) end
		end
	end)

	tab.Fields = {}
	local grid, count = nil, 0
	local function addTile(name)
		if not grid then
			grid = tab:MakeCard(0, true); pad(grid, 10)
			new('UIGridLayout', {CellSize = UDim2.new(.5, -4, 0, 44), CellPadding = UDim2.fromOffset(8, 8), SortOrder = E.SortOrder.LayoutOrder}, grid)
		end
		count += 1
		local tile = new('Frame', {BackgroundColor3 = T.Text, BackgroundTransparency = .96, BorderSizePixel = 0, LayoutOrder = count}, grid); round(tile, 8)
		label(tile, name, 9, T.Muted, true, {Position = pos(10, 6), Size = UDim2.new(1, -20, 0, 12)})
		local f = {Label = label(tile, '', 13, T.Text, true, {Position = pos(10, 20), Size = UDim2.new(1, -20, 0, 18)}), Tile = tile}
		tab.Fields[name] = f
		return f
	end
	function tab:SetField(name, value)
		local f = tab.Fields[name] or addTile(name)
		if type(value) == 'function' then f.Fn = value; local ok, v = pcall(value); f.Label.Text = ok and tostring(v) or '...'
		else f.Fn = nil; f.Label.Text = tostring(value) end
	end
	function tab:SetFieldVisible(name, v) local f = tab.Fields[name]; if f then f.Tile.Visible = v and true or false end end
	for i, fd in ipairs(o.Fields or {'UserId', 'AccountAge', 'Membership', 'Key', 'Game', 'FPS', 'Ping', 'Memory'}) do
		if type(fd) == 'table' then tab:SetField(fd.Title or fd[1], fd.Value or fd[2] or '')
		elseif builtin[fd] then
			local n, v = builtin[fd](self); tab:SetField(n, v)
			if fd == 'Game' then
				task.spawn(function()
					local ok, inf = pcall(function() return Market:GetProductInfo(game.PlaceId) end)
					tab:SetField(n, ok and inf and inf.Name or 'Desconhecido')
				end)
			end
		end
	end
	table.insert(self.Slow, function()
		if not tab.Page.Visible then return end
		for k, f in pairs(tab.Fields) do if f.Fn then local ok, v = pcall(f.Fn); if ok then f.Label.Text = tostring(v) end end end
	end)

	if tab.TabButton.Visible then self:SelectTab(tab) end
	return tab
end

return NzxLib
