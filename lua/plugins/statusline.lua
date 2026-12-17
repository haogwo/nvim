local lualine_colors = require("xixuegui.lualine")
local filetype_icon_fg = lualine_colors.filetype_icon

local function filetype_icon()
    local devicons = require("nvim-web-devicons")
    local icon = devicons.get_icon(vim.fn.expand("%:t"))
        or devicons.get_icon_by_filetype(vim.bo.filetype)
    return icon or ""
end

require("lualine").setup({
    options = {
        icons_enabled = true,
        theme = "xixuegui",
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        globalstatus = false,
        refresh = {
            statusline = 300,
            tabline = 300,
            winbar = 300,
        },
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = {
            "branch",
            {
                "diff",
                diff_color = {
                    added = { fg = lualine_colors.diff.added },
                    modified = { fg = lualine_colors.diff.modified },
                    removed = { fg = lualine_colors.diff.removed },
                },
            },
            {
                "diagnostics",
                symbols = {
                    error = " ",
                    warn = " ",
                    info = " ",
                    hint = "󰌵 ",
                },
            },
        },
        lualine_c = { "filename" },
        lualine_x = {
            "encoding",
            "fileformat",
            {
                filetype_icon,
                color = { fg = filetype_icon_fg },
                padding = { left = 1, right = 0 },
                separator = "",
            },
            { "filetype", icons_enabled = false, padding = { left = 1, right = 1 } },
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
    },
    inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { "filename" },
        lualine_x = { "location" },
        lualine_y = {},
        lualine_z = {},
    },
    tabline = {
        lualine_a = {
            {
                "buffers",
                symbols = {
                    modified = " ●",
                    alternate_file = "",
                    directory = "",
                },
            },
        },
        lualine_b = {},
        lualine_c = {},
        lualine_x = {},
        lualine_y = {},
        lualine_z = {
            {
                "tabs",
                symbols = {
                    modified = " ●",
                    alternate_file = "",
                },
            },
        },
    },
})
