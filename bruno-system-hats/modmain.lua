-- Morreu, mas Passa Bem (Bruno System Hats)
-- Esqueletos usam itens de cabeça como enfeite.

local _G = GLOBAL
local ACTIONS = _G.ACTIONS
local EQUIPSLOTS = _G.EQUIPSLOTS
local STRINGS = _G.STRINGS

PrefabFiles = { "bruno_chapeu_modelo" }

local ESQUELETOS =
{
    "skeleton", "skeleton_player",
    "skeleton_notplayer", "skeleton_notplayer_1", "skeleton_notplayer_2",
    "scorched_skeleton",
}

--------------------------------------------------------------------------
-- Textos: português se o jogo estiver em português, inglês nos demais.

local tradutor = _G.rawget(_G, "LanguageTranslator")
local idioma = tradutor ~= nil and tradutor.defaultlang or nil
local pt = idioma == "pt" or idioma == "br"

--------------------------------------------------------------------------
-- Ações

local function EsqueletoDe(act)
    local alvo = act.target
    return alvo ~= nil and alvo:IsValid() and alvo.components.bruno_chapeu or nil
end

local por = AddAction("BRUNO_POR_CHAPEU", pt and "Colocar chapéu" or "Put Hat On", function(act)
    local chapeu = EsqueletoDe(act)
    return chapeu ~= nil and act.invobject ~= nil and chapeu:Colocar(act.invobject, act.doer)
end)
por.priority = 1
por.strfn = function(act)
    return act.target ~= nil and act.target:HasTag("bruno_com_chapeu") and "TROCAR" or nil
end
STRINGS.ACTIONS.BRUNO_POR_CHAPEU =
{
    GENERIC = pt and "Colocar chapéu" or "Put Hat On",
    TROCAR = pt and "Trocar chapéu" or "Swap Hat",
}

local tirar = AddAction("BRUNO_TIRAR_CHAPEU", pt and "Tirar chapéu" or "Take Hat Off", function(act)
    local chapeu = EsqueletoDe(act)
    return chapeu ~= nil and chapeu:Tirar(act.doer)
end)
tirar.priority = 1

-- Item de cabeça na mão, clique no esqueleto.
AddComponentAction("USEITEM", "equippable", function(inst, doer, target, actions, right)
    if target:HasTag("bruno_esqueleto") and
        inst.replica.equippable ~= nil and
        inst.replica.equippable:EquipSlot() == EQUIPSLOTS.HEAD
    then
        table.insert(actions, ACTIONS.BRUNO_POR_CHAPEU)
    end
end)

-- Botão direito no esqueleto com chapéu.
AddComponentAction("SCENE", "bruno_chapeu", function(inst, doer, actions, right)
    if right and inst:HasTag("bruno_com_chapeu") then
        table.insert(actions, ACTIONS.BRUNO_TIRAR_CHAPEU)
    end
end)

for _, sg in ipairs({ "wilson", "wilson_client" }) do
    AddStategraphActionHandler(sg, _G.ActionHandler(ACTIONS.BRUNO_POR_CHAPEU, "doshortaction"))
    AddStategraphActionHandler(sg, _G.ActionHandler(ACTIONS.BRUNO_TIRAR_CHAPEU, "doshortaction"))
end

--------------------------------------------------------------------------

for _, prefab in ipairs(ESQUELETOS) do
    AddPrefabPostInit(prefab, function(inst)
        inst:AddTag("bruno_esqueleto")
        if _G.TheWorld.ismastersim then
            inst:AddComponent("bruno_chapeu")
        end
    end)
end
