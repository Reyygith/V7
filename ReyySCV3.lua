-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Detach the previous instance when the script is executed again.
if shared.PotentRush then
	pcall(shared.PotentRush.detach)
end

-- Keep top-level functions in a private environment to stay under Luau's local limit.
setfenv(1, setmetatable({}, { __index = getfenv() }))

local PotentRush = {}

-- Constants.
local CONFIG_FOLDER = "PotentRush"
local CONFIG_FILE = CONFIG_FOLDER .. "/config.json"
local LOOT_TAG = "LootBag"
local PROMPT_NAME = "EtkilesimIstemi"
local MENU_KEY = Enum.KeyCode.RightShift

local THEME = {
	pink = Color3.fromRGB(218, 70, 158),
	tab = Color3.fromRGB(184, 62, 130),
	stroke = Color3.fromRGB(140, 82, 190),
	danger = Color3.fromRGB(140, 38, 70),
	background = Color3.fromRGB(36, 14, 54),
	panel = Color3.fromRGB(29, 11, 45),
	row = Color3.fromRGB(50, 23, 72),
	track = Color3.fromRGB(80, 54, 102),
	red = Color3.fromRGB(226, 52, 64),
	blue = Color3.fromRGB(52, 112, 240),
	text = Color3.fromRGB(242, 230, 250),
	muted = Color3.fromRGB(178, 152, 198),
}

local DEFAULT_SETTINGS = {
	espEnabled = false,
	espBox = true,
	espSkeleton = true,
	espTracer = true,
	espName = true,
	espDistance = true,
	espHealth = true,
	espVest = true,
	language = "Indonesia",
	lootEsp = false,
	lootNodes = true,
	lootCargo = true,
	lootHideEmpty = false,
	lootHouses = false,
	lootDropped = false,
	lootVehicle = false,
	lootDeathBags = true,
	lootEspRange = 150,
	lootList = false,
	espVisCheck = true,
	espSquad = true,
	aimLegit = true,
	aimReaction = 150,
	aimMaxSpeed = 220,
	aimOnlyFiring = false,
	autoSell = false,
	sellConfirm = true,
	sellRarity1 = true,
	sellRarity2 = true,
	sellRarity3 = false,
	sellRarity4 = false,
	sellRarity5 = false,
	sellRarity6 = false,
	moneyEsp = false,
	moneyMin = 500,
	aimMethod = "Auto",
	aimMouseSpeed = 50,
	aimFloatButton = true,
	redeemCodes = "",
	autoRedeem = false,
	showPolice = true,
	showCivilian = true,
	npcEsp = false,
	aimIgnoreCivilian = true,
	morphId = "",
	morphScale = 100,
	morphHeight = 0,
	morphLegs = true,
	noRecoil = false,
	noSpread = false,
	noSway = false,
	instantAds = false,
	skinWeapon = "Off",
	skinVehicle = "Off",
	skinClothes = "Off",
	skinBody = "Off",
	skinHideTexture = true,
	skinTransparency = 0,
	skinReflectance = 0,
	espTeamCheck = false,
	teamCheck = true,
	teamRoblox = true,
	itemEsp = false,
	itemUnknown = true,
	itemMaxDistance = 800,
	itemRarity1 = true,
	itemRarity2 = true,
	itemRarity3 = true,
	itemRarity4 = true,
	itemRarity5 = true,
	itemRarity6 = true,
	espMaxDistance = 1500,
	aimEnabled = false,
	aimShowFov = true,
	aimRadius = 150,
	aimSmooth = 5,
	assistEnabled = false,
	boostFps = false,
	assistStrength = 20,
	assistRadius = 90,
	aimPart = "Head",
	aimKey = "Always",
	aimWallCheck = true,
	aimSticky = true,
	aimIgnoreKnocked = true,
	aimVehicleTargets = true,
	aimPrediction = true,
	aimPredStrength = 100,
	autoFireEnabled = false,
	autoFireDelay = 100,
	autoFireDistance = 150,
	lootEnabled = false,
	lootRange = 12,
	autoBag = false,
	autoSort = false,
	takeCash = true,
	lootRarity1 = false,
	lootRarity2 = false,
	lootRarity3 = true,
	lootRarity4 = true,
	lootRarity5 = true,
	lootRarity6 = true,
	hudEnabled = true,
	alertEnabled = true,
	alertSound = true,
	alertDistance = 60,
}

DESCRIPTIONS = {
	espEnabled = "Show players through walls",
	aimEnabled = "Aim at targets inside the FOV",
	autoFireEnabled = "Shoot when a target is in the FOV",
	lootEnabled = "Loot nearby bags automatically",
	itemEsp = "Show the items inside bags",
	noRecoil = "Remove weapon recoil",
	autoSell = "Sell when the truck opens",
}

local INDONESIAN = {
	["Performance"] = "Performa",
	["Boost FPS"] = "Tambah FPS",
	["Aim Assist"] = "Bantuan Bidik",
	["Enable Aim Assist"] = "Aktifkan Aim Assist",
	["Assist Strength"] = "Kekuatan Assist",
	["Assist Radius"] = "Radius Assist",
	["Weapon"] = "Senjata",
	["No Spread"] = "Tanpa Spread",
	["No Sway"] = "Tanpa Goyangan",
	["Instant ADS"] = "Bidik Instan",
	["Gun data not found, equip a gun"] = "Data senjata tidak ditemukan, pegang senjata dulu",
	["Weapon mods: %d values"] = "Mod senjata: %d nilai",
	["Loot nodes"] = "Titik jarahan",
	["Cargo ESP"] = "ESP kargo",
	["Hide empty spawns"] = "Sembunyikan yang kosong",
	["House markers"] = "Penanda rumah",
	["Dropped items"] = "Item terjatuh",
	["Vehicle loot"] = "Jarahan kendaraan",
	["Death bags"] = "Tas mayat",
	["Bag range"] = "Jarak tas",
	["Copy Loot Data"] = "Salin Data Loot",
	["Loot data copied"] = "Data loot disalin",
	["Show players through walls"] = "Tampilkan pemain tembus dinding",
	["Aim at targets inside the FOV"] = "Bidik target di dalam FOV",
	["Shoot when a target is in the FOV"] = "Tembak saat target ada di FOV",
	["Loot nearby bags automatically"] = "Ambil isi tas terdekat otomatis",
	["Show the items inside bags"] = "Tampilkan isi tas",
	["Remove weapon recoil"] = "Hilangkan hentakan senjata",
	["Sell when the truck opens"] = "Jual saat truk terbuka",
	["Item Preview"] = "Pratinjau Item",
	["Show Bag Contents"] = "Tampilkan Isi Tas",
	["Copy Hidden Item Data"] = "Salin Data Item Tersembunyi",
	["BAG CONTENTS"] = "ISI TAS",
	["Not revealed yet"] = "Belum terungkap",
	["Item data copied"] = "Data item disalin",
	["Open a loot bag first"] = "Buka dulu tas jarahan",
	["Vest Bar (%)"] = "Bar Rompi (%)",
	["Copy Vest Data"] = "Salin Data Rompi",
	["Vest data copied"] = "Data rompi disalin",
	["Visible Check"] = "Cek Terlihat",
	["Team Number + Count"] = "Nomor Tim + Jumlah",
	["VISIBLE"] = "TERLIHAT",
	["Legit Mode"] = "Mode Legit",
	["Reaction Delay (ms)"] = "Jeda Reaksi (ms)",
	["Max Turn Speed (deg/s)"] = "Kecepatan Putar Maks (der/dtk)",
	["Only While Shooting"] = "Hanya Saat Menembak",
	["Copy Nearest Prompt"] = "Salin Prompt Terdekat",
	["Prompt data copied"] = "Data prompt disalin",
	["Sell"] = "Jual",
	["Auto Sell When Truck Opens"] = "Jual Otomatis Saat Truk Dibuka",
	["Auto Complete Deal"] = "Selesaikan Transaksi Otomatis",
	["Sell Now"] = "Jual Sekarang",
	["Open the seller truck first"] = "Buka dulu truk penjualnya",
	["Moved %d item(s) to sell"] = "%d item dipindah untuk dijual",
	["Rich Player ESP"] = "ESP Pemain Kaya",
	["Enable Money ESP"] = "Aktifkan ESP Uang",
	["Minimum Cash ($)"] = "Uang Minimal ($)",
	["RICHEST"] = "TERKAYA",
	["Aim Method"] = "Metode Bidik",
	["PC Mouse Speed (%)"] = "Kecepatan Mouse PC (%)",
	["Show AIM Button"] = "Tampilkan Tombol AIM",
	["Redeem Code"] = "Klaim Kode",
	["Auto Redeem On Start"] = "Klaim Otomatis Saat Mulai",
	["Redeem Now"] = "Klaim Sekarang",
	["Enter a code first"] = "Isi kode dulu",
	["Sent code: %s"] = "Kode dikirim: %s",
	["Redeem menu not found, open it in game"] = "Menu redeem tidak ditemukan, buka dulu di game",
	["Add Walking Legs"] = "Tambah Kaki Berjalan",
	["POLICE"] = "POLISI",
	["CIVILIAN"] = "WARGA",
	["Role ESP"] = "ESP Peran",
	["Show Police"] = "Tampilkan Polisi",
	["Show Civilians"] = "Tampilkan Warga",
	["NPC ESP"] = "ESP NPC",
	["Ignore Civilians"] = "Abaikan Warga",
	["Copy Role Data"] = "Salin Data Peran",
	["Role data copied"] = "Data peran disalin",
	["Character Morph"] = "Ganti Karakter",
	["Morph Size (%)"] = "Ukuran Karakter (%)",
	["Height Offset"] = "Atur Tinggi",
	["Apply Morph"] = "Pakai Karakter",
	["Remove Morph"] = "Lepas Karakter",
	["Enter a model asset ID"] = "Isi ID asset model",
	["Model failed to load"] = "Model gagal dimuat",
	["Morph applied"] = "Karakter dipakai",
	["Gun Mods"] = "Mod Senjata",
	["No Recoil (All Guns)"] = "Tanpa Recoil (Semua Senjata)",
	["Rescan Guns"] = "Pindai Ulang Senjata",
	["No Recoil: %d values"] = "Tanpa Recoil: %d nilai",
	["Recoil data not found, equip a gun"] = "Data recoil tidak ditemukan, pegang senjata dulu",
	["Skin Changer"] = "Ganti Skin",
	["Weapon Skin"] = "Skin Senjata",
	["Vehicle Skin"] = "Skin Kendaraan",
	["Outfit Skin"] = "Skin Pakaian",
	["Body Skin"] = "Skin Badan",
	["Remove Original Texture"] = "Hapus Tekstur Asli",
	["Extra Transparency (%)"] = "Transparansi Tambahan (%)",
	["Shine (%)"] = "Kilap (%)",
	["Reset All Skins"] = "Reset Semua Skin",
	["Player ESP"] = "ESP Pemain",
	["Enable ESP"] = "Aktifkan ESP",
	["Box"] = "Kotak",
	["Skeleton"] = "Kerangka",
	["Top Tracer"] = "Garis Atas",
	["Name"] = "Nama",
	["Distance"] = "Jarak",
	["Copy Remote List"] = "Salin Daftar Remote",
	["Remote list copied"] = "Daftar remote disalin",
	["Health Bar"] = "Bar Darah",
	["Hide Teammates"] = "Sembunyikan Teman",
	["Max Distance"] = "Jarak Maksimal",
	["Team"] = "Tim",
	["Same Roblox Team = Friend"] = "Team Roblox Sama = Teman",
	["Mark Team / Enemy (screen center)"] = "Tandai Tim / Musuh (tengah layar)",
	["Item ESP"] = "ESP Item",
	["Enable Item ESP"] = "Aktifkan ESP Item",
	["Show Unopened Bags"] = "Tampilkan Tas Belum Dibuka",
	["Item Max Distance"] = "Jarak Maksimal Item",
	["Common"] = "Umum",
	["Uncommon"] = "Tidak Umum",
	["Rare"] = "Langka",
	["Epic"] = "Epik",
	["Legendary"] = "Legendaris",
	["Exotic"] = "Eksotis",
	["Enable Aimbot"] = "Aktifkan Aimbot",
	["Show FOV Circle"] = "Tampilkan Lingkaran FOV",
	["FOV Radius"] = "Radius FOV",
	["Smoothness"] = "Kehalusan",
	["Aim Part"] = "Bagian Bidik",
	["Aim Key"] = "Tombol Bidik",
	["Wall Check"] = "Cek Tembok",
	["Team Check"] = "Cek Tim",
	["Sticky Target"] = "Kunci Target",
	["Ignore Knocked"] = "Abaikan yang Pingsan",
	["Aim At Vehicles"] = "Bidik Kendaraan",
	["Prediction"] = "Prediksi",
	["Prediction Strength"] = "Kekuatan Prediksi",
	["Auto Fire"] = "Tembak Otomatis",
	["Auto Fire In FOV"] = "Tembak Otomatis di FOV",
	["Fire Delay (ms)"] = "Jeda Tembak (ms)",
	["Fire Distance (m)"] = "Jarak Tembak (m)",
	["Auto Loot"] = "Loot Otomatis",
	["Auto Loot Bags"] = "Ambil Tas Otomatis",
	["Loot Range"] = "Jangkauan Loot",
	["Loot Filter"] = "Filter Loot",
	["Cash"] = "Uang",
	["Player Count"] = "Jumlah Pemain",
	["Show Player Count"] = "Tampilkan Jumlah Pemain",
	["Proximity Alert"] = "Peringatan Jarak",
	["Alert When Player Near"] = "Peringatan Saat Pemain Dekat",
	["Alert Sound"] = "Suara Peringatan",
	["Alert Distance"] = "Jarak Peringatan",
	["Bag Manager"] = "Pengatur Tas",
	["Auto Move To Bag"] = "Pindah ke Tas Otomatis",
	["Auto Sort Bag"] = "Rapikan Tas Otomatis",
	["Move To Bag Now"] = "Pindahkan ke Tas",
	["Sort Bag Now"] = "Rapikan Tas",
	["Save Config"] = "Simpan Config",
	["Load Config"] = "Muat Config",
	["Reset Default"] = "Reset Bawaan",
	["Unload Script"] = "Matikan Script",
	["Inventory"] = "Tas",
	["Loot"] = "Loot",
	["Language"] = "Bahasa",
	["Ready  |  RShift hide"] = "Siap  |  RShift sembunyi",
	["Aim the screen at a player first"] = "Arahkan layar ke pemain dulu",
	["TEAM"] = "TIM",
	["ENEMY"] = "MUSUH",
	["PLAYERS"] = "PEMAIN",
	["NEAR"] = "DEKAT",
	["WARNING: %s is %dm away"] = "AWAS: %s berjarak %dm",
	["Inventory not ready"] = "Tas belum siap",
	["No backpack equipped"] = "Tidak memakai ransel",
	["Bag: moved %d, sorted %d"] = "Tas: %d dipindah, %d dirapikan",
	["No room for an item"] = "Tidak ada tempat untuk item",
	["Looted %d item(s)"] = "%d item diambil",
	["Loot Bag"] = "Tas Loot",
	["Loot Bag (unopened)"] = "Tas Loot (belum dibuka)",
	["Executor has no file support"] = "Executor tidak mendukung file",
	["Config saved"] = "Config disimpan",
	["No config found"] = "Config tidak ditemukan",
	["Config is corrupted"] = "Config rusak",
	["Config loaded"] = "Config dimuat",
	["Config reset"] = "Config direset",
}

local RARITY_NAMES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Exotic" }

local RARITY_COLORS = {
	Color3.fromRGB(190, 195, 205), Color3.fromRGB(80, 220, 110), Color3.fromRGB(70, 150, 255),
	Color3.fromRGB(180, 90, 255), Color3.fromRGB(255, 180, 40), Color3.fromRGB(255, 70, 90),
}
local TEAM_KEYS = { "Crew", "CrewId", "Party", "PartyId", "Squad", "SquadId", "Gang", "GangId" }
local aimLatched = false
local TEAM_COLOR = Color3.fromRGB(70, 220, 110)

-- Bone pairs used by the skeleton ESP.
local R15_BONES = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}

local R6_BONES = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

-- Services.
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local httpService = game:GetService("HttpService")
local collectionService = game:GetService("CollectionService")
local coreGui = game:GetService("CoreGui")
local replicatedStorage = game:GetService("ReplicatedStorage")

-- State.
local localPlayer = playersService.LocalPlayer
local settings = {}
local connections = {}
local espObjects = {}
local elements = {}
local lootedBags = {}
local running = true
local looting = false
local screenGui = nil
local overlayGui = nil
local overlay = nil
local statusLabel = nil
local fovFrame = nil
local organizing = false
local aimTarget = nil
local menuFrame = nil
local inputController = nil
local inputAttempted = 0
local cameraController = nil
local cameraAttempted = 0
local hudLabel = nil
local alertHolder = nil
local alertSound = nil
local alertedPlayers = {}
local lastHudUpdate = 0
local inventoryModules = nil
local failedMoves = {}

for key, value in pairs(DEFAULT_SETTINGS) do
	settings[key] = value
end

---Store a connection so it can be cleaned up on detach.
---@param signal RBXScriptSignal
---@param callback function
function connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(connections, connection)
	return connection
end

---Create an instance with properties and children.
---@param className string
---@param properties table
---@param children table?
function create(className, properties, children)
	local instance = Instance.new(className)
	for key, value in pairs(properties) do
		instance[key] = value
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	return instance
end

function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

function redBlueGradient()
	return create("UIGradient", { Color = ColorSequence.new(THEME.red, THEME.blue) })
end

---Translate an English UI string into the selected language.
function translate(text)
	return settings.language == "Indonesia" and INDONESIAN[text] or text
end

function setStatus(text)
	if statusLabel then
		statusLabel.Text = text
	end
end

-- Team detection state.
local partyMembers = {}
local manualTeam = {}
local lastPartyScan = 0

---Find the player named by a short HUD label.
function matchPlayer(text)
	for _, player in ipairs(playersService:GetPlayers()) do
		for _, name in ipairs({ player.Name, player.DisplayName }) do
			if #text <= #name + 8 and string.find(string.lower(text), string.lower(name), 1, true) then
				return player
			end
		end
	end
	return nil
end

---Read the party frame that lists the local player together with the crew.
function scanParty()
	if os.clock() - lastPartyScan < 3 then
		return
	end
	lastPartyScan = os.clock()

	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end

	local found = {}
	for _, label in ipairs(playerGui:GetDescendants()) do
		if not (label:IsA("TextLabel") and label.Visible and matchPlayer(label.Text) == localPlayer) then
			continue
		end

		local holder = label.Parent
		for _ = 1, 3 do
			if not holder or holder:IsA("LayerCollector") then break end

			local members, count = {}, 0
			for _, other in ipairs(holder:GetDescendants()) do
				local player = other:IsA("TextLabel") and other.Visible and matchPlayer(other.Text)
				if player and player ~= localPlayer and not members[player] then
					members[player] = true
					count = count + 1
				end
			end

			-- Large lists are leaderboards, not a crew.
			if count > 0 then
				if count <= 5 then
					for player in pairs(members) do
						found[player] = true
					end
				end
				break
			end
			holder = holder.Parent
		end
	end

	partyMembers = found
