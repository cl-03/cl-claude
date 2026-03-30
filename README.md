# CL-CLAUDE - Pure Common Lisp Claude Code Clone

一个用**纯 Common Lisp**编写的类似 Claude Code 的 CLI 应用。

## 原则

**"纯 Common Lisp 编写！"** - 不依赖 Python、Node.js 等外部运行时

## 系统要求

- SBCL (Steel Bank Common Lisp)
- Quicklisp 包管理器
- Emacs + SLIME (推荐开发环境)
- 网络连接（用于访问 Anthropic API）

## 安装

### 1. 加载依赖

在 Emacs 中启动 SLIME，然后：

```lisp
(load "C:/Users/Administrator/quicklisp/setup.lisp")
(pushnew #P"D:/Claude/cl-claude/" asdf:*central-registry* :test 'equal)
(ql:quickload '(:dexador :jonathan :cl-fad :bordeaux-threads :lparallel :log4cl :fiveam :uiop :alexandria))
(asdf:load-system :cl-claude)
```

### 2. 启动应用

```lisp
(cl-claude:run-repl)
```

### 或者使用加载脚本

```lisp
(load "D:/Claude/cl-claude/load-and-run.lisp")
```

### 配置 API Key

首次使用前需要配置 Anthropic API Key：

```
/config
# 然后设置 api_key
```

或在启动前设置环境变量：

```bash
export ANTHROPIC_API_KEY="your-api-key-here"
```

### 内置命令

| 命令 | 说明 |
|------|------|
| `/help` | 显示帮助信息 |
| `/exit` | 退出应用 |
| `/clear` | 清除当前会话 |
| `/model` | 设置或显示当前模型 |
| `/config` | 管理配置 |

### 可用工具

| 工具 | 说明 |
|------|------|
| `Bash` | 执行 shell 命令 |
| `Read` | 读取文件内容 |
| `Write` | 写入文件 |
| `Edit` | 编辑文件 |
| `Glob` | 文件模式匹配 |
| `Grep` | 内容搜索 |

## 项目结构

```
cl-claude/
├── cl-claude.asd          # ASDF 系统定义
├── package.lisp           # 包定义
├── main.lisp              # 主入口
├── src/
│   ├── utils/
│   │   ├── config.lisp    # 配置管理
│   │   └── json-util.lisp # JSON 工具
│   ├── core/
│   │   ├── repl.lisp      # REPL 主循环
│   │   ├── command.lisp   # 命令系统
│   │   └── session.lisp   # 会话管理
│   ├── cli/
│   │   ├── interface.lisp # CLI 接口
│   │   └── readline-util.lisp
│   ├── api/
│   │   ├── models.lisp    # 数据模型
│   │   └── anthropic.lisp # API 客户端
│   └── tools/
│       ├── tool-registry.lisp
│       ├── bash.lisp
│       ├── read.lisp
│       ├── write.lisp
│       ├── edit.lisp
│       ├── glob.lisp
│       └── grep.lisp
└── tests/
    └── unit/
```

## 开发

### 运行测试

```lisp
(asdf:test-system :cl-claude)
```

### 构建可执行文件（SBCL）

```bash
sbcl --load main.lisp \
     --eval '(save-lisp-and-die "cl-claude" :toplevel #'\''cl-claude::main :executable t)'
```

## 示例会话

```
➜ /help
Available commands:
  /help - Show this help message
  /exit - Exit the application
  /clear - Clear the current session
  /model - Set or show the current model
  /config - Show or manage configuration

➜ 帮我查看当前目录下的所有 Lisp 文件

[Calling Glob...]
[Result: completed]
找到了以下 Lisp 文件：
- /path/to/cl-claude/package.lisp
- /path/to/cl-claude/main.lisp
- /path/to/cl-claude/src/core/repl.lisp
...

➜ /exit
Goodbye!
```

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！

## 致谢

- [Anthropic](https://anthropic.com) - Claude API
- [Quicklisp](https://quicklisp.org) - Common Lisp 包管理器
- 所有依赖库的维护者
