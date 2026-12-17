# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 仓库概况

HaoGuo 的个人 Neovim 配置，面向 Neovim 0.12+，纯 Lua。没有构建、测试或 CI；插件由 Neovim 内置的 `vim.pack` 管理（不是 lazy.nvim）。所有插件在启动时同步加载，没有懒加载。

## 入口与加载顺序

`init.lua` 先 require `core/` 再 require `plugins/`。顺序有实际依赖，不要随意调整：

- `lua/plugins/init.lua` 必须最先运行，它执行 `vim.pack.add` 安装并加载全部插件。
- `lua/plugins/theme.lua` 执行 `colorscheme xixuegui`（xixuegui 主题，原名「玄同」）；其他插件模块在顶层用 `require("xixuegui.palette")` 取颜色。
- `lua/plugins/completion.lua` 必须先于 `lua/plugins/lsp.lua`：后者在 setup 时调用 `require("blink.cmp").get_lsp_capabilities()`。
- `lua/plugins/treesitter.lua` 返回共享模块（1 MiB 阈值和 `allow_treesitter(bufnr)`），被 `rainbow.lua`、`hlchunk.lua`、`pairs.lua` 使用。新增模块需要判断大文件时复用它，不要另设阈值。

新增插件时：在 `lua/plugins/init.lua` 的 `vim.pack.add` 列表中加入 spec，创建 `lua/plugins/<name>.lua`，并在 `init.lua` 中按依赖顺序 require。

## 目录职责

- `lua/core/`：不依赖插件的编辑器行为（options、keymaps、commands、autocmds）。
- `lua/plugins/init.lua`：插件清单；`nvim-pack-lock.json` 由 `vim.pack` 自动维护并纳入版本控制，**不要手改**。
- `lua/plugins/*.lua`：每个插件一个配置模块。
- `lsp/<server>.lua`：Neovim 0.11+ 的 `vim.lsp.config` 约定，文件名即服务器名，启动时自动发现；返回传给 `vim.lsp.config` 的设置表。
- 颜色一律来自 xixuegui 调色板 `xixuegui.palette`；lualine 使用主题仓库提供的 `theme = "xixuegui"`，diff 和文件类型图标颜色来自 `xixuegui.lualine`。主题用 `roles.lua` 将 Vim 语法、Tree-sitter 捕获和 LSP 语义 token 映射到共享语义角色，语言覆盖通过 `languages/init.lua` 注册。插件自定义高亮组必须在 `ColorScheme` autocmd 中重新应用。
- `README.md` 是面向使用者的行为文档，功能改动应同步更新（现有提交都是这样做的）。

## 插件管理（vim.pack）

- 安装：把 spec 加进 `lua/plugins/init.lua` 的 `vim.pack.add`，重启 Neovim；lockfile 会自动更新，需一并提交。
- 移除：先删除 spec，重启后用 `vim.pack.del({ "name" })` 清理磁盘。
- 更新：`:lua vim.pack.update()`，在确认缓冲区审查后 `:write` 应用，再 `:restart`。
- `PackChanged` autocmd 会在安装/更新 `telescope-fzf-native.nvim` 后自动执行 `make`，失败会抛错。
- 插件实际安装在 `stdpath("data")/site/pack/core/opt`。

## LSP

`lua/plugins/lsp.lua` 负责全局诊断样式、`LspAttach` 键位、blink 补全能力，以及 mason 的 `ensure_installed` / `automatic_enable` 列表。新增服务器需要：

1. 把它同时加入 `ensure_installed` 和 `automatic_enable`（Mason 管理的服务器）；
2. 需要自定义设置时新建 `lsp/<server>.lua`。

Mason 管理的服务器由 `automatic_enable` 启用，不需要写 `vim.lsp.enable()`。当前服务器：`pyrefly`（Python）、`gopls`、`jsonls`、`lua_ls`、`clangd`（C/C++）。`clangd` 使用系统 PATH 中的可执行文件，不加入 Mason 列表；`lua/plugins/lsp.lua` 在 `vim.fn.executable("clangd") == 1` 时显式调用 `vim.lsp.enable("clangd")`，因此 Linux 机器需要预先安装 clangd。clangd 从项目根目录的 `compile_commands.json` 或 `compile_flags.txt` 读取编译参数，两者都没有时按默认参数解析单个文件。

## Tree-sitter 与大小阈值

只有 Python、Go、C、C++ 和 Swift 配置了解析器，其他语言使用 Vim 语法高亮。LSP 语义 token 的优先级高于 Tree-sitter；xixuegui 通过 `roles.lua` 同时映射 `@lsp.type.*` 与 Tree-sitter 捕获，避免两者角色冲突。超过 `lua/plugins/treesitter.lua` 中阈值的缓冲区不启动 Tree-sitter。`hlchunk.lua` 额外包装了 `chunk_helper.get_chunk_range` 来实现按缓冲区限制，因为 hlchunk 自带的 `max_file_size` 一旦触发会对之后所有缓冲区永久失效。

## 常用命令

```bash
nvim                                      # 启动；首次启动会异步安装缺失插件和解析器
nvim --headless "+lua print('ok')" +qa    # 冒烟测试：验证配置能完整加载
stylua --check .                          # 检查 Lua 格式（stylua 需自行安装）
stylua .                                  # 格式化（注意：现有代码 2/4 空格混用，会大范围重排）
```

运行时检查：`:checkhealth`、`:Mason`（LSP 安装状态）、`:restart`。

外部依赖：`git`（vim.pack）、`make` 和 C 编译器（fzf-native、Tree-sitter 解析器）、Go 工具链（gopls）、Node.js/npm（jsonls）、可用的 Python 环境（pyrefly）、系统 `clangd`（C/C++）。

## 代码约定

- 格式标准见 `stylua.toml`：100 列、2 空格缩进、优先双引号。
- leader 是空格，localleader 是反斜杠。窗口导航用 `<leader>h/j/k/l`，Telescope 用 `<leader>ff/fg/fb/fh/fe`，LSP 键位在 `LspAttach` 中定义（`gd`、`gr`、`K`、`<leader>ca`、`<leader>rn`、`<leader>e`）。Git 操作只提供 `:Git*` 命令，没有绑定快捷键。