end

---Check if a player is on the local player's side. Manual marks win.
---@param player Player
function isTeammate(player)
	if manualTeam[player.UserId] ~= nil then
		return manualTeam[player.UserId]
	end

	if partyMembers[player] then
		return true
	end

	for _, key in ipairs(TEAM_KEYS) do
		local mine = localPlayer:GetAttribute(key)
		if mine ~= nil and mine ~= "" and mine ~= 0 and mine ~= false and player:GetAttribute(key) == mine then
			return true
		end
	end

	return settings.teamRoblox and player.Team ~= nil and player.Team == localPlayer.Team
end

local ROLE_WORDS = {
	POLICE = { "police", "polisi", "polis", "cop", "swat", "sheriff", "officer", "guard", "satpam" },
	CIVILIAN = { "civil", "civilian", "citizen", "warga", "sipil", "sivil", "hostage", "sandera", "npc" },
}
local ROLE_KEYS = { "Role", "Team", "Job", "Faction", "Class", "Type" }
local ROLE_COLORS = {
	TEAM = TEAM_COLOR,
	POLICE = Color3.fromRGB(70, 140, 255),
	CIVILIAN = Color3.fromRGB(255, 220, 80),
}

---Match a word at the start of any part of a name, so "cop" skips "scope".
function matchRole(text)
	if type(text) ~= "string" then
		return nil
	end

	local spaced = " " .. string.lower((string.gsub(text, "(%l)(%u)", "%1 %2")))
	spaced = string.gsub(spaced, "[%p%d]", " ")
	for role, words in pairs(ROLE_WORDS) do
		for _, word in ipairs(words) do
			if string.find(spaced, " " .. word, 1, true) then
				return role
			end
		end
	end
	return nil
end

---Read a role from the role attributes of an instance.
function roleFromAttributes(object)
	if not object then
		return nil
	end

	for _, key in ipairs(ROLE_KEYS) do
		local role = matchRole(object:GetAttribute(key))
		if role then
			return role
		end
	end
	return nil
end

---Classify a player as TEAM, POLICE, CIVILIAN or ENEMY.
function getRole(player)
	if isTeammate(player) then
		return "TEAM"
	end

	return matchRole(player.Team and player.Team.Name)
		or roleFromAttributes(player)
		or roleFromAttributes(player.Character)
		or "ENEMY"
end

---Copy the raw role data of everyone for tuning the detection.
function copyRoleData()
	local lines = {}
	for _, player in ipairs(playersService:GetPlayers()) do
		table.insert(lines, player.Name .. " team=" .. tostring(player.Team and player.Team.Name))
		for _, object in ipairs({ player, player.Character }) do
			for key, value in pairs(object:GetAttributes()) do
				table.insert(lines, "  " .. key .. "=" .. tostring(value))
			end
		end
	end
	setclipboard(table.concat(lines, "\n"))
	setStatus(translate("Role data copied"))
end

---Flip the team mark of the player closest to the screen center.
function markTeammate()
	local camera = workspace.CurrentCamera
	local closest, closestDist = nil, 250

	for _, player in ipairs(playersService:GetPlayers()) do
		local hrp = player ~= localPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then continue end

		local point, onScreen = camera:WorldToViewportPoint(hrp.Position)
		local dist = (Vector2.new(point.X, point.Y) - camera.ViewportSize / 2).Magnitude
		if onScreen and dist < closestDist then
			closest, closestDist = player, dist
		end
	end

	if not closest then
		return setStatus(translate("Aim the screen at a player first"))
	end

	manualTeam[closest.UserId] = not isTeammate(closest)
	setStatus(closest.DisplayName .. " = " .. translate(manualTeam[closest.UserId] and "TEAM" or "ENEMY"))
end

-- Overlay helpers.

---Build the fullscreen overlay used by ESP and the FOV circle.
function buildOverlay()
	overlayGui = create("ScreenGui", {
		Name = "PotentRushOverlay",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = (gethui and gethui()) or coreGui,
	})

	overlay = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = overlayGui,
	})

	fovFrame = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = overlay,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		create("UIStroke", { Color = THEME.blue, Thickness = 1.5 }),
	})
end

---Create a thin frame used as a line.
---@param color Color3
---@param thickness number
function newLine(color, thickness)
	return create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Visible = false,
		Size = UDim2.fromOffset(0, thickness),
		Parent = overlay,
	})
end

---Place a line frame between two overlay points.
---@param line Frame
---@param from Vector2
---@param to Vector2
function setLine(line, from, to)
	local delta = to - from
	line.Size = UDim2.fromOffset(delta.Magnitude, line.Size.Y.Offset)
	line.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
	line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	line.Visible = true
end

---Project a world position into overlay space.
---@param camera Camera
---@param position Vector3
---@param scale Vector2
---@return Vector2, boolean
function project(camera, position, scale)
	local point, onScreen = camera:WorldToViewportPoint(position)
	return Vector2.new(point.X * scale.X, point.Y * scale.Y), onScreen and point.Z > 0
end

---Scale between camera viewport and overlay pixels.
---@param camera Camera
function getScale(camera)
	local viewport = camera.ViewportSize
	local size = overlay.AbsoluteSize
	return Vector2.new(size.X / viewport.X, size.Y / viewport.Y)
end

-- ESP.

---Create all gui objects for one player.
---@param player Player
function createEsp(player)
	if player == localPlayer or espObjects[player] then
		return
	end

	local object = {
		box = create("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			Parent = overlay,
		}, { create("UIStroke", { Color = THEME.red, Thickness = 1.5 }) }),
		tracer = newLine(THEME.red, 1.5),
		healthText = create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.fromOffset(40, 12),
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextStrokeTransparency = 0.2,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			Visible = false,
			Parent = overlay,
		}),
		vestText = create("TextLabel", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(40, 12),
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextStrokeTransparency = 0.2,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			Visible = false,
			Parent = overlay,
		}),
		vestBack = create("Frame", {
			BackgroundTransparency = 0.35,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			Visible = false,
			Parent = overlay,
		}),
		vestFill = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.fromRGB(80, 180, 255),
			BorderSizePixel = 0,
			Visible = false,
			Parent = overlay,
		}),
		healthBack = create("Frame", {
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Visible = false,
			Parent = overlay,
		}),
		healthFill = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			BorderSizePixel = 0,
			Visible = false,
			Parent = overlay,
		}),
		name = create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(200, 14),
			BackgroundTransparency = 1,
			TextColor3 = THEME.text,
			TextStrokeTransparency = 0.3,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			Visible = false,
			Parent = overlay,
		}),
		distance = create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(120, 14),
			BackgroundTransparency = 1,
			TextColor3 = THEME.text,
			TextStrokeTransparency = 0.3,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			Visible = false,
			Parent = overlay,
		}),
		bones = {},
	}

	for index = 1, #R15_BONES do
		object.bones[index] = newLine(THEME.blue, 1.5)
	end

	espObjects[player] = object
end

---Remove all gui objects of one player.
---@param player Player
function removeEsp(player)
	local object = espObjects[player]
	if not object then
		return
	end

	object.box:Destroy()
	object.tracer:Destroy()
	object.healthBack:Destroy()
	object.healthText:Destroy()
	object.vestText:Destroy()
	object.vestBack:Destroy()
	object.vestFill:Destroy()
	object.healthFill:Destroy()
	object.name:Destroy()
	object.distance:Destroy()
	for _, bone in ipairs(object.bones) do
		bone:Destroy()
	end

	espObjects[player] = nil
end

function hideEsp(object)
	object.box.Visible = false
	object.tracer.Visible = false
	object.healthBack.Visible = false
	object.healthFill.Visible = false
	object.healthText.Visible = false
	object.vestText.Visible = false
	object.vestBack.Visible = false
	object.vestFill.Visible = false
	object.name.Visible = false
	object.distance.Visible = false
	for _, bone in ipairs(object.bones) do
		bone.Visible = false
	end
end

-- Team numbering.

local squads = { ids = {}, sizes = {}, numbers = {} }

---Return the value the game uses to group a player.
---@param player Player
function squads.key(player)
	for _, key in ipairs(TEAM_KEYS) do
		local value = player:GetAttribute(key)
		if value ~= nil and value ~= "" and value ~= 0 and value ~= false then
			return key .. ":" .. tostring(value)
		end
	end
	return player.Team and "team:" .. player.Team.Name
end

