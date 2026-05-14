# Omni — Implementation Roadmap

This document breaks Omni into discrete, testable milestones. Each milestone should compile and run independently. Treat each as a potential commit.

---

## Milestone 1: Project Scaffold ✅
**Goal:** A buildable macOS app with the correct structure.

- [x] Create `project.yml` for xcodegen
- [x] Create `Omni/OmniApp.swift` with basic `@main` entry point
- [x] Create `Info.plist` and `Omni.entitlements`
- [x] Verify: `xcodegen generate && open Omni.xcodeproj` builds successfully
- [x] Verify: App launches and shows a basic "Hello Omni" window

---

## Milestone 2: Data Models
**Goal:** Define the core data structures.

- [ ] Create `Models/Message.swift` (role, content, toolCalls, toolCallID, timestamp)
- [ ] Create `Models/Conversation.swift` (id, title, messages, createdAt, modelId)
- [ ] Create `Models/ModelConfig.swift` (id, name, provider, baseURL, modelId)
- [ ] Create `Models/ToolCall.swift` (id, function, arguments)
- [ ] Create `Models/PermissionConfig.swift` (tool allowlist enum)
- [ ] Verify: Unit test encoding/decoding of all models to/from JSON

---

## Milestone 3: Persistence Layer
**Goal:** Save and load data from `~/.config/omni/`.

- [ ] Create `Services/HistoryStore.swift` — load/save `history.json`
- [ ] Create `Services/ConfigStore.swift` — load `models.json` and `config.json`
- [ ] Create default `models.json` on first launch (DeepSeek + OpenCode Zen)
- [ ] Create default `config.json` on first launch (permission defaults)
- [ ] Verify: App creates `~/.config/omni/` and default files on first launch
- [ ] Verify: Can save a conversation and reload it after restart

---

## Milestone 4: Secure Key Storage
**Goal:** API keys live in the macOS Keychain.

- [ ] Create `Services/KeychainStore.swift` (get, set, delete generic passwords)
- [ ] Verify: Unit test storing and retrieving a dummy key from Keychain
- [ ] Verify: Keychain items have correct service/account labels

---

## Milestone 5: Menu Bar & App Lifecycle
**Goal:** App runs in background with a menu bar icon. No Dock icon.

- [ ] Configure `LSUIElement = true` in `Info.plist` (no Dock icon)
- [ ] Create `MenuBarController.swift` with `NSStatusBar` extra
- [ ] Add menu items: Show/Hide, Settings, History, Quit
- [ ] Verify: App launches to menu bar only. Right-click shows menu.

---

## Milestone 6: Spotlight Window Shell
**Goal:** The floating overlay appears and dismisses correctly.

- [ ] Create `SpotlightWindow.swift` — `NSPanel`, borderless, `nonactivatingPanel`, centered
- [ ] Apply **Liquid Glass** material (`.glass` visual effect) for native translucency
- [ ] Implement fade-in / fade-out animations
- [ ] Dismiss on `Esc` key and click-outside
- [ ] Verify: Can summon/dismiss the window via menu bar "Show" item
- [ ] Verify: Window has Liquid Glass appearance (translucent, rounded, depth)

---

## Milestone 7: Global Hotkey
**Goal:** `Cmd+Shift+Space` summons Omni from anywhere.

- [ ] Create `HotkeyManager.swift` using Carbon `RegisterEventHotKey`
- [ ] Register `Cmd+Shift+Space` globally
- [ ] Hotkey toggles the Spotlight window (show if hidden, hide if visible)
- [ ] Verify: Hotkey works even when Omni is not the active app
- [ ] Verify: Hotkey does not interfere with system shortcuts

---

## Milestone 8: Ambient Context (Clipboard + Active App)
**Goal:** Omni captures clipboard and active app name on summon.

- [ ] Create `Services/AmbientContext.swift` — captures clipboard + active app
- [ ] Read `NSPasteboard.general` contents on window summon
- [ ] Read `NSWorkspace.shared.frontmostApplication` on window summon
- [ ] Prepend context to the user prompt as a system-like block
- [ ] Verify: Copy text, summon Omni, ask "explain this" — AI references clipboard
- [ ] Verify: Active app name appears in context when Omni is summoned

