local qualities = table.deepcopy(data.raw["quality"])

-- Helper function to count table entries
local function table_size(t)
    if not t then return 0 end
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

log("QualityEffects: === DATA STAGE - Creating quality variants with enhanced module slots ===")

-- Store original machines and furnaces for reference
local original_machines = {}
local original_furnaces = {}

-- First pass: store all original assembling machines
for mname, machine_orig in pairs(data.raw["assembling-machine"]) do
    if machine_orig.module_slots and machine_orig.module_slots > 0 then
        original_machines[mname] = table.deepcopy(machine_orig)
        log("QualityEffects: Stored original assembling machine " .. mname .. " with " .. machine_orig.module_slots .. " module slots")
    end
end

-- First pass: store all original furnaces
for fname, furnace_orig in pairs(data.raw["furnace"]) do
    if furnace_orig.module_slots and furnace_orig.module_slots > 0 then
        original_furnaces[fname] = table.deepcopy(furnace_orig)
        log("QualityEffects: Stored original furnace " .. fname .. " with " .. furnace_orig.module_slots .. " module slots")
    end
end

-- Create quality variants with enhanced module slots
local new_machines = {}

-- Create quality variants for assembling machines
for mname, machine_orig in pairs(original_machines) do
    for qname, qvalue in pairs(qualities) do
        if qvalue.level > 0 then
            local machine = table.deepcopy(machine_orig)
            
            -- Basic properties
            machine.name = "QualityEffects-" .. qname .. "-" .. mname
            machine.hidden = true
            machine.localised_name = {"entity-name." .. mname}
            machine.localised_description = {"entity-description." .. mname}
            
            -- CRITICAL: Enhanced module slots
            machine.module_slots = machine_orig.module_slots + qvalue.level
            
            -- Set placeable_by for quality replacement
            if machine_orig.minable and machine_orig.minable.result then
                machine.placeable_by = {item=machine_orig.minable.result, count=1, quality=qvalue}
            end
            
            -- Preserve ALL original properties to maintain mod compatibility
            machine.crafting_categories = table.deepcopy(machine_orig.crafting_categories)
            machine.crafting_speed = machine_orig.crafting_speed
            machine.energy_source = table.deepcopy(machine_orig.energy_source)
            machine.energy_usage = machine_orig.energy_usage
            machine.ingredient_count = machine_orig.ingredient_count
            machine.result_inventory_size = machine_orig.result_inventory_size
            machine.source_inventory_size = machine_orig.source_inventory_size
            
            -- Preserve fluid handling for chemical plants
            if machine_orig.fluid_boxes then
                machine.fluid_boxes = table.deepcopy(machine_orig.fluid_boxes)
            end
            if machine_orig.fluid_boxes_off_when_no_fluid_recipe then
                machine.fluid_boxes_off_when_no_fluid_recipe = machine_orig.fluid_boxes_off_when_no_fluid_recipe
            end
            
            -- Preserve recipe-related properties
            if machine_orig.fixed_recipe then
                machine.fixed_recipe = machine_orig.fixed_recipe
            end
            if machine_orig.show_recipe_icon then
                machine.show_recipe_icon = machine_orig.show_recipe_icon
            end
            if machine_orig.allowed_effects then
                machine.allowed_effects = table.deepcopy(machine_orig.allowed_effects)
            end
            if machine_orig.effect_receiver then
                machine.effect_receiver = table.deepcopy(machine_orig.effect_receiver)
            end
            
            table.insert(new_machines, machine)
            log("QualityEffects: Created assembling machine " .. machine.name .. " with " .. machine.module_slots .. " module slots (+" .. qvalue.level .. " from quality)")
        end
    end
end