---Number every group and count its members.
function squads.update()
	if os.clock() - (squads.scanned or 0) < 1 then
		return
	end
	squads.scanned = os.clock()

	local groups = {}
	for _, player in ipairs(playersService:GetPlayers()) do
		-- The party frame covers our own crew even without attributes.
		local mine = player == localPlayer or partyMembers[player]
		local key = mine and "mine" or squads.key(player)
		if key then
			groups[key] = groups[key] or {}
			table.insert(groups[key], player)
		end
	end

	table.clear(squads.ids)
	table.clear(squads.sizes)

	local summary = {}
	for key, members in pairs(groups) do
		if not squads.numbers[key] then
			squads.total = (squads.total or 0) + 1
			squads.numbers[key] = squads.total
		end

		local number = squads.numbers[key]
		for _, player in ipairs(members) do
			squads.ids[player] = number
			squads.sizes[player] = #members
		end
		table.insert(summary, { number = number, count = #members })
	end

	table.sort(summary, function(a, b)
		return a.number < b.number
	end)

	local lines = {}
	for _, entry in ipairs(summary) do
		table.insert(lines, string.format("%s%d: %d", translate("TEAM"), entry.number, entry.count))
	end

	if not squads.label and overlay then
		squads.label = create("TextLabel", {
			Position = UDim2.new(0, 8, 0.28, 0),
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = THEME.text,
			TextStrokeTransparency = 0.2,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			Parent = overlay,
		})
	end

	if squads.label then
		squads.label.Visible = settings.espEnabled and settings.espSquad
		squads.label.Size = UDim2.fromOffset(120, 13 * #lines)
		squads.label.Text = table.concat(lines, "\n")
	end
end

-- Vest reading.

local vest = { max = {} }
vest.words = { "armor", "armour", "shield", "vest", "zirh", "yelek", "rompi", "durability", "plate" }

---Check if a name belongs to armor data.
function vest.matches(name)
	local lower = string.lower(name)
	for _, word in ipairs(vest.words) do
		if string.find(lower, word, 1, true) then
			return true
		end
	end
	return false
end

---Return the armor percentage of a player, or nil when the game hides it.
---@param player Player
function vest.read(player)
	local character = player.Character
	local current, maximum = nil, nil

	local roots = { player, character, character:FindFirstChildOfClass("Humanoid") }
	for _, object in ipairs(character:GetDescendants()) do
		if vest.matches(object.Name) then
			table.insert(roots, object)
		end
	end

	for _, root in ipairs(roots) do
		-- Attributes on a vest object may use plain names.
		local isVest = vest.matches(root.Name) and root:IsDescendantOf(character)
		for key, value in pairs(root:GetAttributes()) do
			if type(value) ~= "number" or not (isVest or vest.matches(key)) then continue end

			if string.find(string.lower(key), "max", 1, true) then
				maximum = value
			else
				current = value
			end
		end

		if (root:IsA("NumberValue") or root:IsA("IntValue")) and vest.matches(root.Name) then
			current = root.Value
		end
	end

	if not current then
		return nil
	end

	-- Without a stated maximum, use the highest amount seen on this player.
	vest.max[player] = math.max(vest.max[player] or 100, current)
	return math.clamp(current / math.max(maximum or vest.max[player], 1), 0, 1)
end

---Render ESP for every tracked player.
function updateEsp()
	local camera = workspace.CurrentCamera
	if not camera or not overlay then
		return
	end

	local scale = getScale(camera)
	local topCenter = Vector2.new(overlay.AbsoluteSize.X / 2, 0)

	for player, object in pairs(espObjects) do
		hideEsp(object)

		if not settings.espEnabled then
			continue
		end

		if settings.espTeamCheck and isTeammate(player) then
			continue
		end

		local playerRole = getRole(player)
		if (playerRole == "POLICE" and not settings.showPolice) or (playerRole == "CIVILIAN" and not settings.showCivilian) then
			continue
		end

		local character = player.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (hrp and humanoid and humanoid.Health > 0) then
			continue
		end

		local distance = (hrp.Position - camera.CFrame.Position).Magnitude
		if distance > settings.espMaxDistance then
			continue
		end

		local role = getRole(player)
		local color = ROLE_COLORS[role] or THEME.red
		object.box:FindFirstChildOfClass("UIStroke").Color = color
		object.tracer.BackgroundColor3 = color
		object.name.TextColor3 = color
		for _, bone in ipairs(object.bones) do
			bone.BackgroundColor3 = color
		end

		-- Use the real model extents so the box fits the character.
		local boundsCFrame, boundsSize = character:GetBoundingBox()
		local half = Vector3.new(0, boundsSize.Y / 2, 0)

		local topPos, topOn = project(camera, boundsCFrame.Position + half, scale)
		local bottomPos, bottomOn = project(camera, boundsCFrame.Position - half, scale)
		if not (topOn and bottomOn) then
			continue
		end

		local height = math.abs(bottomPos.Y - topPos.Y)
		local width = height * 0.5
		local centerX = (topPos.X + bottomPos.X) / 2

		if settings.espBox then
			object.box.Size = UDim2.fromOffset(width, height)
			object.box.Position = UDim2.fromOffset(centerX - width / 2, math.min(topPos.Y, bottomPos.Y))
			object.box.Visible = true
		end

		if settings.espHealth then
			local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
			local barX = centerX - width / 2 - 6
			local barTop = math.min(topPos.Y, bottomPos.Y)

			object.healthBack.Position = UDim2.fromOffset(barX - 1, barTop - 1)
			object.healthBack.Size = UDim2.fromOffset(5, height + 2)
			object.healthBack.Visible = true

			-- Fill grows from the bottom and turns from green to red as health drops.
			object.healthFill.Position = UDim2.fromOffset(barX, barTop + height)
			object.healthFill.Size = UDim2.fromOffset(3, math.max(height * ratio, 1))
			object.healthFill.BackgroundColor3 = Color3.fromRGB(226, 52, 64):Lerp(Color3.fromRGB(70, 220, 110), ratio)
			object.healthFill.Visible = true

			object.healthText.Text = math.floor(ratio * 100 + 0.5) .. "%"
			object.healthText.TextColor3 = object.healthFill.BackgroundColor3
			object.healthText.Position = UDim2.fromOffset(barX - 3, barTop)
			object.healthText.Visible = true
		end

		local armor = settings.espVest and vest.read(player)
		if armor then
			local barX = centerX + width / 2 + 3
			local barTop = math.min(topPos.Y, bottomPos.Y)

			object.vestBack.Position = UDim2.fromOffset(barX - 1, barTop - 1)
			object.vestBack.Size = UDim2.fromOffset(5, height + 2)
			object.vestBack.Visible = true

			object.vestFill.Position = UDim2.fromOffset(barX, barTop + height)
			object.vestFill.Size = UDim2.fromOffset(3, math.max(height * armor, 1))
			object.vestFill.Visible = armor > 0

			object.vestText.Text = math.floor(armor * 100 + 0.5) .. "%"
			object.vestText.TextColor3 = object.vestFill.BackgroundColor3
			object.vestText.Position = UDim2.fromOffset(barX + 6, barTop)
			object.vestText.Visible = true
		end

		if settings.espTracer then
			setLine(object.tracer, topCenter, Vector2.new(centerX, math.max(topPos.Y, bottomPos.Y)))
		end

		if settings.espName then
			object.name.Text = "[" .. translate(role) .. "] " .. player.DisplayName
				.. (settings.espSquad and squads.ids[player] and string.format(" (%s%d x%d)", translate("TEAM"), squads.ids[player], squads.sizes[player]) or "")
			object.name.Position = UDim2.fromOffset(centerX, math.min(topPos.Y, bottomPos.Y) - 2)
			object.name.Visible = true
		end

		-- Distance sits under the box, apart from the name.
		if settings.espDistance then
			object.distance.Text = math.floor(distance) .. "m"
			object.distance.TextColor3 = color
			object.distance.Position = UDim2.fromOffset(centerX, math.max(topPos.Y, bottomPos.Y) + 2)
			object.distance.Visible = true
		end

		local head = character:FindFirstChild("Head")
		if settings.espVisCheck and head and squads.isVisible and squads.isVisible(character, head) then
			object.box:FindFirstChildOfClass("UIStroke").Color = Color3.new(1, 1, 1)
			if settings.espName then
				object.name.Text = object.name.Text .. " [" .. translate("VISIBLE") .. "]"
			end
		end


		if settings.espSkeleton then
			local bones = character:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
			for index, pair in ipairs(bones) do
				local partA = character:FindFirstChild(pair[1])
				local partB = character:FindFirstChild(pair[2])
				local line = object.bones[index]
				if partA and partB and line then
					local posA, onA = project(camera, partA.Position, scale)
					local posB, onB = project(camera, partB.Position, scale)
					if onA and onB then
						setLine(line, posA, posB)
					end
				end
			end
		end
	end
end

-- Aimbot.

---Return the vehicle model a humanoid sits in.
---@param humanoid Humanoid?
function getVehicle(humanoid)
	local seat = humanoid and humanoid.SeatPart
	return seat and seat:FindFirstAncestorOfClass("Model") or nil
end

---Check if a character is knocked down.
---@param character Model
---@param humanoid Humanoid
function isKnocked(character, humanoid)
	return character:GetAttribute("Knocked") == true or humanoid:GetAttribute("Knocked") == true
end

---Check if nothing blocks the line from the camera to a part.
---Vehicles of both sides are ignored so a driver is not counted as hidden.
---@param character Model
---@param part BasePart
function isVisible(character, part)
	local camera = workspace.CurrentCamera
	local filter = { character }
	if localPlayer.Character then table.insert(filter, localPlayer.Character) end

	local ownVehicle = getVehicle(localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid"))
	local targetVehicle = getVehicle(character:FindFirstChildOfClass("Humanoid"))
	if ownVehicle then table.insert(filter, ownVehicle) end
	if targetVehicle and targetVehicle ~= character then table.insert(filter, targetVehicle) end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = filter
	params.RespectCanCollide = true

	local origin = camera.CFrame.Position
	return workspace:Raycast(origin, part.Position - origin, params) == nil
end
squads.isVisible = isVisible

---Return the part of a character that should be aimed at.
---@param character Model
---@param partName string
function getAimPart(character, partName)
	local chosen = character:FindFirstChild(partName) or character:FindFirstChild("HumanoidRootPart")
	if not chosen or not settings.aimWallCheck or isVisible(character, chosen) then
		return chosen
	end

	-- Fall back to any exposed part, useful for targets inside vehicles.
	for _, name in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart" }) do
		local part = character:FindFirstChild(name)
		if part and isVisible(character, part) then
			return part
		end
	end

	return chosen
end

---Check that a character is alive and its aim part is inside the radius.
---@param player Player
---@param radius number
---@param wallCheck boolean
---@param partName string
---@param maxDistance number?
---@return BasePart?, number?
function validateTarget(player, radius, wallCheck, partName, maxDistance)
	local camera = workspace.CurrentCamera
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (humanoid and humanoid.Health > 0) then
		return nil
	end

	if settings.teamCheck and isTeammate(player) then
		return nil
	end

	if settings.aimIgnoreCivilian and getRole(player) == "CIVILIAN" then
		return nil
	end

	if settings.aimIgnoreKnocked and isKnocked(character, humanoid) then
		return nil
	end

	if not settings.aimVehicleTargets and humanoid.SeatPart then
		return nil
	end

	local part = getAimPart(character, partName)
	if not part then
		return nil
	end

	if maxDistance and (part.Position - camera.CFrame.Position).Magnitude > maxDistance then
		return nil
	end

	local screenPos, onScreen = project(camera, part.Position, getScale(camera))
	if not onScreen then
		return nil
	end

	local dist = (screenPos - overlay.AbsoluteSize / 2).Magnitude
	if dist > radius then
		return nil
	end

	if wallCheck and not isVisible(character, part) then
		return nil
	end

	return part, dist
end

---Return the player whose aim part projects closest to the screen center
---(the POV) within the given radius.
---@param radius number
---@param wallCheck boolean
---@param partName string
---@param maxDistance number?
---@return Player?, number?
function getClosestPlayer(radius, wallCheck, partName, maxDistance)
	local closest, closestDist = nil, math.huge

	for _, player in ipairs(playersService:GetPlayers()) do
		if player == localPlayer then continue end
		if settings.teamCheck and isTeammate(player) then continue end
		if settings.aimIgnoreCivilian and getRole(player) == "CIVILIAN" then continue end

		local part, dist = validateTarget(player, radius, wallCheck, partName, maxDistance)
		if part and dist < closestDist then
			closest = player
			closestDist = dist
		end
	end

	return closest, closestDist
end

function isAimKeyDown()
	if settings.aimKey == "Always" then
		return true
	end

	-- Click once to lock on, click again to release.
	if settings.aimKey == "RMB Toggle" then
		return aimLatched
	end

	return userInputService:IsMouseButtonPressed(Enum.UserInputType[settings.aimKey])
end

---Resolve the game camera controller that owns yaw and pitch.
function getCameraController()
	if cameraController then
		return cameraController
	end

	-- Avoid retrying every frame when the module is missing.
	if os.clock() - cameraAttempted < 5 then
		return nil
	end

	cameraAttempted = os.clock()

	-- Drop identity so the game module cannot see executor globals.
	local success, result = pcall(function()
		setthreadidentity(2)

		local controllers = localPlayer:WaitForChild("PlayerScripts", 5).Client.Controllers
		local module = require(controllers.CameraController)

		setthreadidentity(8)
		return module
	end)

	pcall(setthreadidentity, 8)

	if success and type(result) == "table" and result.SetYaw then
		cameraController = result
	end

	return cameraController
end

---Estimate where a part will be when a shot reaches it.
---@param part BasePart
local legit = { velocity = Vector3.zero, offset = Vector3.zero, shifted = 0, acquired = 0 }

---Measure speed from movement, since passengers often report none.
function legit.measure(part)
	local now = os.clock()
	local elapsed = now - (legit.time or 0)

	if legit.part ~= part or elapsed > 0.5 then
		legit.part, legit.position, legit.time = part, part.Position, now
		legit.velocity = part.AssemblyLinearVelocity
	elseif elapsed >= 0.05 then
		local sample = (part.Position - legit.position) / elapsed
		legit.velocity = legit.velocity:Lerp(sample, 0.5)
		legit.position, legit.time = part.Position, now
	end

	return legit.velocity
end

---Check whether the player is currently shooting.
function legit.isFiring()
	local controller = legit.getController and legit.getController()
	if controller and controller.IsDown then
		local success, down = pcall(controller.IsDown, "Fire")
		if success and down then
			return true
		end
	end
	return userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
end

---Aim slightly off center and change the spot now and then, like a hand would.
function legit.humanize(position)
	if not settings.aimLegit then
		return position
	end

	if os.clock() - legit.shifted > 0.45 then
		legit.shifted = os.clock()
		legit.goal = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.45
	end
	legit.offset = legit.offset:Lerp(legit.goal or Vector3.zero, 0.08)

	return position + legit.offset
end

function predictPosition(part)
	if not settings.aimPrediction then
		return part.Position
	end

	local camera = workspace.CurrentCamera
	local distance = (part.Position - camera.CFrame.Position).Magnitude
	local leadTime = (distance / 1000) * (settings.aimPredStrength / 100)

	return part.Position + legit.measure(part) * leadTime
end

---Turn the game camera toward a world position.
---@param position Vector3
---@param deltaTime number
function aimCameraAt(position, deltaTime)
	local camera = workspace.CurrentCamera
	local controller = getCameraController()

	-- Same smoothing at any frame rate.
	local base = 1 - 1 / math.max(settings.aimSmooth, 1)
	local alpha = 1 - base ^ (math.clamp(deltaTime, 0, 0.1) * 60)

	-- Cap the turn speed so the view never snaps.
	if settings.aimLegit then
		local toTarget = (position - camera.CFrame.Position).Unit
		local angle = math.deg(math.acos(math.clamp(toTarget:Dot(camera.CFrame.LookVector), -1, 1)))
		if angle < 0.25 then
			return
		end
		alpha = math.min(alpha, settings.aimMaxSpeed * math.clamp(deltaTime, 0, 0.1) / angle)
	end

	-- On PC, moving the mouse works the same way the player aims.
	local locked = userInputService.MouseBehavior ~= Enum.MouseBehavior.Default
		or userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	local useMouse = settings.aimMethod == "Mouse"
		or (settings.aimMethod == "Auto" and userInputService.MouseEnabled and locked)

	if useMouse and mousemoverel then
		local point, onScreen = camera:WorldToViewportPoint(position)
		if onScreen then
			local offset = Vector2.new(point.X, point.Y) - camera.ViewportSize / 2
			local step = offset * alpha * (settings.aimMouseSpeed / 100)
			mousemoverel(step.X, step.Y)
		end
		return
	end

	-- The game rebuilds the camera from its own yaw and pitch every frame.
	if controller then
		-- Correct by the on-screen error so camera offsets do not skew the aim.
		local wanted = (position - camera.CFrame.Position).Unit
		local look = camera.CFrame.LookVector
		local yawDelta = math.atan2(-wanted.X, -wanted.Z) - math.atan2(-look.X, -look.Z)
		yawDelta = (yawDelta + math.pi) % (2 * math.pi) - math.pi
		local pitchDelta = math.asin(math.clamp(wanted.Y, -1, 1)) - math.asin(math.clamp(look.Y, -1, 1))

		local pitch = math.clamp(controller.GetPitch() + pitchDelta * alpha, -1.4, 1.4)
		controller.SetYaw(controller.GetYaw() + yawDelta * alpha, pitch)
		return
	end

	local goal = CFrame.new(camera.CFrame.Position, position)
	camera.CFrame = camera.CFrame:Lerp(goal, alpha)
end

---Move the camera toward the target and keep the FOV circle centered.
---@param deltaTime number
function updateAimbot(deltaTime)
	local camera = workspace.CurrentCamera
	if not camera or not overlay then
		return
	end

	local center = overlay.AbsoluteSize / 2

	fovFrame.Position = UDim2.fromOffset(center.X, center.Y)
	fovFrame.Size = UDim2.fromOffset(settings.aimRadius * 2, settings.aimRadius * 2)
	fovFrame.Visible = settings.aimEnabled and settings.aimShowFov

	if not settings.aimEnabled or not isAimKeyDown() or (settings.aimOnlyFiring and not legit.isFiring()) then
		aimTarget = nil
		return
	end

	-- Keep the current target while it stays valid, so the aim does not jump.
	local part
	if aimTarget and settings.aimSticky then
		part = validateTarget(aimTarget, settings.aimRadius * 1.25, settings.aimWallCheck, settings.aimPart)
	end

	if not part then
		aimTarget = getClosestPlayer(settings.aimRadius, settings.aimWallCheck, settings.aimPart)
		part = aimTarget and aimTarget.Character and getAimPart(aimTarget.Character, settings.aimPart)
	end

	if not part then
		return
	end

	if legit.target ~= aimTarget then
		legit.target, legit.acquired = aimTarget, os.clock()
	end

	if settings.aimLegit and os.clock() - legit.acquired < settings.aimReaction / 1000 then
		return
	end

	aimCameraAt(legit.humanize(predictPosition(part)), deltaTime)
end

-- Auto fire.

---Resolve the game input controller so Fire can be triggered like the touch button.
function getInputController()
	if inputController then
		return inputController
	end

	-- Avoid retrying every frame when the module is missing.
	if os.clock() - inputAttempted < 5 then
		return nil
	end

	inputAttempted = os.clock()

	-- Drop identity so the game module cannot see executor globals.
	local success, result = pcall(function()
		setthreadidentity(2)

		local playerScripts = localPlayer:WaitForChild("PlayerScripts", 5)
		local module = require(playerScripts.Client.Controllers.InputController)

		setthreadidentity(8)
		return module
	end)

	pcall(setthreadidentity, 8)

	if success and type(result) == "table" and result.SetDown then
		inputController = result
	end

	return inputController
end
legit.getController = getInputController

---Press and release the game's Fire action without sending real input.
---This keeps the game in touch mode.
function clickFire(holdTime)
	local controller = getInputController()
	if not controller then
		return false
	end

	pcall(controller.SetDown, "Fire", true)
	task.wait(holdTime)
	pcall(controller.SetDown, "Fire", false)

	return true
end

---Click when an enemy stays inside the aim radius for the chosen delay.
function autoFireLoop()
	local inRangeSince, lastClick = nil, 0

	while running do
		task.wait(0.03)

		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local menuOpen = menuFrame and menuFrame.Visible

		if not settings.autoFireEnabled or menuOpen or not (humanoid and humanoid.Health > 0) or not getInputController() then
			inRangeSince = nil
			continue
		end

		local target = getClosestPlayer(settings.aimRadius, settings.aimWallCheck, settings.aimPart, settings.autoFireDistance)
		if not target then
			inRangeSince = nil
			continue
		end

		local now = os.clock()
		inRangeSince = inRangeSince or now

		-- Wait for the delay once, then keep the same cadence.
		local delay = settings.autoFireDelay / 1000
		if now - inRangeSince >= delay and now - lastClick >= delay then
			lastClick = now
			clickFire(math.min(delay * 0.5, 0.05))
		end
	end
end

-- HUD and alerts.

---Build the player counter and the alert area.
function buildHud()
	hudLabel = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(250, 26),
		BackgroundColor3 = THEME.background,
		BackgroundTransparency = 0.2,
		RichText = true,
		Text = "",
		TextColor3 = THEME.text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Visible = false,
		Parent = overlay,
	}, {
		corner(6),
		create("UIStroke", { Color = THEME.blue, Thickness = 1 }),
	})

	alertHolder = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 42),
		Size = UDim2.fromOffset(260, 120),
		BackgroundTransparency = 1,
		Parent = overlay,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	})

	alertSound = create("Sound", {
		SoundId = "rbxasset://sounds/electronicpingshort.wav",
		Volume = 1,
		Parent = overlay,
	})
end

---Show a temporary warning banner.
---@param text string
function showAlert(text)
	local toast = create("TextLabel", {
		Size = UDim2.fromOffset(250, 24),
		BackgroundColor3 = THEME.red,
		BackgroundTransparency = 0.1,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = alertHolder,
	}, { corner(6) })

	if settings.alertSound and alertSound then
		alertSound:Play()
	end

	task.delay(3, function()
		if toast.Parent then
			toast:Destroy()
		end
	end)
end

---Update the player counter and warn when someone gets close.
function updateHud()
	if not hudLabel then
		return
	end

	local now = os.clock()
	if now - lastHudUpdate < 0.2 then
		return
	end

	lastHudUpdate = now

	local character = localPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local players = playersService:GetPlayers()
	local nearCount = 0

	for _, player in ipairs(players) do
		if player == localPlayer then continue end

		local otherCharacter = player.Character
		local otherHrp = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
		local otherHumanoid = otherCharacter and otherCharacter:FindFirstChildOfClass("Humanoid")
		if not (hrp and otherHrp and otherHumanoid and otherHumanoid.Health > 0) then continue end

		local distance = (otherHrp.Position - hrp.Position).Magnitude

		if distance <= settings.alertDistance then
			nearCount = nearCount + 1

			-- Warn once per approach.
			if settings.alertEnabled and not alertedPlayers[player] and not (settings.teamCheck and isTeammate(player)) then
				alertedPlayers[player] = true
				showAlert(string.format(translate("WARNING: %s is %dm away"), player.DisplayName, math.floor(distance)))
			end
		elseif distance > settings.alertDistance + 10 then
			alertedPlayers[player] = nil
		end
	end

	hudLabel.Text = string.format(
		'<font color="#8C94AF">%s</font> <font color="#3470F0">%d/%d</font>   <font color="#8C94AF">%s</font> <font color="#E23440">%d</font>',
		translate("PLAYERS"), #players, playersService.MaxPlayers, translate("NEAR"), nearCount
	)
	hudLabel.Visible = settings.hudEnabled
end

-- Auto loot.

---Return a part that represents the position of a loot bag.
---@param bag Instance
function getBagPart(bag)
	if bag:IsA("BasePart") then
		return bag
	end

	if bag:IsA("Model") then
		return bag.PrimaryPart or bag:FindFirstChildWhichIsA("BasePart", true)
	end

	return nil
end

-- Inventory.

---Resolve the game modules needed to read the inventory.
function loadInventoryModules()
	if inventoryModules then
		return inventoryModules
	end

	-- Drop identity so the game modules cannot see executor globals.
	local success, result = pcall(function()
		setthreadidentity(2)

		local playerScripts = localPlayer:WaitForChild("PlayerScripts", 5)
		local controllers = playerScripts.Client.Controllers
		local modules = {
			state = require(controllers.StateController),
			veri = require(replicatedStorage.Shared.Veri),
			remote = replicatedStorage:WaitForChild("NetRemotes", 5):WaitForChild("InvMove", 5),
		}

		setthreadidentity(8)
		return modules
	end)

	pcall(setthreadidentity, 8)

	if success then
		inventoryModules = result
	end

	return inventoryModules
end

---Return the inventory containers table.
function getInventory()
	local modules = loadInventoryModules()
	if not modules then
		return nil
	end

	local inventory = modules.state.Get("Inventory")
	if type(inventory) ~= "table" then
		return nil
	end

	return inventory, modules
end

---Return the footprint of an item inside a container.
function getFootprint(container, def, rotated)
	if container.Kind == "Slots" then
		return 1, 1
	end

	if rotated then
		return def.H, def.W
	end

	return def.W, def.H
end

function getDef(veri, id)
	return veri.Esya(id) or { W = 1, H = 1, Stack = 1, Rarity = 0 }
end

function markCells(grid, x, y, width, height)
	for cellY = y, y + height - 1 do
		grid[cellY] = grid[cellY] or {}
		for cellX = x, x + width - 1 do
			grid[cellY][cellX] = true
		end
	end
end

function isFree(grid, x, y, width, height)
	for cellY = y, y + height - 1 do
		for cellX = x, x + width - 1 do
			if grid[cellY] and grid[cellY][cellX] then
				return false
			end
		end
	end

	return true
end

---Build a cell map of a container, ignoring one item.
function buildGrid(container, veri, ignoreUid)
	local grid = {}

	for uid, item in pairs(container.Items) do
		if uid == ignoreUid then continue end

		local width, height = getFootprint(container, getDef(veri, item.Id), item.R)
		markCells(grid, item.X, item.Y, width, height)
	end

	return grid
end

---Find a free spot, laying items horizontally whenever possible.
---@return number?, number?, boolean?
function findSpot(container, grid, def, reverse)
	local rotations = { false }
	if container.Kind == "Grid" and def.W ~= def.H then
		rotations = def.H > def.W and { true, false } or { false, true }
	end

	for _, rotated in ipairs(rotations) do
		local width, height = getFootprint(container, def, rotated)
		local maxX, maxY = container.W - width + 1, container.H - height + 1

		for row = 1, maxY do
			local y = reverse and (maxY - row + 1) or row
			for column = 1, maxX do
				local x = reverse and (maxX - column + 1) or column
				if isFree(grid, x, y, width, height) then
					return x, y, rotated
				end
			end
		end
	end

	return nil, nil, nil
end

---Return the items of a container, including the open external one.
function getContainer(modules, name)
	if name == "External" then
		local external = modules.state.Get("External")
		return type(external) == "table" and external.Container or nil
	end

	local inventory = modules.state.Get("Inventory")
	return type(inventory) == "table" and inventory[name] or nil
end

---Send one move and wait until the server applied it.
function sendMove(modules, sourceName, uid, targetName, x, y, rotated)
	modules.remote:FireServer(sourceName, uid, targetName, x, y, rotated)

	local deadline = os.clock() + 1.5
	while os.clock() < deadline do
		task.wait(0.1)

		local source = getContainer(modules, sourceName)
		local target = getContainer(modules, targetName)
		local moved = target and target.Items[uid]
		if moved and moved.X == x and moved.Y == y and (moved.R == true) == rotated then
			return true
		end

		-- A merged stack removes the source uid.
		if source and not source.Items[uid] then
			return true
		end
	end

	return false
end

---Return a partial stack that can absorb the item.
function findStack(container, veri, item, ignoreUid)
	local def = getDef(veri, item.Id)
	if (def.Stack or 1) <= 1 then
		return nil, nil
	end

	for uid, other in pairs(container.Items) do
		if uid ~= ignoreUid and other.Id == item.Id and other.Count < def.Stack
			and other.Iss == item.Iss and other.Kit == item.Kit then
			return other, uid
		end
	end

	return nil, nil
end

---Combine partial stacks so they use fewer cells.
function mergeStacks(modules)
	local moves = 0

	for _ = 1, 30 do
		local backpack = getContainer(modules, "Backpack")
		if not backpack then break end

		local merged = false
		for uid, item in pairs(backpack.Items) do
			local def = getDef(modules.veri, item.Id)
			if item.Count >= (def.Stack or 1) then continue end

			local other = findStack(backpack, modules.veri, item, uid)
			if not other or other.Count + item.Count > def.Stack then continue end
			if failedMoves[uid] and os.clock() < failedMoves[uid] then continue end

			if sendMove(modules, "Backpack", uid, "Backpack", other.X, other.Y, other.R == true) then
				moves = moves + 1
				merged = true
			else
				failedMoves[uid] = os.clock() + 20
			end

			task.wait(0.25)
			break
		end

		if not merged then break end
	end

	return moves
end

---Compute a tidy layout that groups items by category and size.
function planLayout(backpack, veri, byCategory)
	local list = {}

	for uid, item in pairs(backpack.Items) do
		local def = getDef(veri, item.Id)
		table.insert(list, {
			uid = uid,
			id = tostring(item.Id),
			def = def,
			category = byCategory and tostring(def.Category) or "",
			area = def.W * def.H,
			tall = math.min(def.W, def.H),
		})
	end

	table.sort(list, function(a, b)
		if a.category ~= b.category then return a.category > b.category end
		if a.tall ~= b.tall then return a.tall > b.tall end
		if a.area ~= b.area then return a.area > b.area end
		if a.id ~= b.id then return a.id < b.id end
		return a.uid < b.uid
	end)

	local grid = {}
	for _, entry in ipairs(list) do
		local x, y, rotated = findSpot(backpack, grid, entry.def)
		if not x then
			return nil
		end

		entry.x, entry.y, entry.rotated = x, y, rotated
		entry.width, entry.height = getFootprint(backpack, entry.def, rotated)
		markCells(grid, x, y, entry.width, entry.height)
	end

	return list
