vim.opt.expandtab = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.modeline = false
vim.opt.diffopt:append("algorithm:histogram")
vim.opt.completeopt = { "menuone", "noselect" }
vim.opt.path:append("**")
vim.opt.wildmode = { "longest:full", "full" }
vim.opt.wildignore:append({ ".hg", ".svn", "*~", "*.png", "*.jpg", "*.gif", "*.min.js", "*.swp", "*.o", "vendor", "dist", "_site" })
vim.o.colorcolumn = "80"
vim.o.scrolloff = 5
vim.o.winborder = "rounded"
vim.o.autocomplete = true
vim.o.clipboard = "unnamedplus"
vim.o.jumpoptions = "view"

local function transparent()
    for _, g in ipairs({ "Normal", "NormalNC", "SignColumn", "EndOfBuffer", "MsgArea" }) do 
            vim.api.nvim_set_hl(0, g, { bg = "none" }) 
    end
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = transparent })
transparent()

-- restore last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
    command = [[if &filetype !~# 'commit' | silent! exe 'normal! g`"zv' | endif]],
})

vim.g.mapleader = " "
vim.keymap.set("n", "<leader>le", "<cmd>Lexplore<CR>", { desc = "Toggle Netrw Explorer" })
vim.diagnostic.config({ virtual_text = { spacing = 2 }, severity_sort = true, float = { source = "always" } })

-- lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
                                "https://github.com/folke/lazy.nvim.git", lazypath })
    if vim.v.shell_error ~= 0 then error("Failed to clone lazy.nvim:\n" .. out) end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    {
        "Julian/lean.nvim",
        ft = "lean",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = { mappings = true },
    },
    {
        -- Rust (Neovim 0.12+)
        "mrcjkb/rustaceanvim",
        version = "^9",
        init = function()
            vim.opt.wildignore:append("**/target/**")
            local format_group = vim.api.nvim_create_augroup("RustFormat", {})
            local maps = {
                ["<leader>a"] = "codeAction",
                K = { "hover", "actions" },
                ["<leader>rr"] = "runnables",
                ["<leader>rt"] = "testables",
                ["<leader>re"] = "explainError",
            }
            vim.g.rustaceanvim = {
                server = {
                    default_settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
                    on_attach = function(client, bufnr)
                        for lhs, cmd in pairs(maps) do
                            vim.keymap.set("n", lhs, function() vim.cmd.RustLsp(cmd) end, { buffer = bufnr })
                        end
                        vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
                        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
                        vim.api.nvim_clear_autocmds({ group = format_group, buffer = bufnr })
                        vim.api.nvim_create_autocmd("BufWritePre", {
                            group = format_group,
                            buffer = bufnr,
                            callback = function() vim.lsp.buf.format({ bufnr = bufnr, name = "rust-analyzer", timeout_ms = 300 }) 
                            end,
                        })
                    end,
                },
            }
        end,
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = "markdown",
        opts = { enabled = false, render_modes = { "n", "c" } },
        keys = { { "<leader>mp", "<cmd>RenderMarkdown toggle<cr>", 
        ft = "markdown", 
        desc = "Toggle Markdown preview" } },
    },
})
