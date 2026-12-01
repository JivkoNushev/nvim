-- Prolog setup (SWI-Prolog + lsp_server pack)

-- .pl files are Prolog, not Perl
vim.filetype.add { extension = { pl = 'prolog', pro = 'prolog' } }

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'prolog',
  callback = function(ev)
    vim.bo[ev.buf].shiftwidth = 4
    vim.bo[ev.buf].tabstop = 4
    vim.bo[ev.buf].expandtab = true
    vim.bo[ev.buf].commentstring = '% %s'

    -- Language server (needs: swipl + `pack_install(lsp_server)`)
    if vim.fn.executable 'swipl' == 1 then
      vim.lsp.start {
        name = 'prolog_ls',
        cmd = { 'swipl', '-g', 'use_module(library(lsp_server)).', '-g', 'lsp_server:main', '-t', 'halt', '--', 'stdio' },
        root_dir = vim.fs.root(ev.buf, { 'pack.pl', '.git' }) or vim.fn.getcwd(),
      }
    end

    -- <leader>pr : save and open swipl with this file loaded, in a right split
    vim.keymap.set('n', '<leader>pr', function()
      vim.cmd 'write'
      vim.cmd('botright vsplit | vertical resize 80 | terminal swipl ' .. vim.fn.shellescape(vim.fn.expand '%'))
      vim.cmd 'startinsert'
    end, { buffer = ev.buf, desc = '[P]rolog [R]EPL' })
  end,
})

return {}
