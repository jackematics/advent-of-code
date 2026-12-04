require 'input-reader'

local input = Read_File 'day10/example.txt'
-- local input = Read_File 'day10/input.txt'

-- PART 1

local machines = {}

for _, raw in ipairs(input) do
  local machine = { btn_schema = {} }
  for val in string.gmatch(raw, '([^ ]+)') do
    local val_0 = string.sub(val, 1, 1)
    if val_0 == '[' then
      local dot_to_0 = string.gsub(string.sub(val, 2, #val - 1), '%.', '0')

      machine.il_diagram = string.gsub(dot_to_0, '%#', '1')
    end

    if val_0 == '(' then
      local btn_val = {}
      for i = 1, #machine.il_diagram do
        btn_val[i] = '0'
      end

      for btn_i in string.gmatch(string.sub(val, 2, #val - 1), '([^,]+)') do
        btn_val[btn_i + 1] = '1'
      end

      table.insert(machine.btn_schema, table.concat(btn_val))
    end
  end
  table.insert(machines, machine)
end

local function print_btn_schema(btn_schema)
  for i, schema in ipairs(btn_schema) do
    io.write(schema)
    if i ~= #btn_schema then
      io.write ', '
    end
  end
end

for _, machine in ipairs(machines) do
  print(tonumber(machine.il_diagram, 2))
  print_btn_schema(machine.btn_schema)
  print()
  print()
end

local function at(str, index)
  return string.sub(str, index)
end

local function modulo_binary_add(a, b)
  local result = ''
  for i = 1, #a do
    if at(a, i) == '0' and at(b, i) == '0' or at(a, i) == '1' and at(b, i) == '1' then
      result = result .. '0'
    else
      result = result .. '1'
    end
  end

  return result
end

local function to_binary(n, length)
  local result = {}
  repeat
    table.insert(result, 1, n % 2)
    n = math.floor(n / 2)
  until n == 0

  while #result < length do
    table.insert(result, 1, 0)
  end

  return table.concat(result)
end

--
--TODO:
-- x = tonumber(il_diag, 2)
-- find the smallest a1, a2, ..., ai such that a1 * btn[1] + a2 * btn[2] + ... + ai * btn[n] = x
-- sum a1 to ai for result

local function coin_change_algorithm(btn_schema, amount)
  local dp = {}
  dp[1] = 0

  for i = 2, amount + 1 do
    dp[i] = math.huge
  end

  for i = 2, amount + 1 do
    local currentAmount = i - 1

    for _, btn in ipairs(btn_schema) do
      local dec_btn = tonumber(btn, 2)
      if currentAmount >= dec_btn then
        dp[i] = math.min(dp[i], dp[i - dec_btn] + 1)
      end
    end
  end

  if dp[amount + 1] == math.huge then
    return -1
  end

  return dp[amount + 1]
end

local sum = 0
for _, machine in ipairs(machines) do
  local multiplier = 0
  local coin_change
  repeat
    coin_change = coin_change_algorithm(machine.btn_schema, tonumber(machine.il_diagram, 2) + (multiplier * 2 ^ #machine.il_diagram))
    multiplier = multiplier + 1
  until coin_change ~= -1

  print(coin_change)

  sum = sum + coin_change
end

print('part 1:', sum)
