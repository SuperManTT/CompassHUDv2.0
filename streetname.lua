local streetName = {}

-- Configuration. Please be careful when editing. It does not check for errors.
streetName.show = true
streetName.position = {x = 0.5, y = 0.02, centered = true}
streetName.textSize = 0.35
streetName.textColour = {r = 255, g = 255, b = 255, a = 255}
-- End of configuration


Citizen.CreateThread(function()
    local lastStreetA = 0
    local lastStreetB = 0
    local lastStreetName = ""
    
    while streetName.show do
        -- 从 Wait(0) 改为 Wait(250)，降低更新频率
        Wait(250)
        
        local playerPos = GetEntityCoords(GetPlayerPed(-1), true)
        local streetA, streetB = Citizen.InvokeNative(0x2EB41072B4C1E4C0, playerPos.x, playerPos.y, playerPos.z, Citizen.PointerValueInt(), Citizen.PointerValueInt())
        
        -- 只有当街道真正变化时，才更新缓存的名称
        if not ((streetA == lastStreetA or streetA == lastStreetB) and (streetB == lastStreetA or streetB == lastStreetB)) then
            lastStreetA = streetA
            lastStreetB = streetB
            
            local street = {}
            if lastStreetA ~= 0 then
                table.insert(street, GetStreetNameFromHashKey(lastStreetA))
            end
            if lastStreetB ~= 0 then
                table.insert(street, GetStreetNameFromHashKey(lastStreetB))
            end
            lastStreetName = table.concat(street, " & ")
        end
    end
end)

-- 单独开一个渲染线程，保证画面流畅
Citizen.CreateThread(function()
    while streetName.show do
        Wait(0)
        if lastStreetName ~= "" then
            drawText(lastStreetName, streetName.position.x, streetName.position.y, {
                size = streetName.textSize,
                colour = streetName.textColour,
                outline = true,
                centered = streetName.position.centered
            })
        end
    end
end)