end

---Return true when the item already sits on the planned spot.
function isPlaced(item, entry)
	return item and item.X == entry.x and item.Y == entry.y and (item.R == true) == entry.rotated
end

---Rearrange the backpack into the planned layout.
function sortBag()
	local inventory, modules = getInventory()
	if not inventory or not inventory.Backpack then
		return 0
	end

	local moves = mergeStacks(modules)
	local backpack = getContainer(modules, "Backpack")
	if not backpack then
		return moves
	end

	-- Drop category grouping if it wastes too much room.
	local plan = planLayout(backpack, modules.veri, true) or planLayout(backpack, modules.veri, false)
	if not plan then
		return moves
	end

	for index, entry in ipairs(plan) do
		for _ = 1, 8 do
			backpack = getContainer(modules, "Backpack")
			local item = backpack and backpack.Items[entry.uid]
			if not item or isPlaced(item, entry) then break end

			-- An identical item already on the spot can simply take this slot.
			local swapped = false
			for later = index + 1, #plan do
				local other = backpack.Items[plan[later].uid]
				if plan[later].id == entry.id and isPlaced(other, entry) then
					plan[later].uid, entry.uid = entry.uid, plan[later].uid
					swapped = true
					break
				end
			end
			if swapped then break end

			local target = {}
			markCells(target, entry.x, entry.y, entry.width, entry.height)

			local blockerUid, blocker = nil, nil
			for uid, other in pairs(backpack.Items) do
				if uid == entry.uid then continue end

				local width, height = getFootprint(backpack, getDef(modules.veri, other.Id), other.R)
				for y = other.Y, other.Y + height - 1 do
					for x = other.X, other.X + width - 1 do
						if target[y] and target[y][x] then
							blockerUid, blocker = uid, other
						end
					end
				end
				if blocker then break end
			end

			if blocker then
				-- Park the blocker away from finished slots, bottom-right first.
				local grid = buildGrid(backpack, modules.veri, blockerUid)
				markCells(grid, entry.x, entry.y, entry.width, entry.height)
				for done = 1, index - 1 do
					markCells(grid, plan[done].x, plan[done].y, plan[done].width, plan[done].height)
				end

				local x, y, rotated = findSpot(backpack, grid, getDef(modules.veri, blocker.Id), true)
				if not x or not sendMove(modules, "Backpack", blockerUid, "Backpack", x, y, rotated) then
					break
				end
			elseif not sendMove(modules, "Backpack", entry.uid, "Backpack", entry.x, entry.y, entry.rotated) then
				break
			end

			moves = moves + 1
			task.wait(0.25)
		end
	end

	return moves
end

---Move one item into the backpack, or the pockets when allowed.
function storeItem(modules, sourceName, uid, item, targets)
	local def = getDef(modules.veri, item.Id)

	for _, targetName in ipairs(targets) do
		local container = getContainer(modules, targetName)
		if not container then continue end

		local stack = findStack(container, modules.veri, item)
		if stack and stack.Count + item.Count <= def.Stack then
			return sendMove(modules, sourceName, uid, targetName, stack.X, stack.Y, stack.R == true)
		end

		local x, y, rotated = findSpot(container, buildGrid(container, modules.veri), def)

		-- Tidy the backpack once to open up room.
		if not x and targetName == "Backpack" and sortBag() > 0 then
			container = getContainer(modules, targetName)
			x, y, rotated = findSpot(container, buildGrid(container, modules.veri), def)
		end

		if x then
			return sendMove(modules, sourceName, uid, targetName, x, y, rotated)
		end
	end

	return false
end

---Move every pocket item into the backpack.
function moveToBag()
	local inventory, modules = getInventory()
	if not inventory or not inventory.Pockets or not inventory.Backpack then
		return 0
	end

	local uids = {}
	for uid, item in pairs(inventory.Pockets.Items) do
		local def = getDef(modules.veri, item.Id)
		table.insert(uids, { uid = uid, area = def.W * def.H })
	end

	table.sort(uids, function(a, b)
		if a.area ~= b.area then return a.area > b.area end
		return a.uid < b.uid
	end)

	local moved = 0

	for _, entry in ipairs(uids) do
		local pockets = getContainer(modules, "Pockets")
		local item = pockets and pockets.Items[entry.uid]
		if not item then continue end
		if failedMoves[entry.uid] and os.clock() < failedMoves[entry.uid] then continue end

		if storeItem(modules, "Pockets", entry.uid, item, { "Backpack" }) then
			moved = moved + 1
		else
			failedMoves[entry.uid] = os.clock() + 20
		end

		task.wait(0.25)
	end

	return moved
end

---Run bag tasks once.
---@param doBag boolean
---@param doSort boolean
function organize(doBag, doSort)
	if organizing or looting then
		return
	end

	organizing = true

	local success, error = pcall(function()
		local inventory = getInventory()
		if not inventory then
			return setStatus(translate("Inventory not ready"))
		end

		if not inventory.Backpack then
			return setStatus(translate("No backpack equipped"))
		end

		local moved = doBag and moveToBag() or 0
		local sorted = doSort and sortBag() or 0

		if moved + sorted > 0 then
			setStatus(string.format(translate("Bag: moved %d, sorted %d"), moved, sorted))
		end
	end)

	if not success then
		warn(error)
	end

	organizing = false
end

-- Loot filter.

---Return true when the item passes the selected rarity filter.
function isWanted(def)
	if def.Type == "Cash" then
		return settings.takeCash
	end

	return settings["lootRarity" .. math.clamp(def.Rarity or 1, 1, 6)] == true
end

function getFilterKey()
	local key = tostring(settings.takeCash)
	for index = 1, #RARITY_NAMES do
		key = key .. tostring(settings["lootRarity" .. index])
	end

	return key
end

---Take only the wanted items of the open loot bag, rarest first.
function takeWanted(modules)
	local skipped = {}
	local taken = 0
	local deadline = os.clock() + 30
	local graceUntil = os.clock() + 3

	while running and settings.lootEnabled and os.clock() < deadline do
		local external = modules.state.Get("External")
		if type(external) ~= "table" or external.TitleKey ~= "object.LootBag" or type(external.Container) ~= "table" then
			break
		end

		-- The server may need a moment before it allows taking items.
		if not external.CanTake then
			if os.clock() > graceUntil then break end
			task.wait(0.2)
			continue
		end

		local hidden, bestUid, bestItem, bestRarity = false, nil, nil, -1
		for uid, item in pairs(external.Container.Items) do
			-- Masked ids start with "?" until the server reveals them.
			if string.sub(item.Id, 1, 1) == "?" then
				hidden = true
				continue
			end

			local def = getDef(modules.veri, item.Id)
			if not skipped[uid] and isWanted(def) and (def.Rarity or 0) > bestRarity then
				bestUid, bestItem, bestRarity = uid, item, def.Rarity or 0
			end
		end

		if bestUid then
			if storeItem(modules, "External", bestUid, bestItem, { "Backpack", "Pockets" }) then
				taken = taken + 1
			else
				skipped[bestUid] = true
				setStatus(translate("No room for an item"))
			end

			task.wait(0.25)
		elseif hidden then
			task.wait(0.2)
		else
			break
		end
	end

	return taken
end

---Trigger a prompt through the engine so no keyboard input is simulated.
---@param prompt ProximityPrompt
function holdPrompt(prompt)
	local lineOfSight = prompt.RequiresLineOfSight
	prompt.RequiresLineOfSight = false

	prompt:InputHoldBegin()
	task.wait(prompt.HoldDuration + 0.1)
	prompt:InputHoldEnd()

	prompt.RequiresLineOfSight = lineOfSight
end

---Open a bag, loot by rarity, then close it.
---@param prompt ProximityPrompt
function lootBag(prompt)
	local modules = loadInventoryModules()
	if not modules then
		return
	end

	local netRemotes = replicatedStorage:FindFirstChild("NetRemotes")
	local closeRemote = netRemotes and netRemotes:FindFirstChild("InvCloseExternal")

	looting = true
	local opened = false

	local success, error = pcall(function()
		holdPrompt(prompt)

		local deadline = os.clock() + 1.5
		while os.clock() < deadline and type(modules.state.Get("External")) ~= "table" do
			task.wait(0.1)
		end

		local external = modules.state.Get("External")
		if type(external) ~= "table" or external.TitleKey ~= "object.LootBag" then
			return
		end

		opened = true
		setStatus(string.format(translate("Looted %d item(s)"), takeWanted(modules)))
	end)

	-- Close the bag even when something failed above.
	if type(modules.state.Get("External")) == "table" and closeRemote then
		closeRemote:FireServer()
	end

	if not success then
		warn(error)
	end

	looting = false
	return opened
end

---Loop that loots nearby bags.
function lootLoop()
	while running do
		task.wait(0.25)

		if not settings.lootEnabled or looting or organizing then
			continue
		end

		local modules = loadInventoryModules()
		if not modules or type(modules.state.Get("External")) == "table" then
			continue
		end

		local character = localPlayer.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		if not hrp then
			continue
		end

		for _, bag in ipairs(collectionService:GetTagged(LOOT_TAG)) do
			local part = getBagPart(bag)
			local last = lootedBags[bag]
			if not part or (last and last.filter == getFilterKey() and os.clock() - last.time < 45) then
				continue
			end

			if (part.Position - hrp.Position).Magnitude > settings.lootRange then
				continue
			end

			local prompt = bag:FindFirstChild(PROMPT_NAME, true)
			if not prompt then
				continue
			end

			lootedBags[bag] = { time = os.clock(), filter = getFilterKey() }
			-- Retry soon when the bag did not open.
			if not lootBag(prompt) then
				lootedBags[bag].time = os.clock() - 42
			end
			break
		end
	end
end

---Loop that keeps the bag organized.
function inventoryLoop()
	while running do
		task.wait(1.5)

		if not (settings.autoBag or settings.autoSort) or organizing or looting then
			continue
		end

		-- Do not touch the inventory while a container or bag is open.
		local modules = loadInventoryModules()
		if modules and type(modules.state.Get("External")) == "table" then
			continue
		end

		organize(settings.autoBag, settings.autoSort)
	end
end

-- Item ESP.

local itemLabels = {}
local bagContents = {}
local lastItemScan = 0

---Describe one item id as name and rarity.
function itemName(def, id)
	local name = def.Name

	-- Some definitions store the name as a table of translations.
	if type(name) == "table" then
		name = name.id or name.en or name.tr
	end

	return type(name) == "string" and name or tostring(id)
end

---Describe one item id as name and rarity.
function describeItem(id)
	local modules = loadInventoryModules()
	if not modules or type(id) ~= "string" or string.sub(id, 1, 1) == "?" then
		return nil
	end

	local def = modules.veri.Esya(id)
	if not def then
		return nil
	end

	local rarity = def.Type == "Cash" and 1 or math.clamp(def.Rarity or 1, 1, 6)
	return { name = itemName(def, id), rarity = rarity }
end

---Remember what an opened bag holds, matched to the closest bag.
function cacheOpenBag()
	local modules = loadInventoryModules()
	local external = modules and modules.state.Get("External")
	local character = localPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp or type(external) ~= "table" or external.TitleKey ~= "object.LootBag" or type(external.Container) ~= "table" then
		return
	end

	local nearest, nearestDist = nil, 35
	for _, bag in ipairs(collectionService:GetTagged(LOOT_TAG)) do
		local part = getBagPart(bag)
		if part and (part.Position - hrp.Position).Magnitude < nearestDist then
			nearest, nearestDist = bag, (part.Position - hrp.Position).Magnitude
		end
	end

	if not nearest then
		return
	end

	local items = {}
	for _, item in pairs(external.Container.Items) do
		local info = describeItem(item.Id)
		if info then
			table.insert(items, info)
		end
	end
	bagContents[nearest] = items
end

---Build the text and color of a bag label from the selected rarities.
function readBag(bag)
	local items = bagContents[bag]
	if not items then
		local single = describeItem(bag:GetAttribute("ItemId") or bag:GetAttribute("Id"))
		items = single and { single } or nil
	end

	if not items then
		local rarity = bag:GetAttribute("Rarity")
		if type(rarity) == "number" then
			items = { { name = translate("Loot Bag"), rarity = math.clamp(rarity, 1, 6) } }
		end
	end

	if not items then
		if settings.itemUnknown then
			return translate("Loot Bag (unopened)"), THEME.text, 1
		end
		return nil
	end

	table.sort(items, function(a, b)
		return a.rarity > b.rarity
	end)

	local lines, best = {}, nil
	for _, info in ipairs(items) do
		if settings["itemRarity" .. info.rarity] and #lines < 4 then
			best = best or info.rarity
			table.insert(lines, string.format("%s [%s]", info.name, translate(RARITY_NAMES[info.rarity])))
		end
	end

	if not best then
		return nil
	end

	return table.concat(lines, "\n"), RARITY_COLORS[best], #lines
end

---Draw the bag labels and refresh their contents a few times per second.
function updateItemEsp()
	local camera = workspace.CurrentCamera
	if not camera or not overlay then
		return
	end

	if os.clock() - lastItemScan >= 0.25 then
		lastItemScan = os.clock()
		pcall(cacheOpenBag)

		local alive = {}
		for _, bag in ipairs(settings.itemEsp and collectionService:GetTagged(LOOT_TAG) or {}) do
			local success, text, color, count = pcall(readBag, bag)
			if not (success and text) then continue end

			local label = itemLabels[bag]
			if not label then
				label = create("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = 1,
					TextStrokeTransparency = 0.2,
					Font = Enum.Font.GothamBold,
					TextSize = 11,
					Visible = false,
					Parent = overlay,
				})
				itemLabels[bag] = label
			end

			label:SetAttribute("Base", text)
			label.TextColor3 = color
			label.Size = UDim2.fromOffset(220, 13 * (count + 1))
			alive[bag] = true
		end

		for bag, label in pairs(itemLabels) do
			if not alive[bag] then
				label:Destroy()
				itemLabels[bag] = nil
			end
		end
	end

	local scale = getScale(camera)
	for bag, label in pairs(itemLabels) do
		local part = getBagPart(bag)
		local distance = part and (part.Position - camera.CFrame.Position).Magnitude
		if not distance or distance > settings.itemMaxDistance then
			label.Visible = false
			continue
		end

		local position, onScreen = project(camera, part.Position, scale)
		label.Position = UDim2.fromOffset(position.X, position.Y)
		label.Text = string.format("%s\n%dm", label:GetAttribute("Base"), math.floor(distance))
		label.Visible = onScreen
	end
end

-- NPC ESP.

local npcLabels = {}
local lastNpcScan = 0

---Label non-player characters by their role.
function updateNpcEsp()
	local camera = workspace.CurrentCamera
	if not camera or not overlay then
		return
	end

	if os.clock() - lastNpcScan >= 6 then
		lastNpcScan = os.clock()

		local alive = {}
		for _, object in ipairs(settings.npcEsp and workspace:GetDescendants() or {}) do
			local model = object:IsA("Humanoid") and object.Parent
			if not model or playersService:GetPlayerFromCharacter(model) then continue end

			local role = roleFromAttributes(model) or matchRole(model.Name) or matchRole(model.Parent.Name) or "CIVILIAN"
			alive[model] = role

			if not npcLabels[model] then
				npcLabels[model] = create("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 1),
					Size = UDim2.fromOffset(180, 14),
					BackgroundTransparency = 1,
					TextStrokeTransparency = 0.2,
					Font = Enum.Font.GothamBold,
					TextSize = 11,
					Visible = false,
					Parent = overlay,
				})
			end
		end

		for model, label in pairs(npcLabels) do
			if alive[model] then
				label:SetAttribute("Role", alive[model])
			else
				label:Destroy()
				npcLabels[model] = nil
			end
		end
	end

	local scale = getScale(camera)
	for model, label in pairs(npcLabels) do
		local part = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local role = label:GetAttribute("Role")
		local shown = (role ~= "POLICE" or settings.showPolice) and (role ~= "CIVILIAN" or settings.showCivilian)
		local distance = part and (part.Position - camera.CFrame.Position).Magnitude
		if not (shown and distance and distance <= settings.itemMaxDistance and humanoid and humanoid.Health > 0) then
			label.Visible = false
			continue
		end

		local position, onScreen = project(camera, part.Position + Vector3.new(0, 3, 0), scale)
		label.Position = UDim2.fromOffset(position.X, position.Y)
		label.TextColor3 = ROLE_COLORS[role] or THEME.red
		label.Text = string.format("[NPC %s] %dm", translate(role), math.floor(distance))
		label.Visible = onScreen
	end
end

-- Config.

---Refresh every UI element from the settings table.
function refreshElements()
	for key, setter in pairs(elements) do
		setter(settings[key])
	end
end

function saveConfig()
	if not (writefile and isfolder and makefolder) then
		return setStatus(translate("Executor has no file support"))
	end

	if not isfolder(CONFIG_FOLDER) then
		makefolder(CONFIG_FOLDER)
	end

	writefile(CONFIG_FILE, httpService:JSONEncode(settings))
	setStatus(translate("Config saved"))
end

function loadConfig()
	if not (isfile and readfile) or not isfile(CONFIG_FILE) then
		return setStatus(translate("No config found"))
	end

	local success, decoded = pcall(function()
		return httpService:JSONDecode(readfile(CONFIG_FILE))
	end)

	if not success or type(decoded) ~= "table" then
		return setStatus(translate("Config is corrupted"))
	end

	-- Only accept known keys that keep the same value type.
	for key, defaultValue in pairs(DEFAULT_SETTINGS) do
		if type(decoded[key]) == type(defaultValue) then
			settings[key] = decoded[key]
		end
	end

	refreshElements()
	setStatus(translate("Config loaded"))
end

function resetConfig()
	for key, value in pairs(DEFAULT_SETTINGS) do
		settings[key] = value
	end

	refreshElements()
	setStatus(translate("Config reset"))
end

-- UI.

---Check whether an input is a click or a tap.
function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

---Check whether a moving input belongs to the pointer that started a drag.
function isSamePointer(input, started)
	if started.UserInputType == Enum.UserInputType.Touch then
		return input == started
	end
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1
end

---Make a target follow the pointer when the handle is dragged.
function makeDraggable(handle, target, onClick)
	local started, origin, startPosition, moved = nil, nil, nil, false

	connect(handle.InputBegan, function(input)
		if not isPress(input) then
			return
		end
		started, origin, startPosition, moved = input, input.Position, target.Position, false
	end)

	connect(userInputService.InputChanged, function(input)
		if not started or not isSamePointer(input, started) then
			return
		end

		local delta = input.Position - origin
		moved = moved or delta.Magnitude > 6

		if moved then
			target.Position = UDim2.new(
				startPosition.X.Scale, startPosition.X.Offset + delta.X,
				startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
			)
		end
	end)

	connect(userInputService.InputEnded, function(input)
		if not started or not isPress(input) or not isSamePointer(input, started) then
			return
		end
		started = nil

		if not moved and onClick then
			onClick()
		end
	end)
