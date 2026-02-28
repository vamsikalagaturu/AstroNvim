-- Snacks picker configuration for AstroNvim
-- Adds yank keymap to copy notification content and folder exclusion support

return {
  "folke/snacks.nvim",
  opts = {
    -- Dashboard with recent folders/projects
    dashboard = {
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
        { icon = " ", title = "Recent Folders", section = "projects", limit = 5, indent = 2, padding = 1 },
        { section = "startup" },
      },
    },
    picker = {
      sources = {
        -- File finder with excluded folders
        files = {
          -- Exclude common build/dependency folders
          exclude = {
            "node_modules",
            ".git",
            ".cache",
            "build",
            "dist",
            "target",      -- Rust
            "__pycache__", -- Python
            ".pytest_cache",
            "*.egg-info",
            ".venv",
            "venv",
            ".tox",
            ".mypy_cache",
            ".ruff_cache",
            "log",
            "install",
          },
        },
        -- Grep search with same excluded folders
        grep = {
          exclude = {
            "node_modules",
            ".git",
            ".cache",
            "build",
            "dist",
            "target",
            "__pycache__",
            ".pytest_cache",
            "*.egg-info",
            ".venv",
            "venv",
            ".tox",
            ".mypy_cache",
            ".ruff_cache",
            "log",
            "install",
          },
        },
        -- Explorer with excluded folders
        explorer = {
          exclude = {
            "node_modules",
            ".git",
            ".cache",
            "build",
            "dist",
            "target",
            "__pycache__",
            ".pytest_cache",
            "*.egg-info",
            ".venv",
            "venv",
            "log",
            "install",
          },
        },
        notifications = {
          -- Enable focus on preview window
          focus = "list",
          -- Add custom keymaps for notifications
          win = {
            list = {
              keys = {
                -- Yank notification content with 'y' in normal mode
                ["y"] = { 
                  function(picker, item)
                    if item then
                      local content = item.data or item.text or item.message
                      if content then
                        vim.fn.setreg("+", content)  -- Copy to system clipboard
                        vim.fn.setreg("\"", content) -- Copy to unnamed register
                        vim.notify("Yanked notification content to clipboard", vim.log.levels.INFO)
                      end
                    end
                  end,
                  mode = { "n" },
                  desc = "Yank notification content to clipboard",
                },
              },
            },
            -- Add keymap to preview window to yank content
            preview = {
              keys = {
                ["y"] = { 
                  function(picker, item)
                    if item then
                      local content = item.data or item.text or item.message
                      if content then
                        vim.fn.setreg("+", content)
                        vim.fn.setreg("\"", content)
                        vim.notify("Yanked notification content to clipboard", vim.log.levels.INFO)
                      end
                    end
                  end,
                  mode = { "n" },
                  desc = "Yank notification content",
                },
                -- Close picker with q
                ["q"] = "cancel",
              },
            },
          },
        },
      },
      -- Global preview window configuration
      win = {
        preview = {
          -- Allow focusing the preview window
          wo = {
            -- Make preview window focusable for text selection
            winhighlight = "Normal:Normal",
          },
        },
      },
    },
  },
  -- Add custom keymaps for searching in specific folders
  specs = {
    {
      "AstroNvim/astrocore",
      opts = function(_, opts)
        local maps = opts.mappings

        -- Search in any specific folder (prompts for folder name)
        maps.n["<Leader>fD"] = {
          function()
            vim.ui.input({ prompt = "Search in folder: ", default = "" }, function(folder)
              if folder and folder ~= "" then
                require("snacks").picker.files {
                  dirs = { folder },
                  desc = "Find files in " .. folder,
                }
              end
            end)
          end,
          desc = "Find files in specific folder",
        }
        
        -- Search with NO exclusions (overrides exclude list)
        maps.n["<Leader>fE"] = {
          function()
            require("snacks").picker.files {
              exclude = {}, -- Empty exclude list = no exclusions
              hidden = true,
              ignored = true,
              desc = "Find files (no exclusions)",
            }
          end,
          desc = "Find files (no exclusions)",
        }

        -- Disable the default fF mapping
        maps.n["<Leader>fF"] = false
      end,
    },
  },
}
