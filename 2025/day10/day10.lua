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
      local il_diagram = {}
      for i = 2, #val - 1 do
        if string.sub(val, i, i) == '.' then
          table.insert(il_diagram, false)
        else
          table.insert(il_diagram, true)
        end
      end
      machine.il_diagram = il_diagram
    end

    if val_0 == '(' then
      local btn_schema = {}

      for btn_i in string.gmatch(string.sub(val, 2, #val - 1), '([^,]+)') do
        table.insert(btn_schema, tonumber(btn_i))
      end
      table.insert(machine.btn_schema, btn_schema)
    end

    if val_0 == '{' then
      local jolt_reqs = {}
      for req in string.gmatch(string.sub(val, 2, #val - 1), '([^,]+)') do
        table.insert(jolt_reqs, tonumber(req))
      end
      machine.jolt_reqs = jolt_reqs
    end
  end
  table.insert(machines, machine)
end

local function print_il_diag(il_diag)
  io.write '['
  for _, light in ipairs(il_diag) do
    if light then
      io.write '#'
    else
      io.write '.'
    end
  end
  io.write ']'
  io.flush()
  print()
end

local function print_btn_scheme(btn_schem)
  for _, schem in ipairs(btn_schem) do
    io.write '('

    for i, btn in ipairs(schem) do
      io.write(btn)
      if i ~= #schem then
        io.write ','
      end
    end
    io.write ') '
  end
  io.flush()
  print()
end

local function print_jolt_reqs(jolt_reqs)
  io.write '{'
  for i, req in ipairs(jolt_reqs) do
    io.write(req)
    if i ~= #jolt_reqs then
      io.write ','
    end
  end
  io.write '}'
  io.flush()
  print()
end