end

---Create a left aligned text label.
function createText(parent, text, size, color, position, labelSize)
	return create("TextLabel", {
		Position = position,
		Size = labelSize,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		Font = Enum.Font.Code,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = parent,
	})
end

---Build the base window and return the tab factory.
function buildWindow()
	screenGui = create("ScreenGui", {
		Name = "ReyySC",
		ResetOnSpawn = false,
		DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = (gethui and gethui()) or coreGui,
	})

	local main = create("Frame", {
		Name = "Main",
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(600, 380),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = THEME.background,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Parent = screenGui,
	}, {
		corner(18),
		create("UIStroke", { Color = THEME.stroke, Thickness = 1.5, Transparency = 0.2 }),
	})

	menuFrame = main

	-- Fit the window on small phone screens.
	local scale = create("UIScale", { Parent = main })
	local camera = workspace.CurrentCamera

	local function updateScale()
		local viewport = camera.ViewportSize
		scale.Scale = math.clamp(math.min(viewport.X / 660, viewport.Y / 420), 0.5, 1.1)
	end

	updateScale()
	connect(camera:GetPropertyChangedSignal("ViewportSize"), updateScale)

	local header = create("Frame", {
		Active = true,
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundTransparency = 1,
		Parent = main,
	})

	local dots = {
		{ color = Color3.fromRGB(236, 96, 88), action = function() PotentRush.detach() end },
		{ color = Color3.fromRGB(244, 190, 84), action = function() main.Visible = false end },
		{ color = Color3.fromRGB(96, 200, 104), action = function() main.Position = UDim2.fromScale(0.5, 0.5) end },
	}

	for index, dot in ipairs(dots) do
		local button = create("TextButton", {
			Position = UDim2.fromOffset(20 + (index - 1) * 28, 24),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = dot.color,
			Text = "",
			AutoButtonColor = false,
			Parent = header,
		}, { corner(9) })

		connect(button.Activated, dot.action)
	end

	createText(header, "ReyySC", 21, THEME.text, UDim2.fromOffset(114, 12), UDim2.new(1, -130, 0, 24))
	createText(header, "rob rush city", 15, THEME.muted, UDim2.fromOffset(114, 39), UDim2.new(1, -130, 0, 18))
	makeDraggable(header, main)

	-- Floating button that shows or hides the menu (works on mobile).
	local toggleButton = create("TextButton", {
		Name = "MenuToggle",
		Position = UDim2.new(0, 14, 0.45, 0),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = THEME.pink,
		Text = "R",
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.Code,
		TextSize = 22,
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = screenGui,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		create("UIStroke", { Color = THEME.stroke, Thickness = 2 }),
	})

	makeDraggable(toggleButton, toggleButton, function()
		main.Visible = not main.Visible
	end)

	connect(userInputService.InputBegan, function(input)
		if input.KeyCode == MENU_KEY then
			main.Visible = not main.Visible
		end
	end)

	local sidebar = create("Frame", {
		Position = UDim2.fromOffset(12, 72),
		Size = UDim2.fromOffset(142, 296),
		BackgroundColor3 = THEME.panel,
		BorderSizePixel = 0,
		Parent = main,
	}, { corner(14) })

	local tabList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 1, -40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = sidebar,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})

	statusLabel = create("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -4),
		Size = UDim2.new(1, -12, 0, 28),
		BackgroundTransparency = 1,
		Text = "Ready  |  RShift hide",
		TextColor3 = THEME.muted,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextWrapped = true,
		Parent = sidebar,
	})

	local content = create("Frame", {
		Position = UDim2.fromOffset(166, 70),
		Size = UDim2.fromOffset(424, 300),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = main,
	})

	local tabs = {}

	---Create a tab and return its page.
	---@param name string
	local function addTab(name)
		local button = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundColor3 = THEME.tab,
			BackgroundTransparency = 1,
			Text = name,
			TextColor3 = THEME.muted,
			Font = Enum.Font.Code,
			TextSize = 16,
			AutoButtonColor = false,
			LayoutOrder = #tabs + 1,
			Parent = tabList,
		}, { corner(10) })

		local page = create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = THEME.pink,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			Visible = false,
			Parent = content,
		}, {
			create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			create("UIPadding", { PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		})

		local tab = { button = button, page = page }
		table.insert(tabs, tab)

		local function selectTab()
			for _, other in ipairs(tabs) do
				local active = other == tab
				other.page.Visible = active
				other.button.BackgroundTransparency = active and 0 or 1
				other.button.TextColor3 = active and THEME.text or THEME.muted
			end
		end

		connect(button.Activated, selectTab)

		if #tabs == 1 then
			selectTab()
		end

		return page
	end

	return addTab
end

---Add a small section header.
function addSection(page, text)
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = THEME.pink,
		Font = Enum.Font.Code,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = page,
	})
end

function addRow(page, height)
	return create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = THEME.row,
		BorderSizePixel = 0,
		Parent = page,
	}, { corner(12) })
end

function addLabel(row, text)
	return createText(row, text, 15, THEME.text, UDim2.fromOffset(14, 0), UDim2.new(1, -160, 1, 0))
end

---Add a toggle bound to a settings key.
function addToggle(page, text, key)
	local description = DESCRIPTIONS[key]
	local row = addRow(page, description and 60 or 46)

	if description then
		createText(row, text, 16, THEME.text, UDim2.fromOffset(14, 9), UDim2.new(1, -84, 0, 22))
		createText(row, description, 12, THEME.muted, UDim2.fromOffset(14, 34), UDim2.new(1, -84, 0, 16))
	else
		addLabel(row, text)
	end

	local hitbox = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local pill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(48, 26),
		BackgroundColor3 = THEME.track,
		BorderSizePixel = 0,
		Parent = row,
	}, { corner(13) })

	local knob = create("Frame", {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = pill,
	}, { corner(10) })

	-- Warning sign for features that are easier to detect.
	if key == "noRecoil" or key == "noSpread" or key == "noSway" or key == "instantAds" then
		local warning = createText(row, "⚠", 20, Color3.fromRGB(240, 196, 96), UDim2.new(1, -98, 0.5, -12), UDim2.fromOffset(24, 24))
		warning.TextXAlignment = Enum.TextXAlignment.Center
	end

	local function set(value)
		settings[key] = value
		local info = TweenInfo.new(0.15)
		tweenService:Create(pill, info, { BackgroundColor3 = value and THEME.pink or THEME.track }):Play()
		tweenService:Create(knob, info, { Position = value and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3) }):Play()
	end

	elements[key] = set
	set(settings[key])

	connect(hitbox.Activated, function()
		set(not settings[key])
	end)
end

---Add a slider bound to a settings key.
function addSlider(page, text, key, minValue, maxValue, step)
	local row = addRow(page, 60)
	createText(row, text, 15, THEME.text, UDim2.fromOffset(14, 8), UDim2.new(1, -110, 0, 20))

	local valueLabel = createText(row, "", 14, THEME.text, UDim2.new(1, -94, 0, 8), UDim2.fromOffset(80, 20))
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right

	local hitbox = create("TextButton", {
		Position = UDim2.fromOffset(14, 32),
		Size = UDim2.new(1, -28, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local bar = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = THEME.track,
		BorderSizePixel = 0,
		Parent = hitbox,
	}, { corner(4) })

	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = THEME.pink,
		BorderSizePixel = 0,
		Parent = bar,
	}, { corner(4) })

	local function set(value)
		value = math.clamp(math.floor(value / step + 0.5) * step, minValue, maxValue)
		settings[key] = value
		valueLabel.Text = tostring(value)
		fill.Size = UDim2.fromScale((value - minValue) / (maxValue - minValue), 1)
	end

	elements[key] = set
	set(settings[key])

	local started = nil

	local function update(input)
		local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		set(minValue + (maxValue - minValue) * alpha)
	end

	connect(hitbox.InputBegan, function(input)
		if not isPress(input) then
			return
		end
		started = input
		page.ScrollingEnabled = false
		update(input)
	end)

	connect(userInputService.InputChanged, function(input)
		if started and isSamePointer(input, started) then
			update(input)
		end
	end)

	connect(userInputService.InputEnded, function(input)
		if started and isPress(input) and isSamePointer(input, started) then
			started = nil
			page.ScrollingEnabled = true
		end
	end)
end