---

## Milestone 9: Accessibility Permission & Selected Text
**Goal:** Omni can read the currently selected text in the active app.

- [ ] Request Accessibility permission on first launch (AX API)
- [ ] Create `Services/AccessibilityContext.swift` — reads selected text via `AXUIElement`
- [ ] Capture selected text on window summon
- [ ] Add to AmbientContext payload
- [ ] Verify: Highlight text in Safari, summon Omni, ask "summarize this" — AI references the selection
- [ ] Verify: Graceful fallback when permission is denied or no text is selected

---

## Milestone 10: Basic Chat UI
**Goal:** A minimal chat interface inside the Spotlight window.

- [ ] Create `Views/SpotlightView.swift` with a text input field at top
- [ ] Create `Views/ChatView.swift` — scrollable list of messages
- [ ] Create `Views/MessageBubble.swift` — basic user/assistant styling
- [ ] Create `ViewModels/ChatViewModel.swift` — `@Published` messages, send action
- [ ] Wire text input to append a "user" message to the list
- [ ] Verify: Can type a message, hit Enter, and see it appear in the chat
- [ ] Verify: Chat scrolls to bottom on new messages

---

## Milestone 11: AI Client & Streaming
**Goal:** Real responses stream in from an API.

- [ ] Create `Services/AIProvider.swift` protocol (`streamChat(messages:model:)`)
- [ ] Create `Services/OpenAICompatibleClient.swift` (shared for DeepSeek + OpenCode)
- [ ] Implement SSE parsing with `URLSessionDataDelegate`
- [ ] Yield tokens via `AsyncStream<String>`
- [ ] Wire `ChatViewModel` to stream response into an "assistant" message
- [ ] Verify: Can send a message and receive a streamed response (test with DeepSeek)
- [ ] Verify: Multiple messages maintain conversation context

---

## Milestone 12: Model Switching
**Goal:** `/model` command and settings UI.

- [ ] Add model selection to `ChatViewModel`
- [ ] Parse `/model <id>` command from user input
- [ ] Create `Views/SettingsView.swift` with API key fields + model list
- [ ] Wire Settings to KeychainStore and ConfigStore
- [ ] Verify: `/model` switches the active model for subsequent messages
- [ ] Verify: API keys persist across app restarts

---

## Milestone 13: Tool Registry & Schemas
**Goal:** Tools are defined and sent to the AI API.

- [ ] Create `Services/ToolRegistry.swift` — defines `read_file`, `list_directory`, `search_web`, `run_shell` schemas
- [ ] Format tool definitions as OpenAI-compatible JSON schema
- [ ] Pass available tools to `OpenAICompatibleClient` on every request
- [ ] Parse tool call responses from the API (`tool_calls` field)
- [ ] Verify: API receives correct tool schemas (inspect via proxy or logging)

---

## Milestone 14: FileSystem Tool
**Goal:** AI can read files and list directories.

- [ ] Create `Tools/FileSystemTool.swift` — `read_file` and `list_directory` implementations
- [ ] Handle file size limits and binary file rejection
- [ ] Wire into `ToolExecutor.swift`
- [ ] Verify: Ask AI "what's in my Desktop?" — it calls `list_directory` and reports contents
- [ ] Verify: Ask AI "read my ~/.zshrc" — it calls `read_file` and summarizes

---

## Milestone 15: Shell Tool
**Goal:** AI can run shell commands.

- [ ] Create `Tools/ShellTool.swift` — `Process` wrapper with timeout
- [ ] Implement command denylist (`rm`, `sudo`, `mkfs`, `dd`, etc.)
- [ ] Capture stdout/stderr
- [ ] Wire into `ToolExecutor.swift`
- [ ] Verify: Ask AI "what's my git status?" — it runs `git status` and reports
- [ ] Verify: Denied commands are rejected before execution

---

