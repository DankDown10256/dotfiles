return {
    {
        "stevearc/oil.nvim",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        lazy = false,
        opts = {
            -- Open directories in oil (like dired when you visit a directory)
            default_file_explorer = true,
            columns = {
                "icon",
                "permissions",
                "size",
                "mtime",
            },
            view_options = {
                show_hidden = true,
            },
            -- Edits (rename, delete, create) are applied on :w, like wdired
            delete_to_trash = true,
            skip_confirm_for_simple_edits = false,
        },
        keys = {
            { "-", "<cmd>Oil<CR>", desc = "Open parent directory (dired)" },
            {
                "<leader>-",
                function()
                    require("oil").open(vim.fn.expand("~"))
                end,
                desc = "Open home directory (dired)",
            },
        },
    },
}
