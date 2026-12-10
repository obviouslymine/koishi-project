local EvilFunctions = {}

local LogService = game:GetService("LogService")

for _, Connection in getconnections(LogService.MessageOut) do
    if not Connection then continue end

    local Function = Connection.Function
    if not Function then continue end
    
	table.insert(EvilFunctions, Function)
end

for _, Function in filtergc("function", {IgnoreExecutor = true, Name = "detectSuspiciousObjects"}) do

    table.insert(EvilFunctions, Function)
end

for _, Function in filtergc("function", {IgnoreExecutor = true}) do
	if not Function then continue end
	if iscclosure(Function) then continue end

	local Constants = debug.getconstants(Function)

	for _, Constant in Constants do
		if Constant ~= "The current thread cannot call \'SaveScriptProfilingData\' (lacking capability RobloxScript)" then continue end

        table.insert(EvilFunctions, Function)
	end
end


for _, Function in filtergc("function", {IgnoreExecutor = true, Name = "a"}) do
    table.insert(EvilFunctions, Function)
end

for _, Function in EvilFunctions do
	if not isfunctionhooked(Function) then
    	hookfunction(Function, function() return end)
	end
end

print("DONE, removed " .. tostring(#EvilFunctions) .. " functions.")
