-- Keep blur, but remove the grain added to transparent surfaces.
hl.config({
    decoration = {
        -- 3 gaussian passes at 1080p144 is a lot for the UHD 770. 2 is visually
        -- near-identical and roughly a third cheaper.
        blur = { noise = 0, passes = 2 },
        -- was range=65 render_power=3: a huge soft shadow re-rendered per frame.
        shadow = { range = 20 },
    },
})

-- Hardware cursors: 'auto' (2) silently disables them on this hybrid i915+nvidia
-- box, which forces the cursor to be composited into the framebuffer every frame.
-- 0 = never use software cursors, so the cursor plane is used for real.
hl.config({
    cursor = {
        no_hardware_cursors = 1,
    },
})

-- UHD 770 is the primary render GPU here (i915 primary over nvidia card0) and it
-- carries 1080p@144 + blur. This option exists for exactly that case.
hl.config({
    render = {
        new_render_scheduling = false, -- A-B TEST 2026-11-29: does it stop the flip stalls? revert to true
        -- direct_scanout REVERTED to 0 (default). Tried 1: it did engage once
        -- (scanoutTo=non-zero) but the cursor blit to the nvidia plane fails
        -- intermittently, which flips directScanoutBlockedBy between None and 'SW'.
        -- Fullscreen toggled between two presentation paths -> flicker/hitching.
        -- The cursor bug makes direct scanout unreliable on the dGPU-driven output,
        -- so it stays off until that blit failure is genuinely fixed.
    },
})

-- VRR REVERTED: tried 2 (on-demand) and desktop smoothness got worse. On a weak
-- iGPU, VRR exposes frame-time jitter that fixed-144Hz + buffering was masking,
-- and it interacts badly with render:new_render_scheduling. Back to fixed 144Hz.
hl.config({
    misc = {
        vrr = 0,
    },
})

-- Tearing is broken on this box: aquamarine sets PAGE_FLIP_ASYNC for IMMEDIATE
-- outputs, and the driver rejects every one with EINVAL (~120k failed atomic
-- commits in one session, plus 'activelyTearing: false / NOT_TORN'). So the
-- `immediate` rules in rules.lua were never actually tearing - just failing an
-- ioctl per frame on .exe / minecraft / steam_app windows. Turning the master
-- switch off makes them inert instead of harmful.
hl.config({
    general = {
        allow_tearing = false,
    },
})
