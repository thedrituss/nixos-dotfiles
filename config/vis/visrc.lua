require('vis')

-- 1. Plugins oficiales del sistema
require('plugins/complete-word')
require('plugins/complete-filename')
require('plugins/number-inc-dec')
require('plugins/filetype')

-- 2. Configuración global al iniciar
vis.events.subscribe(vis.events.INIT, function()
    -- Tema por defecto al arrancar ('default', 'zenburn', 'solarized', 'gruvbox')
    vis:command('set theme default')
end)

-- 3. Opciones por ventana / buffer
vis.events.subscribe(vis.events.WIN_OPEN, function(win)
    vis:command('set numbers')
    vis:command('set cursorline')
    vis:command('set tabwidth 4')
    vis:command('set expandtab')
    vis:command('set autoindent')
end)

-- 4. Portapapeles del sistema (Wayland / wl-clipboard)
vis:map(vis.modes.VISUAL, ' y', '"+y')
vis:map(vis.modes.NORMAL, ' p', '"+p')

-- 5. Búsqueda interactiva de archivos con FZF
vis:command_register("fzf", function()
    local tmp = os.tmpname()
    vis:command("!fzf < /dev/tty > " .. tmp .. " || true")

    local f = io.open(tmp, "r")
    if f then
        local file = f:read("*line")
        f:close()
        if file and file ~= "" then
            vis:command(string.format('e "%s"', file))
        end
    end
    os.remove(tmp)
end)

-- 6. Selector interactivo de temas con FZF
vis:command_register("themes", function()
    local tmp = os.tmpname()
    -- Lista los temas de serie más cualquier tema añadido en ~/.config/vis/themes/
    local cmd = "!(printf 'default\nsolarized\nzenburn\n'; [ -d ~/.config/vis/themes ] && ls -1 ~/.config/vis/themes/ | sed 's/\\.lua$//') | sort -u | fzf --prompt='Tema > ' < /dev/tty > " .. tmp .. " || true"
    vis:command(cmd)

    local f = io.open(tmp, "r")
    if f then
        local theme = f:read("*line")
        f:close()
        if theme and theme ~= "" then
            vis:command("set theme " .. theme)
        end
    end
    os.remove(tmp)
end)

-- 7. Atajos de teclado ( como líder)
vis:map(vis.modes.NORMAL, ' f', ':fzf')       -- Buscar archivo
vis:map(vis.modes.NORMAL, ' t', ':themes')    -- Cambiar tema
vis:map(vis.modes.NORMAL, ' w', ':w')         -- Guardar
vis:map(vis.modes.NORMAL, ' q', ':q')         -- Salir