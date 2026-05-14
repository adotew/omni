# Omni

Omni is a native macOS AI harness that brings tool-augmented AI chat directly to your desktop through a fast, Spotlight-like interface. It is designed to feel invisible when you don't need it and instantly available when you do.

## Core Philosophy

- **Native first.** Built with Swift and AppKit/SwiftUI to feel like a real part of macOS — not a web app in a wrapper.
- **Keyboard-driven.** Summon, ask, and dismiss without touching the mouse.
- **BYOK (Bring Your Own Keys).** You bring your own API keys for OpenCode (Zen/Go), DeepSeek, and web search. We never touch your data or host your conversations.
- **Tool-augmented.** The AI can read your files, search the web, and run shell commands — but only within boundaries you control.
- **Ambient context.** Omni knows what you are doing when you summon it. Clipboard, active app, and selected text are automatically included as context — no copy-paste needed.
- **Minimal but powerful.** A compact overlay that can expand into a full chat experience when you need it.

## Features

### Spotlight-like Overlay
- Summon Omni from anywhere with a global shortcut (`Cmd+Shift+Space`).
- A centered, borderless, floating panel with native **Liquid Glass** translucency.
- The desktop and wallpaper shine through — it feels integrated, not intrusive.
- Smooth fade-in / fade-out animations.
- Dismiss with `Esc` or by clicking outside the window.
- Does not appear in the Dock. Lives in the menu bar.

### Quick Mode
- Type a prompt and hit `Enter`.
- Receive a single streamed response directly below the input bar.
- The AI may use tools silently in the background if the permission is set to `allow`.
- Perfect for quick questions, translations, code snippets, or explanations.
- Auto-saves the conversation to history on dismiss.

### Chat Mode
- Expand the overlay into a scrollable chat view to continue a conversation.
- Full message history with per-conversation context.
- Auto-titled conversations (generated from the first user message).
- Switch between Quick and Chat mode seamlessly.

### Ambient Context (v1)
When you summon Omni, it automatically captures context about what you were doing:

| Context Source | What It Provides |
|----------------|------------------|
| **Clipboard** | Contents of the macOS pasteboard at summon time. Zero-config. |
| **Active App** | Name of the frontmost application (e.g., "Xcode", "Safari"). Zero-config. |
| **Selected Text** | Text currently highlighted in the active app, fetched via the macOS Accessibility API. Requires one-time Accessibility permission. |

This context is silently prepended to your prompt. You can ask "explain this" without copying anything.

### Tool-Augmented Chat
Omni can call tools on your behalf. The AI decides when a tool is needed, but you control the boundaries.

#### Available Tools

| Tool | Description |
|------|-------------|
| `read_file` | Read contents of a text file |
| `list_directory` | List files in a directory |
| `search_web` | Search the web (Tavily or DuckDuckGo fallback) |
| `run_shell` | Execute a shell command |

#### Permission Model
Each tool has a configurable permission level in `~/.config/omni/config.json`:

- **`allow`** — executes immediately. Result is streamed back to the AI.
- **`ask`** — pauses the stream and shows an inline approval prompt. You choose `Allow Once`, `Always Allow`, or `Deny`.
- **`deny`** — rejects the tool call. The AI is informed it cannot perform the action.

**Default permissions:**

| Tool | Default |
|------|---------|
| `read_file` | `allow` |
| `list_directory` | `allow` |
| `search_web` | `ask` |
| `run_shell` | `ask` |

For `run_shell`, a command denylist (`rm`, `sudo`, `mkfs`, `dd`, etc.) provides an additional safety layer even for allowed commands.

### Conversation History
- All conversations are stored locally in `~/.config/omni/history.json`.
- Per-conversation storage — each chat is its own thread.
- Load and continue past conversations.
- Searchable history list.

### Multiple Model Support
- Works with any OpenAI-compatible API provider.
- Pre-configured for **OpenCode (Zen/Go)** and **DeepSeek**.
- Switch models on the fly with `/model <id>`.
- Models are configured via a user-editable `models.json` file.

### Command Palette
- Slash commands for power users:
  - `/model <id>` — switch the active model
  - `/new` — start a new conversation
  - `/clear` — clear the current conversation
  - `/history` — open the conversation history list
  - `/settings` — open API key and permission configuration

### Streaming Responses
- Responses stream in word-by-word via Server-Sent Events (SSE).
- Tool results are streamed back into the conversation loop and the AI generates a final response.
- Feels fast and alive — no waiting for the entire response to generate.

### Secure API Key Storage
- API keys are stored in the macOS Keychain, never on disk.
- On first launch, a setup panel prompts for your keys.
- Settings can be re-opened anytime from the menu bar.

### Menu Bar Integration
- Lives quietly in the macOS menu bar.
- Left-click to show/hide the overlay.
- Right-click for quick actions: Settings, History, Quit.

## Config Files

Omni stores configuration in `~/.config/omni/`:

| File | Purpose |
|------|---------|
| `history.json` | Conversation history |
| `models.json` | Model configurations (provider, base URL, model ID) |
| `config.json` | App settings + tool permission allowlist |

## What Omni Is Not

- It is not a web app wrapped in Electron.
- It is not a model host — you bring your own API keys.
- It is not a code editor — it is a conversational interface with tool access.
- It is not a fully autonomous agent — every action is gated by your permission rules.
