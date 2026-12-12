-- =========================
-- INTERCEPTA + MODIFICA EL SHOOT (CON TOGGLE)
-- Aim Silent
-- =========================
if getgenv().OnlyVisible == nil then
    getgenv().OnlyVisible = true
end

-- TOGGLE
getgenv().ShootModEnabled = not getgenv().ShootModEnabled

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local mt = getrawmetatable(game)

-- Guardamos el original solo una vez
if not getgenv().OldNamecallShoot then
	getgenv().OldNamecallShoot = mt.__namecall
end

local sendingOwn = false

-- Si se está desactivando
if not getgenv().ShootModEnabled then
	setreadonly(mt, false)
	mt.__namecall = getgenv().OldNamecallShoot
	setreadonly(mt, true)
	print("Shoot Modifier: DESACTIVADO")
	return
end

-- Si se está activando
local function isVisible(origin, target)
	if not getgenv().OnlyVisible then return true end

	local direction = target.Position - origin.Position
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Blacklist

	local ignoreList = {}
	for _, plr in pairs(Players:GetPlayers()) do
		if plr.Character then
			table.insert(ignoreList, plr.Character)
		end
	end
	rayParams.FilterDescendantsInstances = ignoreList

	return not Workspace:Raycast(origin.Position, direction, rayParams)
end

local function getMurderer()
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			local knife = plr.Character:FindFirstChild("Knife")
				or (plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Knife"))

			if knife and hrp then
				return hrp
			end
		end
	end
	return nil
end

setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
	local method = getnamecallmethod()
	local args = {...}

	if sendingOwn then
		return getgenv().OldNamecallShoot(self, ...)
	end

	if getgenv().ShootModEnabled
		and method == "FireServer"
		and typeof(self) == "Instance"
		and self.Name == "Shoot" then

		local character = LocalPlayer.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		local murderer = getMurderer()

		if hrp and murderer and isVisible(hrp, murderer) then
			sendingOwn = true

			self:FireServer(
				CFrame.new(hrp.Position, murderer.Position),
				CFrame.new(murderer.Position)
			)

			sendingOwn = false
			print("Shoot modificado →", murderer.Parent.Name)
			return -- bloquea el original
		end
	end

	return getgenv().OldNamecallShoot(self, ...)
end)

setreadonly(mt, true)
print("Shoot Modifier: ACTIVADO")
