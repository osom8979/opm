-- nvim-scrollbar v2 configuration.
-- See https://github.com/petertriho/nvim-scrollbar/blob/main/docs/migration.md
require("scrollbar").setup({
    set_highlights = true,
    exclude = {
        buftypes = {
            "terminal",
        },
        filetypes = {
            "blink-cmp-menu",
            "dropbar_menu",
            "dropbar_menu_fzf",
            "DressingInput",
            "cmp_docs",
            "cmp_menu",
            "noice",
            "prompt",
            "snacks_picker_input",
            "TelescopePrompt",
        },
    },
    providers = {
        cursor = true,
        diagnostic = true,
        search = true, -- Native '/' and '?' search (no hlslens required)
        gitsigns = true, -- Requires gitsigns
        ale = false, -- Requires ALE
    },
    marks = {
        Cursor = {
            text = "█",
            priority = 0,
            highlight = "Normal",
        },
        Search = {
            text = { "-", "=" },
            priority = 1,
            highlight = { fg = "#ff9e64" },
        },
        Error = {
            text = { "-", "=" },
            priority = 2,
            highlight = { fg = "#db4b4b" },
        },
        Warn = {
            text = { "-", "=" },
            priority = 3,
            highlight = { fg = "#e0af68" },
        },
        Info = {
            text = { "-", "=" },
            priority = 4,
            highlight = { fg = "#0db9d7" },
        },
        Hint = {
            text = { "-", "=" },
            priority = 5,
            highlight = { fg = "#1abc9c" },
        },
        Misc = {
            text = { "-", "=" },
            priority = 6,
            highlight = { fg = "#9d7cd8" },
        },
        GitAdd = {
            text = "┆",
            priority = 7,
            highlight = { fg = "#9ece6a" },
        },
        GitChange = {
            text = "┆",
            priority = 7,
            highlight = { fg = "#7aa2f7" },
        },
        GitDelete = {
            text = "▁",
            priority = 7,
            highlight = { fg = "#db4b4b" },
        },
    },
    scrollbar = {
        show = true,
        visibility = "all", -- v1: show_in_active_only = false
        max_lines = false, -- disables if no. of lines in buffer exceeds this
        hide_if_all_visible = false, -- Hides everything if all lines are visible
        throttle_ms = 100,
        thumb = {
            text = "▒",
            blend = 30, -- Integer between 0 and 100. 0 for fully opaque and 100 to full transparent.
            highlight = { bg = "#292e42" },
            hide_if_all_visible = true, -- Hides thumb if all lines are visible
        },
    },
})
