local bindings = {
    [3458]  = { [3458]  = {"*"} },
    [8838]  = { [8838]  = {"*"} },
    [6959]  = { [6959]  = {"greyground256128"} },
    [3095]  = { [3095]  = {"sam_camo", "bonyrd_skin2"} },
    [8171]  = { [8171]  = {"ws_runwaytarmac", "white"} },
    [18450] = { [18450] = {"*"} },
    [8858]  = { [8858]  = {"ws_traintrax1"}, [88581] = {"ws_traingravel"} },
    [7657]  = { [7657]  = {"Gen_Meshfencing", "steel64"}, [76571] = {"banding3c_64HV", "trespasign1_256"} },
    [3331]  = { [3331]  = {"des_facmetalsoild", "des_factower", "des_facmetal", "des_byframe1"} },
    [3437]  = { [3437]  = {"ballywall01_64"} },
    [2774]  = { [2774]  = {"cj_white_wall2", "CJ_GALVANISED", ""} },
    [3877]  = { [3877]  = {"sfe_arch10", "sfxref_flagpole"}, [38771] = {"sfxref_lite2c"} },
}

bindings[8558] = bindings[3458]
bindings[18449] = bindings[18450]

local custom = {}
for _, key in ipairs({3458, 8838, 3095, 34580, 30950}) do
    custom[key] = { [key] = {"btd_metal"} }
end
local function customRoad(object)
    local id = getElementID(object)
    local tone = id and id:match("^BTD ([LD]) %d+ ")
    if not tone then return end
    local x1,y1,_,x2,y2 = getElementBoundingBox(object)
    if not x1 then return end
    local w, l = x2-x1, y2-y1
    if l > 30 then
        if w > 35 and w < 45 then return custom[34580] end
        if w > 8 and w < 12 then return custom[30950] end
    elseif math.abs(l-8.98) < .1 and math.abs(w-8.98) < .1 then
        return custom[3095]
    elseif math.abs(l-5.122) < .1 then
        if math.abs(w-33.396) < .1 then return custom[8838] end
        if tone == "L" and math.abs(w-40.396) < .1 then return custom[3458] end
    end
end

local shaders, active, pending, warned = {}, {}, {}, {}
local ready, timer, announced, scanTimer
local apply

local function retryPending()
    timer = nil
    local batch = pending
    pending = {}
    for key, fx in pairs(shaders) do
        if not fx then shaders[key] = nil end
    end
    for object, attempt in pairs(batch) do
        if isElement(object) then apply(object, attempt) end
    end
end

local function retry(object, attempt)
    if attempt >= 3 then return end
    pending[object] = attempt + 1
    if not timer then timer = setTimer(retryPending, 350, 1) end
end

local function detach(object)
    pending[object] = nil
    local set = active[object]
    if not set then return end
    for key, names in pairs(set) do
        for _, name in ipairs(names) do
            engineRemoveShaderFromWorldTexture(shaders[key], name, object)
        end
    end
    active[object] = nil
end

apply = function(object, attempt)
    if not ready or active[object] or getElementType(object) ~= "object" then return end
    local model = getElementModel(object)
    if not isElementStreamedIn(object) then
        if bindings[model] or (getElementID(object) or ""):match("^BTD [LD] %d+ ") then
            retry(object, attempt)
        end
        return
    end
    local set = bindings[model] or customRoad(object)
    if not set then
        if (getElementID(object) or ""):match("^BTD [LD] %d+ ") then retry(object, attempt) end
        return
    end
    pending[object] = nil
    local bound, complete = {}, true
    for key, names in pairs(set) do
        if shaders[key] == nil then
            shaders[key] = dxCreateShader("pegasus_shades/pegasus.fx", {SKIN=tostring(key)}, 6, 0, false, "object") or false
        end
        local fx = shaders[key]
        for _, name in ipairs(names) do
            if fx and engineApplyShaderToWorldTexture(fx, name, object) then
                bound[key] = bound[key] or {}
                table.insert(bound[key], name)
            else
                complete = false
                if attempt == 3 and not warned[key] then
                    local reason = fx and "Cannot bind texture " .. name or "Cannot compile pegasus.fx"
                    outputDebugString("[Pegasus Shades] "..reason.." for model "..model, 2)
                    warned[key] = true
                end
            end
        end
    end
    if next(bound) then active[object] = complete and set or bound end
    if not complete and attempt < 3 then
        detach(object)
        retry(object, attempt)
    elseif complete and not announced then
        announced = true
        outputDebugString("[Pegasus Shades] Shader applied to model "..model, 3)
    end
end

local function scan()
    for _, object in ipairs(getElementsByType("object", root, true)) do
        if not pending[object] then apply(object, 0) end
    end
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    ready = true
    outputDebugString("[Pegasus Shades] v1.2 loaded", 3)
    scan()
    scanTimer = setTimer(scan, 500, 1)
end, false)

addEventHandler("onClientElementStreamIn", root, function() apply(source, 0) end)
addEventHandler("onClientElementStreamOut", root, function() detach(source) end)
addEventHandler("onClientElementModelChange", root, function()
    detach(source)
    apply(source, 0)
end)
addEventHandler("onClientElementDestroy", root, function()
    active[source], pending[source] = nil, nil
end)
addEventHandler("onClientResourceStop", resourceRoot, function()
    ready = false
    if scanTimer and isTimer(scanTimer) then killTimer(scanTimer) end
    if timer and isTimer(timer) then killTimer(timer) end
    for object in pairs(active) do
        if isElement(object) then detach(object) end
    end
    for _, fx in pairs(shaders) do
        if fx then destroyElement(fx) end
    end
end, false)
