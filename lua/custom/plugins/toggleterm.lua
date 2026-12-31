-- Toggleterm: terminal integrada (inferior, flotante y en pestaña)
-- https://github.com/akinsho/toggleterm.nvim

vim.pack.add {
  'https://github.com/akinsho/toggleterm.nvim',
}

require('toggleterm').setup {
  size = 14,
  open_mapping = [[<F7>]], -- Funciona en modo Normal, Insert y Terminal
  shade_terminals = true,
  start_in_insert = true,
  insert_mappings = true,
  terminal_mappings = true,
  persist_size = true,
  direction = 'horizontal',
  close_on_exit = true,
  shell = vim.o.shell,
  float_opts = {
    border = 'rounded',
    winblend = 0,
  },
}

-- Atajos por modo
vim.keymap.set('n', '<leader>ts', '<cmd>ToggleTerm direction=horizontal<CR>', { desc = 'Terminal inferior' })
vim.keymap.set('n', '<leader>tf', '<cmd>ToggleTerm direction=float<CR>', { desc = 'Terminal flotante' })
vim.keymap.set('n', '<leader>tb', '<cmd>ToggleTerm direction=tab<CR>', { desc = 'Terminal en pestaña' })

-- Salir de modo terminal a Normal con doble Esc
vim.keymap.set('t', '<Esc><Esc>', [[<C-\><C-n>]], { desc = 'Salir a modo Normal en terminal' })
