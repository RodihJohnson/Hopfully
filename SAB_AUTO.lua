--[[ 
    SAB: V51 AUTO-RE-EXECUTE
    - Values: 100% Original V34 Logic
    - Feature: Auto-loads itself after every hop
    - Fix: Shuffle Hopper prevents same-server loops
]]

local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

-- 1. SETTINGS LOAD/SAVE (Remembers your Target and Toggle)
local FileName = "SAB_V51_AFK.json"
local function Save(data) writefile(FileName, HttpService:JSONEncode(data)) end
local function Load()
    if isfile(FileName) then 
        local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(FileName)) end)
        if success then return decoded end
    end
    return {AutoHop = false, Target = "100m/s"}
end

local MySettings = Load()

-- 2. YOUR UNIT DATABASE (UNCHANGED)
local UnitNames = {
    "Noobini Pizzanini", "Lirili Larila", "Tim Cheese", "FluriFlura", "Talpa Di Fero", "Svinina Bombardino", "Raccooni Jandelini", "Pipi Kiwi", "Pipi Corni",
    "Trippi Troppi", "Tung Tung Tung Sahur", "Gangster Footera", "Bandito Bobritto", "Boneca Ambalabu", "Cacto Hipopotamo", "Ta Ta Ta Ta Sahur", "Tric Trac Baraboom", "Pipi Avocado",
    "Cappuccino Assassino", "Brr Brr Patapim", "Trulimero Trulicina", "Bambini Crostini", "Bananita Dolphinita", "Perochello Lemonchello", "Brri Brri Bicus Dicus Bombicus", "Avocadini Guffo", "Ti Ti Ti Sahur", "Salamino Penguino", "Penguino Cocosino",
    "Burbaloni Loliloli", "Chimpazini Bananini", "Ballerina Cappuccina", "Chef Crabracadabra", "Lionel Cactuseli", "Glorbo Fruttodrillo", "Blueberrini Octopusini", "Strawberelli Flamingelli", "Pandaccini Bananini",
    "Frigo Camelo", "Orangutini Ananassini", "Rhino Toasterino", "Bombardiro Crocodilo", "Bombombini Gusini", "Cavallo Virtuso", "Gorillo Watermelondrillo", "Spioniro Golubiro", "Zibra Zubra Zibralini", "Tigrilini Watermelini",
    "Coco Elefanto", "Girafa Celestre", "Gattatino Nyanino", "Matteo", "Tralalero Tralala", "Espresso Signora", "Odin Din Din Dun", "Statutino Libertino", "Trenostruzzo Turbo 3000", "Ballerino Lololo", "Trigoligre Frutonni", "Orcalero Orcala", "Los Crocodillitos", "Piccione Macchina",
    "La Vacca Staturno Saturnita", "Chimpanzini Spiderini", "Los Tralaleritos", "Las Tralaleritas", "Graipuss Medussi", "La Grande Combinasion", "Nuclearo Dinossauro", "Garama and Madundung", "Tortuginni Dragonfruitini", "Pot Hotspot", "Las Vaquitas Saturnitas", "Chicleteira Bicicleteira", "Karkerkar Kurkur", "Los Hotspotsitos", "Esok Sekolah", "Los Matteos", "Dul Dul Dul", "Blackhole Goat", "Nooo My Hotspot", "Sammyini Spyderini", "La Supreme Combinasion", "Ketupat Kepat",
    "Strawberry Elephant", "Meowl", "Skibidi Toilet"
}

-- 3. YOUR MATH ENGINE (UNCHANGED)
local function clean(t) return t:gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s+", "") end
local function formatVal(n)
    if n >= 10^9 then return string.format("%.1fb/s", n/10^9) end
    if n >= 10^6 then return string.format("%.1fm/s", n/10^6) end
    if n >= 10^3 then return string.format("%.1fk/s", n/10^3) end
    return tostring(n).."/s"
end
local function parse(t)
    local c = clean(t):lower():gsub(",", ""):gsub(" ", "")
    local n = tonumber(c:match("[%d%.]+"))
    if not n then return 0 end
    if c:find("b") then return n * 10^9 end
    if c:find("m") then return n * 10^6 end
    if c:find("k") then return n * 10^3 end
    return n
end

-- 4. UI SETUP
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
local Main = Instance.new("Frame", ScreenGui)
Main.Size, Main.Position = UDim2.new(0, 240, 0, 310), UDim2.new(0.5, -120, 0.2, 0)
Main.BackgroundColor3, Main.Active, Main.Draggable = Color3.fromRGB(15, 15, 15), true, true
Instance.new("UICorner", Main)

