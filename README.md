# 扫雷游戏 (Minesweeper)

一个使用 Godot 4 开发的经典扫雷游戏，同时提供 Web 版本。

[![Godot Version](https://img.shields.io/badge/Godot-4.3-blue.svg)](https://godotengine.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## 功能特性

- 9x9 网格，10 个地雷（初级难度）
- 左键点击揭开格子
- 右键点击标记/取消旗帜
- 自动展开空白区域
- 数字颜色区分（1-8 不同颜色）
- 胜利/失败判定
- 重新开始功能

## 项目结构

```
.
├── godot/                  # Godot 项目文件
│   ├── project.godot       # Godot 项目配置
│   ├── src/                # 源代码
│   │   ├── cell.gd         # 格子逻辑
│   │   └── game.gd         # 游戏主逻辑
│   └── scenes/             # 场景文件
│       ├── main.tscn       # 主场景
│       └── cell.tscn       # 格子场景
├── web/                    # Web 版本
│   ├── index.html          # 主页面
│   ├── css/
│   │   └── style.css       # 样式
│   └── js/
│       └── game.js         # 游戏逻辑
├── .github/
│   └── workflows/          # CI/CD 配置
├── .gitignore              # Git 忽略规则
├── LICENSE                 # 许可证
└── README.md               # 项目说明
```

## 运行方式

### Godot 版本

1. 安装 [Godot 4.3](https://godotengine.org/download)
2. 打开 Godot 项目管理器
3. 导入 `godot/project.godot`
4. 点击运行按钮 (F5)

### Web 版本

直接打开 `web/index.html` 文件，或在本地启动 HTTP 服务器：

```bash
cd web
python3 -m http.server 8000
```

然后访问 http://localhost:8000

## 操作说明

| 操作 | 功能 |
|------|------|
| 左键点击 | 揭开格子 |
| 右键点击 | 标记/取消旗帜 |
| 重新开始按钮 | 重置游戏 |

## 游戏规则

1. 目标是揭开所有非地雷的格子
2. 数字表示周围 8 个格子中的地雷数量
3. 标记旗帜可以帮助你记住可疑位置
4. 踩到地雷则游戏结束
5. 揭开所有安全格子即获胜

## 技术栈

- **Godot 版本**: Godot 4.3 + GDScript
- **Web 版本**: HTML5 + CSS3 + JavaScript (原生)

## 贡献

欢迎提交 Issue 和 Pull Request！

## 许可证

[MIT](LICENSE)
