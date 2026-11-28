RegisterNetEvent('strp_admin:achat', function (message)
    local src = source
    local admin = Admin.Require(src, "achat")

    if not admin then
        AdminOnlyMsg()
        return
    end

    admin:AChat(message)
end)

RegisterNetEvent('strp_admin:schat', function(message)
    local src = source
    local admin = Admin.Require(src, "schat")

    if not admin then
        AdminOnlyMsg()
        return
    end

    

    admin:SChat(message)
end)

RegisterNetEvent('strp_admin:abchatServer', function(message)
    local src = source
    local admin = Admin.Require(src, "abchat")

    if not admin then
        AdminOnlyMsg()
        return
    end

    

    admin:AbChat(message)
end)

RegisterNetEvent('strp_admin:ebchatServer', function(message)
    local src = source
    local admin = Admin.Require(src, "ebchat")

    if not admin then
        AdminOnlyMsg()
        return
    end

    

    admin:EbChat(message)
end)

RegisterNetEvent('strp_admin:hideAchat', function()
    local src = source
    local admin = Admin.Require(src, "hideachat")

    if not admin then
        AdminOnlyMsg()
        return
    end

    

    admin:HideAChat()
end)