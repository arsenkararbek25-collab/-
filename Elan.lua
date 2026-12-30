-- saturation + key overlay + mouse + autobhop + autostrafe | xeno
local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")

local genv = (getgenv and getgenv()) or _G
if genv.__satkb then pcall(genv.__satkb) end

local CFG = {
    satMin     = -1,
    satMax     = 3,
    satDefault = 0,
    menuKey    = Enum.KeyCode.RightShift,
    idle       = Color3.fromRGB(255, 255, 255), -- контур + текст
    fill       = Color3.fromRGB(150, 150, 150), -- заливка нажатой
    fillAlpha  = 0.35,
    textDown   = Color3.fromRGB(255, 255, 255),
    -- геометрия (px)
    keyH = 30, keyW = 42, firstW = 46, gap = 3, rowGap = 2,
    skew = 9,  line = 2,
    -- мышь (по референсу)
    mouseH      = 126,                          -- высота мыши, ширина считается сама
    mouseGap    = 12,                           -- отступ от клавиш
    mouseLine   = Color3.fromRGB(255, 255, 255),-- контур (как у клавиш)
    mouseWheel  = Color3.fromRGB(255, 255, 255),-- колесо в покое
    mouseWheelA = 0.55,                         -- прозрачность колеса в покое
    mouseHit    = Color3.fromRGB(150, 150, 150),-- серая заливка нажатия
    mouseHitA   = 0.35,
}

local conns = {}
local function bind(sig, fn) local c = sig:Connect(fn); conns[#conns + 1] = c; return c end

local function getParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2 = pcall(function() return game:GetService("CoreGui").Name end)
    if ok2 then return game:GetService("CoreGui") end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- ================= saturation =================
local DEBUG = true -- warn() в консоль когда эффект убили/сбросили

local function rname()
    local t = {}
    for i = 1, math.random(8, 14) do t[i] = string.char(math.random(97, 122)) end
    return table.concat(t)
end

local satValue = CFG.satDefault
local alive = true
local eff
local sigConns = {}

local function dropSignals()
    for _, c in ipairs(sigConns) do pcall(function() c:Disconnect() end) end
    sigConns = {}
end

local make
local function respawn(why)
    if not alive then return end
    if DEBUG then warn("[sat] " .. why) end
    task.delay(0.25, function()
        if alive and (not eff or eff.Parent ~= workspace.CurrentCamera) then make() end
    end)
end

make = function()
    local cam = workspace.CurrentCamera
    if not cam then return end
    if eff then
        local old = eff; eff = nil
        dropSignals()
        pcall(function() old:Destroy() end)
    end
    eff = Instance.new("ColorCorrectionEffect")
    eff.Name = rname()
    eff.Saturation = satValue
    eff.Parent = cam

    sigConns[#sigConns + 1] = eff.AncestryChanged:Connect(function(_, p)
        if p ~= workspace.CurrentCamera then respawn("removed / reparented") end
    end)
    sigConns[#sigConns + 1] = eff:GetPropertyChangedSignal("Saturation"):Connect(function()
        if eff and eff.Saturation ~= satValue then
            if DEBUG then warn("[sat] value reset by game") end
            eff.Saturation = satValue
        end
    end)
    sigConns[#sigConns + 1] = eff:GetPropertyChangedSignal("Enabled"):Connect(function()
        if eff and not eff.Enabled then
            if DEBUG then warn("[sat] disabled by game") end
            eff.Enabled = true
        end
    end)
end

make()
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    if DEBUG then warn("[sat] camera changed") end
    make()
end)

-- ================= gui =================
local gui = Instance.new("ScreenGui")
gui.Name = rname()
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = getParent()

