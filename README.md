# OpenCode Web on GitHub Codespaces

这个仓库提供一个最小化的 GitHub Codespaces 环境，用于运行 OpenCode Web。容器基于 Node.js 22 和 Debian slim；创建容器时会通过 npm 自动安装最新稳定版 `opencode-ai`，不需要 Docker Compose、数据库或反向代理。

OpenCode Web 可以先启动，再配置 provider 和模型。初始配置不绑定任何 API、URL 或模型。

OpenCode 从 `/workspaces` 启动，配置仍由 `/workspaces/MyOpenCode/opencode.json` 提供。普通项目统一放在持久化目录 `/workspaces/projects`，不需要为每个实验项目重新创建 Codespace。

## 1. 添加 Web 访问密码

在 GitHub 仓库页面打开 **Settings > Secrets and variables > Codespaces**，点击 **New repository secret**，创建：

| Secret | 内容 |
| --- | --- |
| `OPENCODE_SERVER_PASSWORD` | OpenCode Web 的访问密码，请使用足够长的随机值 |

这是启动 Web 服务唯一必需的 Secret。它只由 Codespaces 注入为环境变量，不会写入代码。

## 2. 创建并启动 Codespace

1. 打开仓库主页，点击 **Code > Codespaces > Create codespace on main**。
2. 等待容器创建完成。`postCreateCommand` 会安装 Git、CA 证书和最新稳定版 OpenCode。
3. 在 Codespace 终端运行：

```sh
./start-opencode.sh
```

脚本会执行：

```sh
mkdir -p /workspaces/projects
export OPENCODE_CONFIG=/workspaces/MyOpenCode/opencode.json
cd /workspaces
opencode web --hostname 0.0.0.0 --port 4096
```

脚本会在终端中打印当前 Codespace 的完整 HTTPS 访问地址。

## 3. 进入后配置 provider

### OpenCode 已内置的 provider

可以先打开 OpenCode，再连接 OpenAI、Anthropic、OpenRouter 等内置 provider。也可以在 Codespace 新终端中运行 `opencode`，然后使用 `/connect` 添加多个 provider 的凭据，并用 `/models` 选择模型。

### 自定义 OpenAI-compatible API

`/connect` 可以保存凭据，但不能单独定义自定义 Base URL 和模型列表。自定义端点需要在项目根目录的 `opencode.json` 中添加 provider；多个 URL 就添加多个 provider，每个 provider 可以包含多个模型。

例如，先在 **Settings > Secrets and variables > Codespaces** 添加：

| Secret | 内容 |
| --- | --- |
| `PROVIDER_A_BASE_URL` | 第一个 API 的基础地址，通常以 `/v1` 结尾 |
| `PROVIDER_A_API_KEY` | 第一个 API 的密钥 |
| `PROVIDER_B_BASE_URL` | 第二个 API 的基础地址 |
| `PROVIDER_B_API_KEY` | 第二个 API 的密钥 |

然后把 `opencode.json` 扩展为：

```json
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "endpoint-a": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Endpoint A",
      "options": {
        "baseURL": "{env:PROVIDER_A_BASE_URL}",
        "apiKey": "{env:PROVIDER_A_API_KEY}"
      },
      "models": {
        "model-a": { "name": "Model A" },
        "model-b": { "name": "Model B" }
      }
    },
    "endpoint-b": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Endpoint B",
      "options": {
        "baseURL": "{env:PROVIDER_B_BASE_URL}",
        "apiKey": "{env:PROVIDER_B_API_KEY}"
      },
      "models": {
        "model-c": { "name": "Model C" },
        "model-d": { "name": "Model D" }
      }
    }
  },
  "server": {
    "hostname": "0.0.0.0",
    "port": 4096
  }
}
```

`endpoint-a`、`endpoint-b` 是 OpenCode 内部的 provider ID，可以自行命名。`model-a` 等键必须替换为 API 实际接受的模型 ID。继续添加 provider 或模型即可扩展数量，不受两个端点限制。

如果某个服务使用 OpenAI Responses API（`/v1/responses`）而不是 `/v1/chat/completions`，将该 provider 的 `npm` 改为 `@ai-sdk/openai`。

新增或修改 Codespaces Secret 后，需要停止并重新启动 Codespace。修改 `opencode.json` 后，重启 OpenCode Web 进程以加载配置。所有 API Key 都应通过 `{env:...}` 读取，不要直接写进 JSON 或提交到 Git。

## 4. 创建和使用项目

进入 OpenCode Web 后，将 `/workspaces/projects` 添加为项目。之后可以直接在新会话中要求 OpenCode 创建目录，例如：

```text
在 projects 下面创建一个叫 lab5 的 Python 项目，把我上传的文件放进去然后开始做。
```

或者：

```text
clone https://github.com/example/example.git 到 projects，然后帮我修改。
```

目录结构会类似：

```text
/workspaces/
├── MyOpenCode/          # OpenCode 配置仓库
└── projects/            # 日常项目
    ├── lab1/
    ├── lab2/
    └── website/
```

`/workspaces` 会在停止、重新启动和 rebuild container 后保留。删除整个 Codespace 仍会删除其中未推送到远端的数据，因此重要项目最终仍建议提交到 Git。

## 5. 打开 4096 端口

OpenCode 启动后，Codespaces 会检测到端口 `4096`：

1. 打开 VS Code 底部的 **Ports** 面板。
2. 找到标记为 **OpenCode Web** 的 `4096` 端口。
3. 保持端口可见性为 **Private**，点击地球图标或 **Open in Browser**。
4. 浏览器出现 HTTP Basic Auth 提示时，用户名输入 `opencode`，密码输入 `OPENCODE_SERVER_PASSWORD` Secret 的值。

不要为了方便把端口设为 Public。Private 端口还会要求 GitHub 登录。

## 6. 以后从电脑或手机访问

每次运行 `./start-opencode.sh` 时，终端会输出类似地址：

```text
OpenCode Web: https://<codespace-name>-4096.app.github.dev
```

1. 收藏这个地址。同一个 Codespace 在停止、启动和 rebuild 后通常继续使用同一地址。
2. Codespace 停止后，先到 `https://github.com/codespaces` 将它启动。
3. 在 Codespace 终端运行 `cd /workspaces/MyOpenCode && ./start-opencode.sh`。
4. 在电脑或手机浏览器打开收藏的地址。手机需登录有权访问该 Codespace 的 GitHub 账号。
5. HTTP Basic Auth 用户名为 `opencode`，密码为 `OPENCODE_SERVER_PASSWORD`。

Private 端口地址只在 Codespace 和 OpenCode Web 进程运行期间有效。删除并重新创建 Codespace 后地址会变化；在不增加自定义域名或反向代理的前提下，这是 Codespaces 的固有限制。
