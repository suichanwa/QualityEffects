-- Clean up any old QualityEffects entities if they exist from previous versions
log("QualityEffects: Migration - cleaning up old entities if any exist")

for _, surface in pairs(game.surfaces) do
    local old_entities = surface.find_entities_filtered{
        name = {"QualityEffects-uncommon-*", "QualityEffects-rare-*", "QualityEffects-epic-*", "QualityEffects-legendary-*"}
    }
    
    for _, entity in pairs(old_entities) do
        if entity.valid then
            local original_name = entity.name:match("QualityEffects%-[^%-]+%-(.+)")
            if original_name and prototypes.entity[original_name] then
                local info = {
                    name = original_name,
                    position = entity.position,
                    direction = entity.direction,
                    quality = entity.quality,
                    force = entity.force,
                    fast_replace = true,
                }
                
                entity.destroy()
                surface.create_entity(info)
                log("QualityEffects: Migrated old quality entity: " .. original_name)
            end
        end
    end
end

log("QualityEffects: Migration completed")