-- Colocación de figuras y créditos. Solo se usa en el perfil imprenta;
-- en HTML y A4 estas clases no tienen efecto.
--   {.margen}                    a la columna exterior
--   {.ancha ancho="141mm"}       texto y columna (hasta 141 mm), flotante; con lugar="bottom", al pie
--   {.pagina ancho="126mm"}      página completa
--   {.apaisada ancho="165mm"}    página completa, girada con el pie hacia el corte exterior
--   [texto]{.credito}            sale del pie y pasa a «Créditos de las imágenes»
local function typ(s) return pandoc.RawBlock("typst", s) end

local function creditos(el)
  local id = el.identifier or ""
  return el:walk({
    Span = function(s)
      if not s.classes:includes("credito") then return nil end
      local r = pandoc.Inlines({ pandoc.RawInline("typst", "#credito(\"" .. id .. "\")[") })
      r:extend(s.content); r:insert(pandoc.RawInline("typst", "]"))
      return r
    end,
    Image = function(i)
      i.caption = i.caption:walk({ Span = function(s) if s.classes:includes("credito") then return {} end end })
      return i
    end,
  })
end

local function bloque(el, clases, atributos)
  for _, c in ipairs({ "apaisada", "pagina", "ancha" }) do
    if clases:includes(c) then
      local ancho = atributos["ancho"] or "141mm"
      el = el:walk({ Image = function(i)
        i.src = i.attributes["src-apaisada"] or i.src
        i.attributes["src-apaisada"] = nil; i.attributes["ancho"] = nil; i.attributes["lugar"] = nil
        i.attributes["width"] = "100%"
        i.classes = i.classes:filter(function(k) return k ~= c end)
        return i
      end })
      local lugar = c == "ancha" and atributos["lugar"] and ", lugar: " .. atributos["lugar"] or ""
      return { typ("#" .. c .. "(ancho: " .. ancho .. lugar .. ")["), el, typ("]") }
    end
  end
  return el
end

return {
  { Image = function(i)
      if i.classes:includes("margen") then
        i.classes = i.classes:filter(function(c) return c ~= "margen" end)
        i.classes:insert("column-margin"); i.attributes["width"] = nil
        return i
      end
    end },
  { traverse = "topdown",
    Figure = function(f)
      local im; f:walk({ Image = function(i) im = im or i end })
      f = creditos(f)
      if im then return bloque(f, im.classes, im.attributes), false end
      return f, false
    end,
    Div = function(d)
      if d.identifier:match("^fig%-") or d.identifier:match("^tbl%-") or d.classes:includes("ancha") then
        local cl, at = d.classes:clone(), { ancho = d.attributes["ancho"], lugar = d.attributes["lugar"] }
        d.classes = d.classes:filter(function(k) return k ~= "apaisada" and k ~= "pagina" and k ~= "ancha" end)
        d.attributes["ancho"] = nil; d.attributes["lugar"] = nil
        return bloque(creditos(d), cl, at), false
      end
    end },
}