## Milestone 16: Web Search Tool
**Goal:** AI can search the web.

- [ ] Create `Tools/WebSearchTool.swift`
- [ ] Implement Tavily API client (primary)
- [ ] Implement DuckDuckGo Lite scraping fallback (zero-config)
- [ ] Store Tavily API key in Keychain
- [ ] Wire into `ToolExecutor.swift`
- [ ] Verify: Ask AI "latest Swift news" — it searches and summarizes
- [ ] Verify: Falls back to DuckDuckGo when no Tavily key is present

---

## Milestone 17: Permission System
**Goal:** Tool execution respects the allowlist.

- [ ] Create `Services/PermissionManager.swift` — checks `config.json` rules
- [ ] Implement `allow` (execute immediately), `ask` (inline prompt), `deny` (reject)
- [ ] Create `Views/PermissionPromptView.swift` — compact inline approval UI
- [ ] Log all tool executions (allowed and denied)
- [ ] Verify: `allow` tools execute silently
- [ ] Verify: `ask` tools show inline prompt and wait for user action
- [ ] Verify: `deny` tools are rejected and AI is informed

---

## Milestone 18: Chat Loop with Tools
**Goal:** The full tool-augmented conversation flow works end-to-end.

- [ ] Update `ChatViewModel` to handle the full loop:
  1. User sends message
  2. AI responds with text or tool call
  3. If tool call: check permissions, execute, stream result back
  4. AI generates final response
- [ ] Render tool calls and tool results in `MessageBubble`
- [ ] Add collapsible tool result blocks
- [ ] Verify: A multi-turn conversation with tool calls flows correctly

---

## Milestone 19: Quick Mode
**Goal:** Compact single-response mode (the Spotlight-like default).

- [ ] Add "Quick Mode" vs "Chat Mode" toggle to `ChatViewModel`
- [ ] Quick mode: show only the latest response, no scrollable history
- [ ] Chat mode: expand to full scrollable conversation
- [ ] `Cmd+Return` or UI button toggles expansion
- [ ] Verify: Quick mode feels like Spotlight (single bar + response)
- [ ] Verify: Chat mode shows full history

---

## Milestone 20: Slash Commands
**Goal:** All utility commands work.

- [ ] Implement `/new` — clear current conversation, start fresh
- [ ] Implement `/clear` — clear messages but stay in current conversation
- [ ] Implement `/history` — show conversation list sidebar
- [ ] Implement `/settings` — open settings panel
- [ ] Create `Views/CommandPalette.swift` — autocomplete suggestions for commands
- [ ] Verify: Each command performs the expected action

---

## Milestone 21: Conversation History UI
**Goal:** Browse, search, and resume past conversations.

- [ ] Create `Views/HistoryView.swift` — list of conversations with titles and dates
- [ ] Add search/filter by title
- [ ] Click to load a conversation into the chat
- [ ] Add delete conversation action
- [ ] Verify: Can find and resume an old conversation
- [ ] Verify: Deleting a conversation removes it from history.json

---

## Milestone 22: Polish & Edge Cases
**Goal:** The app feels production-ready.

- [ ] Loading spinners during API requests
- [ ] Error handling: network failures, invalid API keys, rate limits
- [ ] Empty states (no conversations, no API keys)
- [ ] Keyboard navigation (Tab, arrow keys, Enter)
- [ ] Auto-focus input field when window appears
- [ ] Smooth scroll to bottom on new messages
- [ ] First-launch onboarding (prompt for API keys if missing)
- [ ] Test on macOS 26 (Tahoe) on Apple Silicon and Intel
- [ ] Code signing and notarization prep (entitlements, bundle ID)

---

## Post-v1 Ideas (Not in Roadmap)

- MCP (Model Context Protocol) support
- AppleScript / JXA probes for app-specific context (Safari URL, Finder selection, VS Code active file)
- Full Accessibility Tree parsing for deeper UI awareness
- Custom user-defined tools via config
- Voice input (macOS Speech framework)
- Image generation tool support
- Export conversations to Markdown
- iCloud sync for history
