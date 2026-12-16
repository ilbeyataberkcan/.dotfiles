return {
    {
        "nvim-flutter/flutter-tools.nvim",
        ft = "dart",
        dependencies = { "nvim-lua/plenary.nvim", "saghen/blink.cmp" },
        config = function()
            require("flutter-tools").setup {
                -- Dart analyzer runs inside dartls, so analysis_options.yaml / flutter_lints are the linter.
                lsp = {
                    capabilities = require("blink.cmp").get_lsp_capabilities(),
                    settings = { completeFunctionCalls = true, showTodos = true },
                },
                widget_guides = { enabled = true },
                dev_log = { open_cmd = "botright 15split" },
            }
            pcall(require("telescope").load_extension, "flutter")

            local map = function(lhs, cmd, desc) vim.keymap.set("n", lhs, cmd, { desc = desc }) end
            map("<leader>Fr", "<cmd>FlutterRun<cr>", "Flutter run")
            map("<leader>Fq", "<cmd>FlutterQuit<cr>", "Flutter quit")
            map("<leader>Fh", "<cmd>FlutterReload<cr>", "Flutter hot reload")
            map("<leader>FR", "<cmd>FlutterRestart<cr>", "Flutter hot restart")
            map("<leader>Fd", "<cmd>FlutterDevices<cr>", "Flutter devices")
            map("<leader>Fe", "<cmd>FlutterEmulators<cr>", "Flutter emulators")
            map("<leader>Fl", "<cmd>FlutterLogToggle<cr>", "Flutter log")
            map("<leader>Fo", "<cmd>FlutterOutlineToggle<cr>", "Flutter widget outline")
        end,
    },
}
