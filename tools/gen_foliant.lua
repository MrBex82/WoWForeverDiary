-- Usage: lua tools/gen_foliant.lua <outdir> [asset ...]
-- Renders the textures of the folio (0.5.0) into <outdir> as TGA, and a BMP preview of each next to it
-- (<name>.bmp, drawn over a dark ground where the texture is transparent). Without assets: all of them.
-- Assets: cover_leder cover_allianz cover_horde binding_leder binding_allianz binding_horde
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
local BINDINGS = {
    leder   = { leather = { 0.30, 0.165, 0.090 }, metal = { 0.86, 0.66, 0.30 }, patina = { 0.35, 0.27, 0.12 } },
    allianz = { leather = { 0.120, 0.185, 0.340 }, metal = { 0.80, 0.82, 0.86 }, patina = { 0.30, 0.32, 0.36 } },
    horde   = { leather = { 0.330, 0.100, 0.075 }, metal = { 0.58, 0.60, 0.63 }, patina = { 0.18, 0.17, 0.16 } },
}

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
local function goldLeaf(x, y)
    local function line(d, wd) local t = 1 - d / wd return t > 0 and min(1, t * 1.8) or 0 end
    local g = 0
    local dx, dy = x - CX, y - CY
    local r = sqrt(dx * dx + dy * dy)
    if r < 160 then
        g = max(g, line(abs(r - ROSE_R), 1.4), line(abs(r - HUB_R), 1.2), line(abs(r - ROSE_R + 6), 0.8))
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

-- metal parts: returns height (0 = none) and a mask 0..1
local function coverMetal(x, y)
    -- corner pieces with a curved inner edge and a boss
    for _, c in ipairs({ { BX0, 0, 1, 1 }, { BX1, 0, -1, 1 }, { BX0, CH - 1, 1, -1 }, { BX1, CH - 1, -1, -1 } }) do
        local u, v = (x - c[1]) * c[3], (y - c[2]) * c[4]
        if u >= 0 and v >= 0 and u < 78 and v < 78 then
            local inner = sqrt((78 - u) ^ 2 + (78 - v) ^ 2) - 58      -- concave cut towards the middle
            if inner > 0 then
                local edge = min(inner, u + 2, v + 2)
                local h = 1.6 * min(1, edge / 3)
                local d = sqrt((u - 30) ^ 2 + (v - 30) ^ 2)        -- boss
                if d < 13 then h = h + 5 * cos(d / 13 * pi / 2) end
                for _, r in ipairs({ { 62, 8 }, { 8, 62 } }) do     -- rivets
                    local dr = sqrt((u - r[1]) ^ 2 + (v - r[2]) ^ 2)
                    if dr < 3.5 then h = h + 1.5 * cos(dr / 3.5 * pi / 2) end
                end
                return h, 1
            end
        end
    end
    -- (8.12.: no medallion ring and no framed plates any more; the title and the name are stamped straight into
    -- the leather, the crest sits in the hub of a compass rose of gold leaf over the map pressed into the board)
    local gl = goldLeaf(x, y)
    if gl > 0.35 then return 0.6 * gl, 1 end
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
    return 0, 0
end

-- the leather: grain, wrinkles, tooling (pressed in), recessed fields, straps and bands (raised)
local function coverLeather(x, y)
    local h = fbm(x / 2.1, y / 2.1, 3, 3) * 0.9
    local w = fbm(x / 20, y / 15, 11, 4)
    h = h + abs(w - 0.5) * 3.2
    local tool, strap = 0, 0
    if x >= BX0 then
        tool = max(tool, groove(rectDist(x, y, BX0 + 16, 16, BX1 - 16, CH - 17), 2.2))
        tool = max(tool, groove(rectDist(x, y, BX0 + 24, 24, BX1 - 24, CH - 25), 1.4))
        tool = max(tool, groove(rectDist(x, y, PANEL[1], PANEL[2], PANEL[3], PANEL[4]), 2.0))
        tool = max(tool, groove(rectDist(x, y, PANEL[1] + 7, PANEL[2] + 7, PANEL[3] - 7, PANEL[4] - 7), 1.2))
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
    else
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
    return h - tool * 2.8, tool, strap
end

