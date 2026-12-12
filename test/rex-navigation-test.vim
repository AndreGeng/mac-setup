if has('nvim')
  lua dofile(vim.env.REX_NVIM_NAVIGATOR)[1].config()
  execute 'source ' . fnameescape($REX_NVIM_LOADER)
else
  execute 'source ' . fnameescape($REX_NAVIGATION_SCRIPT)
endif

function! s:Navigate(key) abort
  if has('nvim')
    call luaeval('vim.fn.maparg("<C-" .. _A .. ">", "n", false, true).callback()', a:key)
  else
    execute 'normal ' . eval('"\<C-' . a:key . '>"')
  endif
endfunction

for [key, direction] in items({'h': 'left', 'j': 'down', 'k': 'up', 'l': 'right'})
  only
  let before = len(readfile($REX_NAVIGATION_TEST_LOG))
  call s:Navigate(key)
  let actual = readfile($REX_NAVIGATION_TEST_LOG)[before:]
  call assert_equal(['-S', $REX_SERVER, 'focus', '-s', $REX_BLOCK, direction], actual)
endfor

only
vsplit
wincmd h
let left = win_getid()
wincmd l
let right = win_getid()
let before = len(readfile($REX_NAVIGATION_TEST_LOG))
call s:Navigate('h')
call assert_equal(left, win_getid())
call s:Navigate('l')
call assert_equal(right, win_getid())
call assert_equal(before, len(readfile($REX_NAVIGATION_TEST_LOG)))

only
split
wincmd k
let top = win_getid()
wincmd j
let bottom = win_getid()
call s:Navigate('k')
call assert_equal(top, win_getid())
call s:Navigate('j')
call assert_equal(bottom, win_getid())
call assert_equal(before, len(readfile($REX_NAVIGATION_TEST_LOG)))
for key in ['h', 'j', 'k', 'l']
  if has('nvim')
    call assert_false(empty(maparg('<C-' . key . '>', 't', 0, 1)))
  else
    call assert_match('RexNavigate', maparg('<C-' . key . '>', 'n'))
  endif
endfor

" Reject unsupported directions without executing a command.
call RexFocus('x')
call assert_equal(before, len(readfile($REX_NAVIGATION_TEST_LOG)))

" Older Rex terminals may supply only a session ID.
let $REX_BLOCK = ''
let $REX_SESSION = 'session:legacy-test'
call RexFocus('l')
call assert_equal(['-S', $REX_SERVER, 'focus', '-s', $REX_SESSION, 'right'],
      \ readfile($REX_NAVIGATION_TEST_LOG)[before:])

" Sourcing the integration outside Rex must not change existing mappings.
let $REX_SESSION = ''
for key in ['h', 'j', 'k', 'l']
  execute 'nnoremap <C-' . key . '> :echo "original"<CR>'
endfor
execute 'source ' . fnameescape($REX_NAVIGATION_SCRIPT)
for key in ['h', 'j', 'k', 'l']
  call assert_match('original', maparg('<C-' . key . '>', 'n'))
endfor

if !empty(v:errors)
  call writefile(v:errors, $REX_NAVIGATION_TEST_ERRORS)
  cquit
endif
qa!
