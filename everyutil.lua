local function import(str)
  local magic = 'https://raw.githubusercontent.com/wuhlog/idk/refs/heads/main/'
  local f, r = loadstring(game:HttpGet(magic .. str .. '.lua')
  if r then warn('there was a SYNTAX error on '..str..': ') return warn(r) end
  local s, r = pcall(f)
  if not s then warn('there was a RUNTIME error on '..str..': ') return warn(r) end
  return r
end

local toimport = {
  'CListener',
  'Event'
}

local result = {}
for _, name in ipairs(toimport) do
  result[name] = import(name)
end

return result