---Add a button that cycles through options.
function addCycle(page, text, key, options)
	local row = addRow(page, 46)
	addLabel(row, text)

	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(136, 30),
		BackgroundColor3 = THEME.track,
		TextColor3 = THEME.text,
		Font = Enum.Font.Code,
		TextSize = 13,
		AutoButtonColor = false,
		Parent = row,
	}, { corner(8) })

	local function set(value)
		settings[key] = value
		button.Text = value
	end

	elements[key] = set
	set(settings[key])

	connect(button.Activated, function()
		local index = table.find(options, settings[key]) or 0
		set(options[index % #options + 1])
	end)
end

---Add an action button.
function addButton(page, text, color, callback)
	local background = THEME.row
	if color == THEME.red then
		background = THEME.danger
	elseif color == THEME.track then
		background = THEME.track
	end

	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = background,
		Text = text,
		TextColor3 = THEME.text,
		Font = Enum.Font.Code,
		TextSize = 15,
		AutoButtonColor = true,
		Parent = page,
	}, {
		corner(12),
		create("UIStroke", {
			Color = THEME.pink,
			Thickness = 1,
			Transparency = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})

	connect(button.Activated, callback)
end

local appliedLanguage = nil

---Retranslate the menu whenever the language setting changes.
function applyLanguage()
	if appliedLanguage == settings.language or not screenGui then
		return
	end
	appliedLanguage = settings.language

	local upperKeys = {}
	for key in pairs(INDONESIAN) do
		upperKeys[string.upper(key)] = key
	end

	for _, object in ipairs(screenGui:GetDescendants()) do
		if not (object:IsA("TextLabel") or object:IsA("TextButton")) or object == statusLabel then continue end

		local source = object:GetAttribute("English") or object.Text
		local upperKey = upperKeys[source]
		if INDONESIAN[source] then
			object:SetAttribute("English", source)
			object.Text = translate(source)
		elseif upperKey then
			object:SetAttribute("English", source)
			object.Text = string.upper(translate(upperKey))
		end
	end

	setStatus(translate("Ready  |  RShift hide"))
end

-- Skin changer (visible on this client only).

local SKINS = {
	Gold = { Color3.fromRGB(255, 190, 40), Enum.Material.Metal, 0.35 },
	Silver = { Color3.fromRGB(215, 220, 230), Enum.Material.Metal, 0.4 },
	Diamond = { Color3.fromRGB(150, 230, 255), Enum.Material.Glass, 0.5 },
	Ruby = { Color3.fromRGB(200, 20, 50), Enum.Material.Glass, 0.3 },
	Emerald = { Color3.fromRGB(20, 190, 100), Enum.Material.Glass, 0.3 },
	Sapphire = { Color3.fromRGB(25, 80, 220), Enum.Material.Glass, 0.3 },
	Obsidian = { Color3.fromRGB(18, 18, 24), Enum.Material.Slate, 0.15 },
	Carbon = { Color3.fromRGB(40, 40, 44), Enum.Material.DiamondPlate, 0.1 },
	Wood = { Color3.fromRGB(130, 85, 45), Enum.Material.WoodPlanks, 0 },
	Lava = { Color3.fromRGB(255, 80, 10), Enum.Material.CrackedLava, 0 },
	Ice = { Color3.fromRGB(180, 230, 255), Enum.Material.Ice, 0.25 },
	["Neon Red"] = { Color3.fromRGB(255, 35, 60), Enum.Material.Neon, 0 },
	["Neon Blue"] = { Color3.fromRGB(30, 140, 255), Enum.Material.Neon, 0 },
	["Neon Pink"] = { Color3.fromRGB(255, 60, 200), Enum.Material.Neon, 0 },
	Galaxy = { Color3.fromRGB(90, 40, 170), Enum.Material.ForceField, 0 },
	Rainbow = { nil, Enum.Material.Neon, 0 },
}
local SKIN_NAMES = {
	"Off", "Gold", "Silver", "Diamond", "Ruby", "Emerald", "Sapphire", "Obsidian", "Carbon",
	"Wood", "Lava", "Ice", "Neon Red", "Neon Blue", "Neon Pink", "Galaxy", "Rainbow",
}

local skinned = {}
local lastSkinUpdate = 0

---Put one object back to how the game made it.
function restoreSkin(object)
	local original = skinned[object]
	for property, value in pairs(original) do
		pcall(function()
			object[property] = value
		end)
	end
	skinned[object] = nil
end

---Restore every skinned object.
function restoreAllSkins()
	for object in pairs(skinned) do
		restoreSkin(object)
	end
end

---Change a property while remembering the first value seen.
function override(object, property, value)
	local original = skinned[object]
	if original[property] == nil then
		original[property] = object[property]
	end
	object[property] = value
end

---Apply a preset to a part, mesh or surface.
function paint(object, skin, wanted)
	local color = skin[1] or Color3.fromHSV(os.clock() * 0.2 % 1, 0.9, 1)
	skinned[object] = skinned[object] or {}
	wanted[object] = true

	if object:IsA("BasePart") then
		override(object, "Color", color)
		override(object, "Material", skin[2])
		override(object, "Reflectance", math.max(skin[3], settings.skinReflectance / 100))

		local base = skinned[object].Transparency or object.Transparency
		override(object, "Transparency", math.min(base + settings.skinTransparency / 100, 0.95))
	end

	if not settings.skinHideTexture then
		return
	end

	if object:IsA("MeshPart") then
		override(object, "TextureID", "")
	elseif object:IsA("SpecialMesh") then
		override(object, "TextureId", "")
	elseif object:IsA("UnionOperation") then
		override(object, "UsePartColor", true)
	elseif object:IsA("SurfaceAppearance") then
		override(object, "Parent", nil)
	end
end

---Paint every visible piece of a model.
function paintModel(root, skin, wanted)
	local objects = root:GetDescendants()
	table.insert(objects, root)

	for _, object in ipairs(objects) do
		-- Fully invisible parts are hitboxes and helpers.
		local hidden = object:IsA("BasePart") and not skinned[object] and object.Transparency >= 1
		if hidden then continue end

		if object:IsA("BasePart") or object:IsA("SpecialMesh") or object:IsA("SurfaceAppearance") then
			pcall(paint, object, skin, wanted)
		end
	end

	-- Detached surfaces are no longer descendants, so keep them tracked.
	for object, original in pairs(skinned) do
		if original.Parent and original.Parent:IsDescendantOf(root) then
			wanted[object] = true
		end
	end
end

---Keep the selected skins on the character, weapon and vehicle.
function updateSkins()
	if settings.skinWeapon == "Off" and settings.skinVehicle == "Off" and settings.skinClothes == "Off"
		and settings.skinBody == "Off" and not next(skinned) then
		return
	end

	if os.clock() - lastSkinUpdate < 0.1 then
		return
	end
	lastSkinUpdate = os.clock()

	local wanted = {}
	local character = localPlayer.Character
	local camera = workspace.CurrentCamera

	if character then
		local weapon, clothes, body = SKINS[settings.skinWeapon], SKINS[settings.skinClothes], SKINS[settings.skinBody]

		for _, child in ipairs(character:GetChildren()) do
			if (child:IsA("Tool") or child:IsA("Model")) and child.Name ~= "Morph" and weapon then
				paintModel(child, weapon, wanted)
			elseif child:IsA("Accessory") and clothes then
				paintModel(child, clothes, wanted)
			elseif child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and body then
				paintModel(child, body, wanted)
			end
		end

		-- First person view models live under the camera.
		if weapon and camera then
			for _, child in ipairs(camera:GetChildren()) do
				if child:IsA("Model") then
					paintModel(child, weapon, wanted)
				end
			end
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local model = humanoid and humanoid.SeatPart and humanoid.SeatPart:FindFirstAncestorOfClass("Model")
		while model and model.Parent ~= workspace and model.Parent:IsA("Model") do
			model = model.Parent
		end

		local vehicle = SKINS[settings.skinVehicle]
		if model and vehicle then
			for _, object in ipairs(model:GetDescendants()) do
				local passenger = object:FindFirstAncestorWhichIsA("Model")
				local isCharacter = passenger and passenger:FindFirstChildOfClass("Humanoid")
				if object:IsA("BasePart") and not isCharacter and (skinned[object] or object.Transparency < 1) then
					pcall(paint, object, vehicle, wanted)
					for _, child in ipairs(object:GetChildren()) do
						if child:IsA("SpecialMesh") or child:IsA("SurfaceAppearance") then
							pcall(paint, child, vehicle, wanted)
						end
					end
				end
			end
			for object, original in pairs(skinned) do
				if original.Parent and original.Parent:IsDescendantOf(model) then
					wanted[object] = true
				end
			end
		end
	end

	for object in pairs(skinned) do
		if not wanted[object] then
			restoreSkin(object)
		end
	end
end

---Turn every skin category off.
function resetSkins()
	for _, key in ipairs({ "skinWeapon", "skinVehicle", "skinClothes", "skinBody" }) do
		elements[key]("Off")
	end
	restoreAllSkins()
end

-- Weapon mods.

GUN_MODS = {
	{ setting = "noRecoil", words = { "recoil", "camerakick", "camkick", "viewkick", "gunkick", "geritepme", "sekme" } },
	{ setting = "noSpread", words = { "spread", "bloom", "inaccuracy", "sacilma" } },
	{ setting = "noSway", words = { "sway" } },
	{ setting = "instantAds", words = { "adstime", "aimtime", "aimdowntime", "aimduration", "adsduration" }, value = 0.01 },
}
gunOriginals = {}
gunState = { signature = "", lastScan = 0, lastTool = nil }

---Check if a table key belongs to a weapon mod.
function matchesMod(key, mod)
	if type(key) ~= "string" then
		return false
	end

	local lower = string.gsub(string.lower(key), "_", "")
	for _, word in ipairs(mod.words) do
		if string.find(lower, word, 1, true) then
			return true
		end
	end
	return false
end

---Write one value into a table that may be frozen.
function writeStat(holder, key, value)
	local frozen = isreadonly(holder)
	if frozen then
		setreadonly(holder, false)
	end
	rawset(holder, key, value)
	if frozen then
		setreadonly(holder, true)
	end
end

---Change one stat, walking nested stat tables.
function patchStat(holder, key, mod, depth)
	local value = rawget(holder, key)
	local kind = typeof(value)

	if kind == "table" and depth < 3 then
		for child in next, value do
			patchStat(value, child, mod, depth + 1)
		end
		return
	end

	local target = nil
	if mod.value then
		-- Only shorten timers, never lengthen them.
		if kind == "number" and value > mod.value then
			target = mod.value
		end
	elseif kind == "number" and value ~= 0 then
		target = 0
	elseif kind == "Vector3" and value ~= Vector3.zero then
		target = Vector3.zero
	elseif kind == "Vector2" and value ~= Vector2.zero then
		target = Vector2.zero
	elseif kind == "NumberRange" and value.Max ~= 0 then
		target = NumberRange.new(0)
	end

	if target == nil then
		return
	end

	local saved = gunOriginals[mod.setting]
	saved[holder] = saved[holder] or {}
	if saved[holder][key] == nil then
		saved[holder][key] = value
	end
	writeStat(holder, key, target)
end

---Find loaded gun stat tables and apply every enabled mod.
function scanRecoil()
	-- Ask for another pass later if one is still running.
	if gunState.busy then
		gunState.signature = nil
		return
	end
	gunState.lastScan = os.clock()

	local active = {}
	for _, mod in ipairs(GUN_MODS) do
		if settings[mod.setting] then
			gunOriginals[mod.setting] = gunOriginals[mod.setting] or {}
			table.insert(active, mod)
		end
	end

	if #active == 0 then
		return
	end

	gunState.busy = true
	for index, object in ipairs(getgc(true)) do
		if index % 3000 == 0 then
			task.wait()
			if gunState.stopped then break end
		end

		if type(object) ~= "table" or object == settings or object == DEFAULT_SETTINGS or object == INDONESIAN then continue end

		pcall(function()
			for key in next, object do
				for _, mod in ipairs(active) do
					if settings[mod.setting] and matchesMod(key, mod) then
						patchStat(object, key, mod, 0)
					end
				end
			end
		end)
	end

	gunState.busy = false

	-- A mod may have been switched off while the scan was waiting.
	for _, mod in ipairs(active) do
		if (gunState.stopped or not settings[mod.setting]) and gunOriginals[mod.setting] then
			restoreRecoil(mod.setting)
		end
	end

	local count = 0
	for _, saved in pairs(gunOriginals) do
		for _, values in pairs(saved) do
			for _ in pairs(values) do
				count = count + 1
			end
		end
	end

	if count == 0 then
		return setStatus(translate("Gun data not found, equip a gun"))
	end
	setStatus(string.format(translate("Weapon mods: %d values"), count))
end

---Give the game back the values of one mod, or of all mods.
function restoreRecoil(setting)
	for name, saved in pairs(gunOriginals) do
		if setting and name ~= setting then continue end

		for holder, values in pairs(saved) do
			pcall(function()
				for key, value in pairs(values) do
					writeStat(holder, key, value)
				end
			end)
		end
		gunOriginals[name] = nil
	end
end

---Apply on toggle and rescan when another weapon is equipped.
function updateRecoil()
	local signature = ""
	for _, mod in ipairs(GUN_MODS) do
		if settings[mod.setting] then
			signature = signature .. mod.setting
		elseif gunOriginals[mod.setting] then
			restoreRecoil(mod.setting)
		end
	end

	local toggled = signature ~= gunState.signature
	gunState.signature = signature

	if signature == "" then
		return
	end

	local character = localPlayer.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	local elapsed = os.clock() - gunState.lastScan
	local changed = tool ~= gunState.lastTool and elapsed > 1

	-- Guns load their stats late, so also rescan now and then.
	if not toggled and not changed and elapsed < 60 then
		return
	end

	gunState.lastTool = tool
	gunState.lastScan = os.clock()
	task.spawn(scanRecoil)
end

-- Character morph (visible on this client only).

local morph = { model = nil, character = nil, active = false, hidden = {}, built = "" }

---Remove the morph model and show the character again.
function clearMorph()
	if morph.model then
		morph.model:Destroy()
		morph.model = nil
	end
	for part in pairs(morph.hidden) do
		if part:IsA("Decal") then
			part.Transparency = morph.hidden[part]
		else
			part.LocalTransparencyModifier = 0
		end
	end
	table.clear(morph.hidden)
end

---Create a weld that holds the parts where they currently are.
function makeWeld(part0, part1)
	local weld = Instance.new("Weld")
	weld.Part0 = part0
	weld.Part1 = part1
	weld.C0 = part0.CFrame:ToObjectSpace(part1.CFrame)
	weld.Parent = part1
	return weld
end

---Turn off physics so the part is visual only.
function makeCosmetic(part)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
end

---Index the joints of the real character by name.
function getMotors(root)
	local motors = {}
	for _, object in ipairs(root:GetDescendants()) do
		if object:IsA("Motor6D") and object.Name ~= "Root" and object.Name ~= "RootJoint" then
			motors[object.Name] = object
		end
	end
	return motors
end

---Build two simple legs that can swing while moving.
function makeLegs(model, hrp, color, ground, length, scale)
	local legs = {}
	for _, side in ipairs({ -1, 1 }) do
		local hip = CFrame.new(side * 0.4 * scale, -ground + length, 0)

		local leg = Instance.new("Part")
		leg.Size = Vector3.new(0.35 * scale, length, 0.35 * scale)
		leg.Color = color
		leg.Material = Enum.Material.SmoothPlastic
		leg.CFrame = hrp.CFrame * hip * CFrame.new(0, -length / 2, 0)
		makeCosmetic(leg)
		leg.Parent = model

		local foot = Instance.new("Part")
		foot.Size = Vector3.new(0.5 * scale, 0.25 * scale, 0.9 * scale)
		foot.Color = color
		foot.Material = Enum.Material.SmoothPlastic
		foot.CFrame = leg.CFrame * CFrame.new(0, -length / 2 + 0.12 * scale, -0.25 * scale)
		makeCosmetic(foot)
		foot.Parent = model

		makeWeld(leg, foot)
		table.insert(legs, { weld = makeWeld(hrp, leg), hip = hip, length = length, side = side })
	end
	return legs
end

---Load the chosen asset and attach it to the character.
function buildMorph(character)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local id = string.match(settings.morphId, "%d+")
	if not (hrp and humanoid and id) then
		return
	end

	local success, objects = pcall(game.GetObjects, game, "rbxassetid://" .. id)
	if not success or not objects[1] then
		return setStatus(translate("Model failed to load"))
	end

	local model = Instance.new("Model")
	model.Name = "Morph"
	for _, object in ipairs(objects) do
		object.Parent = model
	end

	-- A model with matching joints can copy the real walk and run animation.
	local realMotors = getMotors(character)
	local rig = {}
	for name, motor in pairs(getMotors(model)) do
		if realMotors[name] then
			table.insert(rig, { source = realMotors[name], target = motor })
		end
	end
	local rigged = #rig >= 2

	-- Free models can carry scripts, so strip them before parenting.
	for _, object in ipairs(model:GetDescendants()) do
		local looseJoint = not rigged and (object:IsA("JointInstance") or object:IsA("WeldConstraint"))
		if object:IsA("LuaSourceContainer") or object:IsA("Humanoid") or object:IsA("Constraint") or looseJoint then
			object:Destroy()
		end
	end

	local parts, main = {}, nil
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("BasePart") then
			table.insert(parts, object)
			if object.Transparency < 1 and (not main or object.Size.Magnitude > main.Size.Magnitude) then
				main = object
			end
		end
	end
	if not main then
		return setStatus(translate("Model failed to load"))
	end

	local color = main.Color
	if rigged then
		main = model:FindFirstChild("HumanoidRootPart", true) or rig[1].target.Part0
	end

	local scale = settings.morphScale / 100
	model:ScaleTo(scale)

	local ground = humanoid.RigType == Enum.HumanoidRigType.R15 and hrp.Size.Y / 2 + humanoid.HipHeight or 3
	local legLength = (not rigged and settings.morphLegs) and 1.6 * scale or 0
	local box, size = model:GetBoundingBox()
	local height = -ground + legLength + size.Y / 2 + settings.morphHeight
	local target = hrp.CFrame * CFrame.new(0, height, 0)

	for _, part in ipairs(parts) do
		part.CFrame = target * box:ToObjectSpace(part.CFrame)
		makeCosmetic(part)
	end

	local joined = {}
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("JointInstance") and object.Part0 and object.Part1 then
			joined[object.Part0], joined[object.Part1] = true, true
		end
	end
	for _, part in ipairs(parts) do
		if part ~= main and not joined[part] then
			makeWeld(main, part)
		end
	end

	local weld = makeWeld(hrp, main)
	local legs = legLength > 0 and makeLegs(model, hrp, color, ground, legLength, scale) or {}

	-- The settings may have changed while the asset was loading.
	if not morph.active or morph.character ~= character then
		return model:Destroy()
	end

	model.Parent = character
	morph.model = model
	morph.pose = { weld = weld, base = weld.C0, legs = legs, rig = rig, phase = 0, clock = os.clock() }
	setStatus(translate("Morph applied"))
end

---Sway the body and swing the legs according to movement speed.
function animateMorph(character)
	local pose = morph.pose
	local hrp = character.HumanoidRootPart
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	local now = os.clock()
	local delta = math.min(now - pose.clock, 0.1)
	pose.clock = now

	if #pose.rig > 0 then
		for _, joint in ipairs(pose.rig) do
			joint.target.Transform = joint.source.Transform
		end
		return
	end

	local velocity = hrp.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	if humanoid and humanoid.SeatPart then
		speed = 0
	end
	local airborne = humanoid and humanoid.FloorMaterial == Enum.Material.Air and not humanoid.SeatPart

	pose.phase = pose.phase + delta * math.min(speed, 30) * 0.65
	local amount = math.clamp(speed / 12, 0, 1)
	local running = math.clamp((speed - 12) / 12, 0, 1)
	local swing = math.sin(pose.phase)

	local bob = math.abs(swing) * (0.15 + running * 0.2) * amount
	local lean = -math.rad(4 * amount + 14 * running)
	local roll = math.rad(6) * swing * amount
	pose.weld.C0 = CFrame.new(0, bob, 0) * pose.base * CFrame.Angles(lean, 0, roll)

	for _, leg in ipairs(pose.legs) do
		local angle = swing * leg.side * math.rad(35 + 25 * running) * amount
		if airborne then
			angle = leg.side * math.rad(25)
		end
		leg.weld.C0 = leg.hip * CFrame.Angles(angle, 0, 0) * CFrame.new(0, -leg.length / 2, 0)
	end
end

---Keep the body hidden and rebuild after respawn or setting changes.
function updateMorph()
	if not morph.active then
		return
	end

	local character = localPlayer.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then
		return
	end

	local signature = settings.morphId .. "/" .. settings.morphScale .. "/" .. settings.morphHeight .. "/" .. tostring(settings.morphLegs)
	if morph.character ~= character or morph.built ~= signature then
		clearMorph()
		morph.body = nil
		morph.character, morph.built = character, signature
		task.spawn(buildMorph, character)
	end

	if not morph.model then
		return
	end

	animateMorph(character)

	if not morph.body or os.clock() - morph.listed >= 0.5 then
		morph.body, morph.listed = character:GetDescendants(), os.clock()
	end

	for _, object in ipairs(morph.body) do
		if object:IsDescendantOf(morph.model) or object:FindFirstAncestorOfClass("Tool") then continue end

		if object:IsA("BasePart") then
			morph.hidden[object] = true
			object.LocalTransparencyModifier = 1
		elseif object:IsA("Decal") then
			morph.hidden[object] = morph.hidden[object] or object.Transparency
			object.Transparency = 1
		end
	end
end

---Turn the morph off.
function removeMorph()
	morph.active = false
	morph.character = nil
	clearMorph()
end

-- Code redeem.

local redeem = { done = {}, busy = false, started = false }

---Find a redeem remote by its name.
function redeem.findRemote()
	for _, object in ipairs(replicatedStorage:GetDescendants()) do
		if not (object:IsA("RemoteEvent") or object:IsA("RemoteFunction")) then continue end

		local name = string.lower(object.Name)
		for _, word in ipairs({ "redeem", "promo", "kode", "usecode", "entercode", "submitcode" }) do
			if string.find(name, word, 1, true) then
				return object
			end
		end
	end
	return nil
end

---Find the code box and its button inside the game menus.
function redeem.findMenu()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	for _, box in ipairs(playerGui and playerGui:GetDescendants() or {}) do
		if not box:IsA("TextBox") then continue end

		local hint = string.lower(box.Name .. " " .. box.PlaceholderText)
		if not (string.find(hint, "code", 1, true) or string.find(hint, "kode", 1, true)) then continue end

		local holder = box.Parent
		for _ = 1, 3 do
			if not holder then break end

			for _, button in ipairs(holder:GetDescendants()) do
				if not button:IsA("GuiButton") then continue end

				local label = string.lower(button.Name .. " " .. (button:IsA("TextButton") and button.Text or ""))
				for _, child in ipairs(button:GetDescendants()) do
					if child:IsA("TextLabel") then
						label = label .. " " .. string.lower(child.Text)
					end
				end

				for _, word in ipairs({ "redeem", "klaim", "claim", "tukar", "submit" }) do
					if string.find(label, word, 1, true) then
						return box, button
					end
				end
			end
			holder = holder.Parent
		end
	end
	return nil
end

---Send one code through the remote or the game menu.
function redeem.send(code, remote)
	if remote then
		-- A remote function may never answer, so do not wait on this thread.
		task.spawn(pcall, function()
			if remote:IsA("RemoteFunction") then
				remote:InvokeServer(code)
			else
				remote:FireServer(code)
			end
		end)
		return true
	end

	local box, button = redeem.findMenu()
	if not box then
		return false
	end

	box.Text = code
	pcall(firesignal, box.FocusLost, false)
	task.wait(0.2)

	for _, signal in ipairs({ button.Activated, button.MouseButton1Click }) do
		if #getconnections(signal) > 0 then
			pcall(firesignal, signal)
			break
		end
	end
	return true
end

---Redeem every saved code once per session.
function redeem.run()
	if redeem.busy then
		return
	end

	local codes = string.split(settings.redeemCodes, ",")
	if not string.match(settings.redeemCodes, "%w") then
		return setStatus(translate("Enter a code first"))
	end

	redeem.busy = true
	local remote = redeem.findRemote()

	for _, raw in ipairs(codes) do
		local code = string.match(raw, "^%s*(.-)%s*$")
		if code == "" or redeem.done[code] then continue end

		local success, sent = pcall(redeem.send, code, remote)
		if not (success and sent) then
			setStatus(translate("Redeem menu not found, open it in game"))
			break
		end

		redeem.done[code] = true
		setStatus(string.format(translate("Sent code: %s"), code))
		task.wait(2)
	end

	redeem.busy = false
end

-- Floating aim switch.

local aimSwitch = {}

---Keep the AIM button and the auto redeem in step with the settings.
function aimSwitch.update()
	if settings.autoRedeem and not redeem.started then
		redeem.started = true
		task.delay(5, redeem.run)
	end

	local button = aimSwitch.button
	if button then
		button.Visible = settings.aimFloatButton
		button.Text = settings.aimEnabled and "AIM: ON" or "AIM: OFF"
		button.BackgroundColor3 = settings.aimEnabled and TEAM_COLOR or THEME.red
	end
end

---Create the button and bind the PC shortcuts.
function aimSwitch.build()
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.6, 0),
		Size = UDim2.fromOffset(78, 32),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Color3.new(1, 1, 1),
		Parent = screenGui,
	}, { corner(8) })
	aimSwitch.button = button

	connect(button.Activated, function()
		elements.aimEnabled(not settings.aimEnabled)
	end)

	connect(userInputService.InputBegan, function(input)
		if userInputService:GetFocusedTextBox() then
			return
		end

		if input.KeyCode == Enum.KeyCode.Q then
			elements.aimEnabled(not settings.aimEnabled)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			aimLatched = not aimLatched
		end
	end)
end

-- Money ESP.

local money = { labels = {} }

---Check if a value name stands for money carried right now.
function money.isKey(name)
	local lower = string.lower(name)
	for _, word in ipairs({ "bank", "total", "earned", "spent", "rank" }) do
		if string.find(lower, word, 1, true) then
			return false
		end
	end
	for _, word in ipairs({ "cash", "money", "carried", "carry", "tunai", "uang", "lootvalue", "bagvalue" }) do
		if string.find(lower, word, 1, true) then
			return true
		end
	end
	return false
end

---Return the cash the game exposes for a player.
---@param player Player
function money.read(player)
	local best = 0
	for _, root in ipairs({ player, player.Character }) do
		for key, value in pairs(root:GetAttributes()) do
			if type(value) == "number" and money.isKey(key) then
				best = math.max(best, value)
			end
		end

		for _, object in ipairs(root:GetDescendants()) do
			if (object:IsA("IntValue") or object:IsA("NumberValue")) and money.isKey(object.Name) then
				best = math.max(best, object.Value)
			end
		end
	end
	return best
end

---Label only the players who are carrying enough cash.
function money.update()
	local camera = workspace.CurrentCamera
	if not camera or not overlay then
		return
	end

	-- Reading every player is costly, so refresh the amounts twice a second.
	if os.clock() - (money.scanned or 0) >= 1.5 then
		money.scanned = os.clock()
		money.amounts = {}
		money.richest = nil

		for _, player in ipairs(playersService:GetPlayers()) do
			if not settings.moneyEsp or player == localPlayer or not player.Character then continue end
			if settings.espTeamCheck and isTeammate(player) then continue end

			local amount = money.read(player)
			if amount < math.max(settings.moneyMin, 1) then continue end

			money.amounts[player] = amount
			if not money.richest or amount > money.amounts[money.richest] then
				money.richest = player
			end
		end

		for player, label in pairs(money.labels) do
			if not money.amounts[player] then
				label:Destroy()
				money.labels[player] = nil
			end
		end
	end

	local scale = getScale(camera)
	for player, amount in pairs(money.amounts or {}) do
		local label = money.labels[player]
		if not label then
			label = create("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.fromOffset(200, 16),
				BackgroundTransparency = 1,
				TextColor3 = Color3.fromRGB(255, 210, 50),
				TextStrokeTransparency = 0,
				Font = Enum.Font.GothamBlack,
				TextSize = 13,
				Visible = false,
				Parent = overlay,
			})
			money.labels[player] = label
		end

		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then
			label.Visible = false
			continue
		end

		local position, onScreen = project(camera, hrp.Position + Vector3.new(0, 4.5, 0), scale)
		local prefix = player == money.richest and translate("RICHEST") .. " " or ""
		label.Text = string.format("%s$%d %s", prefix, amount, player.DisplayName)
		label.Position = UDim2.fromOffset(position.X, position.Y)
		label.Visible = onScreen
	end
end

-- Fast sell.

local seller = { busy = false, handled = false }

---Check that a gui object is really on screen.
function seller.isShown(object)
	while object and not object:IsA("LayerCollector") do
		if object:IsA("GuiObject") and not object.Visible then
			return false
		end
		object = object.Parent
	end
	return object ~= nil and object.Enabled
end

---Find the deal button of the seller menu.
function seller.findButton()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	for _, button in ipairs(playerGui and playerGui:GetDescendants() or {}) do
		if not (button:IsA("GuiButton") and seller.isShown(button)) then continue end

		local text = button:IsA("TextButton") and button.Text or ""
		for _, child in ipairs(button:GetDescendants()) do
			if child:IsA("TextLabel") then
				text = text .. " " .. child.Text
			end
		end

		text = string.lower(text)
		for _, word in ipairs({ "complete deal", "deal", "selesaikan", "transaksi", "jual", "sell" }) do
			if string.find(text, word, 1, true) then
				return button
			end
		end
	end
	return nil
end

