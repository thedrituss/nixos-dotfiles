return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = { mason = false },
        clangd = { mason = false },
        neocmake = { mason = false },
        marksman = { mason = false },
        nil_ls = { enabled = false },
        nixd = { mason = false },
        ruff = { mason = false },
        pyright = { mason = false },
      },
    },
  },
}
