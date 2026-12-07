<h1 align="center">bufline.nvim</h1>

A minimal bufferline written in Lua for Neovim.

Requires Neovim >= 0.9.

## Installation

### [vim.pack](https://neovim.io/doc/user/pack/#vim.pack) (on Neovim 0.12 and newer)

```lua
vim.pack.add({
  'https://github.com/8lackfish/lum.nvim',
  'https://github.com/8lackfish/bufline.nvim'
})
```

### [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  '8lackfish/bufline.nvim',
  dependencies = { '8lackfish/lum.nvim' },
}
```

## Usage

Call `require('bufline').setup()` to use the default settings, or pass a [configuration](#configuration) table with only the options you want to change:

```lua
require('bufline').setup({
  -- your options here
})
```

## Configuration

| Option               | Type                     | Default         | Description                                                            |
| -------------------- | ------------------------ | --------------- | ---------------------------------------------------------------------- |
| `highlights`         | `table`                    | see [Highlights](#highlights) | Colors of the labels and the line background.            |
| `keymaps`            | `table`                    | see [Keymaps](#keymaps)       | Key mappings for navigating and reordering labels.       |
| `modified_indicator` | `string`                 | `'[M]'`         | Text shown after a buffer name when the buffer is modified.            |
| `separator`          | list of [pieces](#pieces) | `{ {} }`        | Drawn between two adjacent non-focused labels.                         |
| `section_separator`  | `table` of [slots](#slots) | all slots empty | Drawn at the boundaries between sections. One list of pieces per slot. |

### Highlights

`highlights` is a table with three fields. Each one is a highlight group name or a highlight spec such as `{ fg = '#cdd6f4', bg = '#313244', bold = true, italic = true }`.

| Field     | Default         | Applies to                         |
| --------- | --------------- | ---------------------------------- |
| `normal`  | `'TabLine'`     | Buffer labels.                     |
| `focused` | `'TabLineSel'`  | The focused buffer label.          |
| `fill`    | `'TabLineFill'` | The remaining area of the line.    |

For example:
```lua
highlights = {
  normal = 'TabLine',
  focused = { fg = '#1e1e2e', bg = '#89b4fa' },
  fill = 'TabLineFill',
},
```

### Keymaps

`keymaps` is a table with the fields below. Each value uses the same key notation as the `{lhs}` of `vim.keymap.set`, and `false` disables that mapping.

| Field             | Default     | Action                                                       |
| ----------------- | ----------- | ------------------------------------------------------------ |
| `focus_next`      | `']b'`        | Switch to the next buffer label (wraps around).              |
| `focus_prev`      | `'[b'`        | Switch to the previous buffer label (wraps around).          |
| `swap_label_next` | `'<Leader>]'` | Swap the current label one position forward (wraps around).  |
| `swap_label_prev` | `'<Leader>['` | Swap the current label one position backward (wraps around). |

`<Leader>` is the backslash key (`\`) unless you have set `mapleader`.

For example:
```lua
keymaps = {
  focus_prev = '<c-p>',
  focus_next = '<c-n>',
},
```

### Pieces

A piece is a small chunk of text with its own highlight, written as `{ text = ..., hl = ... }`. Pieces are the building block of every separator option: `separator` and each [slot](#slots) of `section_separator` take a **list** of pieces.

Because it is a list, it needs two levels of braces, e.g.:

```lua
separator = { { text = '|' } },

section_separator = {
  left_focused = { { text = '>' } },
},
```

Pieces are drawn from left to right. Both fields are optional.

| Field  | Type              | Default | Description                                                                                                                                                      |
| ------ | ----------------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `text` | `string`          | `''`    | Text of the piece, usually a glyph.                                                                                                                              |
| `hl`   | `string \| table` | omitted | A string is an existing highlight group, used as is. A table is a highlight spec merged over the default colors, so you only need to write what you want to change. |

When `hl` is omitted, the default colors are used:

- in `separator`: the same colors as the buffer labels.
- in `section_separator`: `fg` and `bg` are derived from the neighbouring sections, which gives the usual powerline look.

### Slots

The line is made of up to three **sections**: `LEFT` (labels before the focused one), `FOCUSED` (the current buffer label) and `RIGHT` (labels after it). `section_separator` draws pieces at the boundaries between them and at both ends of the line. Each boundary is a **slot**, and each slot is a list of [pieces](#pieces).

```text
+----------------------+----------------------+----------------------+
|         LEFT         |       FOCUSED        |        RIGHT         |
+----------------------+----------------------+----------------------+
^                      ^                      ^                      ^
empty_left       left_focused           focused_right           right_empty


