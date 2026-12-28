# 同桌游戏厅 · Tabletop Arcade

一台电脑，38 款离线小游戏。支持双人轮流操作、15 款人机对战和单人挑战。收藏、最近游玩、各游戏设置和部分最高分保存在本机。

**[下载 Windows x64 版 Tabletop.exe](https://github.com/pumpingelephant-lang/tabletop-arcade/releases/latest/download/Tabletop.exe)**　 ·　 [版本记录与校验值](https://github.com/pumpingelephant-lang/tabletop-arcade/releases)

双击 EXE 即可启动，首次运行会在当前用户的 `%LOCALAPPDATA%\TabletopArcade` 下展开内置运行环境，无需管理员权限。程序未做代码签名。也可下载源码里的 `index.html`，用桌面浏览器离线打开。

![贪吃蛇、推箱子、斗兽棋和海战棋实机画面](gameplay.jpg)

## 操作

点击游戏进入，右上角的「游戏设置」只影响当前游戏。保存设置会重新开局。按 Esc 返回大厅。贪吃蛇用方向键或 WASD 转向，空格暂停。扫雷、数织支持右键标记。海战棋和吹牛骰子在换手时会遮住棋盘或骰子。

## 从源码构建

游戏逻辑、样式与图像均嵌入 `index.html`。Windows 上安装 NSIS 3 后，在项目目录运行 PowerShell 脚本 `./build.ps1`。脚本会下载并校验 NW.js 0.100.1 Windows x64，生成 `Tabletop.exe`。也可以将已下载的 `nwjs-v0.100.1-win-x64.zip` 放到项目目录进行离线构建。发布新版本时同步更新页面版本和打包脚本里的版本目录。

桌面运行环境来自 [NW.js](https://nwjs.io/)，其组件适用各自的许可条款。
