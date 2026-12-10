-- Usage: lua tools/gen_foliant.lua <outdir> [asset ...]
-- Renders the textures of the folio into <outdir> as TGA, and a BMP preview of each next to it
-- (<name>.bmp, drawn over a dark ground where the texture is transparent). Without assets: all of them.
-- Assets: cover_leder cover_allianz cover_horde binding_leder binding_allianz binding_horde fleuron crest headpiece rose
--         page_dark page_light tab ribbon initial dogear edge
-- Look: blind-tooled calf over boards, metal corners with bosses, two clasps, raised bands on the spine;
-- quiet pages that tile; small grey pieces (tab, ribbon, initial frame, dog-ear) that the game tints.
local OUTDIR = assert(arg[1], "usage: lua tools/gen_foliant.lua <outdir> [asset ...]")
local floor, max, min, sqrt, abs, cos, sin, pi = math.floor, math.max, math.min, math.sqrt, math.abs, math.cos, math.sin, math.pi

---------------------------------------------------------------- noise
local function hash(x, y, s)
    local h = (x * 374761393 + y * 668265263 + s * 2147483647) & 0xffffffff
    h = ((h ~ (h >> 13)) * 1274126177) & 0xffffffff
    return ((h ~ (h >> 16)) & 0xffff) / 65535
end
local function smooth(t) return t * t * (3 - 2 * t) end
-- value noise; with period p (in cells) it wraps, so a tile repeats without seams
local function vnoise(x, y, s, p)
    local xi, yi = floor(x), floor(y)
    local fx, fy = smooth(x - xi), smooth(y - yi)
    local x0, y0, x1, y1 = xi, yi, xi + 1, yi + 1
    if p then x0, y0, x1, y1 = x0 % p, y0 % p, x1 % p, y1 % p end
    local a, b = hash(x0, y0, s), hash(x1, y0, s)
    local c, d = hash(x0, y1, s), hash(x1, y1, s)
    return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy
end
-- fractal noise; p = period of the first octave in cells (doubles with each octave), nil = no wrap
local function fbm(x, y, s, oct, p)
    local v, amp, f, sum = 0, 0.5, 1, 0
    for o = 1, oct do
        v = v + amp * vnoise(x * f, y * f, s + o * 17, p and p * f)
        sum = sum + amp
        amp, f = amp * 0.5, f * 2
    end
    return v / sum
end

---------------------------------------------------------------- image
local function newImage(w, h)
    local img = { w = w, h = h }
    for y = 0, h - 1 do
        local row = {}
        for x = 0, w - 1 do row[x] = { 0, 0, 0, 0 } end
        img[y] = row
    end
    return img
