-- Guarda o item de cabeça que enfeita um esqueleto. Só existe no servidor.

local CHAVE = "bruno_chapeu"

local function EhDeCabeca(item)
    return item ~= nil
        and item:IsValid()
        and item.components.inventoryitem ~= nil
        and item.components.itemmimic == nil
        and item.components.equippable ~= nil
        and item.components.equippable.equipslot == EQUIPSLOTS.HEAD
end

local BrunoChapeu = Class(function(self, inst)
    self.inst = inst
    self.modelo = nil
    self.item = nil
    self.luz = nil
    self.estragava = nil

    -- O jogo ainda usa o modelo para desequipar o item que está sumindo: apagar só depois.
    self.aoSumirItem = function() self:Limpar(true) end
    self.aoMudarImagem = function() self:AgendarRevestir() end
    self.aoSumirEsqueleto = function() self:Soltar() end
    inst:ListenForEvent("onremove", self.aoSumirEsqueleto)
end)

function BrunoChapeu:TemChapeu()
    return self.item ~= nil
end

--------------------------------------------------------------------------
-- Desgaste: parado enquanto o item enfeita, retomado ao sair.

function BrunoChapeu:Pausar(estragava)
    local fueled = self.item.components.fueled
    if fueled ~= nil then
        fueled:StopConsuming()
        fueled.rate_modifiers:SetModifier(self.inst, 0, CHAVE)
    end
    local perishable = self.item.components.perishable
    if perishable ~= nil then
        self.estragava = estragava or perishable:IsPerishing()
        perishable:StopPerishing()
    end
end

function BrunoChapeu:Retomar(item)
    if item.components.fueled ~= nil then
        item.components.fueled.rate_modifiers:RemoveModifier(self.inst, CHAVE)
    end
    if item.components.perishable ~= nil and self.estragava then
        item.components.perishable:StartPerishing()
    end
    self.estragava = nil
end

--------------------------------------------------------------------------
-- O jogo apaga o chapéu de minerador em modelos; aqui ele volta a acender.

function BrunoChapeu:Acender()
    local item = self.item
    if item.prefab ~= "minerhat" or item.components.fueled == nil or item.components.fueled:IsEmpty() then
        return
    end
    local skin = item:GetSkinBuild()
    if skin ~= nil then
        self.modelo.AnimState:OverrideItemSkinSymbol("swap_hat", skin, "swap_hat", item.GUID, "hat_miner")
    else
        self.modelo.AnimState:OverrideSymbol("swap_hat", "hat_miner", "swap_hat")
    end
    self.luz = SpawnPrefab("minerhatlight")
    self.luz.entity:SetParent(self.inst.entity)
end

function BrunoChapeu:Apagar()
    if self.luz ~= nil then
        if self.luz:IsValid() then
            self.luz:Remove()
        end
        self.luz = nil
    end
end

--------------------------------------------------------------------------
-- Skin trocada com o item no esqueleto: veste de novo para mostrar a nova.

function BrunoChapeu:AgendarRevestir()
    if self.revestir == nil then
        self.revestir = self.inst:DoTaskInTime(0, function()
            self.revestir = nil
            self:Revestir()
        end)
    end
end

function BrunoChapeu:Revestir()
    if self.item == nil or not self.item:IsValid() or not self.modelo:IsValid() then
        return
    end
    self:Apagar()
    self.item.components.equippable:Unequip(self.modelo)
    self.item.skin_build_name = nil -- o jogo guarda a skin anterior em cache
    self.item.components.equippable:Equip(self.modelo)
    self:Pausar(self.estragava)
    self:Acender()
end

--------------------------------------------------------------------------

function BrunoChapeu:AtualizarPose()
    if self.modelo ~= nil then
        self.modelo.AnimState:PlayAnimation("idle"..tostring(self.inst.animnum or 1))
    end
end

