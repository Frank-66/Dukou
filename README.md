# 渡口本地版 · Dukou

这是 [Frank-66](https://github.com/Frank-66) 维护的非官方 Fork，基于 [qzz0518/Dukou v0.1.21](https://github.com/qzz0518/Dukou/tree/v0.1.21)。原作者为 [qzz0518](https://github.com/qzz0518)，原项目与本分支沿用 [MIT 许可证](LICENSE)。

[English](README_EN.md) · [上游项目](https://github.com/qzz0518/Dukou) · [上游使用说明](https://github.com/qzz0518/Dukou/blob/v0.1.21/README.md) · [第三方声明](THIRD-PARTY-NOTICES.md)

本分支为 macOS 微信的「快捷微信转发」增加两个选项，适用于需要分段保存聊天记录的场景。

## 下载安装

[下载通用版 DMG](https://github.com/Frank-66/Dukou/releases/download/v0.1.21-local.1/Dukou-Local-0.1.21-local.1-universal.dmg) · [发布说明与 SHA-256 校验文件](https://github.com/Frank-66/Dukou/releases/tag/v0.1.21-local.1)

适用于 macOS 14 及以上，包含 Apple 芯片和 Intel 两种架构。打开 DMG，把「渡口本地版」拖至 Applications，推出磁盘映像后从「应用程序」启动。应用常驻菜单栏。

此版本采用临时签名，未经 Apple 公证。首次打开时 macOS 可能会阻止启动。请先确认来源并核对校验值，再参考 [Apple 的安全打开说明](https://support.apple.com/zh-cn/102445)。如果校验不符，或系统提示软件已损坏、含恶意软件，请停止安装。

## 从指定消息开始

在底部「从第几条开始」输入框中修改数字。新任务从最新消息往前数，最新一条记作第 1 条。任务中断后，如果有可用的断点，输入框会自动填入下一条的位置。

假设选择了「最近 1000 条」，已经完成了前 600 条。

| 输入起点 | 本次操作 |
| --- | --- |
| 601 | 按断点继续，合并已收到的批次 |
| 651 | 只导出第 651 至 1000 条，共 350 条。第 601 至 650 条需要另行补导 |
| 501 | 单独导出第 501 至 1000 条，与先前选取的范围有重叠 |
| 1 | 从当前最新消息重新开始 |

保留断点或改成大于 1 的起点时，程序会尝试找回原任务的计数基准。定位失败会停止。修改起点后，新任务单独保存，之前的文件不会自动并入。微信自身对文件大小的限制仍然适用。

## 导出到最早一条

在「范围」中选择「导出到最早一条」，无需预先猜测总条数。程序分批向前选取消息，检查列表顶部是否稳定，并处理不足 100 条的最后一批。范围限于当前 Mac 微信能加载、读取和转发的内容。请对照原聊天核实首尾消息、条数和附件。

## 在本机构建

使用 macOS、Swift 6 工具链和 macOS SDK。在仓库根目录执行以下命令。首次构建可能需要联网获取 SwiftPM 依赖。

```bash
bash Scripts/make-app.sh
bash Scripts/verify-local.sh
```

默认生成当前 Mac 架构的 `dist/渡口本地版.app`。主程序和内置分享扩展在运行时查找当前用户的收件目录。此分支不会从上游自动更新。

如需制作通用版 DMG，使用同时支持两种架构的工具链，执行以下命令。Python 依赖只用于设置磁盘映像的窗口布局。

```bash
ARCHS="arm64 x86_64" APP_PATH="$PWD/dist/release/渡口本地版.app" bash Scripts/make-app.sh
python3 -m venv .build/dmg-tools
.build/dmg-tools/bin/python -m pip install ds_store==1.3.1 mac_alias==2.2.2
PATH="$PWD/.build/dmg-tools/bin:$PATH" bash Scripts/make-local-dmg.sh
```

本地版有单独的应用标识、设置和分享入口。首次使用时，按系统提示为本地版授予辅助功能权限，并在「入口」中启用「本地版暂存」。选择「送到 → 文件夹」和「Markdown 文件夹」即可将笔记和附件保存在指定目录。

## 测试与限制

`Scripts/verify-local.sh` 只用模拟数据检查起点、断点续传、新消息到达、尾批和 Markdown 合并，不操作微信。真实导出依赖微信界面自动化，结果可能受版本、界面布局和消息加载状态影响。请先手动选择小范围试用，运行时可按 Esc 中断。

请勿在公开反馈中附上聊天内容、个人路径、密钥或未经检查的日志。
