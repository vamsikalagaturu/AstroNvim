-- Heirline statusline configuration for AstroNvim
-- Shows shortened directory path + full filename

return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    local status = require("astroui.status")

    -- Shorten each dir component to first char, keep filename full.
    -- e.g. ~/work/demos/project/file.py -> ~/w/d/p/file.py
    local function short_path()
      local full = vim.fn.expand("%:p:~")
      if full == "" then return "[No Name]" end
      local dir = vim.fn.fnamemodify(full, ":h")
      local file = vim.fn.fnamemodify(full, ":t")
      if dir == "." or dir == "~" or dir == "" then
        return file
      end
      -- split on "/" and shorten each component to its first char,
      -- preserving leading "~" if present
      local parts = vim.split(dir, "/", { plain = true })
      local short_parts = {}
      for i, part in ipairs(parts) do
        if part == "~" or part == "" then
          short_parts[i] = part -- keep "~" and empty leading segment intact
        else
          short_parts[i] = part:sub(1, 1)
        end
      end
      return table.concat(short_parts, "/") .. "/" .. file
    end

    -- true when window is narrow (below 120 columns)
    local function is_narrow() return vim.o.columns < 120 end

    -- file icon + path + flags as one block
    local FileBlock = {
      init = function(self)
        local filename = vim.fn.expand("%:t")
        local ext = vim.fn.expand("%:e")
        self.icon, self.icon_color =
          require("nvim-web-devicons").get_icon_color(filename, ext, { default = true })
      end,
      update = { "BufEnter", "BufNewFile", "BufWritePost", "BufModifiedSet", "VimResized" },
      -- icon
      {
        provider = function(self)
          return self.icon and (" " .. self.icon .. " ") or " "
        end,
        hl = function(self) return { fg = self.icon_color } end,
      },
      -- wide: full short path / narrow: nothing
      {
        condition = function() return not is_narrow() end,
        provider = function() return short_path() end,
      },
      -- modified / readonly flags
      {
        provider = function()
          if vim.bo.modified then return " ●" end
        end,
        hl = { fg = "green" },
      },
      {
        provider = function()
          if not vim.bo.modifiable or vim.bo.readonly then return " " end
        end,
        hl = { fg = "orange" },
      },
      { provider = " " },
    }

    opts.statusline = {
      hl = { fg = "fg", bg = "bg" },
      status.component.mode(),
      status.component.git_branch(),
      FileBlock,
      -- git diff: hidden on narrow windows
      {
        condition = function() return not is_narrow() end,
        status.component.git_diff(),
      },
      status.component.diagnostics(),
      status.component.fill(),
      status.component.cmd_info(),
      status.component.fill(),
      status.component.lsp(),
      status.component.virtual_env(),
      status.component.treesitter(),
      status.component.nav(),
      status.component.mode({ surround = { separator = "right" } }),
    }
  end,
}
