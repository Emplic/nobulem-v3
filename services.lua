local Services = {}

function Services:Get(...)
    local count = select("#", ...)
    local output = {}
    for index = 1, count do
        output[index] = self[select(index, ...)]
    end
    return (table.unpack or unpack)(output, 1, count)
end

return setmetatable(Services, {
    __index = function(self, name)
        if name == "CurrentCamera" then
            return workspace.CurrentCamera
        end
        if name == "VirtualInputManager" and getvirtualinputmanager then
            local ok, manager = pcall(getvirtualinputmanager)
            if ok and manager then
                rawset(self, name, manager)
                return manager
            end
        end
        local ok, service = pcall(game.GetService, game, name)
        if not ok or not service then return nil end
        rawset(self, name, service)
        return service
    end,
})
