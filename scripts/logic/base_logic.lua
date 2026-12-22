DAMAGING_WEAPONS = {
    "weapon_flying_sword",
}

THROWING_WEAPONS = {
    "knife_belt",
}

BOOKS = {
    "book_great_work",
    "book_dragons",
    "book_dams_and_weirs",
    "book_fairy_tales",
    "book_old_ones",
    "book_koko",
    "book_puwema",
    "book_wodaso",
    "book_jigeki",
    "book_sipeha",
    "book_ratty_bug",
    "book_epha",
    "book_bone_machines",
    "book_serve_humans",
}

-- Helper functions, all return a boolean or int.

function uppercut_uses()
    local uppercut_weapon_count = 0
    if Tracker:FindObjectForCode("weapon_cestus").Active then
        uppercut_weapon_count = uppercut_weapon_count + 1
    end
    if Tracker:FindObjectForCode("weapon_bdc").Active then
        uppercut_weapon_count = uppercut_weapon_count + 1
    end
    return uppercut_weapon_count
end

function iron_fist_uses()
    if not Tracker:FindObjectForCode("weapon_iron_fist").Active then
        return 0
    end
    return math.floor(Tracker:FindObjectForCode("energy_cell").AcquiredCount + (Tracker:FindObjectForCode("energy_cell_small").AcquiredCount / 2))
end

function book_count()
    local count = 0
    for _, book in ipairs(BOOKS) do
        if Tracker:FindObjectForCode(book).Active then
            count = count + 1
        end
    end
    return count
end

-- Access functions, all return an AccessibilityLevel.

function has_break_weapon()
    return ANY(table.unpack(DAMAGING_WEAPONS))
end

function has_throw_weapon()
    return ANY(table.unpack(THROWING_WEAPONS))
end

function has_azure_flame()
    return ANY("weapon_torch", "weapon_okbujo_dagger", "weapon_power_cube", "weapon_okbujo_sword")
end

function has_azure_flame_ranged()
    return ANY("weapon_torch", "weapon_okbujo_dagger", "weapon_power_cube")
end

function has_acid_dagger()
    -- TODO: track dagger item
    return ALL("acid_vial")
end

function has_library_books()
    return ALL("book_great_work", "book_dragons", "book_dams_and_weirs", "book_fairy_tales", "book_old_ones", "book_koko")
end

function has_god_books()
    return ALL("book_puwema", "book_wodaso", "book_jigeki", "book_sipeha")
end

-- Distance is measured as the sum of uses of uppercut and wind dash. Flying Mushroom Fossil is counted as 8 wind dashes.
function dash_length(required_distance)
    if required_distance and type(required_distance) == "string" then required_distance = tonumber(required_distance) end
    local max_dash = Tracker:FindObjectForCode("wind_dash").AcquiredCount
    if Tracker:FindObjectForCode("mushroom").Active then
        max_dash = max_dash + 8
    end
    if max_dash >= required_distance then
        return AccessibilityLevel.Normal
    end

    if (max_dash + math.min(1, uppercut_uses())) >= required_distance then
        if Tracker:FindObjectForCode("alt_logic").Active then
            return AccessibilityLevel.Normal
        end
        return AccessibilityLevel.SequenceBreak
    elseif (max_dash + uppercut_uses()) >= required_distance then
        if Tracker:FindObjectForCode("hard_logic").Active then
            return AccessibilityLevel.Normal
        end
        return AccessibilityLevel.SequenceBreak
    end

    return AccessibilityLevel.None
end

-- Using Iron Fist alt attack in the air immediately followed by a wind dash to maintain height, can be repeated. Distance is measured as the sum of the uses of Iron Fist and wind dash.
function iron_fist_dash_length(required_distance)
    if required_distance and type(required_distance) == "string" then required_distance = tonumber(required_distance) end
    local max_dash = Tracker:FindObjectForCode("wind_dash").AcquiredCount
    local max_iron_fist_uses = math.min(max_dash, iron_fist_uses())  -- Require a wind dash after every use of iron fist to maintain height.
    if max_iron_fist_uses == 0 then
        return AccessibilityLevel.None
    end

    max_dash = max_dash + max_iron_fist_uses
    if max_dash >= required_distance then
        if Tracker:FindObjectForCode("alt_logic").Active then
            return AccessibilityLevel.Normal
        end
        return AccessibilityLevel.SequenceBreak
    end

    return AccessibilityLevel.None
end

-- Using Pandora alt attack while grounded followed by a jump to maintain momentum from the stab attack while in the air.
function pandora_jump()
    if not Tracker:FindObjectForCode("weapon_pandora").Active then
        return AccessibilityLevel.None
    end
    if Tracker:FindObjectForCode("hard_logic").Active then
        return AccessibilityLevel.Normal
    end
    return AccessibilityLevel.SequenceBreak
end