-- Create quality variants for furnaces
for fname, furnace_orig in pairs(original_furnaces) do
    for qname, qvalue in pairs(qualities) do
        if qvalue.level > 0 then
            local furnace = table.deepcopy(furnace_orig)
            
            -- Basic properties
            furnace.name = "QualityEffects-" .. qname .. "-" .. fname
            furnace.hidden = true
            furnace.localised_name = {"entity-name." .. fname}
            furnace.localised_description = {"entity-description." .. fname}
            
            -- CRITICAL: Enhanced module slots
            furnace.module_slots = furnace_orig.module_slots + qvalue.level
            
            -- Set placeable_by for quality replacement
            if furnace_orig.minable and furnace_orig.minable.result then
                furnace.placeable_by = {item=furnace_orig.minable.result, count=1, quality=qvalue}
            end
            
            -- Preserve ALL original properties to maintain mod compatibility
            furnace.crafting_categories = table.deepcopy(furnace_orig.crafting_categories)
            furnace.crafting_speed = furnace_orig.crafting_speed
            furnace.energy_source = table.deepcopy(furnace_orig.energy_source)
            furnace.energy_usage = furnace_orig.energy_usage
            furnace.ingredient_count = furnace_orig.ingredient_count
            furnace.result_inventory_size = furnace_orig.result_inventory_size
            furnace.source_inventory_size = furnace_orig.source_inventory_size
            
            -- Preserve furnace-specific properties
            if furnace_orig.smelting_categories then
                furnace.smelting_categories = table.deepcopy(furnace_orig.smelting_categories)
            end
            
            -- Preserve recipe-related properties
            if furnace_orig.fixed_recipe then
                furnace.fixed_recipe = furnace_orig.fixed_recipe
            end
            if furnace_orig.show_recipe_icon then
                furnace.show_recipe_icon = furnace_orig.show_recipe_icon
            end
            if furnace_orig.allowed_effects then
                furnace.allowed_effects = table.deepcopy(furnace_orig.allowed_effects)
            end
            if furnace_orig.effect_receiver then
                furnace.effect_receiver = table.deepcopy(furnace_orig.effect_receiver)
            end
            
            table.insert(new_machines, furnace)
            log("QualityEffects: Created furnace " .. furnace.name .. " with " .. furnace.module_slots .. " module slots (+" .. qvalue.level .. " from quality)")
        end
    end
end

-- Add all quality machines and furnaces to the game
data.extend(new_machines)

log("QualityEffects: Created " .. #new_machines .. " quality variant machines and furnaces with enhanced module slots")

-- Create quality variants for robots (simplified - no module slots, just speed/efficiency bonuses)
local new_robots = {}

-- Construction robots
for rname, robot_orig in pairs(data.raw["construction-robot"]) do
    for qname, qvalue in pairs(qualities) do
        if qvalue.level > 0 then
            local robot = table.deepcopy(robot_orig)
            robot.name = "QualityEffects-" .. qname .. "-" .. rname
            robot.hidden = true
            robot.localised_name = {"entity-name." .. rname}
            robot.localised_description = {"entity-description." .. rname}
            
            if robot_orig.minable and robot_orig.minable.result then
                robot.placeable_by = {item=robot_orig.minable.result, count=1, quality=qvalue}
            end
            
            -- Enhance robot properties
            robot.speed = robot.speed * (1 + qvalue.level * 0.2) -- +20% speed per quality level
            
            table.insert(new_robots, robot)
        end
    end
end

-- Logistic robots
for rname, robot_orig in pairs(data.raw["logistic-robot"]) do
    for qname, qvalue in pairs(qualities) do
        if qvalue.level > 0 then
            local robot = table.deepcopy(robot_orig)
            robot.name = "QualityEffects-" .. qname .. "-" .. rname
            robot.hidden = true
            robot.localised_name = {"entity-name." .. rname}
            robot.localised_description = {"entity-description." .. rname}
            
            if robot_orig.minable and robot_orig.minable.result then
                robot.placeable_by = {item=robot_orig.minable.result, count=1, quality=qvalue}
            end
            
            -- Enhance robot properties
            robot.speed = robot.speed * (1 + qvalue.level * 0.2) -- +20% speed per quality level
            if robot.max_payload_size then
                robot.max_payload_size = robot.max_payload_size + qvalue.level -- +1 cargo per quality level
            end
            
            table.insert(new_robots, robot)
        end
    end
end

data.extend(new_robots)

log("QualityEffects: Data stage complete - enhanced entities created")