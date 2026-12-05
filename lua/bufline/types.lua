---@class BufLinePiece
---@field text? string Plain text of the piece (default: `''`)
---@field hl? string|table Highlight group name, or a highlight spec merged over the default colors of the slot (default: derived from the neighbouring sections)

---@alias BufLinePieces BufLinePiece[] List of pieces

---Section separators, drawn between the sections of the line:
---
--- [empty_left] left [left_focused] focused [focused_right] right [right_empty]
---
---When a section is missing, its neighbours use a different slot:
---  * no left:  [empty_focused] focused ...
---  * no right: ... focused [focused_empty]
---@class BufLineSectionSeparators
---@field empty_left? BufLinePieces Line start, before the first left label
---@field empty_focused? BufLinePieces Line start, before the focused label (only when there is no left)
---@field left_focused? BufLinePieces Between the last left label and the focused label
---@field focused_right? BufLinePieces Between the focused label and the first right label
---@field right_empty? BufLinePieces Line end, after the last right label
---@field focused_empty? BufLinePieces Line end, after the focused label (only when there is no right)

---@class BufLineHighLights
---@field normal? string|table Highlight group name or highlight spec for buffer labels (default: `'TabLine'`)
---@field focused? string|table Highlight group name or highlight spec for focused buffer label (default: `'TabLineSel'`)
---@field fill? string|table Highlight group name or highlight spec for remaining line area (default: `'TabLineFill'`)

---@class BufLineOpts
---@field separator? BufLinePieces Separator between buffer labels
---@field section_separator? BufLineSectionSeparators
---@field modified_indicator? string Indicator when buffer is modified (default: `'[M]'`)
---@field highlights? BufLineHighLights Highlight options
