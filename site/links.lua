-- Only HTML is published, so point relative links to Markdown files at the .html output.
function Link(link)
  if link.target:find(":", 1, true) then
    return link
  end
  local target = link.target:gsub("%.md$", ".html")
  target = target:gsub("%.md([#?])", ".html%1")
  link.target = target
  return link
end
