-- QualityEffects - Entity replacement system for quality enhancement

local function stringStarts(String, Start)
    return string.sub(String, 1, string.len(Start)) == Start
end

-- List of entities that should be replaced with quality variants
local replaceable_entities = {}

-- Initialize the list of replaceable entities
local function init_replaceable_entities()
    if next(replaceable_entities) then return end -- Already initialized
    
    -- Find all assembling machines with module slots
    for name, machine in pairs(prototypes.get_entity_filtered{{filter="type", type="assembling-machine"}}) do
        if machine.module_inventory_size and machine.module_inventory_size > 0 and not stringStarts(name, "QualityEffects-") then
            replaceable_entities[name] = "assembling-machine"
        end
    end
    
    -- Find all furnaces with module slots
    for name, furnace in pairs(prototypes.get_entity_filtered{{filter="type", type="furnace"}}) do
        if furnace.module_inventory_size and furnace.module_inventory_size > 0 and not stringStarts(name, "QualityEffects-") then
            replaceable_entities[name] = "furnace"
        end
    end
    
    -- Find all robots
    for name, robot in pairs(prototypes.get_entity_filtered{{filter="type", type="construction-robot"}}) do
        if not stringStarts(name, "QualityEffects-") then
            replaceable_entities[name] = "construction-robot"
        end
    end
    
    for name, robot in pairs(prototypes.get_entity_filtered{{filter="type", type="logistic-robot"}}) do
        if not stringStarts(name, "QualityEffects-") then
            replaceable_entities[name] = "logistic-robot"
        end
    end
    
    log("QualityEffects: Initialized " .. table_size(replaceable_entities) .. " replaceable entities")
end

-- Helper function to count table entries
local function table_size(t)
    if not t then return 0 end
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

-- Function to replace entity with quality variant
local function replace_with_quality_variant(entity)
    if not entity or not entity.valid then return end
    if entity.quality.level == 0 then return end
    
    init_replaceable_entities()
    
    -- Check if this entity should be replaced
    if not replaceable_entities[entity.name] then return end
    
    local target_name = "QualityEffects-" .. entity.quality.name .. "-" .. entity.name
    
    -- Check if quality variant exists
    if not prototypes.entity[target_name] then
        log("QualityEffects: Quality variant " .. target_name .. " not found")
        return
    end
    
    -- Store entity state before replacement
    local surface = entity.surface
    local position = entity.position
    local direction = entity.direction
    local force = entity.force
    local quality = entity.quality
    local last_user = entity.last_user
    local original_name = entity.name
    local entity_type = entity.type
    
    -- Store recipe and modules for assembling machines and furnaces
    local recipe = nil
    local recipe_quality = nil
    local modules = {}
    
    if entity_type == "assembling-machine" or entity_type == "furnace" then
        if entity.get_recipe then
            recipe, recipe_quality = entity.get_recipe()
        end
        
        local module_inventory = entity.get_module_inventory()
        if module_inventory then
            modules = module_inventory.get_contents()
        end
    end
    
    -- Create replacement
    local info = {
        name = target_name,
        position = position,
        direction = direction,
        quality = quality,
        force = force,
        fast_replace = true,
        player = last_user,
    }
    
    -- Replace entity
    entity.destroy()
    local new_entity = surface.create_entity(info)
    
    if new_entity and new_entity.valid then
        -- Restore recipe for assembling machines and furnaces
        if recipe and new_entity.set_recipe then
            pcall(function()
                new_entity.set_recipe(recipe, recipe_quality)
            end)
        end
        
        -- Restore modules
        local new_module_inventory = new_entity.get_module_inventory()
        if new_module_inventory and modules then
            for _, module in pairs(modules) do
                if new_module_inventory.can_insert({name = module.name, count = 1, quality = module.quality}) then
                    pcall(function()
                        new_module_inventory.insert({
                            name = module.name, 
                            count = math.min(module.count, new_module_inventory.get_insertable_count(module.name)), 
                            quality = module.quality
                        })
                    end)
                end
            end
        end
        
        log("QualityEffects: Replaced " .. original_name .. " (" .. entity_type .. ") with " .. new_entity.name .. " (quality " .. quality.level .. ")")
        return new_entity
    else
        log("QualityEffects: Failed to create quality variant " .. target_name)
    end
end

-- Event handlers
local function on_entity_built(event)
    local entity = event.entity or event.created_entity
    if not entity or not entity.valid then return end
    
    replace_with_quality_variant(entity)
end

local function on_entity_cloned(event)
    local entity = event.destination
    if not entity or not entity.valid then return end
    
    replace_with_quality_variant(entity)
end

-- Initialize
local function on_init()
    log("QualityEffects: Control initialized")
end

local function on_load()
    -- Don't initialize here to avoid errors
end

local function on_configuration_changed(event)
    replaceable_entities = {} -- Clear cache to force reinitialization
    log("QualityEffects: Configuration changed")
end

-- Register events
script.on_init(on_init)
script.on_load(on_load)
script.on_configuration_changed(on_configuration_changed)

script.on_event(defines.events.on_built_entity, on_entity_built)
script.on_event(defines.events.on_robot_built_entity, on_entity_built)
script.on_event(defines.events.on_space_platform_built_entity, on_entity_built)
script.on_event(defines.events.on_entity_cloned, on_entity_cloned)

log("QualityEffects: Control script loaded")