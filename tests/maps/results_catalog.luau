-- Client Studio check. Synthetic presentation states, never a human match.
local P=game.Players.LocalPlayer
local Maps=require(game.ReplicatedStorage.UmbralShared.Maps)
local holder=Instance.new("Folder")
local view=require(P.PlayerScripts.UmbralClient.Interface).create(holder)
local checked={}
local ok,err=pcall(function()
    local state={phase="results",status="alive",ready=true,participating=true,
        winners={},scores={},goal=10,deadline=110,respawnAt=0,protectedUntil=0,killerName=""}
    for _,entry in Maps do
        state.mapId=entry.id
        view.state(state,P.UserId,true)
        local label=holder.Umbral4.Resultados.Tabla.NombreMapa
        assert(label.Text==string.upper(entry.name),"Results name differs from shared catalog")
        table.insert(checked,{mapId=entry.id,heading=label.Text})
    end
end)
holder:Destroy()
assert(ok,err)
return {ok=true,human=false,syntheticStates=true,results=checked}
