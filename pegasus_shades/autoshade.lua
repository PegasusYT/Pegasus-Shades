local road = {
    [3458]=true, [8838]=true, [6959]=true, [3095]=true,
    [8171]=true, [18450]=true, [8858]=true
}
local panelModel = { [8558]=3458, [18449]=18450 }
local atlas, timer, scanTimer
local models, covers, pending, warned = {}, {}, {}, {}

local function modelFor(base)
    if models[base] ~= nil then return models[base] end
    local id = engineRequestModel("object", base)
    local dff = id and engineImportTXD(atlas, id) and engineLoadDFF("pegasus_shades/"..base..".dff")
    if not dff or not engineReplaceModel(dff, id) then
        if id then engineFreeModel(id) end
        if dff then destroyElement(dff) end
        models[base] = false
        return false
    end
    engineSetModelLODDistance(id, 350)
    models[base] = id
    return id
end

local function isPanel(object)
    local id = getElementID(object) or ""
    return id:find("^c_shade%[") or id:find("^PT Shade ") or id:find("^PT Soffit ")
        or id:find("^BTD [LD] %d+ ")
end

local function remove(object)
    pending[object] = nil
    local state = covers[object]
    if not state then return end
    covers[object] = nil
    if isElement(state.part) then destroyElement(state.part) end
end

local function sync(object, state)
    local part = state.part
    local interior, dimension = getElementInterior(object), getElementDimension(object)
    local alpha = getElementAlpha(object)
    local x,y,z = getObjectScale(object)
    if interior ~= state.interior then
        setElementInterior(part, interior)
        state.interior = interior
    end
    if dimension ~= state.dimension then
        setElementDimension(part, dimension)
        state.dimension = dimension
    end
    if alpha ~= state.alpha then
        setElementAlpha(part, alpha)
        state.alpha = alpha
    end
    if x and (x ~= state.x or y ~= state.y or z ~= state.z) then
        setObjectScale(part, x, y or x, z or x)
        state.x, state.y, state.z = x,y,z
    end
end

local function mount(object, attempt)
    if not atlas or covers[object] or getElementType(object) ~= "object" then return end
    local model = getElementModel(object)
    local base = panelModel[model] or model
    if not road[base] or isPanel(object) then return end
    pending[object] = nil
    local streamed = isElementStreamedIn(object)
    local id = streamed and modelFor(base)
    if id then
        local x,y,z = getElementPosition(object)
        local part = createObject(id, x,y,z, 0,0,0, true)
        if part then
            setElementCollisionsEnabled(part, false)
            setElementDoubleSided(part, true)
            local state = { part = part }
            sync(object, state)
            if attachElements(part, object, 0,0,0, 0,0,0) then
                covers[object] = state
                return
            end
            destroyElement(part)
        end
    end
    attempt = attempt or 0
    if attempt < 3 then
        pending[object] = attempt + 1
    elseif streamed and not warned[base] then
        outputDebugString("[Pegasus Shades] Cannot attach pegasus_shades/"..base..".dff to model "..model, 2)
        warned[base] = true
    end
end

local function updateProperties()
    if next(pending) then
        local batch = pending
        pending = {}
        for base, id in pairs(models) do
            if not id then models[base] = nil end
        end
        for object, attempt in pairs(batch) do
            if isElement(object) then mount(object, attempt) end
        end
    end
    for object, state in pairs(covers) do
        if not isElement(object) or not isElementStreamedIn(object) or isPanel(object) then
            remove(object)
        elseif not isElement(state.part) then
            covers[object] = nil
            mount(object)
        else
            sync(object, state)
        end
    end
end

local function scan()
    for _, object in ipairs(getElementsByType("object", root, true)) do
        if not pending[object] then mount(object, 0) end
    end
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    atlas = engineLoadTXD("pegasus_shades/panels.txd", false)
    if not atlas then
        outputDebugString("[Pegasus Shades] Cannot load pegasus_shades/panels.txd", 2)
        return
    end
    scan()
    scanTimer = setTimer(scan, 500, 1)
    timer = setTimer(updateProperties, 200, 0)
end, false)

addEventHandler("onClientElementStreamIn", root, function() mount(source) end)
addEventHandler("onClientElementStreamOut", root, function() remove(source) end)
addEventHandler("onClientElementDestroy", root, function() remove(source) end)
addEventHandler("onClientElementModelChange", root, function()
    local object = source
    remove(object)
    mount(object)
end)
addEventHandler("onClientResourceStop", resourceRoot, function()
    if scanTimer and isTimer(scanTimer) then killTimer(scanTimer) end
    if timer and isTimer(timer) then killTimer(timer) end
    atlas = nil
    for object in pairs(covers) do remove(object) end
    for _, id in pairs(models) do
        if id then engineFreeModel(id) end
    end
end, false)
