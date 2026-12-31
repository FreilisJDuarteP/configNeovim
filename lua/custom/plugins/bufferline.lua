-- Bufferline: barra superior para navegar entre buffers abiertos
-- https://github.com/akinsho/bufferline.nvim

vim.pack.add {
  'https://github.com/akinsho/bufferline.nvim',
}

-- Asegura colores verdaderos en la terminal
vim.o.termguicolors = true

require('bufferline').setup {
  options = {
    mode = 'buffers',
    diagnostics = 'nvim_lsp',
    separator_style = 'slant',
    show_buffer_close_icons = false,
    show_close_icon = false,
  },
}

-- Atajos para moverse entre buffers
vim.keymap.set('n', '<S-h>', '<cmd>BufferLineCyclePrev<CR>', { desc = 'Buffer anterior' })
vim.keymap.set('n', '<S-l>', '<cmd>BufferLineCycleNext<CR>', { desc = 'Siguiente buffer' })