end
local function clamp8(v) v = floor(v * 255 + 0.5) if v < 0 then return 0 elseif v > 255 then return 255 end return v end
local function writeTGA(img, path)
    -- a texture that is opaque everywhere is written in 24 bit (a quarter smaller; the covers were 2 MB each)
    local opaque = true
    for y = 0, img.h - 1 do
        for x = 0, img.w - 1 do if clamp8(img[y][x][4]) < 255 then opaque = false break end end
        if not opaque then break end
    end
    local f = assert(io.open(path, "wb"))
    f:write(string.char(0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, img.w % 256, img.w // 256, img.h % 256, img.h // 256,
        opaque and 24 or 32, opaque and 0x20 or 0x28))
    for y = 0, img.h - 1 do
        local parts = {}
        for x = 0, img.w - 1 do
            local p = img[y][x]
            parts[#parts + 1] = opaque and string.char(clamp8(p[3]), clamp8(p[2]), clamp8(p[1]))
                or string.char(clamp8(p[3]), clamp8(p[2]), clamp8(p[1]), clamp8(p[4]))
        end
        f:write(table.concat(parts))
    end
    f:close()
end
-- preview: 24-bit BMP of the art area, transparent parts over a dark ground, `scale` times bigger
local function writeBMP(img, path, aw, ah, scale, tint)
    aw, ah, scale = aw or img.w, ah or img.h, scale or 1
    local W, H = aw * scale, ah * scale
    local rowBytes = ((W * 3 + 3) // 4) * 4
    local function le32(v) return string.char(v % 256, (v >> 8) % 256, (v >> 16) % 256, (v >> 24) % 256) end
    local f = assert(io.open(path, "wb"))
    f:write("BM", le32(54 + rowBytes * H), le32(0), le32(54), le32(40), le32(W), le32(H), string.char(1, 0, 24, 0),
        le32(0), le32(rowBytes * H), le32(2835), le32(2835), le32(0), le32(0))
    local tr, tg, tb = 1, 1, 1
    if tint then tr, tg, tb = tint[1], tint[2], tint[3] end
    for Y = H - 1, 0, -1 do
        local parts = {}
        local y = Y // scale
        for X = 0, W - 1 do
            local p = img[y][X // scale]
            local a = p[4]
            local bg = 0.09
            parts[#parts + 1] = string.char(clamp8(p[3] * tb * a + bg * (1 - a)), clamp8(p[2] * tg * a + bg * (1 - a)), clamp8(p[1] * tr * a + bg * (1 - a)))
        end
        local s = table.concat(parts)
        f:write(s, string.rep("\0", rowBytes - #s))
    end
    f:close()
end

---------------------------------------------------------------- lighting
local LX, LY, LZ = -0.55, -0.55, 0.63           -- light from the upper left
local HX, HY, HZ = LX, LY, LZ + 1
do local l = sqrt(HX * HX + HY * HY + HZ * HZ) HX, HY, HZ = HX / l, HY / l, HZ / l end
-- diffuse and specular from the slopes of a height map
local function shade(hx, hy, k)
    local nx, ny, nz = -hx * (k or 1), -hy * (k or 1), 2
    local l = sqrt(nx * nx + ny * ny + nz * nz)
    nx, ny, nz = nx / l, ny / l, nz / l
    local diff = nx * LX + ny * LY + nz * LZ
    local spec = max(0, nx * HX + ny * HY + nz * HZ) ^ 28
    return diff, spec
end

---------------------------------------------------------------- shapes
local function rectDist(x, y, x0, y0, x1, y1)   -- signed distance to a rectangle (negative inside)
    local dx = max(x0 - x, x - x1)
    local dy = max(y0 - y, y - y1)
    if dx <= 0 and dy <= 0 then return max(dx, dy) end
    return sqrt(max(dx, 0) ^ 2 + max(dy, 0) ^ 2)
end
local function groove(d, wd)                      -- depth of a tooled line of width wd at distance d
    local t = 1 - abs(d) / wd
    return t > 0 and min(1, t * 1.7) or 0
end

---------------------------------------------------------------- bindings
-- (10.12.: darker, cracked leather with embers glowing in the cracks and gilt filigree on every binding;
-- the gilding differs a little: warm gold, pale gold, red gold)
local BINDINGS = {
    leder   = { leather = { 0.215, 0.118, 0.066 }, metal = { 0.90, 0.68, 0.30 }, patina = { 0.36, 0.26, 0.10 } },
    allianz = { leather = { 0.070, 0.120, 0.235 }, metal = { 0.92, 0.76, 0.40 }, patina = { 0.34, 0.28, 0.14 } },
    horde   = { leather = { 0.230, 0.062, 0.050 }, metal = { 0.88, 0.60, 0.28 }, patina = { 0.32, 0.20, 0.10 } },
}

-- cracks: distance to the edge between the cells of a jittered grid (Voronoi), the coordinates bent a little
local function cellEdge(x, y, cell, seed)
    local wx = x + (fbm(x / 37, y / 37, seed + 5, 2) - 0.5) * cell * 0.6
    local wy = y + (fbm(x / 37, y / 37, seed + 9, 2) - 0.5) * cell * 0.6
    local cx, cy = floor(wx / cell), floor(wy / cell)
    local f1, f2 = 1e9, 1e9
    for j = -1, 1 do
        for i = -1, 1 do
            local px = (cx + i + 0.15 + 0.7 * hash(cx + i, cy + j, seed)) * cell
            local py = (cy + j + 0.15 + 0.7 * hash(cx + i, cy + j, seed + 1)) * cell
            local d = sqrt((wx - px) ^ 2 + (wy - py) ^ 2)
            if d < f1 then f1, f2 = d, f1 elseif d < f2 then f2 = d end
        end
    end
    return (f2 - f1) / 2
end
-- the crack depth (0..1) and the ember glow (0..1) at a point of the board
local function crackAt(x, y)
    local big = cellEdge(x, y, 48, 101)
    local fine = cellEdge(x, y, 17, 131)
    -- the cracks run only where the leather has dried out; the fine ones fade in and out
    local dry = min(1, max(0, (fbm(x / 70, y / 70, 141, 3) - 0.36) * 4))
    local fdry = min(1, max(0, (fbm(x / 40, y / 40, 151, 3) - 0.48) * 4))
    local c = max(groove(big, 1.5) * dry, groove(fine, 0.9) * 0.55 * fdry)
    -- embers: in the big cracks of some stretches only, with a soft glow beside them
    local hot = min(1, max(0, (fbm(x / 95, y / 95, 161, 3) - 0.57) * 4)) * dry * 0.8
    local glow = hot * (math.exp(-big / 1.4) + 0.35 * math.exp(-big / 6))
    return c, min(1, glow)
end

---------------------------------------------------------------- cover (closed book), 512x1024, art 506x644
-- spine 0..45, board 46..505; the page is 5 : 7 (460 x 644)
local CW, CH, SPINE = 506, 644, 46
local BX0, BX1 = SPINE, CW - 1
local CX, CY = (BX0 + BX1) / 2, 322
local PANEL = { BX0 + 46, 140, BX1 - 46, 504 }
local CLASPS = { 172, 472 }

-- distance from (x, y) to the segment (ax, ay)-(bx, by)
local function segDist(x, y, ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
    local px, py = ax + t * dx - x, ay + t * dy - y
    return sqrt(px * px + py * py)
end
-- gold leaf on the board: a compass rose around the crest (eight points, two rings: the gems the honours bring are
-- set on the outer one, UI/Book.lua) and a fillet with a diamond under the title and over the name
local ROSE_R, HUB_R = 124, 36
local MED_R = 140
local function goldLeaf(x, y)
    local function line(d, wd) local t = 1 - d / wd return t > 0 and min(1, t * 1.8) or 0 end
    local g = 0
    local dx, dy = x - CX, y - CY
    local r = sqrt(dx * dx + dy * dy)
    if r < 170 then
        g = max(g, line(abs(r - ROSE_R), 1.4), line(abs(r - HUB_R), 1.2), line(abs(r - ROSE_R + 6), 0.8))
        -- the gilt rim of the medallion: a fillet, a row of beads, a fillet
        g = max(g, line(abs(r - MED_R - 4), 1.6), line(abs(r - MED_R - 16), 1.0))
        if abs(r - MED_R - 10) < 3 then
            local a = math.atan(dy, dx)
            local s = (a / (2 * pi) * 96) % 1
            local bx = (s - 0.5) * (2 * pi * (MED_R + 10) / 96)
            if sqrt(bx * bx + (r - MED_R - 10) ^ 2) < 2.2 then g = 1 end
        end
        for i = 0, 7 do
            local a = i * pi / 4 - pi / 2
            local long = (i % 2 == 0)
            local len, wd = long and 152 or 98, long and 13 or 9
            local ca, sa = cos(a), sin(a)
            local bx, by = CX + ca * HUB_R, CY + sa * HUB_R
            local tx, ty = CX + ca * len, CY + sa * len
            local lx, ly = bx - sa * wd, by + ca * wd
            local rx, ry = bx + sa * wd, by - ca * wd
            g = max(g, line(segDist(x, y, lx, ly, tx, ty), 1.2), line(segDist(x, y, rx, ry, tx, ty), 1.2))
            -- one half of each point filled, as on a sea chart
            local cross = (tx - lx) * (y - ly) - (ty - ly) * (x - lx)
            local cross2 = (bx - lx) * (y - ly) - (by - ly) * (x - lx)
            local along = ((x - bx) * ca + (y - by) * sa)
            local side = (x - bx) * -sa + (y - by) * ca
            if along > 0 and side > 0 and side < wd * (1 - along / (len - HUB_R)) and r > HUB_R + 2 then
                g = max(g, 0.85)
            end
            local _ = cross + cross2
        end
    end
    -- fillets: under the title and over the name, each with a diamond in its middle
    for _, fy in ipairs({ 132, 520 }) do
        if abs(x - CX) < 112 then g = max(g, line(abs(y - fy), 0.9)) end
        if abs(x - CX) + abs(y - fy) < 6 then g = 1 end
    end
    return g
end

-- a raised gilt line: height (domed) and coverage for the edge pixels
local function ridge(d, wd)
    local cov = max(0, min(1, wd - d + 0.5))
    if cov <= 0 then return 0, 0 end
    local t = max(0, 1 - (d / (wd + 0.5)) ^ 2)
    return sqrt(t), cov
end
-- a leaf of the filigree: from (ax, ay) to the tip (bx, by), widest (w) a third of the way, domed
local function leaf(x, y, ax, ay, bx, by, w)
    local dx, dy = bx - ax, by - ay
    local len2 = dx * dx + dy * dy
    local t = ((x - ax) * dx + (y - ay) * dy) / len2
    if t < -0.1 or t > 1 then return 0, 0 end
    local px, py = ax + t * dx - x, ay + t * dy - y
    local d = sqrt(px * px + py * py)
    local ww = w * (t < 0.33 and sqrt(max(0, (t + 0.1) / 0.43)) or (1 - t) / 0.67)
    return ridge(d, ww)
end

-- the gilt filigree on the board: two frame lines with a running twist between them, a fleuron in each corner,
-- a crest at the top and the foot and on the hinge side; returns height and coverage
local FR_OUT, FR_IN = 11, 31                    -- the frame lines, from the edge of the board
local function filigree(x, y)
    if x < BX0 then return 0, 0 end
    local H, C = 0, 0
    local function put(h, c) if c > 0 then H, C = max(H, h), max(C, c) end end
    local u0 = min(x - BX0, BX1 - x)                -- distance to the nearer side edge
    local v0 = min(y, CH - 1 - y)                   -- distance to the top or the foot
    -- the frame lines
    put(ridge(abs(rectDist(x, y, BX0 + FR_OUT, FR_OUT, BX1 - FR_OUT, CH - 1 - FR_OUT)), 1.6))
    put(ridge(abs(rectDist(x, y, BX0 + FR_IN, FR_IN, BX1 - FR_IN, CH - 1 - FR_IN)), 1.3))
    put(ridge(abs(rectDist(x, y, BX0 + FR_IN + 5, FR_IN + 5, BX1 - FR_IN - 5, CH - 6 - FR_IN)), 0.6))
    -- the twist: two waves crossing between the lines, along the side nearer to the point
    local mid = (FR_OUT + FR_IN) / 2
    local s, u
    if u0 < v0 then s, u = y, u0 else s, u = x - BX0, v0 end
    if u > FR_OUT + 2 and u < FR_IN - 2 then
        local A, P = 6, 26
        for _, ph in ipairs({ 0, pi }) do
            local a = 2 * pi * s / P + ph
            local slope = A * 2 * pi / P * cos(a)
            put(ridge(abs(u - mid - A * sin(a)) / sqrt(1 + slope * slope), 0.9))
        end
        -- a dot in each eye of the twist
        local e = (s / P * 2 + 0.5) % 1
        if abs(e - 0.5) < 0.12 then put(ridge(sqrt(((e - 0.5) * P / 2) ^ 2 + (u - mid) ^ 2), 1.5)) end
    end
    -- the corner fleurons
    for _, c in ipairs({ { BX0, 0, 1, 1 }, { BX1, 0, -1, 1 }, { BX0, CH - 1, 1, -1 }, { BX1, CH - 1, -1, -1 } }) do
        local cu, cv = (x - c[1]) * c[3], (y - c[2]) * c[4]
        if cu >= 0 and cv >= 0 and cu < 96 and cv < 96 then
            local r = sqrt((cu - 21) ^ 2 + (cv - 21) ^ 2)
            if r < 11 then put(1.6 + 1.8 * cos(r / 11 * pi / 2), 1) end                -- boss over the frame corner
            put(ridge(abs(r - 15), 1.3))
            put(leaf(cu, cv, 32, 32, 74, 74, 8))                                         -- along the diagonal
            put(leaf(cu, cv, 36, 21, 92, 21, 6))                                         -- along the top or foot
            put(leaf(cu, cv, 21, 36, 21, 92, 6))                                         -- along the side
            put(leaf(cu, cv, 34, 28, 66, 44, 4))                                         -- small leaves beside
            put(leaf(cu, cv, 28, 34, 44, 66, 4))
            local q = sqrt((cu - 21) ^ 2 + (cv - 21) ^ 2)
            if cu > 30 and cv > 30 then put(ridge(abs(q - 62), 1.0)) end                 -- an arc across the corner
        end
    end
    -- the crests at the top and the foot: a lozenge with a boss, a leaf to each side, a spike outward and inward
    for _, cy in ipairs({ mid, CH - 1 - mid }) do
        local dx, dy = x - CX, y - cy
        if abs(dx) < 76 and abs(dy) < 30 then
            local dia = abs(dx) / 22 + abs(dy) / 15
            if dia < 1 then put(1.4 + 1.6 * (1 - dia) - (abs(dia - 0.62) < 0.07 and 1.2 or 0), 1) end
            local r = sqrt(dx * dx + dy * dy)
            if r < 6 then put(3.2 + 1.5 * cos(r / 6 * pi / 2), 1) end
            for sx = -1, 1, 2 do
                put(leaf(x, y, CX + sx * 18, cy, CX + sx * 74, cy, 5))
                put(leaf(x, y, CX + sx * 24, cy, CX + sx * 48, cy + 13, 3))
                put(leaf(x, y, CX + sx * 24, cy, CX + sx * 48, cy - 13, 3))
            end
        end
    end
    -- on the hinge side, half way down: the same crest turned upright
    do
        local cx = BX0 + mid
        local dx, dy = x - cx, y - CY
        if abs(dx) < 30 and abs(dy) < 76 then
            local dia = abs(dx) / 15 + abs(dy) / 22
            if dia < 1 then put(1.4 + 1.6 * (1 - dia) - (abs(dia - 0.62) < 0.07 and 1.2 or 0), 1) end
            local r = sqrt(dx * dx + dy * dy)
            if r < 6 then put(3.2 + 1.5 * cos(r / 6 * pi / 2), 1) end
            for sy = -1, 1, 2 do put(leaf(x, y, cx, CY + sy * 18, cx, CY + sy * 74, 5)) end
        end
    end
    return H, C
end

-- metal parts: returns height (0 = none) and a coverage 0..1
local function coverMetal(x, y)
    -- (10.12.: gilt filigree in place of the plain brass corner plates)
    local fh, fc = filigree(x, y)
    -- (8.12.: no medallion ring and no framed plates any more; the title and the name are stamped straight into
    -- the leather, the crest sits in the hub of a compass rose of gold leaf over the map pressed into the board)
    local gl = goldLeaf(x, y)
    if gl > 0.35 and gl * 0.6 >= fh then return 0.6 * gl, 1 end
    -- catches of the clasps on the fore-edge: a cast plate, domed with a bevelled rim, an engraved border, a
    -- boss in the middle and two rivets, so it catches the light like the corners
    for _, cy in ipairs(CLASPS) do
        local x0, x1 = BX1 - 42, BX1 - 4          -- (outside the panel: the map pressed into it stays clear of them)
        if x > x0 and x < x1 and abs(y - cy) < 23 then
            local e = min(x - x0, x1 - x, 23 - abs(y - cy))
            local h = 1.0 + 3.2 * sin(min(1, e / 7) * pi / 2)
            h = h - 1.1 * groove(e - 6.5, 1.2)                          -- engraved border
            local cx = (x0 + x1) / 2
            local d = sqrt((x - cx) ^ 2 + (y - cy) ^ 2)
            if d < 9 then h = h + 4.5 * cos(d / 9 * pi / 2) end       -- boss
            for _, ry in ipairs({ cy - 15, cy + 15 }) do
                local dr = sqrt((x - cx) ^ 2 + (y - ry) ^ 2)
                if dr < 3 then h = h + 1.6 * cos(dr / 3 * pi / 2) end
            end
            return h, 1
        end
    end
    return fh, fc
end

-- the leather: grain, wrinkles, tooling (pressed in), recessed fields, straps and bands (raised)
local function coverLeather(x, y)
    local h = fbm(x / 2.1, y / 2.1, 3, 3) * 0.9
    local w = fbm(x / 20, y / 15, 11, 4)
    h = h + abs(w - 0.5) * 3.2
    local tool, strap, crack, glow = 0, 0, 0, 0
    if x >= BX0 then
        -- (the old blind lines at 16 and 24 gave way to the gilt frame; 10.12.)
        -- the medallion: a round field pressed into the board, the map of the land inside it
        local mr = sqrt((x - CX) ^ 2 + (y - CY) ^ 2)
        if mr < MED_R then h = h - 1.4 * min(1, (MED_R - mr) / 3) end
        tool = max(tool, groove(mr - MED_R, 1.6))
        -- (the panel is left smooth: the game presses the map of the land where the journey began into it)
        -- the hub of the rose is pressed in a little, so the crest lies in a hollow
        local r = sqrt((x - CX) ^ 2 + (y - CY) ^ 2)
        if r <= 34 then h = h - 1.6 * min(1, (34 - r) / 3) end
        -- leather straps of the clasps, coming round from the back
        -- (a thick strap, rounded at its edges, stitched along both sides, darker than the board)
        for _, cy in ipairs(CLASPS) do
            local dy = abs(y - cy)
            if x > BX1 - 20 and dy < 16 then
                h = h + 7 * sin(min(1, (16 - dy) / 5) * pi / 2) + 0.6 * fbm(x / 3, y / 3, 61, 2)
                if abs(dy - 11.5) < 1.1 and (x % 6) < 3 then h = h - 1.6 end      -- stitches
                strap, tool = 1, 0                                                    -- (lies over the tooling)
            end
        end
        -- the cracked leather (not on the straps); in the panel, where the game presses the map in, fainter
        if strap == 0 then
            crack, glow = crackAt(x, y)
            if sqrt((x - CX) ^ 2 + (y - CY) ^ 2) < MED_R then crack, glow = crack * 0.25, 0 end
            h = h - crack * 2.4
        end
    else
        crack, glow = crackAt(x, y)
        crack, glow = crack * 0.7, glow * 0.3
        h = h - crack * 2.0
        -- spine: five raised bands and a recessed label
        for i = 0, 4 do
            local by = 96 + i * 120
            local d = abs(y - by)
            if d < 12 then h = h + 7 * cos(d / 12 * pi / 2) end
        end
        local d = rectDist(x, y, 8, 134, SPINE - 8, 204)
        if d < 0 then h = h - min(1, -d / 2) * 1.6 end
        h = h - (1 - min(1, x / 6)) * 3 - (1 - min(1, (SPINE - x) / 4)) * 1.5   -- rounded spine and hinge
    end
    return h - tool * 2.8, tool, strap, crack, glow
end

local function renderCover(name)
    local B = BINDINGS[name]
    local img = newImage(512, 1024)
    for y = 0, 1023 do for x = 0, 511 do img[y][x][4] = 1 end end   -- opaque, so it can be stored at 24 bit
    local LH, MH, MM, TL, SL, CR, GL = {}, {}, {}, {}, {}, {}, {}
    for y = -1, CH do
        local lh, mh, mm, tl, sl, cr, gl = {}, {}, {}, {}, {}, {}, {}
        SL[y], CR[y], GL[y] = sl, cr, gl
        for x = -1, CW do
            lh[x], tl[x], sl[x], cr[x], gl[x] = coverLeather(x, y)
            mh[x], mm[x] = coverMetal(x, y)
        end
        LH[y], MH[y], MM[y], TL[y] = lh, mh, mm, tl
    end
    local function leatherAt(x, y)
        local diff, spec = shade(LH[y][x + 1] - LH[y][x - 1], LH[y + 1][x] - LH[y - 1][x], 1.0)
        local c = B.leather
        local mott = 0.80 + 0.40 * fbm(x / 40, y / 40, 23, 3)
        local rub = 0
        -- rubbed lighter along the edges, the bands and around the metal
        local edge = min(x - BX0 + (x < BX0 and 999 or 0), BX1 - x, y, CH - 1 - y)
        if x >= BX0 and edge < 14 then rub = (14 - edge) / 14 * 0.35 end
        -- the board a little lighter in its middle, darker towards the edges
        local dx, dy = (x - CX) / (CW / 2), (y - CY) / (CH / 2)
        local vig = 1.12 - 0.30 * min(1, dx * dx + dy * dy)
        local k = (0.55 + diff * 0.62) * mott * (1 + rub) * vig
        k = k * (1 - TL[y][x] * 0.38) * (1 - SL[y][x] * 0.42) * (1 - CR[y][x] * 0.55)
        local r, g, b = c[1] * k + spec * 0.05, c[2] * k + spec * 0.04, c[3] * k + spec * 0.03
        -- embers: a hot core in the crack, an orange glow beside it
        local e = GL[y][x]
        if e > 0 then
            r, g, b = r + e * 1.05, g + e * e * 0.62 + e * 0.12, b + e * e * 0.16
        end
        return r, g, b
    end
    for y = 0, CH - 1 do
        for x = 0, CW - 1 do
            local r, g, b
            local cov = MM[y][x]
            if cov > 0 then
                local diff, spec = shade(MH[y][x + 1] - MH[y][x - 1], MH[y + 1][x] - MH[y - 1][x], 1.4)
                local pat = fbm(x / 7, y / 7, 71, 3)
                local wear = max(0, pat - 0.55) * 1.8
                local m, p = B.metal, B.patina
                local k = 0.42 + diff * 0.75
                r = (m[1] * (1 - wear) + p[1] * wear) * k + spec * 0.9
                g = (m[2] * (1 - wear) + p[2] * wear) * k + spec * 0.85
                b = (m[3] * (1 - wear) + p[3] * wear) * k + spec * 0.7
                -- dark seam where metal meets leather
                if MM[y][x - 1] == 0 or MM[y][x + 1] == 0 or MM[y - 1][x] == 0 or MM[y + 1][x] == 0 then r, g, b = r * 0.6, g * 0.6, b * 0.6 end
                -- thin gilt lines cover a pixel only in part: the leather shows through at their edges
                if cov < 1 then
                    local lr, lg, lb = leatherAt(x, y)
                    r, g, b = r * cov + lr * (1 - cov), g * cov + lg * (1 - cov), b * cov + lb * (1 - cov)
                end
            else
                r, g, b = leatherAt(x, y)
                -- a soft shadow beside the gilding (towards the lower right, away from the light)
                local sh = max(MM[y - 1][x - 1], MM[y - 1][x] * 0.6, MM[y][x - 1] * 0.6)
                if sh > 0 then r, g, b = r * (1 - sh * 0.45), g * (1 - sh * 0.45), b * (1 - sh * 0.45) end
            end
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = r, g, b, 1
        end
    end
    return img, CW, CH
end

---------------------------------------------------------------- binding tile (leather around the open pages), 256x256
-- the cracks of the cover again, but wrapping at the edge of the tile (cells of a grid that repeats every n cells)
local function cellEdgeTile(x, y, cell, seed, n)
    local wx = x + (fbm(x / cell, y / cell, seed + 5, 2, n) - 0.5) * cell * 0.6
    local wy = y + (fbm(x / cell, y / cell, seed + 9, 2, n) - 0.5) * cell * 0.6
    local cx, cy = floor(wx / cell), floor(wy / cell)
    local f1, f2 = 1e9, 1e9
    for j = -1, 1 do
        for i = -1, 1 do
            local hx, hy = (cx + i) % n, (cy + j) % n
            local px = (cx + i + 0.15 + 0.7 * hash(hx, hy, seed)) * cell
            local py = (cy + j + 0.15 + 0.7 * hash(hx, hy, seed + 1)) * cell
            local d = sqrt((wx - px) ^ 2 + (wy - py) ^ 2)
            if d < f1 then f1, f2 = d, f1 elseif d < f2 then f2 = d end
        end
    end
    return (f2 - f1) / 2
end

local function renderBinding(name)
    local B, N = BINDINGS[name], 256
    local img = newImage(N, N)
    local H, CRK, GLO = {}, {}, {}
    for y = -1, N do
        local row, cr, gl = {}, {}, {}
        for x = -1, N do
            local xx, yy = x % N, y % N
            local g = fbm(xx / 2, yy / 2, 3, 3, N / 2) * 0.9
            local w = fbm(xx / 32, yy / 32, 11, 4, N / 32)
            -- (10.12.: cracked like the cover, a few embers in the big cracks)
            local big = cellEdgeTile(xx, yy, 32, 101, 8)
            local fine = cellEdgeTile(xx, yy, 16, 131, 16)
            local dry = min(1, max(0, (fbm(xx / 64, yy / 64, 141, 3, 4) - 0.36) * 4))
            local c = max(groove(big, 1.4) * dry, groove(fine, 0.9) * 0.5)
            local hot = min(1, max(0, (fbm(xx / 128, yy / 128, 161, 3, 2) - 0.58) * 4)) * dry * 0.6
            cr[x], gl[x] = c, min(1, hot * (math.exp(-big / 1.4) + 0.35 * math.exp(-big / 6)))
            row[x] = g + abs(w - 0.5) * 3.2 - c * 2.2
        end
        H[y], CRK[y], GLO[y] = row, cr, gl
    end
    for y = 0, N - 1 do
        for x = 0, N - 1 do
            local diff = shade(H[y][x + 1] - H[y][x - 1], H[y + 1][x] - H[y - 1][x], 1)
            local mott = 0.80 + 0.40 * fbm(x / 64, y / 64, 23, 3, 4)
            local k = (0.55 + diff * 0.6) * mott * (1 - CRK[y][x] * 0.55)
            local p, c = img[y][x], B.leather
            local e = GLO[y][x]
            p[1], p[2], p[3], p[4] = c[1] * k + e * 1.05, c[2] * k + e * e * 0.62 + e * 0.12, c[3] * k + e * e * 0.16, 1
        end
    end
    return img
end

---------------------------------------------------------------- gilt pieces for the binding of the open book
-- (10.12.: the filigree of the cover carried onto the binding around the open pages: a fleuron for the corners,
-- a crest for the head and the foot over the fold; drawn in gold with their own light, transparent around)
local GILT = { 0.90, 0.68, 0.30 }
local GILT_PATINA = { 0.36, 0.26, 0.10 }
local function renderGilt(w, h, fn)
    local img = newImage(w, h)
    local HH, CC = {}, {}
    for y = -1, h do
        local hr, cr = {}, {}
        for x = -1, w do hr[x], cr[x] = fn(x + 0.5, y + 0.5) end
        HH[y], CC[y] = hr, cr
    end
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local p = img[y][x]
            local cov = CC[y][x]
            if cov > 0 then
                local diff, spec = shade(HH[y][x + 1] - HH[y][x - 1], HH[y + 1][x] - HH[y - 1][x], 1.4)
                local wear = max(0, fbm(x / 7, y / 7, 71, 3) - 0.55) * 1.8
                local k = 0.42 + diff * 0.75
                for i = 1, 3 do p[i] = (GILT[i] * (1 - wear) + GILT_PATINA[i] * wear) * k + spec * (i == 3 and 0.7 or 0.88) end
                p[4] = cov
            else
                -- a soft shadow on the leather beside the gilding, towards the lower right
                local sh = max(CC[y - 1][x - 1], CC[y - 1][x] * 0.6, CC[y][x - 1] * 0.6)
                p[1], p[2], p[3], p[4] = 0, 0, 0, sh * 0.45
            end
        end
    end
    return img
end
-- the corner of the binding: 64 x 64, the corner of the book at the upper left, the band 22 wide
local function renderFleuron()
    return renderGilt(64, 64, function(x, y)
        local H, C = 0, 0
        local function put(h, c) if c > 0 then H, C = max(H, h), max(C, c) end end
        local r = sqrt((x - 11) ^ 2 + (y - 11) ^ 2)
        if r < 6.5 then put(1.6 + 1.8 * cos(r / 6.5 * pi / 2), 1) end
        put(ridge(abs(r - 8.5), 1.0))
        put(leaf(x, y, 17, 11, 60, 11, 3.6))
        put(leaf(x, y, 11, 17, 11, 60, 3.6))
        put(leaf(x, y, 16, 16, 22, 22, 3))
        put(leaf(x, y, 18, 14, 34, 18, 2))
        put(leaf(x, y, 14, 18, 18, 34, 2))
        return H, C
    end)
end
-- the crest at the head and the foot of the binding: 128 x 24 (in a texture of 128 x 32), its middle on the fold
local function renderCrest()
    return renderGilt(128, 32, function(x, y)  -- (drawn in the upper 24 rows; a texture needs 32)
        local H, C = 0, 0
        local function put(h, c) if c > 0 then H, C = max(H, h), max(C, c) end end
        local dx, dy = x - 64, y - 12
        local dia = abs(dx) / 15 + abs(dy) / 9.5
        if dia < 1 then put(1.4 + 1.6 * (1 - dia) - (abs(dia - 0.62) < 0.08 and 1.2 or 0), 1) end
        local r = sqrt(dx * dx + dy * dy)
        if r < 4 then put(3.2 + 1.5 * cos(r / 4 * pi / 2), 1) end
        for sx = -1, 1, 2 do
            put(leaf(x, y, 64 + sx * 12, 12, 64 + sx * 60, 12, 3.4))
            put(leaf(x, y, 64 + sx * 17, 12, 64 + sx * 36, 4, 2.2))
            put(leaf(x, y, 64 + sx * 17, 12, 64 + sx * 36, 20, 2.2))
        end
        return H, C
    end)
end

-- the headpiece over the title of a page or a chapter: 112 x 18 (in a texture of 128 x 32), the family of the crest
-- but finer (10.12.)
local function renderHeadpiece()
    return renderGilt(128, 32, function(x, y)
        local H, C = 0, 0
        local function put(h, c) if c > 0 then H, C = max(H, h), max(C, c) end end
        local dx, dy = x - 64, y - 9
        local dia = abs(dx) / 10 + abs(dy) / 6.5
        if dia < 1 then put(1.2 + 1.4 * (1 - dia) - (abs(dia - 0.6) < 0.1 and 1.0 or 0), 1) end
        local r = sqrt(dx * dx + dy * dy)
        if r < 2.6 then put(2.8 + 1.2 * cos(r / 2.6 * pi / 2), 1) end
        for sx = -1, 1, 2 do
            put(leaf(x, y, 64 + sx * 8, 9, 64 + sx * 54, 9, 2.4))
            put(leaf(x, y, 64 + sx * 12, 9, 64 + sx * 26, 3, 1.6))
            put(leaf(x, y, 64 + sx * 12, 9, 64 + sx * 26, 15, 1.6))
            local dr = sqrt((x - 64 - sx * 58) ^ 2 + (y - 9) ^ 2)
            if dr < 2 then put(1.5 + cos(dr / 2 * pi / 2), 1) end
        end
        return H, C
    end)
end

-- the compass rose alone, to lie over the map in the medallion: 512 x 512, its hub in the middle
local function renderRose()
    return renderGilt(512, 512, function(x, y)
        local cx, cy = x - 256 + CX, y - 256 + CY
        if sqrt((cx - CX) ^ 2 + (cy - CY) ^ 2) > MED_R - 2 then return 0, 0 end
        local g = goldLeaf(cx, cy)
        if g <= 0.2 then return 0, 0 end
        return 0.6 * g, min(1, g * 1.2)
    end)
end

---------------------------------------------------------------- page tiles, 512x512, quiet so writing stays easy to read
local PAGES = {
    dark  = { col = { 0.205, 0.150, 0.105 }, mott = 0.10, fibre = 0.05, dots = -0.06 },
    light = { col = { 0.925, 0.875, 0.755 }, mott = 0.06, fibre = 0.035, dots = -0.10 },
}
local function renderPage(name)
    local P, N = PAGES[name], 512
    local img = newImage(N, N)
    for y = 0, N - 1 do
        for x = 0, N - 1 do
            local m = (fbm(x / 64, y / 64, 5, 4, 8) - 0.5) * 2 * P.mott
            -- fibres: stretched noise, mostly along the page
            local fi = (vnoise(x / 2, y / 8, 7, N / 2) - 0.5) * 2 * P.fibre
            local grain = (vnoise(x / 1.1, y / 1.1, 13, nil) - 0.5) * 0.03
            local d = hash(x // 3, y // 3, 29)
            local dot = d > 0.9985 and P.dots or 0
            local k = 1 + m + fi + grain + dot
            local p, c = img[y][x], P.col
            p[1], p[2], p[3], p[4] = c[1] * k, c[2] * k, c[3] * k, 1
        end
    end
    -- make the fine noise seamless by cross-fading a band at the right and bottom edge with the opposite side
    local B = 24
    for y = 0, N - 1 do
        for x = N - B, N - 1 do
            local t = (x - (N - B)) / B
            local a, o = img[y][x], img[y][x - (N - B)]
            for i = 1, 3 do a[i] = a[i] * (1 - t) + o[i] * t end
        end
    end
    for y = N - B, N - 1 do
        local t = (y - (N - B)) / B
        for x = 0, N - 1 do
            local a, o = img[y][x], img[y - (N - B)][x]
            for i = 1, 3 do a[i] = a[i] * (1 - t) + o[i] * t end
        end
    end
    return img
end

---------------------------------------------------------------- small grey pieces, tinted in the game
-- thumb tab: 64x64, leather tongue with a rounded end on the right and a stitch line, art 48x40
local function renderTab()
    local img = newImage(64, 64)
    local W, H, R = 48, 40, 12
    local function inside(x, y)
        if y < 0 or y >= H or x < 0 then return -1 end
        local dx = x - (W - R)
        if dx <= 0 then return min(y, H - 1 - y, W - x) end
        local cy = y < R and R or (y > H - 1 - R and H - 1 - R or y)
        return R - sqrt(dx * dx + (y - cy) ^ 2)
    end
    for y = 0, 63 do
        for x = 0, 63 do
            local e = inside(x, y)
            if e > 0 then
                local hx = inside(x + 1, y) - inside(x - 1, y)
                local hy = inside(x, y + 1) - inside(x, y - 1)
                local bulge = min(1, e / 6)
                local diff = shade(hx * (1 - bulge) * 0.5, hy * (1 - bulge) * 0.5, 1)
                local g = 0.72 + 0.22 * fbm(x / 2, y / 2, 3, 3)
                local k = (0.55 + diff * 0.55) * g
                local st = abs(inside(x, y) - 4) < 0.6 and (x % 4 < 2) and 0.55 or 1   -- stitch
                local p = img[y][x]
                p[1], p[2], p[3], p[4] = k * st, k * st, k * st, min(1, e)
            end
        end
    end
    return img, 48, 40
end

-- ribbon: 32x128 silk with a V-cut end, art 16x100
local function renderRibbon()
    local img = newImage(32, 128)
    local W, H = 16, 100
    for y = 0, H - 1 do
        for x = 0, W - 1 do
            local cut = H - 1 - 14 + abs(x - (W - 1) / 2) / ((W - 1) / 2) * 14   -- V notch
            if y < cut then
                local u = (x + 0.5) / W
                local sheen = 0.62 + 0.38 * sin(u * pi) + 0.06 * sin(y / 3 + u * 9)
                local weave = 0.94 + 0.06 * ((x + y) % 2)
                local k = sheen * weave * (0.9 + 0.1 * fbm(x / 2, y / 6, 5, 2))
                local a = min(1, cut - y)
                local p = img[y][x]
                p[1], p[2], p[3], p[4] = k, k, k, a
            end
        end
    end
    return img, W, H
end

-- frame of an initial: 128x128 white lines with alpha; a square with double rule and a flourish at each corner
local function renderInitial()
    local img = newImage(128, 128)
    for y = 0, 127 do
        for x = 0, 127 do
            local a = 0
            a = max(a, groove(rectDist(x, y, 10, 10, 117, 117), 1.6))
            a = max(a, groove(rectDist(x, y, 15, 15, 112, 112), 0.9))
            for _, c in ipairs({ { 10, 10 }, { 117, 10 }, { 10, 117 }, { 117, 117 } }) do
                local dx, dy = x - c[1], y - c[2]
                local r = sqrt(dx * dx + dy * dy)
                a = max(a, groove(r - 6, 1.3))                       -- little ring on the corner
                local ang = math.atan(dy, dx)
                -- curling tendril: an arc that spirals outwards
                local sp = 9 + (ang % (2 * pi)) * 1.2
                if r > 7 and r < 18 then a = max(a, groove(r - sp, 0.9) * 0.9) end
            end
            -- leaf dots in the middle of each side
            for _, m in ipairs({ { 64, 10 }, { 64, 117 }, { 10, 64 }, { 117, 64 } }) do
                local d = abs(x - m[1]) + abs(y - m[2]) - 4
                if d < 0 then a = 1 end
            end
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = 1, 1, 1, a
        end
    end
    return img
end

-- dog-ear: 64x64, the turned-down corner at the bottom right (the game mirrors it for the left page)
local function renderDogear()
    local img = newImage(64, 64)
    local S = 40
    for y = 0, 63 do
        for x = 0, 63 do
            local u, v = x - (64 - S), y - (64 - S)                -- 0..S inside the corner square
            if u >= 0 and v >= 0 then
                local p = img[y][x]
                if u + v < S then
                    -- the fold: lighter, with a soft shade towards the crease
                    local t = (u + v) / S
                    local k = 0.92 - 0.25 * t
                    p[1], p[2], p[3], p[4] = k, k, k, 1
                    if u + v > S - 1.5 then p[1], p[2], p[3] = 0.35, 0.35, 0.35 end
                else
                    -- the cut-away part shows the next leaf in shadow
                    local t = min(1, (u + v - S) / 10)
                    p[1], p[2], p[3], p[4] = 0, 0, 0, 0.45 * (1 - t) + 0.12
                end
            end
        end
    end
    return img
end

-- edge of the page block: 16x256, leaves seen from the side (tiles downwards)
local function renderEdge()
    local img = newImage(16, 256)
    for y = 0, 255 do
        for x = 0, 15 do
            local leaf = 0.78 + 0.22 * hash(x, 0, 3)               -- each column a leaf
            local dark = (x % 2 == 1) and 0.7 or 1
            local k = leaf * dark * (0.92 + 0.08 * vnoise(x, y / 16, 5, 16))
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = k * 0.86, k * 0.78, k * 0.60, 1
        end
    end
    return img
end

-- a patch of mist for the world map: 64x64 white, alpha falling off softly from the middle with a ragged, washed
-- edge (overlapping patches cover what was not yet walked; the map is uncovered where they are missing)
local function renderFog()
    local img = newImage(64, 64)
    for y = 0, 63 do
        for x = 0, 63 do
            local u, v = (x - 31.5) / 32, (y - 31.5) / 32
            local d = math.sqrt(u * u + v * v)
            local n = fbm(x / 64 * 4, y / 64 * 4, 7, 3, 4) - 0.5
            local a = 1 - smooth(math.max(0, math.min(1, (d + n * 0.35 - 0.35) / 0.65)))
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = 1, 1, 1, a
        end
    end
    return img
end

-- pencil hatching for the explored parts of the world map: 64x64 white, fine strokes at 45 degrees every 4 pixels,
-- the pressure of the pencil wandering and the strokes broken now and then; tiles without a seam
local function renderHatch()
    local img = newImage(64, 64)
    for y = 0, 63 do
        for x = 0, 63 do
            local t = (x + y) % 4
            local a = (t == 0) and 1 or ((t == 1 or t == 3) and 0.30 or 0)
            local press = 0.45 + 0.55 * fbm(x / 64 * 4, y / 64 * 4, 11, 3, 4)
            local gap = fbm(x / 64 * 8, y / 64 * 8, 23, 2, 8)
            if gap < 0.38 then press = press * 0.25 end
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = 1, 1, 1, a * press
        end
    end
    return img
end

-- crossed swords for the kill sites of the world map: 64x64 white, two blades crossed with guard, grip and pommel,
-- drawn as one ink silhouette with soft edges (the game tints it)
local function renderSwords()
    local img = newImage(64, 64)
    local function seg(x, y, ax, ay, bx, by)          -- distance to the segment a-b and where along it (0..1)
        local dx, dy = bx - ax, by - ay
        local t = ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)
        t = math.max(0, math.min(1, t))
        local px, py = ax + dx * t - x, ay + dy * t - y
        return math.sqrt(px * px + py * py), t
    end
    local function sword(x, y)
        local cover = 0
        local function add(d, hw) cover = math.max(cover, math.max(0, math.min(1, hw - d + 0.5))) end
        local d, t = seg(x, y, 21, 43, 57, 7)            -- blade, narrowing to the tip
        add(d, 4.2 * (1 - t) + 1.0 * t)
        d = seg(x, y, 14.5, 37.5, 26.5, 49.5)            -- guard, across the blade
        add(d, 2.8)
        d = seg(x, y, 21, 43, 12, 52)                    -- grip
        add(d, 2.4)
        d = seg(x, y, 10, 54, 10, 54)                    -- pommel
        add(d, 4.2)
        return cover
    end
    for y = 0, 63 do
        for x = 0, 63 do
            local fx, fy = x + 0.5, y + 0.5
            local a = math.max(sword(fx, fy), sword(64 - fx, fy))
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = 1, 1, 1, a
        end
    end
    return img
end

---------------------------------------------------------------- run
local JOBS = {
    cover_leder = function() return renderCover("leder") end,
    cover_allianz = function() return renderCover("allianz") end,
    cover_horde = function() return renderCover("horde") end,
    binding_leder = function() return renderBinding("leder") end,
    binding_allianz = function() return renderBinding("allianz") end,
    binding_horde = function() return renderBinding("horde") end,
    page_dark = function() return renderPage("dark") end,
    page_light = function() return renderPage("light") end,
    tab = renderTab, ribbon = renderRibbon, initial = renderInitial, dogear = renderDogear, edge = renderEdge, fog = renderFog,
    hatch = renderHatch, swords = renderSwords, fleuron = renderFleuron, crest = renderCrest, headpiece = renderHeadpiece, rose = renderRose,
}
local ORDER = { "cover_leder", "cover_allianz", "cover_horde", "binding_leder", "binding_allianz", "binding_horde",
    "page_dark", "page_light", "tab", "ribbon", "initial", "dogear", "edge", "fog", "hatch", "swords", "fleuron", "crest", "headpiece", "rose" }
local list = {}
for i = 2, #arg do list[#list + 1] = arg[i] end
if #list == 0 then list = ORDER end
for _, name in ipairs(list) do
    local fn = assert(JOBS[name], "unknown asset " .. name)
    local t0 = os.clock()
    local img, aw, ah = fn()
    writeTGA(img, OUTDIR .. "/" .. name .. ".tga")
    local scale = (img.w <= 64) and 4 or ((img.w <= 128) and 2 or 1)
    writeBMP(img, OUTDIR .. "/" .. name .. ".bmp", aw, ah, scale)
    print(string.format("%-16s %4dx%-4d %.1fs", name, img.w, img.h, os.clock() - t0))
end
