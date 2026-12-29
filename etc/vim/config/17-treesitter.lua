-- Neovim 0.12 호환성 처리:
-- nvim-treesitter의 master 브랜치는 `all = false` 옵션으로 predicate/directive를 등록하지만,
-- Neovim 0.12부터 이 옵션이 제거되어 `match[id]`가 항상 TSNode 리스트로 전달된다.
-- 핸들러를 다시 등록하면서 리스트를 기존 방식의 단일 노드(마지막 노드)로 변환한다.
if vim.fn.has("nvim-0.12") == 1 then
    local query = require("vim.treesitter.query")
    local add_predicate = query.add_predicate
    local add_directive = query.add_directive

    local function wrap(register)
        return function(name, handler, opts)
            register(name, function(match, ...)
                local nodes = {}
                for id, value in pairs(match) do
                    nodes[id] = type(value) == "table" and value[#value] or value
                end
                return handler(nodes, ...)
            end, opts)
        end
    end

    query.add_predicate = wrap(add_predicate)
    query.add_directive = wrap(add_directive)
    package.loaded["nvim-treesitter.query_predicates"] = nil
    local ok, err = pcall(require, "nvim-treesitter.query_predicates")
    query.add_predicate = add_predicate
    query.add_directive = add_directive

    if not ok then
        vim.notify("nvim-treesitter 호환성 처리 실패: " .. tostring(err), vim.log.levels.WARN)
    end
end

require'nvim-treesitter.configs'.setup {
    ensure_installed = {
        "c",
        "c_sharp",
        -- "cmake",
        "cpp",
        -- "css",
        -- "cuda",
        -- "dart",
        -- "diff",
        -- "dockerfile",
        -- "gdscript",
        -- "gitattribute",
        -- "gitconfig",
        -- "gitignore",
        -- "glsl",
        "go",
        -- "html",
        -- "http",
        -- "ini",
        -- "java",
        -- "javascript",
        -- "jsdoc",
        -- "json",
        -- "kotlin",
        -- "latex",
        -- "llvm",
        "lua",
        -- "make",
        "markdown",
        -- "perl",
        -- "php",
        "python",
        -- "query",
        -- "regex",
        -- "rst",
        -- "rust",
        -- "scala",
        -- "scss",
        -- "sql",
        -- "swift",
        -- "toml",
        -- "typescript",
        -- "vim",
        -- "vimdoc",
        -- "vue",
        -- "yaml",
    },
    sync_install = true,
    auto_install = true,
    ignore_install = {""},

    -- If you need to change the installation directory of the parsers (see -> Advanced Setup)
    -- parser_install_dir = "/some/path/to/store/parsers",
    -- Remember to run `vim.opt.runtimepath:append("/some/path/to/store/parsers")!`

    highlight = {
        enable = true,
        disable = function(lang, buf)
            local max_filesize = 10 * 1024 * 1024 -- 10 MB
            local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
            if ok and stats and stats.size > max_filesize then
                return true
            end
        end,

        -- Setting this to true will run `:h syntax` and tree-sitter at the same time.
        -- Set this to `true` if you depend on 'syntax' being enabled (like for indentation).
        -- Using this option may slow down your editor, and you may see some duplicate highlights.
        -- Instead of true it can also be a list of languages
        additional_vim_regex_highlighting = false,
    },
}
