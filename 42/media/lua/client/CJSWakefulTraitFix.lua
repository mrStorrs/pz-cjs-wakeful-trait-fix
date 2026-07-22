require("CharacterCreationProfession")

local wakefulType = CharacterTrait.NEEDS_LESS_SLEEP
local originalPopulateTraitList = CharacterCreationProfession.populateTraitList

local function containsTrait(list, traitDefinition)
    for index = 1, #list.items do
        if list.items[index].item == traitDefinition then
            return true
        end
    end

    return false
end

local function addWakefulWhenAllowed(self, list)
    local wakeful = CharacterTraitDefinition.getCharacterTraitDefinition(wakefulType)
    if not wakeful then
        error("[cjsWakefulTraitFix] Missing vanilla base:needslesssleep trait definition")
    end

    if containsTrait(list, wakeful)
        or wakeful:isFree()
        or wakeful:getCost() <= 0
        or not self:isTraitEnabled(wakeful)
        or self:isTraitExcluded(wakeful) then
        return
    end

    local description = wakeful:getDescription()
    if MDFT and MDFT.addDescriptionToTooltip then
        description = MDFT.addDescriptionToTooltip(wakeful, description)
    end

    list:addItem(wakeful:getLabel(), wakeful, description)
end

function CharacterCreationProfession:populateTraitList(list)
    originalPopulateTraitList(self, list)
    addWakefulWhenAllowed(self, list)
end