function BrunoChapeu:Vestir(item, estragava)
    self.modelo = SpawnPrefab("bruno_chapeu_modelo")
    self.modelo.entity:SetParent(self.inst.entity)
    if not TheNet:IsDedicated() then
        self.modelo:RegistrarDestaque()
    end
    self:AtualizarPose()

    if estragava == nil and item.components.perishable ~= nil then
        estragava = item.components.perishable:IsPerishing()
    end

    self.modelo.components.inventory:Equip(item)
    if self.modelo.components.inventory:GetEquippedItem(EQUIPSLOTS.HEAD) ~= item then
        self:Limpar()
        return false
    end

    self.item = item
    self.inst:ListenForEvent("onremove", self.aoSumirItem, item)
    self.inst:ListenForEvent("imagechange", self.aoMudarImagem, item)
    self.inst.reskin_tool_target_redirect = item -- a vassoura de skins age no chapéu
    self.inst:AddTag("bruno_com_chapeu")
    self:Pausar(estragava)
    self:Acender()
    return true
end

function BrunoChapeu:Limpar(depois)
    if self.item ~= nil then
        self.inst:RemoveEventCallback("onremove", self.aoSumirItem, self.item)
        self.inst:RemoveEventCallback("imagechange", self.aoMudarImagem, self.item)
        self.item = nil
        self.inst.reskin_tool_target_redirect = nil
    end
    self:Apagar()
    if self.modelo ~= nil then
        if depois then
            self.modelo:DoTaskInTime(0, self.modelo.Remove)
        elseif self.modelo:IsValid() then
            self.modelo:Remove()
        end
        self.modelo = nil
    end
    self.estragava = nil
    self.inst:RemoveTag("bruno_com_chapeu")
end

-- Tira o item do esqueleto e o devolve solto, sem dono.
function BrunoChapeu:Desvestir()
    local item = self.item
    if item == nil then
        return nil
    end
    self.modelo.components.inventory:RemoveItem(item, true)
    self:Retomar(item)
    self:Limpar()
    return item
end

local function Entregar(item, jogador, pos)
    local inventario = jogador ~= nil and jogador:IsValid() and jogador.components.inventory or nil
    if inventario ~= nil and item.components.inventoryitem.cangoincontainer then
        inventario:GiveItem(item, nil, pos) -- cai no chão se não houver espaço
    else
        item.Transform:SetPosition(pos:Get())
        item.components.inventoryitem:OnDropped(true)
    end
end

function BrunoChapeu:Colocar(item, jogador)
    if not EhDeCabeca(item) then
        return false
    end

    local pos = self.inst:GetPosition()
    item = item.components.inventoryitem:RemoveFromOwner(false) or item

    local anterior = self:Desvestir()
    if not self:Vestir(item) then
        Entregar(item, jogador, pos)
        if anterior ~= nil then
            self:Vestir(anterior)
        end
        return false
    end

    if anterior ~= nil then
        Entregar(anterior, jogador, pos)
    end
    return true
end

function BrunoChapeu:Tirar(jogador)
    local item = self:Desvestir()
    if item == nil then
        return false
    end
    Entregar(item, jogador, self.inst:GetPosition())
    return true
end

-- Esqueleto quebrado ou removido: o item cai no chão.
function BrunoChapeu:Soltar()
    self:Tirar(nil)
end

function BrunoChapeu:OnRemoveFromEntity()
    self.inst:RemoveEventCallback("onremove", self.aoSumirEsqueleto)
    self:Soltar()
end

--------------------------------------------------------------------------

function BrunoChapeu:OnSave()
    if self.item == nil then
        return
    end
    local registro, refs = self.item:GetSaveRecord()
    local referencias = nil
    if refs ~= nil then
        referencias = {}
        for _, guid in pairs(refs) do
            table.insert(referencias, guid)
        end
    end
    return { item = registro, estragava = self.estragava or nil }, referencias
end

function BrunoChapeu:OnLoad(data, newents)
    if data == nil or data.item == nil or self.item ~= nil then
        return
    end
    local item = SpawnSaveRecord(data.item, newents)
    if item ~= nil then
        if self:Vestir(item, data.estragava or false) then
            -- a pose do esqueleto só é restaurada depois dos componentes
            self.inst:DoTaskInTime(0, function() self:AtualizarPose() end)
        else
            Entregar(item, nil, self.inst:GetPosition())
        end
    end
end

return BrunoChapeu
