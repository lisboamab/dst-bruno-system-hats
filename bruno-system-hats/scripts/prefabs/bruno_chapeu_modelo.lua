-- Entidade invisível presa ao esqueleto que "veste" o chapéu, como o boneco de neve do jogo.
-- A animação só tem o símbolo "swap_hat", já alinhado ao crânio em cada pose.

local assets =
{
    Asset("ANIM", "anim/bruno_chapeu_esqueleto.zip"),
    Asset("ANIM", "anim/skeletons.zip"),
}

local prefabs = { "minerhatlight" }

local function RegistrarDestaque(inst)
    local pai = inst.entity:GetParent()
    if pai ~= nil then
        pai.highlightchildren = pai.highlightchildren or {}
        table.insert(pai.highlightchildren, inst)
    end
end

local function OnRemoveEntity(inst)
    local pai = inst.entity:GetParent()
    if pai ~= nil and pai.highlightchildren ~= nil then
        table.removearrayvalue(pai.highlightchildren, inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("bruno_chapeu_esqueleto")
    inst.AnimState:SetBuild("skeletons") -- não tem swap_hat: nada aparece até vestir
    inst.AnimState:PlayAnimation("idle1")
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("equipmentmodel") -- o jogo desliga os efeitos ativos dos itens em modelos
    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    if not TheNet:IsDedicated() then
        inst.OnRemoveEntity = OnRemoveEntity
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = RegistrarDestaque
        return inst
    end

    inst.RegistrarDestaque = RegistrarDestaque
    inst.persists = false

    inst:AddComponent("inventory")
    inst.components.inventory.maxslots = 0

    return inst
end

return Prefab("bruno_chapeu_modelo", fn, assets, prefabs)