---Fire every matching move at once, reserving cells locally.
function seller.moveItems(modules)
	local external = getContainer(modules, "External")
	local grid = buildGrid(external, modules.veri)
	local moved = 0

	for _, sourceName in ipairs({ "Backpack", "Pockets" }) do
		local source = getContainer(modules, sourceName)
		if not source then continue end

		local queue = {}
		for uid, item in pairs(source.Items) do
			local def = getDef(modules.veri, item.Id)
			if def.Type ~= "Cash" and settings["sellRarity" .. math.clamp(def.Rarity or 1, 1, 6)] then
				table.insert(queue, { uid = uid, def = def })
			end
		end

		for _, entry in ipairs(queue) do
			local x, y, rotated = findSpot(external, grid, entry.def)
			if not x then continue end

			local width, height = getFootprint(external, entry.def, rotated)
			markCells(grid, x, y, width, height)
			modules.remote:FireServer(sourceName, entry.uid, "External", x, y, rotated)
			moved = moved + 1
			task.wait(0.05)
		end
	end

	return moved
end

---Move the selected rarities to the seller and confirm the deal.
function seller.run()
	if seller.busy or looting or organizing then
		return
	end

	local modules = loadInventoryModules()
	local external = modules and modules.state.Get("External")
	local button = seller.findButton()
	if type(external) ~= "table" or external.TitleKey == "object.LootBag" or type(external.Container) ~= "table" or not button then
		return setStatus(translate("Open the seller truck first"))
	end

	seller.busy = true
	local success, result = pcall(function()
		local moved = seller.moveItems(modules)
		setStatus(string.format(translate("Moved %d item(s) to sell"), moved))

		if moved > 0 and settings.sellConfirm then
			-- Give the server a moment to register the last move.
			task.wait(0.4)
			for _, signal in ipairs({ button.Activated, button.MouseButton1Click }) do
				if #getconnections(signal) > 0 then
					firesignal(signal)
					break
				end
			end
		end
	end)

	if not success then
		warn(result)
	end
	seller.busy = false
end

---Collect the text that identifies a prompt.
function seller.describe(prompt)
	local text = prompt.ActionText .. " " .. prompt.ObjectText .. " " .. prompt.Name
	local parent = prompt.Parent
	while parent and parent ~= workspace do
		text = text .. " " .. parent.Name
		parent = parent.Parent
	end
	return string.lower(text)
end

---Return the closest prompt in reach, optionally only fence prompts.
function seller.findPrompt(onlyFence)
	local character = localPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end

	-- Walking the whole map is costly, so keep the prompt list for a while.
	if os.clock() - (seller.scanned or 0) >= 5 then
		seller.scanned = os.clock()
		seller.prompts = {}
		for _, object in ipairs(workspace:GetDescendants()) do
			if object:IsA("ProximityPrompt") then
				table.insert(seller.prompts, object)
			end
		end
	end

	local closest, closestDist = nil, math.huge
	for _, prompt in ipairs(seller.prompts) do
		local part = prompt.Parent
		local position = part and (part:IsA("Attachment") and part.WorldPosition
			or part:IsA("BasePart") and part.Position
			or part:IsA("Model") and part:GetPivot().Position)
		if not (position and prompt.Enabled) then continue end

		local distance = (position - hrp.Position).Magnitude
		if distance > math.max(prompt.MaxActivationDistance, 10) or distance >= closestDist then continue end

		if onlyFence then
			local text = seller.describe(prompt)
			if not (string.find(text, "fence", 1, true) or string.find(text, "penadah", 1, true)
				or string.find(text, "sell", 1, true) or string.find(text, "jual", 1, true)) then
				continue
			end
		end

		closest, closestDist = prompt, distance
	end
	return closest
end

---Check for anything that matches the selected rarities.
function seller.hasItems()
	local inventory, modules = getInventory()
	if not inventory then
		return false
	end

	for _, name in ipairs({ "Backpack", "Pockets" }) do
		for _, item in pairs(inventory[name] and inventory[name].Items or {}) do
			local def = getDef(modules.veri, item.Id)
			if def.Type ~= "Cash" and settings["sellRarity" .. math.clamp(def.Rarity or 1, 1, 6)] then
				return true
			end
		end
	end
	return false
end

---Open the fence, sell, then close it again.
function seller.visit(prompt)
	local modules = loadInventoryModules()
	seller.handled = true

	local success, result = pcall(function()
		holdPrompt(prompt)

		local deadline = os.clock() + 2
		while os.clock() < deadline and type(modules.state.Get("External")) ~= "table" do
			task.wait(0.1)
		end

		if type(modules.state.Get("External")) ~= "table" then
			return
		end

		task.wait(0.3)
		seller.run()

		local netRemotes = replicatedStorage:FindFirstChild("NetRemotes")
		local closeRemote = netRemotes and netRemotes:FindFirstChild("InvCloseExternal")
		if closeRemote and settings.sellConfirm then
			task.wait(0.4)
			closeRemote:FireServer()
		end
	end)

	if not success then
		warn(result)
	end
	seller.visiting = false
end

---Sell once each time the seller menu is opened.
function seller.update()
	if not settings.autoSell or os.clock() - (seller.checked or 0) < 0.25 then
		return
	end
	seller.checked = os.clock()

	local modules = loadInventoryModules()
	local external = modules and modules.state.Get("External")
	if seller.visiting then
		return
	end

	if type(external) ~= "table" then
		seller.handled = false

		-- Walking up to the fence is enough to start a sale.
		if modules and not (seller.busy or looting or organizing) and os.clock() - (seller.visited or 0) >= 10 then
			local prompt = seller.findPrompt(true)
			if prompt and seller.hasItems() then
				seller.visited = os.clock()
				seller.visiting = true
				task.spawn(seller.visit, prompt)
			end
		end
		return
	end

	if external.TitleKey == "object.LootBag" then
		return
	end

	if not seller.handled and seller.findButton() then
		seller.handled = true
		task.spawn(seller.run)
	end
end

-- Bag preview.

local preview = {}

---Return the open loot bag contents, if any.
function preview.items()
	local modules = loadInventoryModules()
	local external = modules and modules.state.Get("External")
	if type(external) ~= "table" or external.TitleKey ~= "object.LootBag" or type(external.Container) ~= "table" then
		return nil
	end
	return external.Container.Items, modules
end

---Build one colored row from whatever the client knows about an item.
function preview.describe(modules, item)
	local id = tostring(item.Id)
	local hidden = string.sub(id, 1, 1) == "?"

	-- Some masked entries still carry the real id or a rarity.
	local def = modules.veri.Esya(hidden and string.sub(id, 2) or id)
	local rarity = math.clamp(tonumber(def and def.Rarity or item.Rarity) or 0, 0, 6)

	local text = def and itemName(def, (string.gsub(id, "^%?", ""))) or translate("Not revealed yet")
	if def and (item.Count or item.Amount) then
		text = text .. " x" .. tostring(item.Count or item.Amount)
	end
	if rarity > 0 then
		text = string.format("%s [%s]", text, translate(RARITY_NAMES[rarity]))
	end

	local color = RARITY_COLORS[rarity] or THEME.muted
	local prefix = hidden and "? " or ""
	return string.format('<font color="#%s">%s%s</font>', color:ToHex(), prefix, (string.gsub(text, "[<>&]", ""))), rarity
end