local function drag(frame, canDrag)
    local dragging, start, origin
    bind(frame.InputBegan, function(i)
        if canDrag and not canDrag() then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, frame.Position
        end
    end)
    bind(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            frame.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
    bind(UIS.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ---------- menu (slider) ----------
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(230, 74)
menu.Position = UDim2.fromOffset(20, 60)
menu.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
menu.BackgroundTransparency = 0.15
menu.BorderSizePixel = 0
menu.Active = true
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(12, 8)
title.Size = UDim2.new(1, -24, 0, 20)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Parent = menu

local hit = Instance.new("Frame")
hit.BackgroundTransparency = 1
hit.Position = UDim2.fromOffset(12, 38)
hit.Size = UDim2.new(1, -24, 0, 24)
hit.Parent = menu

local track = Instance.new("Frame")
track.AnchorPoint = Vector2.new(0, 0.5)
track.Position = UDim2.fromScale(0, 0.5)
track.Size = UDim2.new(1, 0, 0, 6)
track.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
track.BorderSizePixel = 0
track.Parent = hit
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
fill.BorderSizePixel = 0
fill.Parent = track
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Size = UDim2.fromOffset(14, 14)
knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
knob.BorderSizePixel = 0
knob.Parent = track
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local function setSat(v)
    v = math.clamp(math.floor(v * 100 + 0.5) / 100, CFG.satMin, CFG.satMax)
    satValue = v
    if eff then eff.Saturation = v end
    local a = (v - CFG.satMin) / (CFG.satMax - CFG.satMin)
    fill.Size = UDim2.fromScale(a, 1)
    knob.Position = UDim2.fromScale(a, 0.5)
    title.Text = ("Saturation: %.2f  (max %d)"):format(v, CFG.satMax)
end
setSat(CFG.satDefault)

local sliding = false
local function fromX(x)
    local a = math.clamp((x - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)
    setSat(CFG.satMin + a * (CFG.satMax - CFG.satMin))
end
bind(hit.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        sliding = true; fromX(i.Position.X)
    end
end)
bind(UIS.InputChanged, function(i)
    if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        fromX(i.Position.X)
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)
drag(menu, function() return not sliding end)

-- ---------- keyboard overlay (skewed, outline only) ----------
local K = Enum.KeyCode
local H, S, TH = CFG.keyH, CFG.skew, CFG.line
local LAYOUT = {
    { x = 0,  keys = { {"TAB",   {K.Tab},                         CFG.firstW}, {"Q", {K.Q}, CFG.keyW}, {"W", {K.W}, CFG.keyW}, {"E", {K.E}, CFG.keyW}, {"R", {K.R}, CFG.keyW} } },
    { x = 0,  keys = { {"SHIFT", {K.LeftShift, K.RightShift},     CFG.firstW}, {"A", {K.A}, CFG.keyW}, {"S", {K.S}, CFG.keyW}, {"D", {K.D}, CFG.keyW}, {"F", {K.F}, CFG.keyW} } },
    { x = 0,  keys = { {"CTRL",  {K.LeftControl, K.RightControl}, CFG.firstW}, {"Z", {K.Z}, CFG.keyW}, {"X", {K.X}, CFG.keyW}, {"C", {K.C}, CFG.keyW} } },
    { x = 46, keys = { {"",      {K.Space},                       134} } },
}

-- размеры мыши нужны заранее для ширины оверлея (референс 342 px по высоте)
local MH     = CFG.mouseH
local sc     = MH / 342
local mHalf  = math.ceil(104 * sc + TH)
local MWpx   = mHalf * 2
local mouseX = CFG.firstW + 4 * (CFG.keyW + CFG.gap) + S + CFG.mouseGap

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromOffset(mouseX + MWpx, 4 * (H + CFG.rowGap))
overlay.Position = UDim2.new(0, 5, 0.6, 0)
overlay.BackgroundTransparency = 1
overlay.Active = true
overlay.Parent = gui

local fontFace
pcall(function()
    fontFace = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
end)

local function seg(parent, cx, cy, w, h, rot, color, z)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromOffset(cx, cy)
    f.Size = UDim2.fromOffset(w, h)
    f.Rotation = rot
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.ZIndex = z or 1
    f.Parent = parent
    return f
end

local function makeKey(parent, x, y, W, label)
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.Position = UDim2.fromOffset(x, y)
    holder.Size = UDim2.fromOffset(W + S, H)
    holder.Parent = parent

    -- заливка (нажато): полоски по 2px со сдвигом по скосу
    local strips = {}
    for yy = 0, H - 2, 2 do
        local xo = S * (1 - (yy + 1) / H)
        local f = Instance.new("Frame")
        f.Position = UDim2.fromOffset(xo, yy)
        f.Size = UDim2.fromOffset(W, 2)
        f.BackgroundColor3 = CFG.fill
        f.BackgroundTransparency = CFG.fillAlpha
        f.BorderSizePixel = 0
        f.Visible = false
        f.ZIndex = 1
        f.Parent = holder
        strips[#strips + 1] = f
    end

    -- контур
    local sideLen = math.sqrt(H * H + S * S)
    local ang = math.deg(math.atan(S / H))
    seg(holder, S + W / 2, TH / 2,     W, TH, 0, CFG.idle, 3)           -- top
    seg(holder, W / 2,     H - TH / 2, W, TH, 0, CFG.idle, 3)           -- bottom
    seg(holder, S / 2,     H / 2,      TH, sideLen, ang, CFG.idle, 3)   -- left
    seg(holder, W + S / 2, H / 2,      TH, sideLen, ang, CFG.idle, 3)   -- right

    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Position = UDim2.fromOffset(S / 2, 0)
    t.Size = UDim2.fromOffset(W, H)
    if fontFace then t.FontFace = fontFace else t.Font = Enum.Font.SourceSansItalic end
    t.TextSize = (#label > 2) and 13 or 17
    t.Text = label
    t.TextColor3 = CFG.idle
    t.ZIndex = 4
    t.Parent = holder

    return { strips = strips, text = t }
end

local keyMap = {}
for r, row in ipairs(LAYOUT) do
    local x = row.x
    for _, k in ipairs(row.keys) do
        local obj = makeKey(overlay, x, (r - 1) * (H + CFG.rowGap), k[3], k[1])
        for _, kc in ipairs(k[2]) do keyMap[kc] = obj end
        x = x + k[3] + CFG.gap
    end
end

local function paint(o, down)
    for _, s in ipairs(o.strips) do s.Visible = down end
    o.text.TextColor3 = down and CFG.textDown or CFG.idle
end

bind(UIS.InputBegan, function(i, gpe)
    if i.UserInputType == Enum.UserInputType.Keyboard then
        local o = keyMap[i.KeyCode]
        if o then paint(o, true) end
        if not gpe and i.KeyCode == CFG.menuKey then menu.Visible = not menu.Visible end
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.Keyboard then
        local o = keyMap[i.KeyCode]
        if o then paint(o, false) end
    end
end)
bind(UIS.WindowFocusReleased, function()
    for _, o in pairs(keyMap) do paint(o, false) end
end)

-- ---------- mouse (силуэт 1:1 с референсом, корпус прозрачный) ----------
-- все размеры ниже в "единицах референса" (342 по высоте), sc переводит в px
do
    local mouse = Instance.new("Frame")
    mouse.BackgroundTransparency = 1
    mouse.Position = UDim2.fromOffset(mouseX, 0)
    mouse.Size = UDim2.fromOffset(MWpx, MH + TH)
    mouse.Parent = overlay

    local cx, oy = mHalf, TH / 2

    -- полуширина корпуса на высоте y (единицы референса)
    local MID = { {65, 99.5}, {100, 99}, {135, 96}, {165, 95.5}, {190, 98}, {215, 101.5}, {250, 103.5} }
    local function hwAt(y)
        if y <= 65 then
            local u = (65 - y) / 65
            return 99.5 * math.max(0, 1 - u ^ 2.4) ^ (1 / 2.4)
        elseif y >= 250 then
            local u = (y - 250) / 92
            return 103.5 * math.max(0, 1 - u ^ 2.3) ^ (1 / 2.3)
        end
        for i = 1, #MID - 1 do
            local a, b = MID[i], MID[i + 1]
            if y <= b[1] then
                return a[2] + (b[2] - a[2]) * (y - a[1]) / (b[1] - a[1])
            end
        end
        return 103.5
    end

    local function P(x, y) return cx + x * sc, oy + y * sc end

    local function line(x1, y1, x2, y2, col, th, z)
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy)
        if len < 0.01 then return end
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
        f.Size = UDim2.fromOffset(len + th * 0.6, th)
        f.Rotation = math.deg(math.atan2(dy, dx))
        f.BackgroundColor3 = col
        f.BorderSizePixel = 0
        f.ZIndex = z
        f.Parent = mouse
        return f
    end

    local function strip(x, y, w, col, z, vis, a)
        local f = Instance.new("Frame")
        f.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y))
        f.Size = UDim2.fromOffset(math.max(1, math.floor(w + 0.5)), 1)
        f.BackgroundColor3 = col
        f.BackgroundTransparency = a or 0
        f.BorderSizePixel = 0
        f.ZIndex = z
        f.Visible = vis
        f.Parent = mouse
        return f
    end

    -- 1) контур: правая половина по точкам, левая зеркалом
    local pts, N = {}, 16
    for i = 0, N do -- верхняя дуга
        local th = (math.pi / 2) * (1 - i / N)
        pts[#pts + 1] = { 99.5 * math.cos(th) ^ (2 / 2.4), 65 * (1 - math.sin(th) ^ (2 / 2.4)) }
    end
    for i = 2, #MID - 1 do pts[#pts + 1] = { MID[i][2], MID[i][1] } end
    for i = 0, N do -- нижняя дуга
        local th = (math.pi / 2) * (i / N)
        pts[#pts + 1] = { 103.5 * math.cos(th) ^ (2 / 2.3), 250 + 92 * math.sin(th) ^ (2 / 2.3) }
    end
    for i = 1, #pts - 1 do
        local ax, ay = P(pts[i][1], pts[i][2])
        local bx, by = P(pts[i + 1][1], pts[i + 1][2])
        line(ax, ay, bx, by, CFG.mouseLine, TH, 5)
        local cx1, cy1 = P(-pts[i][1], pts[i][2])
        local cx2, cy2 = P(-pts[i + 1][1], pts[i + 1][2])
        line(cx1, cy1, cx2, cy2, CFG.mouseLine, TH, 5)
    end

    -- 2) разрез кнопок (изгиб-"улыбка") и перегородка ЛКМ/ПКМ
    local YC0, YC1 = 137, 164            -- y изгиба у края / в центре
    local dE = hwAt(YC0)
    local prevX, prevY
    for s = -24, 24 do
        local d = (s / 24) * dE
        local y = YC1 - (YC1 - YC0) * (math.abs(d) / dE) ^ 3
        local x, yy = P(d, y)
        if prevX then line(prevX, prevY, x, yy, CFG.mouseLine, TH, 5) end
        prevX, prevY = x, yy
    end
    local divider = Instance.new("Frame")
    divider.Position = UDim2.fromOffset(cx - TH / 2, oy)
    divider.Size = UDim2.fromOffset(TH, YC1 * sc)
    divider.BackgroundColor3 = CFG.mouseLine
    divider.BorderSizePixel = 0
    divider.ZIndex = 5
    divider.Parent = mouse

    -- 3) заливка кнопок при нажатии (повторяет форму: сверху по корпус, снизу по изгиб)
    local lmb, rmb = {}, {}
    local gp = TH / 2
    for py = 0, math.floor(YC1 * sc) do
        local yu = (py + 0.5) / sc
        if yu < YC1 then
            local span = hwAt(yu)
            if yu > YC0 then
                span = math.min(span, dE * ((YC1 - yu) / (YC1 - YC0)) ^ (1 / 3))
            end
            span = span * sc
            local ww = span - gp
            if ww > 0.5 then
                lmb[#lmb + 1] = strip(cx - span, oy + py, ww, CFG.mouseHit, 2, false, CFG.mouseHitA)
                rmb[#rmb + 1] = strip(cx + gp,   oy + py, ww, CFG.mouseHit, 2, false, CFG.mouseHitA)
            end
        end
    end

    -- 4) колесо: капсула с контуром (x 748..788, y 377..462 в референсе)
    local ww, wh = 40 * sc, 85 * sc
    local outer = Instance.new("Frame")
    outer.Position = UDim2.fromOffset(math.floor(cx - ww / 2 + 0.5), math.floor(oy + 44 * sc + 0.5))
    outer.Size = UDim2.fromOffset(math.floor(ww + 0.5), math.floor(wh + 0.5))
    outer.BackgroundTransparency = 1
    outer.BorderSizePixel = 0
    outer.ZIndex = 6
    outer.Parent = mouse
    Instance.new("UICorner", outer).CornerRadius = UDim.new(1, 0)
    local ost = Instance.new("UIStroke")
    ost.Thickness = TH
    ost.Color = CFG.mouseLine
    ost.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ost.Parent = outer

    local wheel = Instance.new("Frame")
    wheel.Position = UDim2.fromOffset(TH, TH)
    wheel.Size = UDim2.new(1, -TH * 2, 1, -TH * 2)
    wheel.BackgroundColor3 = CFG.mouseWheel
    wheel.BackgroundTransparency = CFG.mouseWheelA
    wheel.BorderSizePixel = 0
    wheel.ZIndex = 7
    wheel.Parent = outer
    Instance.new("UICorner", wheel).CornerRadius = UDim.new(1, 0)

    -- 5) ввод
    local function setVis(list, v) for _, f in ipairs(list) do f.Visible = v end end
    local function wheelPaint(on)
        wheel.BackgroundColor3 = on and CFG.mouseHit or CFG.mouseWheel
        wheel.BackgroundTransparency = on and CFG.mouseHitA or CFG.mouseWheelA
    end

    local mmbHeld, scrollTok = false, 0
    local MB = Enum.UserInputType

    bind(UIS.InputBegan, function(i)
        local t = i.UserInputType
        if t == MB.MouseButton1 then setVis(lmb, true)
        elseif t == MB.MouseButton2 then setVis(rmb, true)
        elseif t == MB.MouseButton3 then mmbHeld = true; wheelPaint(true) end
    end)
    bind(UIS.InputEnded, function(i)
        local t = i.UserInputType
        if t == MB.MouseButton1 then setVis(lmb, false)
        elseif t == MB.MouseButton2 then setVis(rmb, false)
        elseif t == MB.MouseButton3 then mmbHeld = false; wheelPaint(false) end
    end)
    bind(UIS.InputChanged, function(i)
        if i.UserInputType == MB.MouseWheel then
            scrollTok += 1
            local my = scrollTok
            wheelPaint(true)
            task.delay(0.12, function()
                if my == scrollTok and not mmbHeld then wheelPaint(false) end
            end)
        end
    end)
    bind(UIS.WindowFocusReleased, function()
        setVis(lmb, false); setVis(rmb, false)
        mmbHeld = false; wheelPaint(false)
    end)
end

-- ---------- autobhop ----------
local RunService = game:GetService("RunService")
local bhopOn = true

menu.Size = UDim2.fromOffset(230, 114)

local btn = Instance.new("TextButton")
btn.Position = UDim2.fromOffset(12, 76)
btn.Size = UDim2.new(1, -24, 0, 26)
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Font = Enum.Font.GothamBold
btn.TextSize = 13
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Parent = menu
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

local function refreshBtn()
    btn.Text = "Autobhop: " .. (bhopOn and "ON" or "OFF")
    btn.BackgroundColor3 = bhopOn and Color3.fromRGB(40, 120, 60) or Color3.fromRGB(45, 45, 45)
end
refreshBtn()
bind(btn.MouseButton1Click, function() bhopOn = not bhopOn; refreshBtn() end)

bind(RunService.Heartbeat, function()
    if not bhopOn or not UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:GetFocusedTextBox() then return end
    local char = Players.LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and hum.FloorMaterial ~= Enum.Material.Air then
        hum.Jump = true
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ---------- autostrafe ----------
local strafeOn = true
menu.Size = UDim2.fromOffset(230, 144)

local btn2 = Instance.new("TextButton")
btn2.Position = UDim2.fromOffset(12, 108)
btn2.Size = UDim2.new(1, -24, 0, 26)
btn2.BorderSizePixel = 0
btn2.AutoButtonColor = false
btn2.Font = Enum.Font.GothamBold
btn2.TextSize = 13
btn2.TextColor3 = Color3.fromRGB(255, 255, 255)
btn2.Parent = menu
Instance.new("UICorner", btn2).CornerRadius = UDim.new(0, 6)

local function refreshBtn2()
    btn2.Text = "Autostrafe: " .. (strafeOn and "ON" or "OFF")
    btn2.BackgroundColor3 = strafeOn and Color3.fromRGB(40, 120, 60) or Color3.fromRGB(45, 45, 45)
end
refreshBtn2()
bind(btn2.MouseButton1Click, function() strafeOn = not strafeOn; refreshBtn2() end)

local function flatLook()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local l = cam.CFrame.LookVector
    return Vector3.new(l.X, 0, l.Z)
end

local lastLook = flatLook()
local stName = rname()
RunService:BindToRenderStep(stName, Enum.RenderPriority.Last.Value, function()
    local cur = flatLook()
    if not cur or cur.Magnitude < 1e-3 then return end
    cur = cur.Unit
    local prev = lastLook
    lastLook = cur
    if not strafeOn or not prev then return end
    if not UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:GetFocusedTextBox() then return end

    local char = Players.LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum.FloorMaterial ~= Enum.Material.Air then return end

    -- >0 = камера повернулась влево, <0 = вправо
    local delta = math.atan2(prev:Cross(cur).Y, prev:Dot(cur))
    if math.abs(delta) < 0.0008 then return end

    local fwd = UIS:IsKeyDown(Enum.KeyCode.S) and 1 or (UIS:IsKeyDown(Enum.KeyCode.W) and -1 or 0)
    hum:Move(Vector3.new(delta > 0 and -1 or 1, 0, fwd), true) -- relative to camera
end)
conns[#conns + 1] = { Disconnect = function() RunService:UnbindFromRenderStep(stName) end }

drag(overlay, function() return menu.Visible end)

genv.__satkb = function()
    alive = false
    dropSignals()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    pcall(function() if eff then eff:Destroy() end end)
    genv.__satkb = nil
end
