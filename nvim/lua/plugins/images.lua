-- Show images, LaTeX math and Mermaid diagrams inside Neovim.
-- Works in Ghostty (kitty graphics protocol), including inside tmux (allow-passthrough on).
vim.env.PUPPETEER_EXECUTABLE_PATH = vim.env.PUPPETEER_EXECUTABLE_PATH or "/usr/bin/chromium"

-- Normal mode: concealed diagrams always cover their code, even under the cursor.
-- Any other mode (insert, visual, ...): all diagrams hide and the code shows.
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    require("snacks.image.inline").conceal = function(self)
      local normal = vim.fn.mode():sub(1, 1) == "n"
      for _, img in pairs(self.imgs) do
        if normal or not img.opts.conceal then
          img:show()
        else
          img:hide()
        end
      end
    end
  end,
})

return {
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
        -- normal mode: diagram covers its code; code shows while the cursor is inside the block
        doc = {
          conceal = function(_, type)
            return type == "math" or type == "chart"
          end,
        },
      },
    },
  },
  {
    -- render-markdown hides the closing ``` line, which also hides the bottom of a tall
    -- diagram (snacks draws its overflow there). Leave mermaid blocks to snacks.
    "MeanderingProgrammer/render-markdown.nvim",
    opts = { code = { disable = { "mermaid" } } },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "css", "latex", "scss", "svelte", "typst", "vue" } },
  },
}