---Show the contents panel while a loot bag is open.
function preview.update()
	if not overlay or os.clock() - (preview.scanned or 0) < 0.2 then
		return
	end
	preview.scanned = os.clock()

	local items, modules = nil, nil
	if settings.lootList then
		items, modules = preview.items()
	end

	if not preview.label then
		preview.label = create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0.3, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromOffset(200, 0),
			BackgroundColor3 = THEME.background,
			BackgroundTransparency = 0.2,
			TextColor3 = THEME.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			RichText = true,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			Visible = false,
			Parent = overlay,
		}, { corner(6) })
	end

	preview.label.Visible = items ~= nil
	if not items then
		return
	end

	local rows = {}
	for _, item in pairs(items) do
		local text, rarity = preview.describe(modules, item)
		table.insert(rows, { text = text, rarity = rarity })
	end
	table.sort(rows, function(a, b)
		return a.rarity > b.rarity
	end)

	local lines = { translate("BAG CONTENTS") }
	for index = 1, math.min(#rows, 18) do
		table.insert(lines, rows[index].text)
	end
	preview.label.Text = table.concat(lines, "\n")
end

---Copy the raw bag data to find what hidden items expose.
function preview.copy()
	local items = preview.items()
	if not items then
		return setStatus(translate("Open a loot bag first"))
	end

	local success, serializer = pcall(function()
		return loadstring(game:HttpGet(
			"https://raw.githubusercontent.com/Awakenchan/GcViewerV2/refs/heads/main/Utility/Data2Code%40Amity.lua"
		))()
	end)
	if success and serializer then
		serializer.setclipboard(items, true)
		setStatus(translate("Item data copied"))
	end
end

---Remove everything this script created.
-- World loot ESP.

local world = { entries = {}, labels = {} }

world.kinds = {
	{ key = "lootVehicle", title = "Vehicle loot", color = Color3.fromRGB(255, 140, 60), words = { "trunk", "bagaj", "bagasi", "glovebox", "torpido" } },
	{ key = "lootCargo", title = "Cargo ESP", color = Color3.fromRGB(70, 200, 255), words = { "cargo", "kargo", "container", "konteyner", "konteiner", "shipment", "airdrop", "freight", "teslimat" } },
	{ key = "lootDropped", title = "Dropped items", color = Color3.fromRGB(120, 255, 140), words = { "dropped", "drop", "pickup", "yerdeki", "dusen", "atilan", "jatuh", "grounditem", "worlditem" } },
	{ key = "lootHouses", title = "House markers", color = Color3.fromRGB(255, 225, 120), words = { "house", "home", "villa", "apartment", "ev", "konut", "bina", "rumah" } },
	{ key = "lootNodes", title = "Loot nodes", color = Color3.fromRGB(215, 140, 255), words = { "loot", "crate", "chest", "safe", "kasa", "dolap", "cekmece", "drawer", "locker", "shelf", "raf", "sandik", "ganimet", "esya", "search", "arama", "ara", "jarah", "jarahan", "cari", "brankas", "lemari", "laci", "peti", "spawn", "register", "atm", "vault" } },
}

---Split a name into lowercase words.
function world.words(text)
	local spaced = string.gsub(text, "(%l)(%u)", "%1 %2")
	local words = {}
	for word in string.gmatch(string.lower(spaced), "%a+") do
		table.insert(words, word)
	end
	return words
end

---Pick the loot category of a text, short words must match exactly.
function world.classify(text)
	local words = world.words(text)
	for _, kind in ipairs(world.kinds) do
		for _, wanted in ipairs(kind.words) do
			for _, word in ipairs(words) do
				if word == wanted or (#wanted >= 4 and string.sub(word, 1, #wanted) == wanted) then
					return kind
				end
			end
		end
	end
	return nil
end

---Return the world position of a model, part or attachment.
function world.position(object)
	if object:IsA("Attachment") then
		return object.WorldPosition
	end
	if object:IsA("BasePart") then
		return object.Position
	end
	if object:IsA("Model") then
		return object:GetPivot().Position
	end
	return nil
end

---Gather everything that describes an object by name.
function world.describe(object, prompt)
	local text = object.Name
	if prompt then
		text = prompt.ActionText .. " " .. prompt.ObjectText .. " " .. text
	end
	for _, tag in ipairs(collectionService:GetTags(object)) do
		text = text .. " " .. tag
	end
	for _, source in ipairs({ object, prompt }) do
		for _, value in pairs(source:GetAttributes()) do
			if type(value) == "string" then
				text = text .. " " .. value
			end
		end
	end

	local parent = object.Parent
	for _ = 1, 3 do
		if not parent or parent == workspace then break end
		text = text .. " " .. parent.Name
		parent = parent.Parent
	end
	return text
end

---Check whether a spawn has nothing left to take.
function world.isEmpty(entry)
	if entry.prompt and not entry.prompt.Enabled then
		return true
	end
	for _, object in ipairs({ entry.object, entry.object.Parent }) do
		if object:GetAttribute("Empty") == true or object:GetAttribute("Looted") == true or object:GetAttribute("Bos") == true then
			return true
		end
	end
	return false
end

---Rebuild the list of loot spots from tags and prompts.
function world.scan()
	local entries = {}
	local players = {}
	for _, player in ipairs(playersService:GetPlayers()) do
		if player.Character then
			players[player.Character] = true
		end
	end

	local function add(object, prompt, kind)
		if entries[object] or not object:IsDescendantOf(workspace) or not world.position(object) then
			return
		end
		local model = object:FindFirstAncestorOfClass("Model")
		if model and players[model] then
			return
		end
		entries[object] = { object = object, prompt = prompt, kind = kind }
	end

	local deathKind = { key = "lootDeathBags", title = "Death bags", color = Color3.fromRGB(255, 80, 90), range = true }
	for _, bag in ipairs(collectionService:GetTagged(LOOT_TAG)) do
		local part = getBagPart(bag)
		if part then
			add(part, bag:FindFirstChildWhichIsA("ProximityPrompt", true), deathKind)
		end
	end

	for _, tag in ipairs(collectionService:GetAllTags()) do
		local kind = tag ~= LOOT_TAG and world.classify(tag)
		if kind then
			for _, object in ipairs(collectionService:GetTagged(tag)) do
				add(object, object:FindFirstChildWhichIsA("ProximityPrompt", true), kind)
			end
		end
	end

	for index, object in ipairs(workspace:GetDescendants()) do
		if index % 2000 == 0 then
			task.wait()
		end

		if object:IsA("ProximityPrompt") then
			local parent = object.Parent
			if not parent or collectionService:HasTag(parent, LOOT_TAG) then continue end

			local kind = world.classify(world.describe(parent, object))
			local model = parent:FindFirstAncestorOfClass("Model")
			if kind and model and model:FindFirstChildWhichIsA("VehicleSeat", true) then
				kind = world.kinds[1]
			end

			if kind then
				add(parent, object, kind)
			end
		elseif object:IsA("Folder") or object:IsA("Model") then
			local kind = world.classify(object.Name)
			if not kind then continue end

			local children = object:IsA("Folder") and object:GetChildren() or { object }
			for _, child in ipairs(children) do
				if (child:IsA("Model") or child:IsA("BasePart")) and not child:FindFirstChildWhichIsA("ProximityPrompt", true) then
					add(child, nil, kind)
				end
			end
		end
	end

	world.entries = entries

	local counts = {}
	for _, entry in pairs(entries) do
		counts[entry.kind.title] = (counts[entry.kind.title] or 0) + 1
	end

	local parts = {}
	for title, count in pairs(counts) do
		table.insert(parts, translate(title) .. " " .. count)
	end
	table.sort(parts)

	local summary = #parts > 0 and table.concat(parts, ", ") or "Loot ESP: 0"
	if summary ~= world.summary then
		world.summary = summary
		setStatus(summary)
	end
end

---Draw the enabled categories within range.
function world.update()
	local camera = workspace.CurrentCamera
	if not camera or not overlay then
		return
	end

	if settings.lootEsp and os.clock() - (world.scanned or 0) >= 12 then
		world.scanned = os.clock()
		if not world.busy then
			world.busy = true
			task.spawn(function()
				local success, result = pcall(world.scan)
				world.busy = false
				if not success then
					warn(result)
				end
			end)
		end
	end

	for object, label in pairs(world.labels) do
		if not (settings.lootEsp and world.entries[object] and object.Parent) then
			label:Destroy()
			world.labels[object] = nil
		end
	end

	if not settings.lootEsp then
		return
	end

	local scale = getScale(camera)
	local drawn = 0
	for object, entry in pairs(world.entries) do
		if not object.Parent then continue end

		local position = world.position(object)
		local distance = (position - camera.CFrame.Position).Magnitude
		local shown = settings[entry.kind.key] and distance <= settings.lootEspRange
			and not (settings.lootHideEmpty and world.isEmpty(entry))

		if shown then
			drawn = drawn + 1
			shown = drawn <= 40
		end

		local label = world.labels[object]
		if not shown then
			if label then
				label.Visible = false
			end
			continue
		end

		if not label then
			label = create("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.fromOffset(160, 26),
				BackgroundTransparency = 1,
				TextColor3 = entry.kind.color,
				TextStrokeTransparency = 0.2,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				Parent = overlay,
			})
			world.labels[object] = label
		end

		local point, onScreen = project(camera, position, scale)
		label.Text = string.format("%s\n%dm", translate(entry.kind.title), math.floor(distance))
		label.Position = UDim2.fromOffset(point.X, point.Y)
		label.Visible = onScreen
	end
end

---Copy tags and prompts so the categories can be tuned.
function world.copy()
	local lines = {}
	for _, tag in ipairs(collectionService:GetAllTags()) do
		table.insert(lines, "TAG " .. tag .. " x" .. #collectionService:GetTagged(tag))
	end

	local seen = {}
	for _, prompt in ipairs(workspace:GetDescendants()) do
		if not (prompt:IsA("ProximityPrompt") and prompt.Parent) then continue end

		local line = world.describe(prompt.Parent, prompt)
		if not seen[line] and #lines < 300 then
			seen[line] = true
			table.insert(lines, "PROMPT " .. line)
		end
	end

	for _, object in ipairs(workspace:GetDescendants()) do
		if object:IsA("Folder") and #lines < 600 then
			local child = object:GetChildren()[1]
			table.insert(lines, "FOLDER " .. object:GetFullName() .. " x" .. #object:GetChildren() .. " " .. (child and child.Name or ""))
		end
	end

	setclipboard(table.concat(lines, "\n"))
	setStatus(translate("Loot data copied"))
end

-- Aim assist.

assist = { lastYaw = nil, lastPitch = nil, movedAt = 0 }

---Nudge the view toward a nearby target, only while the player is aiming.
function updateAimAssist(deltaTime)
	local camera = workspace.CurrentCamera
	if not settings.assistEnabled or not camera or not overlay then
		assist.lastYaw = nil
		return
	end

	local controller = getCameraController()
	if controller and assist.lastYaw then
		-- A change we did not make means the player moved the view.
		local moved = math.abs(controller.GetYaw() - assist.lastYaw) + math.abs(controller.GetPitch() - assist.lastPitch)
		if moved > 0.002 then
			assist.movedAt = os.clock()
		end
	end

	local active = legit.isFiring() or os.clock() - assist.movedAt < 0.25

	-- The full aimbot already owns the view when it has a target.
	local player = active and not aimTarget and getClosestPlayer(settings.assistRadius, true, settings.aimPart)
	local part = player and player.Character and getAimPart(player.Character, settings.aimPart)

	if part then
		local wanted = (part.Position - camera.CFrame.Position).Unit
		local look = camera.CFrame.LookVector
		local angle = math.deg(math.acos(math.clamp(wanted:Dot(look), -1, 1)))
		local alpha = angle > 0.4 and math.min(1, settings.assistStrength * math.min(deltaTime, 0.1) / angle) or 0

		if alpha > 0 and controller then
			local yawDelta = math.atan2(-wanted.X, -wanted.Z) - math.atan2(-look.X, -look.Z)
			yawDelta = (yawDelta + math.pi) % (2 * math.pi) - math.pi
			local pitchDelta = math.asin(math.clamp(wanted.Y, -1, 1)) - math.asin(math.clamp(look.Y, -1, 1))

			local pitch = math.clamp(controller.GetPitch() + pitchDelta * alpha, -1.4, 1.4)
			controller.SetYaw(controller.GetYaw() + yawDelta * alpha, pitch)
		elseif alpha > 0 and mousemoverel and userInputService.MouseEnabled then
			local point, onScreen = camera:WorldToViewportPoint(part.Position)
			if onScreen then
				local offset = (Vector2.new(point.X, point.Y) - camera.ViewportSize / 2) * alpha * 0.5
				mousemoverel(offset.X, offset.Y)
			end
		end
	end

	if controller then
		assist.lastYaw, assist.lastPitch = controller.GetYaw(), controller.GetPitch()
	end
end

-- Boost FPS.

boost = { active = false, saved = setmetatable({}, { __mode = "k" }), connection = nil }

---Change a graphics property and remember what it was.
function boost.set(object, property, value)
	pcall(function()
		local old = object[property]
		if old ~= value then
			boost.saved[object] = boost.saved[object] or {}
			if boost.saved[object][property] == nil then
				boost.saved[object][property] = old
			end
			object[property] = value
		end
	end)
end

---Turn off the expensive look of one object.
function boost.strip(object)
	if object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") or object:IsA("Smoke")
		or object:IsA("Fire") or object:IsA("Sparkles") or object:IsA("PostEffect") then
		boost.set(object, "Enabled", false)
	elseif object:IsA("BasePart") then
		boost.set(object, "CastShadow", false)
	end
end

---Lower the graphics load without freezing while doing it.
function boost.enable()
	boost.active = true
	local lighting = game:GetService("Lighting")
	boost.set(lighting, "GlobalShadows", false)
	for _, object in ipairs(lighting:GetDescendants()) do
		boost.strip(object)
	end

	boost.set(workspace.Terrain, "WaterWaveSize", 0)
	boost.set(workspace.Terrain, "WaterReflectance", 0)
	boost.connection = workspace.DescendantAdded:Connect(boost.strip)

	task.spawn(function()
		for index, object in ipairs(workspace:GetDescendants()) do
			if index % 1500 == 0 then
				task.wait()
			end
			if not boost.active then break end
			boost.strip(object)
		end
	end)
end

---Put every changed property back.
function boost.disable()
	if not boost.active then
		return
	end
	boost.active = false

	if boost.connection then
		boost.connection:Disconnect()
		boost.connection = nil
	end

	for object, values in pairs(boost.saved) do
		for property, value in pairs(values) do
			pcall(function()
				object[property] = value
			end)
		end
	end
	table.clear(boost.saved)
end

---Follow the menu toggle.
function boost.update()
	if settings.boostFps and not boost.active then
		boost.enable()
	elseif not settings.boostFps and boost.active then
		boost.disable()
	end
end

---Reuse the results of costly lookups for a short moment.
function cacheExpensiveReads()
	local weak = { __mode = "k" }

	local readRole = getRole
	local roles = setmetatable({}, weak)
	function getRole(player)
		local entry = roles[player]
		if not entry or os.clock() >= entry.expires then
			entry = { value = readRole(player), expires = os.clock() + 0.5 }
			roles[player] = entry
		end
		return entry.value
	end

	-- A manual mark must show immediately.
	local mark = markTeammate
	function markTeammate()
		mark()
		table.clear(roles)
	end

	local readVest = vest.read
	local vests = setmetatable({}, weak)
	function vest.read(player)
		local entry = vests[player]
		if not entry or entry.character ~= player.Character or os.clock() >= entry.expires then
			local armor, worn = readVest(player)
			entry = { character = player.Character, armor = armor, worn = worn, expires = os.clock() + 0.75 }
			vests[player] = entry
		end
		return entry.armor, entry.worn
	end

	local castRay = squads.isVisible
	local sights = setmetatable({}, weak)
	function squads.isVisible(character, part)
		local entry = sights[part]
		if not entry or os.clock() >= entry.expires then
			entry = { value = castRay(character, part), expires = os.clock() + 0.1 }
			sights[part] = entry
		end
		return entry.value
	end
end

function PotentRush.detach()
	gunState.stopped = true
	boost.disable()
	running = false
	restoreAllSkins()
	restoreRecoil()
	removeMorph()

	for _, connection in ipairs(connections) do
		pcall(connection.Disconnect, connection)
	end

	pcall(function()
		runService:UnbindFromRenderStep("PotentRushRender")
	end)

	if overlayGui then
		overlayGui:Destroy()
	end

	if screenGui then
		screenGui:Destroy()
	end

	shared.PotentRush = nil
end

---Build the menu, hook the events and start the loops.
function PotentRush.init()
	local addTab = buildWindow()

	local espPage = addTab("ESP")
	addSection(espPage, "Performance")
	addToggle(espPage, "Boost FPS", "boostFps")
	addSection(espPage, "Player ESP")
	addToggle(espPage, "Enable ESP", "espEnabled")
	addToggle(espPage, "Box", "espBox")
	addToggle(espPage, "Skeleton", "espSkeleton")
	addToggle(espPage, "Top Tracer", "espTracer")
	addToggle(espPage, "Name", "espName")
	addToggle(espPage, "Distance", "espDistance")
	addToggle(espPage, "Visible Check", "espVisCheck")
	addToggle(espPage, "Team Number + Count", "espSquad")
	addToggle(espPage, "Health Bar", "espHealth")
	addToggle(espPage, "Vest Bar (%)", "espVest")
	addButton(espPage, "Copy Vest Data", THEME.blue, function()
		local lines = {}
		local character = localPlayer.Character
		local objects = character and character:GetDescendants() or {}
		table.insert(objects, localPlayer)
		table.insert(objects, character)
		for _, object in ipairs(objects) do
			for key, value in pairs(object:GetAttributes()) do
				table.insert(lines, object.Name .. " @" .. key .. "=" .. tostring(value))
			end
		end
		setclipboard(table.concat(lines, "\n"))
		setStatus(translate("Vest data copied"))
	end)
	addToggle(espPage, "Hide Teammates", "espTeamCheck")
	addSlider(espPage, "Max Distance", "espMaxDistance", 100, 5000, 50)

	addSection(espPage, "Team")
	addToggle(espPage, "Same Roblox Team = Friend", "teamRoblox")
	addButton(espPage, "Mark Team / Enemy (screen center)", THEME.blue, function()
		markTeammate()
	end)

	addSection(espPage, "Role ESP")
	addToggle(espPage, "Show Police", "showPolice")
	addToggle(espPage, "Show Civilians", "showCivilian")
	addToggle(espPage, "NPC ESP", "npcEsp")
	addButton(espPage, "Copy Role Data", THEME.blue, copyRoleData)

	addSection(espPage, "Rich Player ESP")
	addToggle(espPage, "Enable Money ESP", "moneyEsp")
	addSlider(espPage, "Minimum Cash ($)", "moneyMin", 0, 50000, 500)

	addSection(espPage, "Item ESP")
	addToggle(espPage, "Enable Item ESP", "itemEsp")
	addToggle(espPage, "Show Unopened Bags", "itemUnknown")
	addSlider(espPage, "Item Max Distance", "itemMaxDistance", 50, 3000, 50)
	for index, rarityName in ipairs(RARITY_NAMES) do
		addToggle(espPage, rarityName, "itemRarity" .. index)
	end

	local aimPage = addTab("Aimbot")
	addSection(aimPage, "Aimbot")
	addToggle(aimPage, "Enable Aimbot", "aimEnabled")
	addToggle(aimPage, "Show FOV Circle", "aimShowFov")
	addSlider(aimPage, "FOV Radius", "aimRadius", 30, 500, 5)
	addSlider(aimPage, "Smoothness", "aimSmooth", 1, 20, 1)
	addCycle(aimPage, "Aim Part", "aimPart", { "Head", "HumanoidRootPart" })
	addCycle(aimPage, "Aim Key", "aimKey", { "Always", "RMB Toggle", "MouseButton2", "MouseButton1" })
	addToggle(aimPage, "Wall Check", "aimWallCheck")
	addToggle(aimPage, "Team Check", "teamCheck")
	addToggle(aimPage, "Ignore Civilians", "aimIgnoreCivilian")
	addToggle(aimPage, "Sticky Target", "aimSticky")
	addToggle(aimPage, "Ignore Knocked", "aimIgnoreKnocked")
	addToggle(aimPage, "Aim At Vehicles", "aimVehicleTargets")
	addToggle(aimPage, "Prediction", "aimPrediction")
	addSlider(aimPage, "Prediction Strength", "aimPredStrength", 0, 200, 10)

	addSection(aimPage, "Aim Assist")
	addToggle(aimPage, "Enable Aim Assist", "assistEnabled")
	addSlider(aimPage, "Assist Strength", "assistStrength", 5, 60, 5)
	addSlider(aimPage, "Assist Radius", "assistRadius", 30, 200, 10)

	addSection(aimPage, "Auto Fire")
	addToggle(aimPage, "Auto Fire In FOV", "autoFireEnabled")
	addSlider(aimPage, "Fire Delay (ms)", "autoFireDelay", 50, 500, 10)
	addSlider(aimPage, "Fire Distance (m)", "autoFireDistance", 10, 600, 10)

	addCycle(aimPage, "Aim Method", "aimMethod", { "Auto", "Mouse", "Camera" })
	addSlider(aimPage, "PC Mouse Speed (%)", "aimMouseSpeed", 10, 200, 10)
	addToggle(aimPage, "Show AIM Button", "aimFloatButton")
	addToggle(aimPage, "Legit Mode", "aimLegit")
	addSlider(aimPage, "Reaction Delay (ms)", "aimReaction", 0, 500, 25)
	addSlider(aimPage, "Max Turn Speed (deg/s)", "aimMaxSpeed", 40, 600, 20)
	addToggle(aimPage, "Only While Shooting", "aimOnlyFiring")
	aimSwitch.build()

	addSection(aimPage, "Weapon")
	addToggle(aimPage, "No Recoil (All Guns)", "noRecoil")
	addToggle(aimPage, "No Spread", "noSpread")
	addToggle(aimPage, "No Sway", "noSway")
	addToggle(aimPage, "Instant ADS", "instantAds")
	addButton(aimPage, "Rescan Guns", THEME.blue, function()
		task.spawn(scanRecoil)
	end)

	local lootPage = addTab("Loot")
	addSection(lootPage, "Loot ESP")
	addToggle(lootPage, "Loot ESP", "lootEsp")
	addToggle(lootPage, "Loot nodes", "lootNodes")
	addToggle(lootPage, "Cargo ESP", "lootCargo")
	addToggle(lootPage, "Hide empty spawns", "lootHideEmpty")
	addToggle(lootPage, "House markers", "lootHouses")
	addToggle(lootPage, "Dropped items", "lootDropped")
	addToggle(lootPage, "Vehicle loot", "lootVehicle")
	addToggle(lootPage, "Death bags", "lootDeathBags")
	addSlider(lootPage, "Bag range", "lootEspRange", 50, 1000, 50)
	addButton(lootPage, "Copy Loot Data", THEME.blue, world.copy)
	addSection(lootPage, "Auto Loot")
	addToggle(lootPage, "Auto Loot Bags", "lootEnabled")
	addSlider(lootPage, "Loot Range", "lootRange", 5, 30, 1)
	addSection(lootPage, "Loot Filter")
	addToggle(lootPage, "Cash", "takeCash")
	for index, rarityName in ipairs(RARITY_NAMES) do
		addToggle(lootPage, rarityName, "lootRarity" .. index)
	end

	addSection(lootPage, "Item Preview")
	addToggle(lootPage, "Show Bag Contents", "lootList")
	addButton(lootPage, "Copy Hidden Item Data", THEME.blue, function()
		task.spawn(preview.copy)
	end)

	local miscPage = addTab("Radar")
	addSection(miscPage, "Player Count")
	addToggle(miscPage, "Show Player Count", "hudEnabled")
	addSection(miscPage, "Proximity Alert")
	addToggle(miscPage, "Alert When Player Near", "alertEnabled")
	addToggle(miscPage, "Alert Sound", "alertSound")
	addSlider(miscPage, "Alert Distance", "alertDistance", 10, 300, 5)

	local bagPage = addTab("Inventory")
	addSection(bagPage, "Bag Manager")
	addToggle(bagPage, "Auto Move To Bag", "autoBag")
	addToggle(bagPage, "Auto Sort Bag", "autoSort")
	addButton(bagPage, "Move To Bag Now", THEME.blue, function()
		task.spawn(organize, true, false)
	end)
	addButton(bagPage, "Sort Bag Now", THEME.blue, function()
		task.spawn(organize, false, true)
	end)

	local skinPage = addTab("Skin")
	addSection(skinPage, "Skin Changer")
	addCycle(skinPage, "Weapon Skin", "skinWeapon", SKIN_NAMES)
	addCycle(skinPage, "Vehicle Skin", "skinVehicle", SKIN_NAMES)
	addCycle(skinPage, "Outfit Skin", "skinClothes", SKIN_NAMES)
	addCycle(skinPage, "Body Skin", "skinBody", SKIN_NAMES)
	addToggle(skinPage, "Remove Original Texture", "skinHideTexture")
	addSlider(skinPage, "Extra Transparency (%)", "skinTransparency", 0, 80, 10)
	addSlider(skinPage, "Shine (%)", "skinReflectance", 0, 100, 10)
	addButton(skinPage, "Reset All Skins", THEME.red, resetSkins)

	addSection(skinPage, "Character Morph")
	local morphBox = create("TextBox", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Color3.fromRGB(30, 32, 44),
		PlaceholderText = "Asset ID",
		Text = settings.morphId,
		ClearTextOnFocus = false,
		TextColor3 = THEME.text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Parent = skinPage,
	}, { corner(6) })
	connect(morphBox.FocusLost, function()
		settings.morphId = morphBox.Text
	end)
	addSlider(skinPage, "Morph Size (%)", "morphScale", 25, 300, 25)
	addSlider(skinPage, "Height Offset", "morphHeight", -5, 5, 1)
	addToggle(skinPage, "Add Walking Legs", "morphLegs")
	addButton(skinPage, "Apply Morph", THEME.blue, function()
		settings.morphId = morphBox.Text
		if not string.match(settings.morphId, "%d+") then
			return setStatus(translate("Enter a model asset ID"))
		end
		morph.active = true
		morph.character = nil
	end)
	addButton(skinPage, "Remove Morph", THEME.red, removeMorph)

	local codePage = addTab("Code")
	addSection(codePage, "Redeem Code")
	local codeBox = create("TextBox", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Color3.fromRGB(30, 32, 44),
		PlaceholderText = "CODE1, CODE2",
		Text = settings.redeemCodes,
		ClearTextOnFocus = false,
		TextColor3 = THEME.text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Parent = codePage,
	}, { corner(6) })
	connect(codeBox.FocusLost, function()
		settings.redeemCodes = codeBox.Text
	end)
	addToggle(codePage, "Auto Redeem On Start", "autoRedeem")
	addButton(codePage, "Redeem Now", THEME.blue, function()
		settings.redeemCodes = codeBox.Text
		table.clear(redeem.done)
		task.spawn(redeem.run)
	end)

	local sellPage = addTab("Sell")
	addSection(sellPage, "Sell")
	addToggle(sellPage, "Auto Sell When Truck Opens", "autoSell")
	addToggle(sellPage, "Auto Complete Deal", "sellConfirm")
	for index, rarityName in ipairs(RARITY_NAMES) do
		addToggle(sellPage, rarityName, "sellRarity" .. index)
	end
	addButton(sellPage, "Sell Now", THEME.blue, function()
		task.spawn(seller.run)
	end)
	addButton(sellPage, "Copy Nearest Prompt", THEME.blue, function()
		local prompt = seller.findPrompt(false)
		setclipboard(prompt and seller.describe(prompt) or "no prompt")
		setStatus(translate("Prompt data copied"))
	end)

	local configPage = addTab("Config")
	addSection(configPage, "Config")
	addButton(configPage, "Copy Remote List", THEME.blue, function()
		local lines = {}
		local folder = replicatedStorage:FindFirstChild("NetRemotes")
		for _, object in ipairs(folder and folder:GetDescendants() or {}) do
			table.insert(lines, object.ClassName .. " " .. object.Name)
		end
		setclipboard(table.concat(lines, "\n"))
		setStatus(translate("Remote list copied"))
	end)
	addCycle(configPage, "Language", "language", { "Indonesia", "English" })
	addButton(configPage, "Save Config", THEME.blue, saveConfig)
	addButton(configPage, "Load Config", THEME.blue, loadConfig)
	addButton(configPage, "Reset Default", THEME.track, resetConfig)
	addButton(configPage, "Unload Script", THEME.red, PotentRush.detach)

	buildOverlay()
	buildHud()

	-- Track every player for the ESP.
	for _, player in ipairs(playersService:GetPlayers()) do
		createEsp(player)
	end

	connect(playersService.PlayerAdded, createEsp)
	connect(playersService.PlayerRemoving, function(player)
		alertedPlayers[player] = nil
		removeEsp(player)
	end)

	-- Render ESP and aimbot after the game camera updates.
	cacheExpensiveReads()

	local steps = {
		{ name = "applyLanguage", run = applyLanguage },
		{ name = "scanParty", run = scanParty },
		{ name = "squads.update", run = squads.update },
		{ name = "updateEsp", run = updateEsp },
		{ name = "updateSkins", run = updateSkins },
		{ name = "updateRecoil", run = updateRecoil },
		{ name = "updateMorph", run = updateMorph },
		{ name = "aimSwitch.update", run = aimSwitch.update },
		{ name = "updateItemEsp", run = updateItemEsp },
		{ name = "updateNpcEsp", run = updateNpcEsp },
		{ name = "money.update", run = money.update },
		{ name = "seller.update", run = seller.update },
		{ name = "preview.update", run = preview.update },
		{ name = "world.update", run = world.update },
		{ name = "updateAimbot", run = updateAimbot },
		{ name = "updateHud", run = updateHud },
		{ name = "updateAimAssist", run = updateAimAssist },
		{ name = "boost.update", run = boost.update },
	}

	runService:BindToRenderStep("PotentRushRender", Enum.RenderPriority.Last.Value, function(deltaTime)
		for _, step in ipairs(steps) do
			local success, result = pcall(step.run, deltaTime)

			-- Report a broken step at most once every ten seconds.
			if not success and os.clock() - (step.warned or -10) >= 10 then
				step.warned = os.clock()
				warn(step.name .. ": " .. tostring(result))
			end
		end
	end)

	task.spawn(autoFireLoop)
	task.spawn(lootLoop)
	task.spawn(inventoryLoop)

	-- Load the saved config if one exists.
	if isfile and isfile(CONFIG_FILE) then
		loadConfig()
	end
end

-- Safely initialize the script and handle errors.
---@param error string
function onInitializeError(error)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "ReyySC error",
			Text = tostring(error),
			Duration = 60,
		})
	end)
	warn("Failed to initialize.")
	warn(error)
	warn(debug.traceback())
	PotentRush.detach()
end

shared.PotentRush = PotentRush
xpcall(PotentRush.init, onInitializeError)
