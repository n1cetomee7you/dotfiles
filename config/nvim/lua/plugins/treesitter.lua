local languages = {
  "bash",
  "css",
  "go",
  "gomod",
  "gowork",
  "html",
  "java",
  "javascript",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "rust",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

local function start_highlight(bufnr)
  local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)
  if not lang or #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0 then
    return
  end

  local ok, err = pcall(vim.treesitter.start, bufnr, lang)
  if not ok then
    vim.notify("Treesitter highlighting failed for " .. lang .. ": " .. tostring(err), vim.log.levels.WARN)
  end
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")
      treesitter.setup()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter-highlight", { clear = true }),
        callback = function(args)
          start_highlight(args.buf)
        end,
      })

      local installed = treesitter.get_installed()
      local missing = vim.tbl_filter(function(lang)
        return not vim.tbl_contains(installed, lang)
      end, languages)
      if #missing > 0 and vim.fn.executable("tree-sitter") == 0 then
        vim.notify(
          "Treesitter parsers are missing; install the tree-sitter CLI and restart Neovim",
          vim.log.levels.WARN
        )
        return
      end

      treesitter.install(languages):await(function(err, success)
        vim.schedule(function()
          if err or not success then
            vim.notify(
              "Treesitter parser installation failed: " .. tostring(err or "see :messages"),
              vim.log.levels.ERROR
            )
          end
          for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
            if vim.api.nvim_buf_is_loaded(bufnr) and not vim.treesitter.highlighter.active[bufnr] then
              start_highlight(bufnr)
            end
          end
        end)
      end)
    end,
  },
}
