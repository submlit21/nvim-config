# AGENTS.md - Neovim LazyVim Configuration Guidelines

This document provides guidelines for coding agents working on this Neovim configuration repository.

## Project Overview

This is a **LazyVim** starter configuration using **lazy.nvim** as the plugin manager. All configuration is written in pure Lua following LazyVim conventions.

- **Main Entry Point**: `init.lua` → `lua/config/lazy.lua`
- **Core Configuration**: `lua/config/` (options, keymaps, autocmds)
- **Plugin Specifications**: `lua/plugins/` (auto-imported by lazy.nvim)

---

## Build, Lint, and Format Commands

### Formatting
This project uses **StyLua** for code formatting, configured in `stylua.toml`.

```bash
# Format all Lua files
stylua .

# Format a single file
stylua lua/plugins/example.lua

# Check formatting without modifying files
stylua --check .
```

### Linting
Linting tools are managed via mason.nvim, which is included in LazyVim. The following tools are configured for automatic installation:
- `stylua` - Lua formatting
- `shellcheck` - Shell script linting
- `shfmt` - Shell script formatting
- `flake8` - Python linting

```bash
# Within Neovim, check for plugin updates
:Lazy check

# Update all plugins
:Lazy update

# Sync plugins (install + clean)
:Lazy sync
```

### Testing
This repository doesn't have automated tests. When adding or modifying configuration:
1. Verify the changes work by restarting Neovim
2. Check for any error messages on startup
3. Test any new keybindings or plugin functionality

### Lua Language Server
This project uses Neoconf for LuaLS configuration. The language server provides:
- Type checking
- Autocompletion
- Go to definition
- Find references

---

## Code Style Guidelines

### General
- **Language**: All configuration must be written in Lua, not Vimscript.
- **File Structure**: Follow the existing LazyVim structure:
  - Core config goes in `lua/config/`
  - Plugin specs go in `lua/plugins/` (one file per plugin or related group)
  - Each plugin file returns a plugin spec table (or array of specs)

### Formatting
Follow `stylua.toml` configuration:
- **Indentation**: 2 spaces (no tabs)
- **Column Width**: 120 characters maximum
- **Quote Style**: Prefer double quotes where not required otherwise (StyLua defaults)
- **Trailing Commas**: Always include trailing commas in table definitions

**Example**:
```lua
{
  "nvim-telescope/telescope.nvim",
  keys = {
    { "<leader>fp", function() ... end, desc = "Find Plugin File" },
  },
  opts = {
    layout_config = { prompt_position = "top" },
  },
}
```

### Imports
- Use `local module = require("module")` at the top of files for dependencies
- LazyVim automatically imports all plugin specs from `lua/plugins/` via lazy.nvim
- When extending existing plugin configurations, use functions to merge rather than completely replacing:

```lua
-- Good: extends existing opts
opts = function(_, opts)
  vim.list_extend(opts.ensure_installed, { "tsx", "typescript" })
end

-- Good: replaces with new options
opts = function()
  return {
    -- new options here
  }
end
```

### Types and Annotations
Use LuaLS (Lua Language Server) annotations for type hints:
```lua
---@param opts cmp.ConfigSchema
opts = function(_, opts)
  table.insert(opts.sources, { name = "emoji" })
end
```

- Use `---@class` to define custom types
- Use `---@param` for function parameter annotations
- Follow existing conventions used in the LazyVim codebase
- Common type annotations include:
  - `---@class PluginLspOpts` for LSP options
  - `---@param opts cmp.ConfigSchema` for nvim-cmp options

### Naming Conventions
- **Files**: Lowercase with underscores (`keymaps.lua`, `autocmds.lua`)
- **Variables**: Lowercase with underscores for local variables
- **Functions**: Lowercase with underscores
- **Plugin specs**: Use the repository name as the plugin identifier (e.g., `"folke/trouble.nvim"`)
- **Keys**: Use descriptive `desc` fields for all keybindings

**Example**:
```lua
{
  "<leader>co",
  "TypescriptOrganizeImports",
  { buffer = buffer, desc = "Organize Imports" },
}
```

### Plugin Spec Conventions
Follow the lazy.nvim spec format:
- Use `opts` for configuration (gets merged with default options)
- Use `dependencies` to declare plugin dependencies
- Use `enabled = false` to disable an existing LazyVim plugin
- Use `keys` to declare lazy-loaded keybindings
- Use `event` or `cmd` to specify when the plugin should be lazy-loaded
- Use functions for `opts` when you need to modify existing options rather than replacing them

**Common patterns**:

1. **Add a new plugin**:
```lua
{ "ellisonleao/gruvbox.nvim" },
```

2. **Configure an existing plugin**:
```lua
{
  "folke/trouble.nvim",
  opts = { use_diagnostic_signs = true }, -- merged with default
},
```

3. **Disable a plugin**:
```lua
{ "folke/trouble.nvim", enabled = false },
```

4. **Modify existing options**:
```lua
{
  "hrsh7th/nvim-cmp",
  dependencies = { "hrsh7th/cmp-emoji" },
  ---@param opts cmp.ConfigSchema
  opts = function(_, opts)
    table.insert(opts.sources, { name = "emoji" })
  end,
},
```

### Comments and Documentation
- Add comments to explain non-obvious configuration choices
- Keep comments concise and relevant
- Use `-- stylua: ignore` for blocks where formatting should be preserved:
```lua
-- stylua: ignore
if true then return {} end
```

### Error Handling
- When bootstrapping, check for errors and provide meaningful feedback (see `lazy.lua` example)
- Prefer early returns for guard clauses
- In Neovim configuration, keep error handling minimal since configuration should "just work"

### Editor Configuration
- This project includes `.neoconf.json` for Neoconf, which provides project-specific LuaLS settings
- All formatting is handled by StyLua to ensure consistency

---

## AI Agent Guidance

When modifying this configuration:
1. Always follow the existing LazyVim/lazy.nvim patterns shown in `lua/plugins/example.lua`
2. When adding new plugins, use the same spec format as existing plugins
3. Maintain the existing directory structure
4. Use StyLua to format all changed Lua files
5. When editing plugin `ensure_installed` lists, add new tools alphabetically when possible
6. Keep the `lazy-lock.json` file managed automatically by lazy.nvim - don't edit it manually

## Additional Notes

- This is a user configuration repository, not a library or plugin
- The code should be kept clean and minimal
- Override LazyVim defaults only when necessary
- Prefer the LazyVim defaults in most cases - only add your customizations