local function renderCover(name)
    local B = BINDINGS[name]
    local img = newImage(512, 1024)
    for y = 0, 1023 do for x = 0, 511 do img[y][x][4] = 1 end end   -- opaque, so it can be stored at 24 bit
    local LH, MH, MM, TL, SL = {}, {}, {}, {}, {}
    for y = -1, CH do
        local lh, mh, mm, tl, sl = {}, {}, {}, {}, {}
        SL[y] = sl
        for x = -1, CW do
            lh[x], tl[x], sl[x] = coverLeather(x, y)
            mh[x], mm[x] = coverMetal(x, y)
        end
        LH[y], MH[y], MM[y], TL[y] = lh, mh, mm, tl
    end
    for y = 0, CH - 1 do
        for x = 0, CW - 1 do
            local r, g, b
            if MM[y][x] > 0 then
                local diff, spec = shade(MH[y][x + 1] - MH[y][x - 1], MH[y + 1][x] - MH[y - 1][x], 1.4)
                local pat = fbm(x / 7, y / 7, 71, 3)
                local wear = max(0, pat - 0.55) * 1.8
                local m, p = B.metal, B.patina
                local k = 0.42 + diff * 0.75
                r = (m[1] * (1 - wear) + p[1] * wear) * k + spec * 0.9
                g = (m[2] * (1 - wear) + p[2] * wear) * k + spec * 0.85
                b = (m[3] * (1 - wear) + p[3] * wear) * k + spec * 0.7
                -- dark seam where metal meets leather
                if MM[y][x - 1] == 0 or MM[y][x + 1] == 0 or MM[y - 1][x] == 0 or MM[y + 1][x] == 0 then r, g, b = r * 0.45, g * 0.45, b * 0.45 end
            else
                local diff, spec = shade(LH[y][x + 1] - LH[y][x - 1], LH[y + 1][x] - LH[y - 1][x], 1.0)
                local c = B.leather
                local mott = 0.86 + 0.28 * fbm(x / 40, y / 40, 23, 3)
                local rub = 0
                -- rubbed lighter along the edges, the bands and around the metal
                local edge = min(x - BX0 + (x < BX0 and 999 or 0), BX1 - x, y, CH - 1 - y)
                if x >= BX0 and edge < 14 then rub = (14 - edge) / 14 * 0.35 end
                local k = (0.55 + diff * 0.62) * mott * (1 + rub)
                local tool = TL[y][x]
                k = k * (1 - tool * 0.38) * (1 - SL[y][x] * 0.42)
                r, g, b = c[1] * k + spec * 0.05, c[2] * k + spec * 0.04, c[3] * k + spec * 0.03
            end
            local p = img[y][x]
            p[1], p[2], p[3], p[4] = r, g, b, 1
        end
    end
    return img, CW, CH
end

---------------------------------------------------------------- binding tile (leather around the open pages), 256x256
local function renderBinding(name)
    local B, N = BINDINGS[name], 256
    local img = newImage(N, N)
    local H = {}
    for y = -1, N do
        local row = {}
        for x = -1, N do
            local xx, yy = x % N, y % N
            local g = fbm(xx / 2, yy / 2, 3, 3, N / 2) * 0.9
            local w = fbm(xx / 32, yy / 32, 11, 4, N / 32)
            row[x] = g + abs(w - 0.5) * 3.2
        end
        H[y] = row
    end
    for y = 0, N - 1 do
        for x = 0, N - 1 do
            local diff = shade(H[y][x + 1] - H[y][x - 1], H[y + 1][x] - H[y - 1][x], 1)
            local mott = 0.86 + 0.28 * fbm(x / 64, y / 64, 23, 3, 4)
            local k = (0.55 + diff * 0.6) * mott
            local p, c = img[y][x], B.leather
            p[1], p[2], p[3], p[4] = c[1] * k, c[2] * k, c[3] * k, 1
        end
    end
    return img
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
    hatch = renderHatch, swords = renderSwords,
}
local ORDER = { "cover_leder", "cover_allianz", "cover_horde", "binding_leder", "binding_allianz", "binding_horde",
    "page_dark", "page_light", "tab", "ribbon", "initial", "dogear", "edge", "fog", "hatch", "swords" }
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
