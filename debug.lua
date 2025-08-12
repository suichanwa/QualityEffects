-- Debug functionality for QualityEffects mod - Currently disabled
-- Uncomment the code below to enable debug features

--[[
local function stringStarts(String,Start)
    return string.sub(String,1,string.len(Start))==Start
end

local machines = {}
for name, machine in pairs(prototypes.get_entity_filtered{{filter="type", type="assembling-machine"}}) do
    if machine.module_inventory_size > 0 and not stringStarts(name, "QualityEffects-") then
        machines[name] = true
    end
end

local robots = {}
for name, robot in pairs(prototypes.get_entity_filtered{{filter="type", type="construction-robot"}}) do
    if not stringStarts(name, "QualityEffects-") then
        robots[name] = true
    end
end
for name, robot in pairs(prototypes.get_entity_filtered{{filter="type", type="logistic-robot"}}) do
    if not stringStarts(name, "QualityEffects-") then
        robots[name] = true
    end
end

local function check_entity(entity_name)
    if machines[entity_name] ~= nil then return true end
    return false
end

local function check_robot(entity_name)
    if robots[entity_name] ~= nil then return true end
    return false
end

-- Debug functions
local function debug_print(message)
    game.print("DEBUG: " .. message)
    log("QualityEffects DEBUG: " .. message)
end

local function debug_recipe_availability(entity)
    if not entity or not entity.valid then return end
    
    debug_print("=== Recipe Debug for " .. entity.name .. " ===")
    debug_print("Quality: " .. entity.quality.name .. " (level " .. entity.quality.level .. ")")
    
    -- Fix: Use prototype to get module slots, not entity directly
    local module_inventory = entity.get_module_inventory()
    local module_slots = module_inventory and #module_inventory or 0
    debug_print("Module slots: " .. module_slots)
    
    -- Check crafting categories
    local categories = {}
    for category, _ in pairs(entity.prototype.crafting_categories or {}) do
        table.insert(categories, category)
    end
    debug_print("Crafting categories: " .. table.concat(categories, ", "))
    
    -- Test specific recipes that should be available
    local test_recipes = {
        "electronic-circuit",
        "iron-gear-wheel", 
        "energy-shield-equipment",
        "energy-shield-mk2-equipment",
        "rocket",
        "advanced-circuit",
        "processing-unit"
    }
    
    debug_print("Testing recipe availability:")
    for _, recipe_name in pairs(test_recipes) do
        local recipe = prototypes.recipe[recipe_name]
        if recipe then
            local can_craft = false
            local recipe_category = recipe.category or "crafting"
            
            if entity.prototype.crafting_categories[recipe_category] then
                can_craft = true
            end
            
            debug_print("  " .. recipe_name .. " (category: " .. recipe_category .. "): " .. (can_craft and "YES" or "NO"))
        else
            debug_print("  " .. recipe_name .. ": RECIPE NOT FOUND")
        end
    end
end

local function debug_prototype_comparison(original_name, quality_name)
    local original = prototypes.entity[original_name]
    local quality_variant = prototypes.entity[quality_name]
    
    if not original or not quality_variant then
        debug_print("ERROR: Could not find prototypes for comparison")
        return
    end
    
    debug_print("=== Prototype Comparison ===")
    debug_print("Original: " .. original_name)
    debug_print("Quality variant: " .. quality_name)
    
    -- Compare crafting categories
    local orig_categories = {}
    local qual_categories = {}
    
    for category, _ in pairs(original.crafting_categories or {}) do
        table.insert(orig_categories, category)
    end
    
    for category, _ in pairs(quality_variant.crafting_categories or {}) do
        table.insert(qual_categories, category)
    end
    
    debug_print("Original categories: " .. table.concat(orig_categories, ", "))
    debug_print("Quality categories: " .. table.concat(qual_categories, ", "))
    
    -- Check if they match
    local categories_match = true
    for _, category in pairs(orig_categories) do
        if not quality_variant.crafting_categories[category] then
            categories_match = false
            break
        end
    end
    
    debug_print("Categories match: " .. (categories_match and "YES" or "NO"))
    
    -- Compare other properties (safely check if they exist)
    debug_print("Original module slots: " .. (original.module_inventory_size or 0))
    debug_print("Quality module slots: " .. (quality_variant.module_inventory_size or 0))
    
    -- Fix: Safely check for crafting_speed property using pcall
    local success, crafting_speed = pcall(function() return original.crafting_speed end)
    if success and crafting_speed then
        debug_print("Original crafting speed: " .. crafting_speed)
    else
        debug_print("Original crafting speed: N/A")
    end
    
    success, crafting_speed = pcall(function() return quality_variant.crafting_speed end)
    if success and crafting_speed then
        debug_print("Quality crafting speed: " .. crafting_speed)
    else
        debug_print("Quality crafting speed: N/A")
    end
end

local on_built_debug = function (data)
    local entity = data.entity
    if entity.quality.level == 0 then return end
    
    local should_replace = false
    if check_entity(entity.name) then
        should_replace = true
    end
    
    if not should_replace then return end

    local surface = entity.surface
    local target_name = "QualityEffects-" .. entity.quality.name .. "-" .. entity.name
    
    debug_print("=== Entity Replacement Debug ===")
    debug_print("Original entity: " .. entity.name)
    debug_print("Target entity: " .. target_name)
    
    -- Check if target entity exists
    if not prototypes.entity[target_name] then
        debug_print("ERROR: Target entity " .. target_name .. " does not exist!")
        return
    end
    
    -- Compare prototypes before replacement
    debug_prototype_comparison(entity.name, target_name)
    
    local info = {
        name = target_name,
        position = entity.position,
        direction = entity.direction,
        quality = entity.quality,
        force = entity.force,
        fast_replace = true,
        player = entity.last_user,
    }
    
    entity.destroy()
    local new_entity = surface.create_entity(info)
    
    if new_entity and new_entity.valid then
        debug_print("New entity created successfully")
        debug_recipe_availability(new_entity)
    else
        debug_print("ERROR: Failed to create new entity")
    end
end

-- Hook into GUI events for debugging
local function on_gui_opened_debug(event)
    if event.gui_type == defines.gui_type.entity then
        local entity = event.entity
        if entity and entity.valid and check_entity(entity.name:gsub("QualityEffects%-[^%-]+%-", "")) then
            debug_print("=== GUI Opened Debug ===")
            debug_recipe_availability(entity)
        end
    end
end

-- Export debug functions
return {
    on_built = on_built_debug,
    on_gui_opened = on_gui_opened_debug,
    debug_recipe_availability = debug_recipe_availability,
    debug_prototype_comparison = debug_prototype_comparison
}
--]]

-- Debug functionality disabled - uncomment the block above to enable debug features
log("QualityEffects: Debug module loaded (debug features disabled)")