+----------------------+----------------------+
|       FOCUSED        |        RIGHT         |
+----------------------+----------------------+
^                      ^                      ^
empty_focused    focused_right           right_empty


+----------------------+----------------------+
|         LEFT         |       FOCUSED        |
+----------------------+----------------------+
^                      ^                      ^
empty_left       left_focused           focused_empty
```

| Slot            | Where it is drawn                                         |
| --------------- | --------------------------------------------------------- |
| `empty_left`    | Line start, before the first left label.                  |
| `empty_focused` | Line start, before the focused label (only when no left). |
| `left_focused`  | Between the last left label and the focused label.        |
| `focused_right` | Between the focused label and the first right label.      |
| `right_empty`   | Line end, after the last right label.                     |
| `focused_empty` | Line end, after the focused label (only when no right).   |

### Examples

The following examples demonstrate how glyphs can be combined to create different separator shapes. Use them as a starting point for customizing glyphs, colors, and piece combinations.

#### A simple arrangement that evokes the silhouette of traditional East Asian rooflines.

![East Asian rooflines](https://raw.githubusercontent.com/8lackfish/assets/main/bufline.nvim/screenshots/east-asian-rooflines.png)

```lua
highlights = {
  normal = { bg = '#56635f', fg = '#1e2326' },
  focused = { bg = '#859900', fg = '#1e2326' },
},

separator = {
  {
    text = '',
    hl = { bg = 'NONE', fg = '#56635f' },
  },
  {
    text = '',
    hl = { bg = 'NONE', fg = '#56635f' },
  },
},

section_separator = {
  empty_left = {
    {
      text = '',
      hl = { bg = 'NONE', fg = '#56635f' },
    },
  },

  empty_focused = {
    {
      text = '',
      hl = { bg = 'NONE', fg = '#859900' },
    },
  },

  left_focused = {
    {
      text = '',
      hl = { bg = 'NONE', fg = '#56635f' },
    },
    {
      text = '',
      hl = { bg = 'NONE', fg = '#859900' },
    },
  },

  focused_right = {
    {
      text = '',
      hl = { bg = 'NONE', fg = '#859900' },
    },
    {
      text = '',
      hl = { bg = 'NONE', fg = '#56635f' },
    },
  },

  right_empty = {
    {
      text = '',
      hl = { bg = 'NONE', fg = '#56635f' },
    },
  },

  focused_empty = {
    {
      text = '',
      hl = { bg = 'NONE', fg = '#859900' },
    },
  },
},
```

#### A simple arrangement with a capsule-like silhouette.

![capsule-like](https://raw.githubusercontent.com/8lackfish/assets/main/bufline.nvim/screenshots/capsule.png)

```lua
highlights = {
  normal = { bg = '#56635f', fg = '#1e2326' },
  focused = { bg = '#859900', fg = '#1e2326' },
},

separator = {
  { text = '', hl = { bg = 'NONE', fg = '#56635f' } },
  { text = ' ', hl = { bg = 'NONE' } },
  { text = '', hl = { bg = 'NONE', fg = '#56635f' } },
},

section_separator = {
  empty_left = {
    { text = '', hl = { bg = 'NONE', fg = '#56635f' } },
  },

  empty_focused = {
    { text = '', hl = { bg = 'NONE', fg = '#859900' } },
  },

  left_focused = {
    { text = '', hl = { bg = 'NONE', fg = '#56635f' } },
    { text = ' ', hl = { bg = 'NONE' } },
    { text = '', hl = { bg = 'NONE', fg = '#859900' } },
  },

  focused_right = {
    { text = '', hl = { bg = 'NONE', fg = '#859900' } },
    { text = ' ', hl = { bg = 'NONE' } },
    { text = '', hl = { bg = 'NONE', fg = '#56635f' } },
  },

  right_empty = {
    { text = '', hl = { bg = 'NONE', fg = '#56635f' } },
  },

  focused_empty = {
    { text = '', hl = { bg = 'NONE', fg = '#859900' } },
  },
},
```