local ToggleBtn = Instance.new("TextButton", Main)
ToggleBtn.Position, ToggleBtn.Size = UDim2.new(0, 5, 0, 5), UDim2.new(1, -10, 0, 40)
ToggleBtn.BackgroundColor3 = MySettings.AutoHop and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
ToggleBtn.Text = "AUTO-HOP: " .. (MySettings.AutoHop and "ON" or "OFF")
ToggleBtn.TextColor3, ToggleBtn.Font = Color3.new(1,1,1), Enum.Font.GothamBold
Instance.new("UICorner", ToggleBtn)

local Input = Instance.new("TextBox", Main)
Input.Position, Input.Size = UDim2.new(0, 5, 0, 50), UDim2.new(1, -10, 0, 30)
Input.BackgroundColor3, Input.Text = Color3.fromRGB(25, 25, 25), MySettings.Target
Input.TextColor3 = Color3.fromRGB(0, 255, 150)
Instance.new("UICorner", Input)

local ListBox = Instance.new("TextLabel", Main)
ListBox.Position, ListBox.Size = UDim2.new(0, 5, 0, 85), UDim2.new(1, -10, 0, 220)
ListBox.BackgroundColor3, ListBox.TextColor3 = Color3.fromRGB(5, 5, 5), Color3.new(1,1,1)
ListBox.Text, ListBox.TextSize, ListBox.TextYAlignment = "AFK ACTIVE...", 12, Enum.TextYAlignment.Top
Instance.new("UICorner", ListBox)

-- 5. TOGGLE & INPUT LOGIC
ToggleBtn.MouseButton1Click:Connect(function()
    MySettings.AutoHop = not MySettings.AutoHop
    ToggleBtn.Text = "AUTO-HOP: " .. (MySettings.AutoHop and "ON" or "OFF")
    ToggleBtn.BackgroundColor3 = MySettings.AutoHop and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    Save(MySettings)
end)

Input.FocusLost:Connect(function()
    MySettings.Target = Input.Text
    Save(MySettings)
end)

-- 6. SHUFFLE HOPPER + AUTO-EXECUTE HOOK
local function ForceNewHop()
    -- Prepare the script to run again in the next server
    if queue_on_teleport then
        queue_on_teleport([[
            repeat task.wait() until game:IsLoaded()
            loadstring(readfile("SAB_V51_SCRIPT.lua"))()
        ]])
    end

    local success, res = pcall(function()
        return game:HttpGet("https://games.roproxy.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Desc&limit=100")
    end)
    
    if success and res:find("id") then
        local data = HttpService:JSONDecode(res).data
        local valid = {}
        for _, s in pairs(data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then table.insert(valid, s.id) end
        end
        if #valid > 0 then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, valid[math.random(1, #valid)], game.Players.LocalPlayer)
            return
        end
    end
    TeleportService:Teleport(game.PlaceId)
end

-- 7. SCANNER
local function UpdateList()
    local found = {}
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("TextLabel") and v.Visible and v.Text:find("/s") then
            local val = parse(v.Text)
            if val > 0 and val < 100 * 10^9 then
                local bestName = "Unknown"
                if v.Parent:IsA("BillboardGui") then
                    for _, child in pairs(v.Parent:GetChildren()) do
                        if child:IsA("TextLabel") and child ~= v then
                            local cText = clean(child.Text)
                            for _, realName in pairs(UnitNames) do
                                if cText:find(realName) then bestName = realName break end
                            end
                        end
                    end
                end
                table.insert(found, {Name = bestName, Value = val})
            end
        end
    end
    table.sort(found, function(a, b) return a.Value > b.Value end)
    local d = "[AFK SCANNING...]\n\n"
    for i = 1, 4 do if found[i] then d = d..i..". "..found[i].Name.."\n("..formatVal(found[i].Value)..")\n\n" end end
    ListBox.Text = d
    return found[1] and found[1].Value or 0
end

-- 8. MAIN LOOP
-- SAVE SELF TO FILE (Important for Auto-Re-Execute)
writefile("SAB_V51_SCRIPT.lua", debug.info(1, "s"):find("@") and readfile(debug.info(1, "s"):sub(2)) or [[-- Paste the whole code here if you're not loading from a file --]])

task.spawn(function()
    while task.wait(5) do
        local currentMax = UpdateList()
        local target = parse(MySettings.Target)
        
        if target > 0 and currentMax >= target then
            local s = Instance.new("Sound", workspace)
            s.SoundId, s.Volume = "rbxassetid://138081509", 10
            s:Play() task.wait(0.5) s:Destroy()
            ListBox.TextColor3 = Color3.new(0, 1, 0)
            MySettings.AutoHop = false
            Save(MySettings)
            ToggleBtn.Text = "TARGET FOUND!"
        elseif MySettings.AutoHop then
            task.wait(2)
            ForceNewHop()
        end
    end
end)
