-- Dashboard-style custom tiling layout.
-- Slot order follows Hyprland's tiled target order.
--
-- 1-3: three equal columns
-- 4: splits the right column in half
-- 5+: stack new windows in 25% slices at the top of the middle column;
--     the original middle-column window occupies the remaining space.

local function place(target, box)
    if target ~= nil and box ~= nil then
        target:place(box)
    end
end

local function dashboard(ctx)
    local targets = ctx.targets
    local count = #targets
    if count == 0 then
        return
    end

    if count == 1 then
        place(targets[1], ctx.area)
        return
    end

    local left = ctx:column(1, 3)
    local middle = ctx:column(2, 3)
    local right = ctx:column(3, 3)

    place(targets[1], left)

    if count == 2 then
        place(targets[2], middle)
        return
    end

    -- The third window starts in the right column. Later windows split it.
    place(targets[3], right)

    if count >= 4 then
        place(targets[4], ctx:split(right, "top", 0.5))
        place(targets[3], ctx:split(right, "bottom", 0.5))
    end

    if count == 3 then
        return
    end

    -- Keep the original second window at the bottom and add new windows
    -- above it in quarter-height slices. With six windows this produces:
    --   window 5 = top quarter, window 6 = second quarter,
    --   window 2 = bottom half.
    local remaining = middle
    local newest = 5
    while newest <= count do
        place(targets[newest], ctx:split(remaining, "top", 0.25))
        remaining = ctx:split(remaining, "bottom", 0.75)
        newest = newest + 1
    end
    place(targets[2], remaining)
end

hl.layout.register("dashboard", {
    recalculate = dashboard,
})

hl.config({
    general = {
        layout = "dashboard",
    },
})
