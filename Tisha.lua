-------------------------------------------------------------------------------------------------------------------------------

local Tisha = {}
Tisha.__index = Tisha

-------------------------------------------------------------------------------------------------------------------------------

function Tisha.new()
	return setmetatable({
		tasks = {},
		alive = true,
	}, Tisha)
end

function Tisha.cleanup(item)
	local kind = typeof(item)

	if kind == "RBXScriptConnection" then
		if item.Connected then
			item:Disconnect()
		end

	elseif kind == "thread" then
		pcall(task.cancel, item)

	elseif kind == "Instance" then
		pcall(function()
			item:Destroy()
		end)

	elseif kind == "function" then
		pcall(item)

	elseif kind == "table" then
		for _, method in ipairs({ "Destroy", "destroy", "Disconnect" }) do
			if typeof(item[method]) == "function" then
				pcall(item[method], item)
				return
			end
		end
	end
end

function Tisha:give(item, key)
	if not self.alive then
		Tisha.cleanup(item)
		return item
	end

	if key ~= nil then
		local old = self.tasks[key]
		if old ~= nil and old ~= item then
			Tisha.cleanup(old)
		end

		self.tasks[key] = item
	else
		table.insert(self.tasks, item)
	end

	return item
end

function Tisha:spawn(fn, ...)
	local thread = task.spawn(fn, ...)

	return self:give(thread)
end

function Tisha:remove(key)
	local item = self.tasks[key]

	if item ~= nil then
		self.tasks[key] = nil
		Tisha.cleanup(item)
	end
end

function Tisha:destroy()
	if not self.alive then return end
	self.alive = false

	local items = self.tasks
	self.tasks = {}

	for _, item in pairs(items) do
		Tisha.cleanup(item)
	end
end

-------------------------------------------------------------------------------------------------------------------------------

return Tisha

-------------------------------------------------------------------------------------------------------------------------------
