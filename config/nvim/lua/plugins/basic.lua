return {
  {
    'andymass/vim-matchup',
    config = function()
      vim.keymap.set('n', '%', function()
        local filetype = vim.bo.filetype
        if vim.v.count == 0 and (filetype == 'typescript' or filetype == 'typescriptreact') then
          local column = vim.fn.col('.')
          local character = vim.api.nvim_get_current_line():sub(column, column)
          if character == '{' or character == '}' then
            -- Match method braces directly instead of stopping at return statements.
            return '%'
          end
        end
        return '<Plug>(matchup-%)'
      end, { expr = true, silent = true, desc = 'Jump to matching delimiter' })
    end,
  },
  {
    -- auto rename closing HTML/XML tags
    'AndrewRadev/tagalong.vim'
  },

  {
    -- common used mappings [q,]q fro :cnext, :cprevious
    'tpope/vim-unimpaired',
  },
  {
    -- icons
    'kyazdani42/nvim-web-devicons',
  },
  {
    -- This plugin provides basic support for .env and Procfile
    'tpope/vim-dotenv'
  },
  { 'editorconfig/editorconfig-vim' },
  {
    -- Auto close parentheses and repeat by dot dot dot...
    'cohama/lexima.vim',
  },
  {
    -- zoom window using <c-w>o
    'troydm/zoomwintab.vim',
  },
  {
    -- quick rename var: crs(snake_case), crm(MixedCase),crc(camelCase),cru(UPPER_CASE),cr-(dash-case),cr.(dot.case),cr<space>(space case),crt(Title Case)
    'tpope/vim-abolish',
  },
  {
    -- Repeat.vim remaps . in a way that plugins can tap into it.
    'tpope/vim-repeat',
  },
  {
    -- Surround.vim is all about "surroundings": parentheses, brackets, quotes, XML tags, and more.
    'tpope/vim-surround',
  },

  {
    -- extend text objects
    -- Vim plugin that provides additional text objects
    'wellle/targets.vim',
  }
}
