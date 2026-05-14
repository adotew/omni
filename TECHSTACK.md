# Tech Stack

## Language & Frameworks

### Swift + SwiftUI
**Why:** Native performance, native UI components, and first-class integration with macOS. SwiftUI provides rapid UI development while still allowing AppKit bridging for low-level window and hotkey behavior. This ensures Omni feels like a real macOS app — not a cross-platform approximation.

### AppKit (Bridging)
**Why:** SwiftUI alone cannot create a borderless, non-activating floating panel with global hotkey support. We use AppKit for:
- `NSPanel` with `nonactivatingPanel` level
- Custom window chrome (no title bar, rounded corners, shadow)
- `Carbon`/`CGEventTap` for global shortcut registration (`Cmd+Shift+Space`)
- Menu bar extra (`NSStatusBar`)

## Networking

### URLSession + Custom SSE Parser
**Why:** Both OpenCode (Zen/Go) and DeepSeek expose OpenAI-compatible chat completions endpoints that support Server-Sent Events (SSE) streaming. `URLSession` with a custom `URLSessionDataDelegate` gives us full control over the byte stream, allowing us to parse `data:` lines as they arrive and yield tokens via `AsyncStream`. No third-party networking libraries are needed.

### Tool Calling via OpenAI-Compatible Functions
**Why:** The OpenAI chat completions API supports `tools` (function calling). Both DeepSeek and OpenCode support this schema. We define tool schemas in Swift (`ToolRegistry`), pass them to the API, and the model returns structured JSON tool calls. This is the standard mechanism used by Claude Desktop, Cursor, and OpenCode itself.

## Data Persistence

### JSON (Foundation `JSONEncoder/Decoder`)
**Why:** Conversation history is stored as plain JSON in `~/.config/omni/history.json`. This keeps the app lightweight, makes backups trivial, and avoids the complexity of Core Data or SQLite for what is essentially a simple append-only log of text messages. Users can even inspect or edit their history manually if needed.

### User Configuration (`models.json` + `config.json`)
**Why:** Model configurations (provider name, base URL, model ID) live in a user-editable `~/.config/omni/models.json`. This allows power users to add new OpenAI-compatible providers without waiting for an app update or recompilation. App settings and tool permissions live in `~/.config/omni/config.json`, keeping behavior configurable without recompilation.

## Tool Execution

### FileSystemTool
**Why:** Direct `Foundation` APIs (`FileManager`, `String(contentsOf:)`) for reading files and listing directories. Fast, reliable, no external dependencies.

### WebSearchTool
**Why:** Tiered approach for reliability:
- **Primary:** Tavily API — purpose-built for AI agents; returns cleaned, LLM-optimized snippets with title, URL, and content. Free tier is generous.
- **Fallback:** DuckDuckGo Lite HTML scraping — zero-config fallback when no search API key is provided. Marked as experimental.
This mirrors the approach used by Claude Desktop and OpenCode: a proper API for reliability, a no-key fallback for convenience.

### ShellTool
**Why:** `Process` API (`Foundation`) for shell execution. Simple, native, and integrates with the macOS environment. A configurable denylist blocks dangerous commands (`rm`, `sudo`, `mkfs`, etc.) even when permission is `allow`.

## Ambient Context

### Clipboard (`NSPasteboard`)
**Why:** Reading the macOS pasteboard (`NSPasteboard.general`) requires no permissions and is incredibly useful. If the user copies an error message or code snippet and immediately summons Omni, the clipboard content is automatically included as context.

### Active App + Window Title (`NSWorkspace`)
**Why:** `NSWorkspace.shared.frontmostApplication` gives us the active app name and bundle identifier instantly. Combined with the Accessibility API, we can also fetch the window title — giving the AI a strong hint about the user's current task without any heavy APIs.

### Selected Text (macOS Accessibility API)
**Why:** The macOS Accessibility API (`AXUIElementCreateSystemWide`, `AXUIElementCopyAttributeValue`) lets us read the currently selected/highlighted text in the active application. This is the same API screen readers use. It requires a one-time Accessibility permission, but it is the most precise zero-friction context source: the user highlights text, hits `Cmd+Shift+Space`, and Omni already knows what they want to ask about.

**Not used (post-v1):** Full Accessibility Tree parsing and AppleScript/JXA probes for deeper app-specific context (e.g., Safari URL, Finder selection, VS Code active file path).

## Security

### macOS Keychain (`Security` framework)
**Why:** API keys (LLM and search) are secrets. Storing them in the macOS Keychain (`kSecClassGenericPassword`) provides hardware-backed encryption, access control, and integrates with macOS security policies. We never write keys to disk, environment variables, or `UserDefaults`.

## Project & Build

### Xcode Project (generated via `xcodegen`)
**Why:** `xcodegen` allows us to define the project structure declaratively in a `project.yml` file. This keeps the repository clean (no bulky `.xcodeproj` merge conflicts), makes the build reproducible, and allows adding new Swift files without manually updating the project in Xcode.

## What We Deliberately Avoided

| Technology | Reason for Exclusion |
|-----------|---------------------|
| Electron / Tauri | Too heavy, non-native feel, large bundle size |
| React Native / Flutter | Not truly native on macOS, unnecessary abstraction |
| Combine | `AsyncStream` and `Task` are simpler and sufficient for our needs |
| Core Data | Overkill for a JSON-backed chat history |
| Third-party HTTP libs (Alamofire) | `URLSession` is sufficient for SSE and tool calls |
| SwiftData | macOS 14+ only; we target earlier versions for broader compatibility |
| MCP (Model Context Protocol) | Not a priority for v1; we use native tool definitions instead |
| Screenshot / Vision models | Too token-heavy; Accessibility API gives us the same context as text |

## Target Platform

- **macOS 26.0+ (Tahoe)**
- **Apple Silicon & Intel**
- **Not sandboxed** (required for global hotkeys, accessibility features, and shell execution)

## UI Design

### Liquid Glass (macOS 26 Native Design Language)
**Why:** macOS 26 Tahoe introduced Liquid Glass as the system-wide design language. It features real-time translucency, refraction, and depth that lets the user's desktop and wallpaper show through. For a Spotlight-like overlay that "doesn't disrupt what the user is doing," this is the perfect native foundation.

- Uses `NSVisualEffectView` with the new `.glass` material
- SwiftUI native glass backgrounds via `glassBackgroundEffect()`
- Rounded corners, subtle shadows, and depth that responds to the environment
- No custom approximation needed — this is the real system aesthetic
- The overlay feels like a natural extension of macOS, not a third-party approximation
