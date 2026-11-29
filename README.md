# 学习通刷课助手（DeepSeek 自动答题版）

视频自动播、章节测验自动答并提交、纯文字/课件小节自动跳过。
在浏览器控制台里跑，配合一个本机小服务调 DeepSeek 答题。

基于 [chaolucky18/xuexitongScript](https://github.com/chaolucky18/xuexitongScript) 的 `deepseek-console/` 整理，修了一批页面识别和等待逻辑的问题，改动见 [CHANGELOG.md](CHANGELOG.md)。

## 需要什么

- Windows
- Edge 或 Chrome
- Node.js 18+（本机没装也行，`一键刷课.cmd` 会去找常见的安装位置）
- 一个 DeepSeek API Key：<https://platform.deepseek.com>，按量计费，一道题几分钱

## 五分钟开始

1. 把 `api-key.example.txt` 改名成 `api-key.txt`，里面只放你的 key（`sk-` 开头，不要引号、不要空格、不要换行）。
2. 双击 `一键刷课.cmd`。它会启动本地服务、等它就绪，然后把最新版脚本复制到剪贴板。**那个黑窗口别关**，关了服务就停。
3. 打开学习通课程页面（学生页面，`mooc1.chaoxing.com/mycourse/studentstudy?...`）。
4. 按 `Ctrl+Shift+J` 打开控制台。Edge 第一次会拦粘贴：先在控制台输入 `允许粘贴` 回车，再 `Ctrl+V`，回车。
5. 会弹出一个「学习通自动任务辅助窗口」，**别关它**。页面整页跳转后它会自己重新接管。

想停：关掉辅助窗口 → 关掉 `DeepSeek Local Service` 黑窗口 → 刷新课程页。

## 它到底在干什么

- **视频**：自动播放、静音、每秒检查有没有被暂停，掉了自己恢复；播完接着下一节。
- **测验**：认出题目（单选/多选/判断/填空），发给本地服务让 DeepSeek 答，自动勾选，点提交，处理「确认提交」弹窗。
- **纯文字 / 课件小节**：内容框里是长文字、没有播放器，就跳过。
- **同一节里视频 + 测验**：视频结束后先等页面换卡片，有题先答，答完再往下。
- **倍速**：默认 1.5x，监控里会每秒重设一次，防止被播放器改回去。

## 控制台里能用的命令

| 命令 | 作用 |
| --- | --- |
| `app.configs.autoAdvanceNoVideo = false` | 关掉「无视频自动跳过」 |
| `app.configs.playbackRate = 2` | 改倍速，立刻生效 |
| `app.nextUnit()` | 手动跳下一节 |
| `app.inspectQuiz()` | 看看它识别到的题目 |
| `app.stop()` | 停 |

## 常见问题

**红字 `DeepSeek 本地服务不可用 … TimeoutError: signal timed out`**

Edge 158 / Chromium 142 之后默认拦「本地网络访问」。三条路任选：

- 地址栏左边那个小图标点开，允许本次访问
- `edge://settings/content/sitePermissions` → 「本地网络访问」里放行 `mooc1.chaoxing.com`
- `edge://flags/#local-network-access-check` 设成 Disabled，重启浏览器

**卡在「下一学习步骤仍在加载」**

页面结构和脚本假设的不一样。翻一下控制台日志里的「当前页签」，能看出它把这页当成了什么。

**分数会算吗**

答案是模型给的，**答错也照样提交**，交完分数就锁了。重要的题自己多看一眼再跑。

**key 安全吗**

`api-key.txt` 里是明文，`.gitignore` 已经把 `api-key.txt` 排除了，别删那行。服务只在本机 `127.0.0.1:37841` 上听，请求从本机发。

## 风险

这类脚本属于自动化操作，学校如果查异常播放/答题记录是有风险的。用不用、用在哪门课上，自己判断。作者不对任何后果负责，也不保证符合任何学校的规定。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `一键刷课.cmd` / `start-and-copy.ps1` | 找 node → 起服务 → 等 token 就绪 → 把脚本塞进剪贴板 |
| `deepseek-local.mjs` | 本地 HTTP 服务（`127.0.0.1:37841`），把题发给模型，key 只留本机 |
| `deepseek-request.mjs` | 调 DeepSeek API 的那一层 |
| `xuexitong-console.js` | 贴进浏览器控制台的核心脚本 |
| `start-local-service.cmd` | 原始启动器：手动在黑窗口粘 key，不自动复制脚本 |

## 来源

- 上游：<https://github.com/chaolucky18/xuexitongScript>（`deepseek-console/`，提交 `9a23b35`）
- 本仓库：在上面那份的基础上改的，没有重新发明轮子
