-- Heirline statusline configuration for AstroNvim
-- Adds full file path to the statusline

return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    local status = require("astroui.status")

    opts.statusline = {
      hl = { fg = "fg", bg = "bg" },
      status.component.mode(),
      status.component.git_branch(),
      status.component.file_info({
        -- Enable filename provider with full path
        filename = {
          modify = ":p:~", -- Show full path relative to home with ~
        },
        -- Disable unique_path since we're showing full path
        unique_path = false,
        filetype = false,
        file_modified = {
          padding = { left = 1 },
        },
        file_read_only = {
          padding = { left = 1 },
        },
      }),
      status.component.git_diff(),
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
