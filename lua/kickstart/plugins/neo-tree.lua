-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

-- Let Neo-tree handle directory buffers from startup.
vim.g.loaded_netrwPlugin = 1

vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '3' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

-- vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })

vim.keymap.set('n', '<leader>e', '<Cmd>Neotree reveal toggle left<CR>', { desc = '[E]xplorer' })

require('neo-tree').setup {
  source_selector = {
    winbar = true,
  },
  window = {
    mappings = {
      ['l'] = 'open',
      ['h'] = 'close_node',
      ['<CR>'] = 'open',
      ['Y'] = function(state)
        local node = state.tree:get_node()
        if not node or not node.id then
          vim.notify('No node selected.', vim.log.levels.WARN)
          return
        end

        if vim.fn.has 'clipboard' == 0 then
          vim.notify('System clipboard is not available.', vim.log.levels.ERROR)
          return
        end

        local filepath = node:get_id()
        local filename = node.name
        local modify = vim.fn.fnamemodify
        local choices = {
          { label = 'Filename without extension', value = modify(filename, ':r') },
          { label = 'Filename', value = filename },
          { label = 'Path relative to CWD', value = modify(filepath, ':.') },
          { label = 'Absolute path', value = filepath },
          { label = 'Path relative to HOME', value = modify(filepath, ':~') },
          { label = 'Extension', value = modify(filename, ':e') },
        }

        vim.ui.select(choices, {
          prompt = 'Choose what to copy:',
          format_item = function(item) return string.format('%-30s %s', item.label, item.value) end,
        }, function(choice)
          if choice then
            vim.fn.setreg('+', choice.value)
            vim.notify('Copied: ' .. choice.value)
          end
        end)
      end,
    },
  },
  filesystem = {
    hijack_netrw_behavior = 'open_default',
    filtered_items = { visible = true },
    window = {
      mappings = {
        ['\\'] = 'close_window',
      },
    },
  },
}
