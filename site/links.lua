-- Only handout.html is published, so point cross-course links at it.
function Link(link)
  link.target = link.target:gsub("handout%.md([#?]?)", "handout.html%1")
  return link
end
