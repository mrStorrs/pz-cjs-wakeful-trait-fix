local wakeful = {
    cost = 4,
    description = "Needs less sleep.",
    free = false,
    label = "Wakeful",
}
local unrelatedTrait = {
    label = "Unrelated trait",
}

function wakeful:getCost()
    return self.cost
end

function wakeful:getDescription()
    return self.description
end

function wakeful:getLabel()
    return self.label
end

function wakeful:isFree()
    return self.free
end

CharacterTrait = {
    NEEDS_LESS_SLEEP = {},
}

CharacterTraitDefinition = {
    getCharacterTraitDefinition = function(traitType)
        assert(traitType == CharacterTrait.NEEDS_LESS_SLEEP)
        return wakeful
    end,
}

MDFT = {
    addDescriptionToTooltip = function(trait, description)
        assert(trait == wakeful)
        return description .. " Enhanced."
    end,
}

local originalIncludesWakeful = false

CharacterCreationProfession = {
    populateTraitList = function(_, list)
        list:clear()
        list:addItem(unrelatedTrait.label, unrelatedTrait, "Unchanged.")
        if originalIncludesWakeful then
            list:addItem(wakeful:getLabel(), wakeful, wakeful:getDescription())
        end
    end,
}

package.preload.CharacterCreationProfession = function()
    return CharacterCreationProfession
end

local function newList()
    return {
        items = {},
        addItem = function(self, label, item, description)
            table.insert(self.items, {
                text = label,
                item = item,
                tooltip = description,
            })
        end,
        clear = function(self)
            self.items = {}
        end,
    }
end

local enabled = true
local excluded = false
local screen = {
    isTraitEnabled = function(_, trait)
        assert(trait == wakeful)
        return enabled
    end,
    isTraitExcluded = function(_, trait)
        assert(trait == wakeful)
        return excluded
    end,
}
setmetatable(screen, { __index = CharacterCreationProfession })

assert(loadfile("42/media/lua/client/CJSWakefulTraitFix.lua"))()

local list = newList()
screen:populateTraitList(list)
assert(#list.items == 2, "Wakeful should be restored without replacing other traits")
assert(list.items[1].item == unrelatedTrait, "The original trait-list output must be preserved")
assert(list.items[2].item == wakeful)
assert(list.items[2].tooltip == "Needs less sleep. Enhanced.")

originalIncludesWakeful = true
screen:populateTraitList(list)
assert(#list.items == 2, "Wakeful must not be duplicated when already present")

originalIncludesWakeful = false
enabled = false
screen:populateTraitList(list)
assert(#list.items == 1, "Wakeful must stay hidden when vanilla disables it")
assert(list.items[1].item == unrelatedTrait)

enabled = true
excluded = true
screen:populateTraitList(list)
assert(#list.items == 1, "Wakeful must stay hidden when a selected trait excludes it")
assert(list.items[1].item == unrelatedTrait)

print("cjsWakefulTraitFix regression tests passed")
