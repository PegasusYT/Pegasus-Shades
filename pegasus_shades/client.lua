local bindings = {
    [3458]  = { [3458]  = {"corr_roof1", "Metalox64", "Metal1_128"} },
    [8838]  = { [8838]  = {"corr_roof1", "Metalox64", "Metal1_128"} },
    [6959]  = { [6959]  = {"greyground256128"} },
    [3095]  = { [3095]  = {"sam_camo", "bonyrd_skin2"} },
    [8171]  = { [8171]  = {"ws_runwaytarmac", "white"} },
    [18450] = { [18450] = {"Tar_1line256HV", "pavea256", "BLOCK2", "stormdrain4_nt", "des_facmetal"} },
    [8858]  = { [8858]  = {"ws_traintrax1"}, [88581] = {"ws_traingravel"} },
    [7657]  = { [7657]  = {"Gen_Meshfencing", "steel64"}, [76571] = {"banding3c_64HV", "trespasign1_256"} },
    [3331]  = { [3331]  = {"des_facmetalsoild", "des_factower", "des_facmetal", "des_byframe1"} },
    [3437]  = { [3437]  = {"ballywall01_64"} },
    [2774]  = { [2774]  = {"cj_white_wall2", "CJ_GALVANISED", ""} },
    [3877]  = { [3877]  = {"sfe_arch10", "sfxref_flagpole"}, [38771] = {"sfxref_lite2c"} },
}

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

local sourceCode
local shaders, active = {}, {}
local pending = {}

local function material(key)
    if shaders[key] == nil then
        local fx = dxCreateShader("#define SKIN "..key.."\n"..sourceCode, 6, 0, false, "object")
        shaders[key] = fx or false
        if not fx then
            outputDebugString("[Pegasus Shades] Shader "..key.." unavailable. Keeping original material.", 2)
        end
    end
    return shaders[key]
end

local function detach(object)
    local set = active[object]
    if not set then return end
    for key, names in pairs(set) do
        local fx = shaders[key]
        if fx then
            for _, name in ipairs(names) do
                engineRemoveShaderFromWorldTexture(fx, name, object)
            end
        end
    end
    active[object] = nil
end

local function apply(object)
    if not sourceCode or getElementType(object) ~= "object" then return end
    if not isElementStreamedIn(object) then return detach(object) end
    local model = getElementModel(object)
    local set = bindings[model] or customRoad(object)
    if active[object] == set then return end
    detach(object)
    if not set then return end
    for key, names in pairs(set) do
        local fx = material(key)
        if fx then
            for _, name in ipairs(names) do
                engineApplyShaderToWorldTexture(fx, name, object)
            end
        end
    end
    active[object] = set
end

local function recheckSwaps()
    for object in pairs(pending) do
        pending[object] = nil
        if isElement(object) then apply(object) end
    end
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    local file = fileOpen("pegasus_shades/pegasus.fx", true)
    if file then
        sourceCode = fileRead(file, fileGetSize(file))
        fileClose(file)
    end
    if not sourceCode or sourceCode == "" then
        sourceCode = nil
        outputDebugString("[Pegasus Shades] Cannot read pegasus_shades/pegasus.fx", 1)
        return
    end
    for _, object in ipairs(getElementsByType("object", root, true)) do apply(object) end
end, false)

addEventHandler("onClientElementStreamIn", root, function() apply(source) end)
addEventHandler("onClientElementStreamOut", root, function() detach(source) end)
addEventHandler("onClientElementModelChange", root, function(oldModel, newModel)
    detach(source)
    apply(source)
    if custom[oldModel] and not bindings[newModel] and getElementType(source) == "object"
        and (getElementID(source) or ""):match("^BTD [LD] %d+ ") then
        if not next(pending) then setTimer(recheckSwaps, 100, 1) end
        pending[source] = true
    end
end)
addEventHandler("onClientElementDestroy", root, function()
    active[source] = nil
end)
addEventHandler("onClientResourceStop", resourceRoot, function()
    for object in pairs(active) do
        if isElement(object) then detach(object) end
    end
    for _, fx in pairs(shaders) do
        if isElement(fx) then destroyElement(fx) end
    end
end, false)
