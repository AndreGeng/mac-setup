local spec = dofile('config/nvim/lua/plugins/basic.lua')[1]
local fallback_count
vim.keymap.set('n', '<Plug>(matchup-%)', function()
  fallback_count = vim.v.count
  vim.api.nvim_win_set_cursor(0, { 3, 4 })
end)
vim.keymap.set('n', '%', '<Plug>(matchup-%)')
if spec.config then
  spec.config()
end

vim.api.nvim_buf_set_lines(0, 0, -1, false, {
  '  parse(command: unknown): string {',
  '    if (typeof command === "string") {',
  '      return command;',
  '    }',
  '  }',
})

local function check_jump(start, keys, expected)
  vim.api.nvim_win_set_cursor(0, start)
  vim.cmd.normal(keys)
  local actual = vim.api.nvim_win_get_cursor(0)
  assert(vim.deep_equal(actual, expected), string.format(
    '%s from %s in %s reached %s, expected %s',
    keys, vim.inspect(start), vim.bo.filetype, vim.inspect(actual), vim.inspect(expected)
  ))
end

local open = { 1, #vim.fn.getline(1) - 1 }
local close = { 5, 2 }
for _, filetype in ipairs({ 'typescript', 'typescriptreact' }) do
  vim.bo.filetype = filetype
  check_jump(open, '%', close)
  check_jump(close, '%', open)
  check_jump({ 1, 2 }, '%', { 3, 4 })
  check_jump(open, '2%', { 3, 4 })
  assert(fallback_count == 2, 'Counted % must pass the count to vim-matchup')
end

vim.bo.filetype = 'javascript'
check_jump(open, '%', { 3, 4 })
print('PASS Neovim TypeScript brace matching')
