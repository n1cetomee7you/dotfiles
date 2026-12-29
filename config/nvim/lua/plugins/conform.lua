return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        javascript = { "oxfmt" },
        javascriptreact = { "oxfmt" },
        typescript = { "oxfmt" },
        typescriptreact = { "oxfmt" },
        json = { "oxfmt" },
        jsonc = { "oxfmt" },
        yaml = { "oxfmt" },
        markdown = { "oxfmt" },
        html = { "oxfmt" },
        css = { "oxfmt" },
        scss = { "oxfmt" },
        python = { "ruff_format", "ruff_organize_imports" },
        go = { "gofmt" },
        rust = { "rustfmt" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
      },
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end
        return {
          lsp_format = "fallback",
          timeout_ms = 3000,
        }
      end,
    },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format buffer",
      },
      {
        "<leader>cF",
        function()
          vim.b.disable_autoformat = not vim.b.disable_autoformat
          vim.notify(
            vim.b.disable_autoformat and "Format on save disabled" or "Format on save enabled",
            vim.log.levels.INFO
          )
        end,
        desc = "Toggle format on save",
      },
    },
  },
}
