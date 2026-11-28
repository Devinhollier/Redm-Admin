function DecodeJson(str)
    if type(str) ~= "string" or str == "" then
        return {}
    end

    local ok, res = pcall(json.decode, str)
    if ok and type(res) == "table" then
        return res
    end

    print(("[STRP_ADMIN] Failed to decode JSON: %s"):format(tostring(str)))
    return {}
end

function EncodeJson(tbl)
    if type(tbl) ~= "table" then
        return "{}"
    end

    local ok, res = pcall(json.encode, tbl)
    if ok and type(res) == "string" then
        return res
    end

    print(("[STRP_ADMIN] Failed to encode JSON: %s"):format(tostring(tbl)))
    return "{}"
end

function DebugPrint(...)
    if Config.Debug then
        print("[DEBUG]", ...)
    end
end

function Trim(str)
    if str == nil then return "" end
    str = tostring(str)
    return str:match("^%s*(.-)%s*$")
end

function FormatDateOnly(dateStr)
    if type(dateStr) ~= "string" or dateStr == "" then
        return "N/A"
    end

    local y, m, d = dateStr:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if not y then
        return dateStr
    end

    return ("%s/%s/%s"):format(d, m, y)
end