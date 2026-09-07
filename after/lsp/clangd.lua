-- ESP-IDF clangd setup. Auto-merged over nvim-lspconfig's lsp/clangd.lua.
--
--  * esp-clangd          - Espressif's clangd fork; upstream clangd has no
--                          Xtensa target so ESP32 TUs never compile/index.
--  * --resource-dir      - esp-clangd ships no builtin headers; borrow them
--                          from the esp-clang package or every TU dies on a
--                          missing <stddef.h> and definitions never get indexed.
--  * --query-driver      - let clangd run the xtensa/riscv GCC to learn its
--                          target + system header paths (keep `**/*` literal).
--  * --compile-commands-dir - point clangd at <project>/build explicitly.
--                          Its auto-discovery misses a sibling build/ dir, and
--                          without this it uses a different index cache than the
--                          one warm-clangd-index.py filled -> you land on the
--                          .h *declaration* instead of the *definition*.
--
-- Project side: run the indexer once so cross-file "go to definition" works --
--   cd <project> && ./warm-clangd-index.py     (or leave the editor open ~15m)

local tools = vim.fn.expand '~/.espressif/tools'
local ver = 'esp-21.1.3_20260408' -- bump when the esp-clang / esp-clangd tools update

-- Nearest ancestor of `path` that contains build/compile_commands.json.
local function find_build_dir(path)
  local start = (path and path ~= '') and path or (vim.fn.getcwd() .. '/_')
  for dir in vim.fs.parents(start) do
    if vim.uv.fs_stat(dir .. '/build/compile_commands.json') then
      return dir .. '/build'
    end
    if vim.uv.fs_stat(dir .. '/.git') then
      return -- stop at the repo root
    end
  end
end

return {
  cmd = function(dispatchers, config)
    local cmd = {
      tools .. '/esp-clangd/' .. ver .. '/esp-clangd/bin/clangd',
      '--background-index',
      '--resource-dir=' .. tools .. '/esp-clang/' .. ver .. '/esp-clang/lib/clang/21',
      '--query-driver=' .. tools .. '/**/bin/*-elf-*',
      '-j=12',
    }
    local root = config and config.root_dir
    local build_dir = (root and vim.uv.fs_stat(root .. '/build/compile_commands.json') and root .. '/build')
      or find_build_dir(vim.api.nvim_buf_get_name(0))
    if build_dir then
      cmd[#cmd + 1] = '--compile-commands-dir=' .. build_dir
    end
    return vim.lsp.rpc.start(cmd, dispatchers)
  end,
}
