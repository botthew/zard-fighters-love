-- Minimal JSON encoder/decoder for save data
local json = {}

local function escape(s)
  return s:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('\t', '\\t')
end

local function encodeValue(v)
  local t = type(v)
  if t == "nil" then return "null"
  elseif t == "boolean" then return v and "true" or "false"
  elseif t == "number" then return tostring(v)
  elseif t == "string" then return '"' .. escape(v) .. '"'
  elseif t == "table" then
    local isArray = #v > 0
    if isArray then
      local parts = {}
      for i = 1, #v do
        parts[i] = encodeValue(v[i])
      end
      return "[" .. table.concat(parts, ",") .. "]"
    else
      local parts = {}
      for k, val in pairs(v) do
        if type(k) == "string" then
          table.insert(parts, '"' .. escape(k) .. '":' .. encodeValue(val))
        end
      end
      return "{" .. table.concat(parts, ",") .. "}"
    end
  end
  return "null"
end

function json.encode(tbl)
  return encodeValue(tbl)
end

local function skipWhitespace(s, pos)
  return s:find("%S", pos) or #s + 1
end

local function decodeValue(s, pos)
  pos = skipWhitespace(s, pos)
  local c = s:sub(pos, pos)
  if c == '"' then
    local str = ""
    pos = pos + 1
    while pos <= #s do
      local ch = s:sub(pos, pos)
      if ch == '"' then return str, pos + 1
      elseif ch == '\\' then
        pos = pos + 1
        ch = s:sub(pos, pos)
        if ch == 'n' then str = str .. '\n'
        elseif ch == 't' then str = str .. '\t'
        elseif ch == 'r' then str = str .. '\r'
        else str = str .. ch end
      else
        str = str .. ch
      end
      pos = pos + 1
    end
  elseif c == '{' then
    local obj = {}
    pos = pos + 1
    pos = skipWhitespace(s, pos)
    if s:sub(pos, pos) == '}' then return obj, pos + 1 end
    while pos <= #s do
      local key
      key, pos = decodeValue(s, pos)
      pos = skipWhitespace(s, pos)
      if s:sub(pos, pos) ~= ':' then error("Expected :") end
      pos = pos + 1
      local val
      val, pos = decodeValue(s, pos)
      obj[key] = val
      pos = skipWhitespace(s, pos)
      local ch = s:sub(pos, pos)
      if ch == '}' then return obj, pos + 1
      elseif ch == ',' then pos = pos + 1
      else error("Expected , or }") end
    end
  elseif c == '[' then
    local arr = {}
    pos = pos + 1
    pos = skipWhitespace(s, pos)
    if s:sub(pos, pos) == ']' then return arr, pos + 1 end
    while pos <= #s do
      local val
      val, pos = decodeValue(s, pos)
      table.insert(arr, val)
      pos = skipWhitespace(s, pos)
      local ch = s:sub(pos, pos)
      if ch == ']' then return arr, pos + 1
      elseif ch == ',' then pos = pos + 1
      else error("Expected , or ]") end
    end
  elseif s:sub(pos, pos + 3) == "true" then return true, pos + 4
  elseif s:sub(pos, pos + 4) == "false" then return false, pos + 5
  elseif s:sub(pos, pos + 3) == "null" then return nil, pos + 4
  else
    local numStr = s:match("^%-?%d+%.?%d*", pos)
    if numStr then return tonumber(numStr), pos + #numStr end
  end
  error("JSON decode error at pos " .. pos)
end

function json.decode(s)
  local val, _ = decodeValue(s, 1)
  return val
end

return json
