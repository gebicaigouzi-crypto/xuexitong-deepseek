# 改动记录

相对上游 [chaolucky18/xuexitongScript](https://github.com/chaolucky18/xuexitongScript) 提交 `9a23b35` 的 `deepseek-console/`。

## 本地服务

- `deepseek-local.mjs`
  - 支持从同目录 `api-key.txt` 读 API Key，不用每次在窗口里手输；读不到才退回原来的隐藏输入。
  - 每次启动仍会生成新 token 并写回 `xuexitong-console.js` 里的 `const LOCAL_TOKEN = '...'`。
- `deepseek-request.mjs`
  - `fetch` 失败时把底层原因（`cause.code` / `cause.message`）一起报出来，不再只有一个 `fetch failed`。
- `start-local-service.cmd`
  - 修 node 探测：上游指向一个 `codex-runtimes` 目录，实际机器上不存在。改成候选列表 + `where node.exe` 兜底。

## 新增

- `start-and-copy.ps1` + `一键刷课.cmd`
  - 一次做完：找 node → 检查 `api-key.txt` → 起服务 → 轮询脚本里的 token 并用 `/health` 校验 → 把最新脚本复制到剪贴板。
  - 解决「服务每次重启都换 token，必须重新复制脚本」的坑。
  - 服务已经在跑就直接复用，不再开第二个窗口（不会端口冲突）。
  - 脚本存成 UTF-8 带 BOM，PowerShell 5.1 读中文不会乱码。

## 浏览器脚本 `xuexitong-console.js`

1. **章节测验页被当成视频页**
   原来靠 iframe `num` 参数判断当前学习步骤，测页会判成「视频」，于是死循环重试 `视频组件尚未加载完成`。
   现在加了 `_quizQuestionsVisible()`：页面上只要有题目，就按章节测验处理。
2. **点「下一节」后靠页签名字变化等加载**
   页签识别本身就会错，同名页签跳转永远等不到「变化」，最长空等 120 秒然后报错。
   现在不等名字，直接看新页面有没有视频、有没有题目、是不是纯文字页，有就往下走。
3. **纯文字 / 课件小节**
   新增 `_looksLikeDocPage()`：内容框里是长文字且没有任何播放器，就判定为无视频小节，跳过。
   注意：只在「确实没有播放器」时跳，视频加载慢的会继续等，不会把真视频跳过。
4. **同一节里视频 + 测验**
   视频结束后先等 1~3 秒看页面有没有自己换到测验卡片；有就答题。没有再试顶部任务点标签的下一个；都没有才跳下一节。
5. **倍速**
   新增 `configs.playbackRate`（默认 `1.5`），播放成功后设置一次，监控里每秒重设，防止被播放器改回去。
   控制台 `app.configs.playbackRate = 2` 可临时调高。
