# OpenCode Web on GitHub Codespaces

这个仓库提供一个最小化的 GitHub Codespaces 环境，用于运行 OpenCode Web。容器基于 Node.js 22 和 Debian slim；创建容器时会通过 npm 自动安装最新稳定版 `opencode-ai`，不需要 Docker Compose、数据库或反向代理。

## 1. 配置 Codespaces Secrets

在 GitHub 仓库页面打开 **Settings > Secrets and variables > Codespaces**，点击 **New repository secret**，依次创建以下 Secrets，并允许当前仓库使用：

| Secret | 内容 |
| --- | --- |
| `BASE_URL` | OpenAI-compatible API 的完整基础地址，通常以 `/v1` 结尾 |
| `API_KEY` | API 服务的密钥 |
| `MODEL_NAME` | API 实际使用的模型 ID，例如服务端 `/v1/models` 返回的 ID |
| `OPENCODE_SERVER_PASSWORD` | OpenCode Web 的访问密码，请使用足够长的随机值 |

这些值只由 Codespaces 注入为环境变量。仓库配置不会保存 API Key 或 Web 密码，也不要把它们写进 `.env` 后提交。新增或修改 Secret 后，请停止并重新启动已有 Codespace，使环境变量生效。

`opencode.json` 默认使用适配 `/v1/chat/completions` 的 `@ai-sdk/openai-compatible`。如果你的服务只支持 OpenAI Responses API（`/v1/responses`），请把其中的 `npm` 改为 `@ai-sdk/openai`。

## 2. 创建 Codespace

1. 打开仓库主页，点击 **Code > Codespaces > Create codespace on main**。
2. 等待容器创建完成。`postCreateCommand` 会安装 Git、CA 证书和最新稳定版 OpenCode。
3. 如果 Codespace 是在添加 Secrets 之前创建的，先停止再重新启动它。

## 3. 启动 OpenCode Web

在 Codespace 终端的仓库根目录运行：

```sh
./start-opencode.sh
```

脚本会先检查 `BASE_URL`、`API_KEY`、`MODEL_NAME` 和 `OPENCODE_SERVER_PASSWORD`，然后执行：

```sh
opencode web --hostname 0.0.0.0 --port 4096
```

不要在命令行中直接写 API Key 或密码，因为命令可能进入 shell 历史。

## 4. 打开 4096 端口

OpenCode 启动后，Codespaces 会检测到端口 `4096`：

1. 打开 VS Code 底部的 **Ports** 面板。
2. 找到标记为 **OpenCode Web** 的 `4096` 端口。
3. 保持端口可见性为 **Private**，点击地球图标或 **Open in Browser**。
4. 浏览器出现 HTTP Basic Auth 提示时，用户名输入 `opencode`，密码输入 `OPENCODE_SERVER_PASSWORD` Secret 的值。

不要为了方便把端口设为 Public。即使 OpenCode 有密码保护，Private 端口仍能额外要求 GitHub 登录。

## 5. 使用手机访问

1. 在电脑的 **Ports** 面板中右键 `4096`，复制转发后的 HTTPS 地址，格式通常为 `https://<codespace-name>-4096.app.github.dev`。
2. 在手机浏览器中登录有权访问该 Codespace 的同一个 GitHub 账号。
3. 打开复制的地址，然后用用户名 `opencode` 和 `OPENCODE_SERVER_PASSWORD` 登录。

Private 端口地址只在 Codespace 运行期间有效。停止 Codespace 后无法访问；重新创建 Codespace 时地址也可能变化。

## 配置说明

项目根目录的 `opencode.json` 通过 OpenCode 的 `{env:...}` 语法读取环境变量：

- `BASE_URL` 和 `API_KEY` 配置自定义 OpenAI-compatible provider。
- `MODEL_NAME` 决定实际发送给 API 的模型 ID，修改 Secret 即可切换模型。
- `OPENCODE_SERVER_PASSWORD` 由 OpenCode 进程直接读取，不写入 JSON。

如需确认变量已注入，只检查变量是否存在，不要输出其内容：

```sh
test -n "$BASE_URL" && echo "BASE_URL is set"
test -n "$API_KEY" && echo "API_KEY is set"
test -n "$MODEL_NAME" && echo "MODEL_NAME is set"
test -n "$OPENCODE_SERVER_PASSWORD" && echo "OPENCODE_SERVER_PASSWORD is set"
```
