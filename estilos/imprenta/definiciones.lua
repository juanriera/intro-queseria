-- Solo actúa en Typst; el HTML no cambia.
if not quarto.doc.is_format("typst") then return {} end
local List = pandoc.List

-- Lee glosario.qmd: **Término.** Definición
local glosario = {}
local function clave(s)
  return pandoc.text.lower(s):gsub("%s*%b()", ""):gsub("[%.%s]+$", "")
end
local function leer()
  local dir = quarto.project.directory or "."
  local f = io.open(dir .. "/glosario.qmd", "r")
  if not f then return end
  local doc = pandoc.read(f:read("a"), "markdown"); f:close()
  for _, b in ipairs(doc.blocks) do
    if b.t == "Para" and b.content[1] and b.content[1].t == "Strong" then
      local t = clave(pandoc.utils.stringify(b.content[1]))
      local d = List(b.content); d:remove(1)
      if d[1] and d[1].t == "Space" then d:remove(1) end
      glosario[t] = d
    end
  end
end
leer()

local function typ(s) return pandoc.RawBlock("typst", s) end
local function ityp(s) return pandoc.RawInline("typst", s) end
local function envuelve(fn, titulo, contenido)
  local r = List({ typ("#" .. fn .. "([" .. titulo .. "])[") })
  r:extend(contenido); r:insert(typ("]"))
  return r
end

return {
  {
    -- Los #v(…) sueltos de los .qmd son para el A4: aquí los espacios los pone la plantilla
    RawBlock = function(r)
      if r.format == "typst" and r.text:match("^%s*#v%b()%s*$") then return {} end
    end,
    -- [término]{.glos}  o  [variante]{.glos def="entrada del glosario"}
    Span = function(s)
      if not s.classes:includes("glos") then return nil end
      local texto = pandoc.utils.stringify(s.content)
      local d = glosario[clave(s.attributes["def"] or texto)]
      if not d then
        quarto.log.warning("Sin entrada en el glosario: " .. texto)
        return pandoc.Strong(s.content)
      end
      local r = List({ ityp("#termino[") }); r:extend(s.content); r:insert(ityp("]#definicion["))
      r:extend(pandoc.List(s.attributes["def"] and pandoc.Inlines(s.attributes["def"]) or s.content))
      r:insert(ityp("][")); r:extend(d); r:insert(ityp("]"))
      return r
    end,
    Callout = function(c)
      local t = c.title and pandoc.utils.stringify(c.title) or ""
      local cont = pandoc.utils.type(c.content) == "Blocks" and c.content or List({ c.content })
      if t:match("^En este cap") then return envuelve("objetivos", t, cont) end
      if t:match("^En pocas") then return envuelve("breve", t, cont) end
      if t:match("^Resumen") then return envuelve("resumen", t, cont) end
      if t:match("^Para saber") then return envuelve("saber-mas", t, cont) end
      if c.attr and c.attr.classes:includes("columna") then return envuelve("recuadro-columna", t, cont) end
      return envuelve("recuadro", t, cont)
    end,
  }
}
