local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent

local info1 = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
local info2 = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)

local UIAnimations = {}

function UIAnimations.AnimateSpinner(scope, spinner: GuiObject)
	local rotationTween

	local function stopAnimation()
		if rotationTween then
			rotationTween:Cancel()
			rotationTween = nil
		end
	end

	local function startAnimation()
		stopAnimation()

		local tweenInfo = TweenInfo.new(10, Enum.EasingStyle.Linear) -- 5 seconds for a slow spin

		local function createTween()
			rotationTween = TweenService:Create(spinner, tweenInfo, { Rotation = spinner.Rotation + 360 })

			local connection
			connection = rotationTween.Completed:Connect(function()
				connection:Disconnect()
				-- Check if the spinner is still valid and in the game tree
				if spinner and spinner.Parent and spinner:IsDescendantOf(game) then
					createTween()
				else
					stopAnimation()
				end
			end)

			rotationTween:Play()
		end

		createTween()
	end

	-- Add the cleanup function to the scope
	table.insert(scope, stopAnimation)

	scope:Hydrate(spinner)({
		[OnEvent("AncestryChanged")] = function()
			if spinner:IsDescendantOf(game) then
				startAnimation()
			else
				stopAnimation()
			end
		end,
	})

	-- Initial start if already in game
	if spinner:IsDescendantOf(game) then
		startAnimation()
	end
end

function UIAnimations.AnimateButtonPress(scope, button: GuiButton)
	local clickTween, hoverTween
	local ogSize = button.Size

	scope:Hydrate(button)({
		[OnEvent("MouseButton1Down")] = function()
			if clickTween then
				clickTween:Cancel()
			end
			clickTween = TweenService:Create(button, info2, {
				Size = UDim2.fromScale(ogSize.X.Scale * 0.9, ogSize.Y.Scale * 0.9),
			})
			clickTween:Play()
		end,
		[OnEvent("MouseButton1Up")] = function()
			if clickTween then
				clickTween:Cancel()
			end
			clickTween = TweenService:Create(button, info2, {
				Size = ogSize,
			})
			clickTween:Play()
		end,

		[OnEvent("MouseEnter")] = function()
			if hoverTween then
				hoverTween:Cancel()
			end
			hoverTween = TweenService:Create(button, info1, {
				Size = UDim2.fromScale(ogSize.X.Scale * 1.05, ogSize.Y.Scale * 1.05),
			})
			hoverTween:Play()
		end,
		[OnEvent("MouseLeave")] = function()
			if clickTween then
				clickTween:Cancel()
			end
			clickTween = TweenService:Create(button, info2, {
				Size = ogSize,
			})
			clickTween:Play()
		end,
	})
end

return UIAnimations
