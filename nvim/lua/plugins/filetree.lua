return {
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        opts = {
            -- Let oil.nvim handle directory buffers
            hijack_netrw = false,
            hijack_directories = {
                enable = false,
            },
            view = {
                width = 30,
                side = "right",
            },
            renderer = {
                indent_markers = {
                    enable = true,
                },
            },
        },
    },
}
