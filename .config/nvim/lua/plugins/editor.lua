return {
  {
    "j-hui/fidget.nvim",
    enabled = true,
    opts = {
      notification = {
        override_vim_notify = true, -- Automatically override vim.notify() with Fidget
        window = {
          max_width = 0,
        },
      },
    },
  },

  -- Todo comments
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("todo-comments").setup({
        signs = false,
      })
      local map = require("user.util").map
      -- stylua: ignore start
      map("n", "]t", function() require("todo-comments").jump_next({ "FIX", "TODO" }) end, { desc = "Next todo comment" })
      map("n", "[t", function() require("todo-comments").jump_prev({ "FIX", "TODO" }) end, { desc = "Previous todo comment" })
      map("n", "<leader>xt", "<cmd>TodoQuickFix<cr>", { desc = "Open Todo" })
      -- stylua: ignore end
    end,
  },

  -- Markdown rendering
  {
    "OXY2DEV/markview.nvim",
    ft = { "markdown", "quarto", "rmd" },
    config = function()
      require("markview").setup({
        preview = {
          filetypes = { "markdown", "quarto", "rmd" },
        },
      })
    end,
  },
}
