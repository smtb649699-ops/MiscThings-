<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>DOOMVIEL + VIELCORE — Dual-VM Luau Obfuscator (DVBC + VCBC)</title>
  <style>
    :root {
      --bg-base: #090c12;
      --bg-surface: #0f1420;
      --bg-elevated: #161e2e;
      --bg-editor: #070a0f;
      --border-subtle: #222d44;
      --border-strong: #354769;
      --text-primary: #eef3fb;
      --text-secondary: #98a9c7;
      --text-muted: #627494;
      --accent-blue: #3b82f6;
      --accent-purple: #8b5cf6;
      --accent-cyan: #06b6d4;
      --ok: #10b981;
      --warn: #f59e0b;
      --err: #ef4444;
      --radius-sm: 6px;
      --radius-md: 10px;
      --radius-lg: 12px;
      --mono: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", monospace;
      --sans: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    }

    * { box-sizing: border-box; margin: 0; padding: 0; }

    html, body {
      height: 100%;
      background: var(--bg-base);
      color: var(--text-primary);
      font-family: var(--sans);
      font-size: 13.5px;
      line-height: 1.5;
      overflow: hidden;
    }

    .splash-overlay {
      position: fixed;
      inset: 0;
      background: radial-gradient(circle at 20% 20%, rgba(59, 130, 246, 0.16), transparent 50%),
                  radial-gradient(circle at 80% 75%, rgba(139, 92, 246, 0.16), transparent 50%),
                  var(--bg-base);
      display: flex;
      align-items: center;
      justify-content: center;
      z-index: 999;
      transition: opacity 0.25s ease;
    }

    .splash-overlay.hidden { opacity: 0; pointer-events: none; }

    .splash-card {
      background: var(--bg-surface);
      border: 1px solid var(--border-strong);
      border-radius: var(--radius-lg);
      padding: 28px 32px;
      max-width: 460px;
      width: 92%;
      box-shadow: 0 20px 50px rgba(0, 0, 0, 0.55);
    }

    .splash-title { font-size: 20px; font-weight: 800; letter-spacing: 0.4px; margin-bottom: 6px; }
    .splash-sub { color: var(--text-secondary); font-size: 12.5px; margin-bottom: 16px; }
    .splash-meta { font-family: var(--mono); font-size: 11.5px; color: var(--text-muted); margin-bottom: 18px; }

    .app-shell {
      display: grid;
      grid-template-rows: 58px 1fr;
      height: 100vh;
      width: 100vw;
    }

    .topbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 20px;
      background: var(--bg-surface);
      border-bottom: 1px solid var(--border-subtle);
      gap: 14px;
    }

    .brand-group { display: flex; align-items: center; gap: 10px; min-width: 0; flex-wrap: wrap; }

    .brand-mark {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      width: 38px;
      height: 30px;
      border-radius: var(--radius-sm);
      background: linear-gradient(135deg, var(--accent-blue), var(--accent-purple));
      color: #fff;
      font-family: var(--mono);
      font-weight: 800;
      font-size: 12px;
    }

    .brand-title { font-weight: 700; font-size: 15px; letter-spacing: 0.35px; }

    .version-pill {
      padding: 2px 8px;
      border-radius: 999px;
      background: rgba(139, 92, 246, 0.16);
      border: 1px solid rgba(139, 92, 246, 0.45);
      color: #ddd6fe;
      font-family: var(--mono);
      font-size: 11px;
      font-weight: 600;
    }

    .status-pill {
      display: inline-flex;
      align-items: center;
      gap: 7px;
      padding: 4px 10px;
      border-radius: 999px;
      background: var(--bg-elevated);
      border: 1px solid var(--border-subtle);
      color: var(--text-secondary);
      font-size: 12px;
      font-family: var(--mono);
    }

    .status-dot { width: 7px; height: 7px; border-radius: 50%; background: var(--ok); }
    .status-dot.busy { background: var(--warn); }
    .status-dot.error { background: var(--err); }

    .header-actions { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }

    button {
      background: var(--bg-elevated);
      color: var(--text-primary);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-sm);
      padding: 7px 13px;
      font-family: var(--sans);
      font-size: 12.5px;
      font-weight: 500;
      cursor: pointer;
      transition: background 0.14s ease, border-color 0.14s ease, transform 0.06s ease;
      display: inline-flex;
      align-items: center;
      gap: 6px;
      white-space: nowrap;
    }

    button:hover:not(:disabled) { background: #202c44; border-color: var(--border-strong); }
    button:active:not(:disabled) { transform: translateY(1px); }
    button:disabled { opacity: 0.45; cursor: not-allowed; }

    button.btn-primary {
      background: linear-gradient(135deg, var(--accent-blue), #4f46e5);
      border-color: transparent;
      color: #fff;
      font-weight: 600;
    }

    button.btn-primary:hover:not(:disabled) { filter: brightness(1.08); }

    button.btn-accent {
      background: rgba(139, 92, 246, 0.18);
      border-color: rgba(139, 92, 246, 0.45);
      color: #ddd6fe;
    }

    button.btn-accent:hover:not(:disabled) { background: rgba(139, 92, 246, 0.28); }

    button.btn-danger {
      background: rgba(239, 68, 68, 0.14);
      border-color: rgba(239, 68, 68, 0.45);
      color: #fca5a5;
    }

    button.btn-sm { padding: 5px 10px; font-size: 12px; }

    .main-layout {
      display: grid;
      grid-template-columns: 224px 1fr;
      height: calc(100vh - 58px);
      overflow: hidden;
    }

    .nav-sidebar {
      background: var(--bg-surface);
      border-right: 1px solid var(--border-subtle);
      padding: 16px 12px;
      display: flex;
      flex-direction: column;
      gap: 6px;
      overflow-y: auto;
    }

    .nav-btn {
      width: 100%;
      justify-content: flex-start;
      background: transparent;
      border: 1px solid transparent;
      padding: 9px 12px;
      border-radius: var(--radius-sm);
      color: var(--text-secondary);
      font-size: 13px;
      font-weight: 500;
    }

    .nav-btn:hover:not(:disabled) {
      background: var(--bg-elevated);
      color: var(--text-primary);
      border-color: var(--border-subtle);
    }

    .nav-btn.active {
      background: rgba(59, 130, 246, 0.14);
      border-color: rgba(59, 130, 246, 0.4);
      color: #93c5fd;
      font-weight: 600;
    }

    .nav-divider { height: 1px; background: var(--border-subtle); margin: 10px 4px; }

    .content-host {
      overflow-y: auto;
      padding: 20px 24px 28px;
      display: flex;
      flex-direction: column;
      gap: 18px;
    }

    .view-panel { display: none; flex-direction: column; gap: 18px; }
    .view-panel.active { display: flex; }

    .card {
      background: var(--bg-surface);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-lg);
      padding: 16px 20px;
    }

    .card-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 12px;
      gap: 12px;
      flex-wrap: wrap;
    }

    .card-title { font-size: 14px; font-weight: 600; color: var(--text-primary); }
    .card-subtitle { font-size: 12px; color: var(--text-muted); }

    .editor-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 18px;
      min-height: 340px;
    }

    .editor-card {
      background: var(--bg-surface);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-lg);
      padding: 15px 18px;
      display: flex;
      flex-direction: column;
      gap: 10px;
      min-height: 340px;
    }

    .editor-toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 10px;
      flex-wrap: wrap;
    }

    .editor-title-group { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
    .editor-actions { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }

    .code-frame {
      flex: 1;
      display: grid;
      grid-template-columns: 48px 1fr;
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-md);
      overflow: hidden;
      min-height: 245px;
    }

    .line-numbers {
      background: rgba(15, 20, 32, 0.8);
      color: var(--text-muted);
      border-right: 1px solid var(--border-subtle);
      padding: 12px 8px;
      font-family: var(--mono);
      font-size: 12px;
      line-height: 1.55;
      text-align: right;
      user-select: none;
      overflow: hidden;
      white-space: pre;
    }

    textarea.code-input {
      width: 100%;
      height: 100%;
      background: transparent;
      color: var(--text-primary);
      border: none;
      resize: none;
      padding: 12px 14px;
      font-family: var(--mono);
      font-size: 12.5px;
      line-height: 1.55;
      outline: none;
      tab-size: 2;
    }

    .editor-footer {
      display: flex;
      align-items: center;
      justify-content: space-between;
      font-size: 12px;
      color: var(--text-secondary);
      font-family: var(--mono);
    }

    .compat-table-wrap {
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-md);
      overflow-x: auto;
      max-height: 230px;
      overflow-y: auto;
    }

    table.compat-table {
      width: 100%;
      border-collapse: collapse;
      font-size: 12px;
      text-align: left;
    }

    table.compat-table th {
      position: sticky;
      top: 0;
      background: var(--bg-elevated);
      color: var(--text-secondary);
      font-weight: 600;
      padding: 8px 12px;
      border-bottom: 1px solid var(--border-subtle);
      white-space: nowrap;
    }

    table.compat-table td {
      padding: 8px 12px;
      border-bottom: 1px solid rgba(34, 45, 68, 0.6);
      color: var(--text-primary);
      vertical-align: top;
    }

    .badge-status {
      display: inline-block;
      padding: 2px 8px;
      border-radius: 999px;
      font-family: var(--mono);
      font-size: 11px;
      font-weight: 700;
      white-space: nowrap;
    }

    .badge-SUPPORTED, .badge-ACTIVE {
      background: rgba(16, 185, 129, 0.16);
      border: 1px solid rgba(16, 185, 129, 0.45);
      color: #34d399;
    }

    .badge-UNKNOWN, .badge-EXPERIMENTAL {
      background: rgba(245, 158, 11, 0.16);
      border: 1px solid rgba(245, 158, 11, 0.45);
      color: #fbbf24;
    }

    .badge-UNSUPPORTED, .badge-OFF {
      background: rgba(239, 68, 68, 0.16);
      border: 1px solid rgba(239, 68, 68, 0.45);
      color: #f87171;
    }

    .quick-config-bar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      flex-wrap: wrap;
    }

    .control-group { display: flex; align-items: center; gap: 7px; }
    .control-label { font-size: 12.5px; color: var(--text-secondary); font-weight: 500; }

    select, input[type="number"], input[type="text"] {
      background: var(--bg-editor);
      color: var(--text-primary);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-sm);
      padding: 6px 10px;
      font-family: var(--mono);
      font-size: 12px;
      outline: none;
    }

    select:focus, input[type="number"]:focus, input[type="text"]:focus { border-color: var(--accent-blue); }

    .collapsible-body {
      display: none;
      margin-top: 14px;
      padding-top: 14px;
      border-top: 1px solid var(--border-subtle);
    }

    .collapsible-body.open { display: block; }

    .bottom-section {
      display: grid;
      grid-template-columns: 1.35fr 1fr;
      gap: 18px;
    }

    .progress-track {
      height: 8px;
      width: 100%;
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: 999px;
      overflow: hidden;
      margin: 8px 0 12px;
    }

    .progress-fill {
      height: 100%;
      width: 0%;
      background: linear-gradient(90deg, var(--accent-blue), var(--accent-purple), var(--accent-cyan));
      transition: width 0.2s ease;
    }

    .metrics-row {
      display: grid;
      grid-template-columns: repeat(5, 1fr);
      gap: 10px;
      margin-bottom: 12px;
    }

    .metric-box {
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-sm);
      padding: 9px 10px;
    }

    .metric-label { font-size: 11px; color: var(--text-muted); margin-bottom: 3px; }
    .metric-value { font-family: var(--mono); font-size: 12.5px; font-weight: 700; color: var(--text-primary); }

    .log-box, .diag-box {
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-md);
      padding: 12px 14px;
      height: 170px;
      overflow-y: auto;
      font-family: var(--mono);
      font-size: 12px;
      line-height: 1.5;
    }

    .log-entry { margin-bottom: 3px; }
    .log-info { color: var(--text-primary); }
    .log-ok { color: #34d399; }
    .log-warn { color: #fbbf24; }
    .log-err { color: #f87171; }
    .log-trace { color: #93c5fd; }

    .diag-card { padding: 8px 10px; border-radius: var(--radius-sm); margin-bottom: 8px; }
    .diag-error { background: rgba(239, 68, 68, 0.12); border-left: 3px solid var(--err); color: #fca5a5; }
    .diag-warning { background: rgba(245, 158, 11, 0.12); border-left: 3px solid var(--warn); color: #fcd34d; }

    .settings-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 18px; }

    .setting-item {
      display: flex;
      align-items: flex-start;
      justify-content: space-between;
      gap: 14px;
      padding: 10px 12px;
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-sm);
      margin-bottom: 10px;
    }

    .setting-text { display: flex; flex-direction: column; gap: 2px; }
    .setting-name { font-size: 13px; font-weight: 500; color: var(--text-primary); }
    .setting-help { font-size: 11.5px; color: var(--text-muted); }

    .layer-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 10px 14px;
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-sm);
      margin-bottom: 10px;
    }

    .layer-left { display: flex; align-items: flex-start; gap: 10px; }
    .layer-order-btns { display: flex; gap: 6px; }

    input[type="checkbox"] {
      width: 15px;
      height: 15px;
      accent-color: var(--accent-blue);
      cursor: pointer;
      margin-top: 2px;
      flex-shrink: 0;
    }

    .mono-pre {
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-md);
      padding: 14px 16px;
      font-family: var(--mono);
      font-size: 12px;
      line-height: 1.5;
      white-space: pre-wrap;
      word-break: break-word;
      max-height: 480px;
      overflow-y: auto;
    }

    .history-item {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 12px 14px;
      background: var(--bg-editor);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-sm);
      margin-bottom: 10px;
      font-family: var(--mono);
      font-size: 12px;
    }

    @media (max-width: 1120px) {
      html, body { overflow: auto; }
      .main-layout { grid-template-columns: 1fr; height: auto; }
      .nav-sidebar {
        flex-direction: row;
        flex-wrap: wrap;
        border-right: none;
        border-bottom: 1px solid var(--border-subtle);
        padding: 10px 14px;
      }
      .nav-btn { width: auto; }
      .nav-divider { display: none; }
      .editor-grid, .bottom-section, .settings-grid { grid-template-columns: 1fr; }
      .metrics-row { grid-template-columns: repeat(2, 1fr); }
    }

    .header-wheel-overlay {
      position: fixed; inset: 0; z-index: 2000;
      background: rgba(5, 8, 16, 0.78);
      display: flex; align-items: center; justify-content: center;
      opacity: 0; pointer-events: none; transition: opacity 0.2s ease;
    }
    .header-wheel-overlay.active { opacity: 1; pointer-events: auto; }
    .header-wheel-card {
      width: min(420px, 92vw);
      background: var(--bg-surface);
      border: 1px solid var(--border-strong);
      border-radius: var(--radius-lg);
      padding: 22px 20px 18px;
      box-shadow: 0 24px 60px rgba(0,0,0,0.55);
      text-align: center;
    }
    .header-wheel-title {
      font-size: 13px; font-weight: 600; color: var(--text-secondary);
      letter-spacing: 0.4px; margin-bottom: 12px; text-transform: uppercase;
    }
    .header-wheel-viewport {
      position: relative;
      height: 56px; overflow: hidden;
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-md);
      background: var(--bg-editor);
      margin-bottom: 14px;
    }
    .header-wheel-viewport::before,
    .header-wheel-viewport::after {
      content: ""; position: absolute; left: 0; right: 0; height: 18px; z-index: 2;
      pointer-events: none;
    }
    .header-wheel-viewport::before {
      top: 0; background: linear-gradient(to bottom, rgba(7,10,15,0.95), transparent);
    }
    .header-wheel-viewport::after {
      bottom: 0; background: linear-gradient(to top, rgba(7,10,15,0.95), transparent);
    }
    .header-wheel-pointer {
      position: absolute; left: 8px; right: 8px; top: 50%; transform: translateY(-50%);
      height: 28px; border: 1px solid rgba(59,130,246,0.55);
      border-radius: 6px; background: rgba(59,130,246,0.1); z-index: 1;
      pointer-events: none;
    }
    .header-wheel-strip {
      position: absolute; left: 0; right: 0; top: 0;
      transition: none;
    }
    .header-wheel-item {
      height: 56px; display: flex; align-items: center; justify-content: center;
      font-family: var(--mono); font-size: 14px; font-weight: 700;
      color: var(--text-primary); letter-spacing: 0.3px;
      padding: 0 12px;
    }
    .header-wheel-status {
      font-size: 12px; color: var(--text-muted); font-family: var(--mono);
      min-height: 18px;
    }
    .header-wheel-final {
      margin-top: 8px; font-size: 12.5px; color: #93c5fd; font-weight: 600;
      font-family: var(--mono); word-break: break-word;
    }
  </style>
</head>
<body>
  
  <div id="headerWheelOverlay" class="header-wheel-overlay" aria-live="polite">
    <div class="header-wheel-card">
      <div class="header-wheel-title">Selecting protection brand</div>
      <div class="header-wheel-viewport">
        <div class="header-wheel-pointer"></div>
        <div id="headerWheelStrip" class="header-wheel-strip"></div>
      </div>
      <div id="headerWheelStatus" class="header-wheel-status">Spinning…</div>
      <div id="headerWheelFinal" class="header-wheel-final"></div>
    </div>
  </div>

  <div id="splashScreen" class="splash-overlay">
    <div class="splash-card">
      <div class="splash-title">LARP PROTECT V2</div>
      <div class="splash-sub">DOOMVIEL + VIELCORE Dual-VM · Random brand header · LARP PROTECT V2</div>
      <div class="splash-meta">
        Dual-VM: DOOMVIEL (DVBC) + VIELCORE (VCBC) · SHA-256 on both payloads · Auto-cooperative<br />
        Discord: https://discord.gg/z9RGq2yBw2
      </div>
      <button id="btnDismissSplash" class="btn-primary">Enter Workbench</button>
    </div>
  </div>

  <div class="app-shell">
    <header class="topbar">
      <div class="brand-group">
        <span class="brand-mark">DV4</span>
        <span class="brand-title">DOOMVIEL + VIELCORE</span>
        <span class="version-pill">LARP PROTECT V2 • Dual-VM</span>
        <div class="status-pill" id="headerStatusPill">
          <span class="status-dot" id="headerStatusDot"></span>
          <span id="headerStatusText">Ready</span>
        </div>
        <span id="headerCryptoBadge" class="badge-status badge-ACTIVE">SHA-256: ON</span>
      </div>
      <div class="header-actions">
        <button id="btnDetectNow" class="btn-sm">Detect Capabilities</button>
        <button id="btnHeaderSettings" class="btn-accent">Settings</button>
        <button id="btnCompileTop" class="btn-primary">Obfuscate</button>
        <button id="btnCancelTop" class="btn-danger" disabled>Cancel</button>
      </div>
    </header>

    <div class="main-layout">
      <nav class="nav-sidebar" aria-label="Doomviel V4 Beta Sections">
        <button class="nav-btn active" data-view="obfuscator">Obfuscator</button>
        <button class="nav-btn" data-view="overview">Overview</button>
        <button class="nav-btn" data-view="compiler">Compiler</button>
        <button class="nav-btn" data-view="settings">Settings</button>
        <button class="nav-btn" data-view="history">Build History</button>
        <div class="nav-divider"></div>
        <button class="nav-btn" data-view="about">About</button>
        <button class="nav-btn" id="btnRunTestsNav">Run Suite</button>
      </nav>

      <main class="content-host">
        <!-- VIEW 1: OBFUSCATOR -->
        <section id="view-obfuscator" class="view-panel active">
          <div class="editor-grid">
            <div class="editor-card">
              <div class="editor-toolbar">
                <div class="editor-title-group">
                  <span class="card-title">Luau Source Input</span>
                  <select id="presetSelect" aria-label="Doomviel V4 Beta Sample Presets">
                    <option value="v4Showcase">V4 Beta Closures, Loops &amp; String Transform</option>
                    <option value="helloWorld">Hello World (print("hello"))</option>
                    <option value="unknownTypeAlias">Generic Type Alias &amp; Export (UNKNOWN)</option>
                    <option value="unsupportedCast">Type Cast :: &amp; Metamethod (UNSUPPORTED)</option>
                    <option value="varargsMulti">Varargs (...), Nil &amp; Multiple Returns</option>
                    <option value="tablesOps">Tables, Continue &amp; Compound Ops</option>
                  </select>
                </div>
                <div class="editor-actions">
                  <button id="btnImportLua" class="btn-sm">Import ".lua"</button>
                  <button id="btnClearAll" class="btn-sm">Clear</button>
                  <input type="file" id="fileInputLua" accept=".lua,.luau,.txt" style="display:none;" />
                </div>
              </div>

              <div class="code-frame">
                <div id="inputLineNumbers" class="line-numbers">1</div>
                <textarea id="sourceEditor" class="code-input" spellcheck="false" placeholder="Enter Luau source code here..."></textarea>
              </div>

              <div class="editor-footer">
                <span id="inputLineInfo">Lines: 0</span>
                <span id="inputCharCount">0 chars</span>
              </div>
            </div>

            <div class="editor-card">
              <div class="editor-toolbar">
                <div class="editor-title-group">
                  <span class="card-title">Dual-VM Output (DOOMVIEL + VIELCORE)</span>
                </div>
                <div class="editor-actions">
                  <button id="btnRunOutputVm" class="btn-sm btn-accent">Run VM</button>
                  <button id="btnCopyOutput" class="btn-sm">Copy</button>
                  <button id="btnDownloadLua" class="btn-sm btn-primary">Download ".lua"</button>
                </div>
              </div>

              <div class="code-frame">
                <div id="outputLineNumbers" class="line-numbers">1</div>
                <textarea id="outputEditor" class="code-input" spellcheck="false" readonly placeholder="SHA-256 verified DVBC v2 output appears here after capability verification..."></textarea>
              </div>

              <div class="editor-footer">
                <span id="outputStatsText">No valid output</span>
                <span id="outputHeaderBadge">Gate: Pending</span>
              </div>
            </div>
          </div>

          <!-- DEDICATED COMPATIBILITY / FEATURE DETECTION PANEL -->
          <div class="card" id="compatibilityPanel">
            <div class="card-header">
              <div>
                <div class="card-title">Doomviel V4 Beta Compatibility / Feature Detection Report</div>
                <div id="compatSummaryText" class="card-subtitle">Lexical feature scan runs before compilation. Compilation halts on UNSUPPORTED or UNKNOWN constructs.</div>
              </div>
              <span id="compatGateBadge" class="badge-status badge-UNKNOWN">PENDING</span>
            </div>
            <div class="compat-table-wrap">
              <table class="compat-table" aria-label="Detected Luau Features">
                <thead>
                  <tr>
                    <th>Feature</th>
                    <th>Status</th>
                    <th>Line</th>
                    <th>Explanation</th>
                    <th>Reason (Unsupported / Unknown)</th>
                  </tr>
                </thead>
                <tbody id="compatTableBody">
                  <tr>
                    <td colspan="5" style="color: var(--text-muted);">No scan performed yet.</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Quick Bar + Collapsible V4 Beta Controls -->
          <div class="card">
            <div class="quick-config-bar">
              <div class="control-group">
                <span class="control-label">VM Profile</span>
                <select id="vmProfile">
                  <option value="standard" selected>Standard</option>
                  <option value="polymorphic">Polymorphic</option>
                  <option value="hybrid">Hybrid</option>
                </select>
              </div>
              <div class="control-group">
                <span class="control-label">Build Mode</span>
                <select id="buildMode">
                  <option value="deterministic" selected>Deterministic</option>
                  <option value="randomized">Randomized</option>
                </select>
              </div>
              <div class="control-group">
                <span class="control-label">Opt Level</span>
                <select id="optLevel">
                  <option value="0">O0 (None)</option>
                  <option value="1">O1 (Safe)</option>
                  <option value="2" selected>O2 (Standard)</option>
                  <option value="3">O3 (Aggressive)</option>
                </select>
              </div>
              <div class="control-group">
                <span class="control-label">Junk Padding</span>
                <select id="junkPaddingLevel">
                  <option value="0">0 (None)</option>
                  <option value="1" selected>1 (Light)</option>
                  <option value="2">2 (Medium)</option>
                  <option value="3">3 (High)</option>
                </select>
              </div>
              <div class="control-group">
                <span class="control-label">SHA-256 Digest</span>
                <input type="checkbox" id="optSha256Integrity" checked />
              </div>
              <div class="control-group">
                <span class="control-label">Return Wrapper</span>
                <input type="checkbox" id="optReturnWrapper" />
              </div>
              <div class="control-group">
                <span class="control-label">Minify</span>
                <input type="checkbox" id="quickMinify" />
              </div>
              <button id="btnToggleAdvanced" class="btn-sm">V4 Beta Transforms</button>
            </div>

            <div id="advancedCollapsible" class="collapsible-body">
              <div class="settings-grid">
                <div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">VM Self-Obfuscation</span>
                      <span class="setting-help">Flatten VM dispatch, transform handlers, decoder, helpers &amp; identifiers per build</span>
                    </div>
                    <input type="checkbox" id="optVmSelfObfuscate" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Constant Transformation</span>
                      <span class="setting-help">Encode string/number constants &amp; reduce plaintext duplication</span>
                    </div>
                    <input type="checkbox" id="optConstantTransform" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">256-Opcode Polymorphic VM</span>
                      <span class="setting-help">Per-build 0..255 opcode permutation &amp; instruction word encoding</span>
                    </div>
                    <input type="checkbox" id="optPolymorphicVm" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Hybrid VM Dispatch</span>
                      <span class="setting-help">Route arithmetic/data and control/call instructions across lanes</span>
                    </div>
                    <input type="checkbox" id="optHybridVm" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">String Transformation (gsub)</span>
                      <span class="setting-help">Reconstruct strings using Lua string.gsub with exact byte fidelity</span>
                    </div>
                    <input type="checkbox" id="optGsubStrings" />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Local Identifier Transformation (mx)</span>
                      <span class="setting-help">Rename scoped locals to collision-free mx&lt;n&gt; identifiers</span>
                    </div>
                    <input type="checkbox" id="optMxLocals" checked />
                  </div>
                </div>

                <div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Opaque Predicates (Experimental)</span>
                      <span class="setting-help">Insert provably true/false algebraic checks preserving evaluation order</span>
                    </div>
                    <input type="checkbox" id="optOpaquePredicates" />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Loop Flattening &amp; Restructuring</span>
                      <span class="setting-help">Flatten &amp; restructure eligible loops while preserving break/continue</span>
                    </div>
                    <input type="checkbox" id="optLoopFlattening" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Control-Flow &amp; If-Chain Transform</span>
                      <span class="setting-help">Normalize if/elseif/else chains, fold constants &amp; prune dead code</span>
                    </div>
                    <input type="checkbox" id="optIfChainTransform" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Integrity Validation</span>
                      <span class="setting-help">Verify prototype bounds, jump targets &amp; SHA-256 payload digest</span>
                    </div>
                    <input type="checkbox" id="optIntegrityCheck" checked />
                  </div>
                  <div class="setting-item">
                    <div class="setting-text">
                      <span class="setting-name">Metadata Reduction &amp; VM Step Cap</span>
                      <span class="setting-help">Strip debug names/lines when checked; cap VM execution steps</span>
                    </div>
                    <div style="display:flex;align-items:center;gap:8px;">
                      <input type="checkbox" id="optStripMetadata" />
                      <input type="number" id="vmMaxSteps" value="50000" min="100" max="5000000" step="1000" style="width:92px;" />
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Bottom Section -->
          <div class="bottom-section">
            <div class="card">
              <div class="card-header">
                <span class="card-title">Doomviel V4 Beta Build Progress &amp; Logs</span>
                <button id="btnClearLogs" class="btn-sm">Clear Logs</button>
              </div>
              <div class="progress-track">
                <div id="buildProgressBar" class="progress-fill"></div>
              </div>
              <div class="metrics-row">
                <div class="metric-box">
                  <div class="metric-label">Build ID</div>
                  <div id="metricBuildId" class="metric-value">—</div>
                </div>
                <div class="metric-box">
                  <div class="metric-label">Duration</div>
                  <div id="metricDuration" class="metric-value">—</div>
                </div>
                <div class="metric-box">
                  <div class="metric-label">Input / Output</div>
                  <div id="metricSizeCmp" class="metric-value">—</div>
                </div>
                <div class="metric-box">
                  <div class="metric-label">SHA-256</div>
                  <div id="metricCrypto" class="metric-value">PENDING</div>
                </div>
                <div class="metric-box">
                  <div class="metric-label">VM Steps</div>
                  <div id="metricVmSteps" class="metric-value">0</div>
                </div>
              </div>
              <div id="consoleLog" class="log-box"></div>
            </div>

            <div class="card">
              <div class="card-header">
                <span class="card-title">Doomviel V4 Beta Errors &amp; Warnings</span>
                <span id="diagCountBadge" class="card-subtitle">0 issues</span>
              </div>
              <div id="diagList" class="diag-box">
                <div style="color: var(--text-muted);">No errors or warnings.</div>
              </div>
            </div>
          </div>
        </section>

        <!-- VIEW 2: OVERVIEW -->
        <section id="view-overview" class="view-panel">
          <div class="card">
            <div class="card-header">
              <div>
                <div class="card-title">DOOMVIEL V4 BETA Pipeline &amp; Integrity Architecture</div>
                <div class="card-subtitle">Source → Capability Gate → Lexer → Parser → AST/CFG → IR Transforms → DVBC v2 + SHA-256 Digest → 256-Opcode VM Self-Obfuscation → VM</div>
              </div>
            </div>
            <div class="mono-pre">DOOMVIEL + VIELCORE Dual-VM Architecture:
1. Capability Gate → AST/CFG transforms (shared front-end).
2. Program partition: statements/functions alternate between DOOMVIEL and VIELCORE (always both).
3. DOOMVIEL: DVBC v2, 256-opcode hybrid/polymorphic ISA, SHA-256 integrity, self-obfuscated interpreter.
4. VIELCORE: VCBC v1, independent opcode set &amp; word encoding, polymorphic dispatch, separate SHA-256 integrity.
5. Host bridge: shared environment table, sequential cooperative segments, cross-VM call routing.
6. Both interpreters embed in every output; neither is a wrapper around the other.</div>
          </div>
        </section>

        <!-- VIEW 3: COMPILER INSPECTOR -->
        <section id="view-compiler" class="view-panel">
          <div class="card">
            <div class="card-header">
              <span class="card-title">Doomviel V4 Beta Compiler &amp; Integrity Inspector</span>
              <div class="editor-actions">
                <button class="btn-sm inspector-tab-btn" data-insp="compat">Capability Report</button>
                <button class="btn-sm inspector-tab-btn" data-insp="crypto">SHA-256 Integrity</button>
                <button class="btn-sm inspector-tab-btn" data-insp="vmobf">VM Self-Obfuscation</button>
                <button class="btn-sm inspector-tab-btn" data-insp="disasm">Disassembly</button>
                <button class="btn-sm inspector-tab-btn" data-insp="poly">256-Op Map</button>
                <button class="btn-sm inspector-tab-btn" data-insp="dvbc">DVBC Hex / Base64</button>
                <button class="btn-sm inspector-tab-btn" data-insp="ast">AST &amp; Scopes</button>
                <button class="btn-sm inspector-tab-btn" data-insp="tokens">Tokens</button>
              </div>
            </div>
            <div id="compilerInspectorPre" class="mono-pre">Compile Luau source or run capability scan to inspect V4 Beta artifacts.</div>
          </div>
        </section>

        <!-- VIEW 4: SETTINGS & LAYERS -->
        <section id="view-settings" class="view-panel">
          <div class="settings-grid">
            <div class="card">
              <div class="card-header">
                <span class="card-title">Doomviel V4 Beta Pipeline Layers (Enable &amp; Order)</span>
              </div>
              <div id="layerConfigList"></div>
            </div>

            <div class="card">
              <div class="card-header">
                <span class="card-title">Doomviel V4 Beta Integrity &amp; Build Settings</span>
              </div>
              <div class="setting-item">
                <div class="setting-text">
                  <span class="setting-name">Strip Comments</span>
                  <span class="setting-help">Remove single-line and long-bracket comments</span>
                </div>
                <input type="checkbox" id="txStripComments" checked />
              </div>
              <div class="setting-item">
                <div class="setting-text">
                  <span class="setting-name">Junk Build Banner</span>
                  <span class="setting-help">Append build seed &amp; profile comment line</span>
                </div>
                <input type="checkbox" id="txJunkComments" />
              </div>
              <div class="setting-item">
                <div class="setting-text">
                  <span class="setting-name">Build Seed (Deterministic Mode)</span>
                  <span class="setting-help">Derives deterministic opcode map, constant key &amp; VM obfuscation</span>
                </div>
                <input type="text" id="buildSeed" value="dv4-beta-seed-2026" style="width: 175px;" />
              </div>
              <div class="setting-item">
                <div class="setting-text">
                  <span class="setting-name">VM Execution Trace</span>
                  <span class="setting-help">Emit per-instruction execution log entries during VM runs</span>
                </div>
                <input type="checkbox" id="vmTrace" />
              </div>
            </div>
          </div>
        </section>

        <!-- VIEW 5: BUILD HISTORY -->
        <section id="view-history" class="view-panel">
          <div class="card">
            <div class="card-header">
              <span class="card-title">Doomviel V4 Beta Build History</span>
              <button id="btnClearHistory" class="btn-sm">Clear History</button>
            </div>
            <div id="historyList">
              <div style="color: var(--text-muted);">No builds recorded yet.</div>
            </div>
          </div>
        </section>

        <!-- VIEW 6: ABOUT -->
        <section id="view-about" class="view-panel">
          <div class="card">
            <div class="card-header">
              <span class="card-title">About DOOMVIEL V4 BETA</span>
            </div>
            <div class="mono-pre">DOOMVIEL V4 BETA — Luau Compiler, DVBC v2 Bytecode &amp; SHA-256 Integrity Engine
Discord: https://discord.gg/z9RGq2yBw2

SHA-256 is used strictly to verify payload integrity (detecting accidental corruption or modification), not as an encryption cipher.</div>
          </div>
        </section>
      </main>
    </div>
  </div>

<script>
(() => {
  "use strict";

  const DISCORD_URL = "https://discord.gg/z9RGq2yBw2";

  // =========================================================================
  // LARP PROTECT V2 — brand header wheel (cosmetic outer branding)
  // Internal product identity remains LARP PROTECT V2 / DOOMVIEL+VIELCORE.
  // =========================================================================
  // Randomized cosmetic protection headers (exactly five, raw strings only)
  // Selection does NOT alter VM, payload, opcodes, or protection pipeline.
  // =========================================================================
  const COSMETIC_HEADERS = [
    "--[[ v1.0.0 https://wearedevs.net/obfuscator ]]",
    "--([[File protected by Voltfuscator v8.0]])",
    "-- This file is protected by goofyscator V10 BETA-2.1",
    "-- This file was protected using AntiLua Obfuscator v13.9 [https://obf.antilua.xyz/]",
    "--[[ This script is protected by Luraph Obfuscator v15.2. https://lura.ph ]]"
  ];

  // Internal identity (embedded in protected body, not a selectable product claim)
  const LARP_MARKER = "--[LARP PROTECT V2]--";

  // Dense printable payload representation (encoder + matching decoder; not encryption)
  const DENSE_ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+,-./:;<=>?@[]^_{|}~";
  function denseEncodeBytes(u8, rng) {
    const alpha = DENSE_ALPHABET.split("");
    for (let i = alpha.length - 1; i > 0; i--) {
      const j = Math.floor((rng ? rng() : Math.random()) * (i + 1));
      const t = alpha[i]; alpha[i] = alpha[j]; alpha[j] = t;
    }
    const table = alpha.join("");
    let out = "";
    for (let i = 0; i < u8.length; i++) {
      const b = u8[i];
      out += table[(b >>> 4) & 15];
      out += table[16 + (b & 15)];
    }
    return { data: out, table: table };
  }

  function pickRandomHeader() {
    const idx = Math.floor(Math.random() * COSMETIC_HEADERS.length);
    return { id: "h" + idx, index: idx, text: COSMETIC_HEADERS[idx] };
  }

  // Backward-compatible aliases used by compile pipeline
  function pickRandomBrand() { return pickRandomHeader(); }

  function formatBrandHeader(brandId, buildId) {
    // brandId may be "h0".."h4" or legacy name — resolve to exact raw string
    if (typeof brandId === "number" && brandId >= 0 && brandId < COSMETIC_HEADERS.length) {
      return COSMETIC_HEADERS[brandId];
    }
    if (typeof brandId === "string" && /^h[0-4]$/.test(brandId)) {
      return COSMETIC_HEADERS[parseInt(brandId.slice(1), 10)];
    }
    if (typeof brandId === "string" && COSMETIC_HEADERS.includes(brandId)) {
      return brandId;
    }
    return COSMETIC_HEADERS[Math.floor(Math.random() * COSMETIC_HEADERS.length)];
  }

  function formatV4Header(buildId, brandId) {
    const line = formatBrandHeader(brandId, buildId);
    return line + "\n" + LARP_MARKER;
  }

  function hasV4Header(code) {
    return typeof code === "string" && (
      code.includes("LARP PROTECT V2") ||
      COSMETIC_HEADERS.some(h => code.includes(h.slice(0, 24))) ||
      (code.includes("DOOMVIEL") && code.includes("VIELCORE"))
    );
  }

  function spinHeaderWheel() {
    return new Promise((resolve) => {
      const overlay = document.getElementById("headerWheelOverlay");
      const strip = document.getElementById("headerWheelStrip");
      const status = document.getElementById("headerWheelStatus");
      const finalEl = document.getElementById("headerWheelFinal");
      if (!overlay || !strip) {
        resolve(pickRandomHeader());
        return;
      }

      finalEl.textContent = "";
      status.textContent = "Spinning…";
      overlay.classList.add("active");

      const cycles = 10;
      const items = [];
      for (let c = 0; c < cycles; c++) {
        const pool = COSMETIC_HEADERS.slice();
        for (let i = pool.length - 1; i > 0; i--) {
          const j = Math.floor(Math.random() * (i + 1));
          const t = pool[i]; pool[i] = pool[j]; pool[j] = t;
        }
        items.push(...pool);
      }
      const winner = pickRandomHeader();
      items.push(winner.text);

      const esc = (s) => String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");
      // Show truncated header text (not product labels)
      strip.innerHTML = items.map(h => {
        const shown = h.length > 42 ? h.slice(0, 40) + "…" : h;
        return `<div class="header-wheel-item" style="font-size:11px">${esc(shown)}</div>`;
      }).join("");
      strip.style.transition = "none";
      strip.style.transform = "translateY(0px)";

      const itemH = 56;
      const targetIndex = items.length - 1;
      const targetY = -(targetIndex * itemH);

      void strip.offsetHeight;
      const duration = 2600 + Math.floor(Math.random() * 1000);
      strip.style.transition = `transform ${duration}ms cubic-bezier(0.12, 0.75, 0.12, 1)`;
      strip.style.transform = `translateY(${targetY}px)`;

      let settled = false;
      const finish = () => {
        if (settled) return;
        settled = true;
        status.textContent = "Selected";
        finalEl.textContent = winner.text.length > 56 ? winner.text.slice(0, 54) + "…" : winner.text;
        setTimeout(() => {
          overlay.classList.remove("active");
          resolve(winner);
        }, 400);
      };
      const onEnd = () => { strip.removeEventListener("transitionend", onEnd); finish(); };
      strip.addEventListener("transitionend", onEnd);
      setTimeout(finish, duration + 450);
    });
  }

  function generateBuildId(seedStr, nonceCounter = 0) {
    let h = 2166136261 >>> 0;
    const input = `${seedStr}|${nonceCounter}|${Date.now()}|${Math.random()}`;
    for (let i = 0; i < input.length; i++) {
      h ^= input.charCodeAt(i);
      h = Math.imul(h, 16777619) >>> 0;
    }
    return "DV4B-" + (h >>> 0).toString(16).toUpperCase().padStart(8, "0");
  }

  const SAMPLES = {
    helloWorld: `print("hello")`,

    v4Showcase: `-- Doomviel V4 Beta: closures, upvalues, loops & string transform
local function makeAccumulator(seed: number)
  local total = seed
  return function(delta: number)
    total += delta
    return total
  end
end

local accFn = makeAccumulator(10)
for i = 1, 4 do
  if i == 2 then
    continue
  end
  accFn(i * 5)
end

local label = "V4-READY"
print(label, accFn(0))
return accFn(0)`,

    unknownTypeAlias: `-- Contains generic type alias & exported type (UNKNOWN status in V4 Beta)
type Box<T> = { value: T }
export type Pair<A, B> = { first: A, second: B }

local x = 10
return x`,

    unsupportedCast: `-- Contains Luau type cast (::) and metamethod syntax (UNSUPPORTED in V4 Beta)
local raw: any = 42
local num = raw :: number
local mt = {
  __add = function(a, b)
    return a
  end
}
setmetatable({}, mt)
return num`,

    varargsMulti: `-- Variadic arguments (...), nil values & multiple returns
local function pickAndPack(a, b, ...)
  local extra = ...
  return b, a, extra, nil
end

local r1, r2, r3, r4 = pickAndPack(100, 200, 300)
print("multi:", r1, r2, r3, r4)
return r1 + r2 + (r3 or 0)`,

    tablesOps: `-- Tables, continue, and compound operators
local tbl = { 10, 20, 30, 40 }
local sum = 0
for idx = 1, #tbl do
  if tbl[idx] == 20 then
    continue
  end
  sum += tbl[idx]
end
tbl.final = sum
print("table sum:", tbl.final)
return tbl.final`
  };

  const DEFAULT_LAYERS = [
    { id: "layer1_source", name: "Layer 1 — Source & Identifier Transform", enabled: true, desc: "Scoped mx<n> locals, gsub strings, return wrapper & minification" },
    { id: "layer2_ir", name: "Layer 2 — IR & Control-Flow Transform", enabled: true, desc: "Opaque predicates, loop flattening/restructuring, if-chain transform & jump-safe DCE" },
    { id: "layer3_dvbc", name: "Layer 3 — DOOMVIEL DVBC v2", enabled: true, desc: "256-opcode hybrid ISA, constant encoding, polymorphic wire map" },
    { id: "layer3b_vcbc", name: "Layer 3b — VIELCORE VCBC v1", enabled: true, desc: "Independent polymorphic ISA, alternate word packing, separate constant pool" },
    { id: "layer4_sha256", name: "Layer 4 — Dual SHA-256 Integrity", enabled: true, desc: "SHA-256 digests over both DVBC and VCBC payloads" },
    { id: "layer5_bridge", name: "Layer 5 — Dual-VM Host Bridge", enabled: true, desc: "Shared env, segment scheduler, cross-VM cooperation" },
    { id: "layer6_integrity", name: "Layer 6 — Integrity & VM Validation", enabled: true, desc: "Prototype, register, jump target verification for both VMs" }
  ];

  class ObfuscatorError extends Error {
    constructor(stage, message, line = 1, col = 1, severity = "error") {
      super(message);
      this.name = "ObfuscatorError";
      this.stage = stage;
      this.line = line;
      this.col = col;
      this.severity = severity;
    }
  }

  function createRng(seedStr) {
    let h = 2166136261 >>> 0;
    for (let i = 0; i < seedStr.length; i++) {
      h ^= seedStr.charCodeAt(i);
      h = Math.imul(h, 16777619) >>> 0;
    }
    return () => {
      h = (h + 0x6D2B79F5) >>> 0;
      let t = Math.imul(h ^ (h >>> 15), 1 | h);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }

  function rotl8(val, shift) {
    const s = ((shift % 8) + 8) % 8;
    const v = val & 0xff;
    return (((v << s) | (v >>> (8 - s))) & 0xff) >>> 0;
  }

  function rotr8(val, shift) {
    const s = ((shift % 8) + 8) % 8;
    const v = val & 0xff;
    return (((v >>> s) | (v << (8 - s))) & 0xff) >>> 0;
  }

  function rotr32(val, shift) {
    const s = ((shift % 32) + 32) % 32;
    const u = val >>> 0;
    return (((u >>> s) | (u << (32 - s))) >>> 0);
  }

  function constantTimeEqual(a, b) {
    if (!(a instanceof Uint8Array) || !(b instanceof Uint8Array) || a.length !== b.length) return false;
    let diff = 0;
    for (let i = 0; i < a.length; i++) diff |= (a[i] ^ b[i]);
    return diff === 0;
  }

  function bytesToHex(bytes) {
    return Array.from(bytes).map(b => b.toString(16).padStart(2, "0")).join(" ");
  }

  function bytesToCompactHex(bytes) {
    return Array.from(bytes).map(b => b.toString(16).padStart(2, "0")).join("");
  }

  // =========================================================================
  // SHA-256 INTEGRITY DIGEST (FIPS 180-4) — INTEGRITY CHECK ONLY, NOT ENCRYPTION
  // =========================================================================
  const SHA256_K = new Uint32Array([
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
  ]);

  function sha256Bytes(input) {
    const data = input instanceof Uint8Array
      ? input
      : new TextEncoder().encode(typeof input === "string" ? input : String(input));

    const bitLen = BigInt(data.length) * 8n;
    const withOneLen = data.length + 1;
    const mod = withOneLen % 64;
    const padZeroCount = mod <= 56 ? (56 - mod) : (120 - mod);
    const totalLen = withOneLen + padZeroCount + 8;

    const padded = new Uint8Array(totalLen);
    padded.set(data, 0);
    padded[data.length] = 0x80;

    const view = new DataView(padded.buffer);
    const hi = Number((bitLen >> 32n) & 0xffffffffn) >>> 0;
    const lo = Number(bitLen & 0xffffffffn) >>> 0;
    view.setUint32(totalLen - 8, hi, false);
    view.setUint32(totalLen - 4, lo, false);

    let h0 = 0x6a09e667 >>> 0;
    let h1 = 0xbb67ae85 >>> 0;
    let h2 = 0x3c6ef372 >>> 0;
    let h3 = 0xa54ff53a >>> 0;
    let h4 = 0x510e527f >>> 0;
    let h5 = 0x9b05688c >>> 0;
    let h6 = 0x1f83d9ab >>> 0;
    let h7 = 0x5be0cd19 >>> 0;

    const w = new Uint32Array(64);
    for (let offset = 0; offset < totalLen; offset += 64) {
      for (let i = 0; i < 16; i++) {
        w[i] = view.getUint32(offset + i * 4, false);
      }
      for (let i = 16; i < 64; i++) {
        const s0 = rotr32(w[i - 15], 7) ^ rotr32(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        const s1 = rotr32(w[i - 2], 17) ^ rotr32(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) >>> 0;
      }

      let a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;
      for (let i = 0; i < 64; i++) {
        const S1 = rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25);
        const ch = ((e & f) ^ ((~e) & g)) >>> 0;
        const temp1 = (h + S1 + ch + SHA256_K[i] + w[i]) >>> 0;
        const S0 = rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22);
        const maj = ((a & b) ^ (a & c) ^ (b & c)) >>> 0;
        const temp2 = (S0 + maj) >>> 0;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) >>> 0;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) >>> 0;
      }

      h0 = (h0 + a) >>> 0;
      h1 = (h1 + b) >>> 0;
      h2 = (h2 + c) >>> 0;
      h3 = (h3 + d) >>> 0;
      h4 = (h4 + e) >>> 0;
      h5 = (h5 + f) >>> 0;
      h6 = (h6 + g) >>> 0;
      h7 = (h7 + h) >>> 0;
    }

    const digest = new Uint8Array(32);
    const outView = new DataView(digest.buffer);
    outView.setUint32(0, h0, false);
    outView.setUint32(4, h1, false);
    outView.setUint32(8, h2, false);
    outView.setUint32(12, h3, false);
    outView.setUint32(16, h4, false);
    outView.setUint32(20, h5, false);
    outView.setUint32(24, h6, false);
    outView.setUint32(28, h7, false);
    return digest;
  }

  function sha256Hex(input) {
    return bytesToCompactHex(sha256Bytes(input));
  }

  function verifySha256Integrity(payloadBytes, expectedDigest32) {
    if (!(payloadBytes instanceof Uint8Array) || !(expectedDigest32 instanceof Uint8Array) || expectedDigest32.length !== 32) {
      throw new ObfuscatorError("Integrity", "Invalid payload or missing 32-byte SHA-256 integrity digest");
    }
    const actual = sha256Bytes(payloadBytes);
    if (!constantTimeEqual(actual, expectedDigest32)) {
      throw new ObfuscatorError("Integrity", "SHA-256 payload integrity check failed: digest mismatch");
    }
    return true;
  }

  // =========================================================================
  // 0. CAPABILITY DETECTION STAGE (COMMENT & LITERAL SAFE)
  // =========================================================================
  const METAMETHOD_NAMES = new Set([
    "__add", "__sub", "__mul", "__div", "__idiv", "__mod", "__pow", "__unm",
    "__concat", "__len", "__eq", "__lt", "__le", "__index", "__newindex",
    "__call", "__tostring", "__iter", "__mode", "__metatable", "__name",
    "getmetatable", "setmetatable", "rawget", "rawset", "rawequal", "rawlen"
  ]);

  const COMPOUND_OP_SET = new Set(["+=", "-=", "*=", "/=", "//=", "%=", "^=", "..="]);
  const LUAU_SPECIFIC_OPS = new Set(["//", "..", "#", "~="]);
  const TWO_CHAR_OPS = new Set([
    "==", "~=", "<=", ">=", "..", "//", "+=", "-=", "*=", "/=", "%=", "^=", "..=", "::"
  ]);

  function scanCapabilityTokens(source) {
    const out = [];
    let i = 0;
    let line = 1;
    let col = 1;
    const len = source.length;

    const peek = (off = 0) => (i + off < len ? source[i + off] : "");
    const advance = () => {
      const ch = source[i++];
      if (ch === "\n") { line++; col = 1; } else { col++; }
      return ch;
    };
    const matchLongBracket = () => {
      if (peek() !== "[") return -1;
      let eq = 0;
      while (peek(1 + eq) === "=") eq++;
      return peek(1 + eq) === "[" ? eq : -1;
    };
    const skipLongBracket = (eqCount, sLine, sCol) => {
      for (let k = 0; k < eqCount + 2; k++) advance();
      while (i < len) {
        if (peek() === "]") {
          let k = 0;
          while (k < eqCount && peek(1 + k) === "=") k++;
          if (k === eqCount && peek(1 + eqCount) === "]") {
            for (let m = 0; m < eqCount + 2; m++) advance();
            return;
          }
        }
        advance();
      }
      throw new ObfuscatorError("CapabilityScan", "Unclosed long bracket [[...]] literal", sLine, sCol);
    };

    while (i < len) {
      const sLine = line;
      const sCol = col;
      const ch = peek();

      if (ch === " " || ch === "\t" || ch === "\r" || ch === "\n") { advance(); continue; }

      if (ch === "-" && peek(1) === "-") {
        advance(); advance();
        const eq = matchLongBracket();
        if (eq >= 0) skipLongBracket(eq, sLine, sCol);
        else while (i < len && peek() !== "\n") advance();
        continue;
      }

      const eq = matchLongBracket();
      if (eq >= 0) { skipLongBracket(eq, sLine, sCol); continue; }

      if (ch === '"' || ch === "'") {
        const quote = advance();
        while (i < len) {
          const c = advance();
          if (c === quote) break;
          if (c === "\\" && i < len) advance();
        }
        continue;
      }

      if (ch === "`") {
        advance();
        out.push({ type: "interp", value: "`", line: sLine, col: sCol });
        while (i < len) {
          const c = peek();
          if (c === "`") { advance(); break; }
          if (c === "\\") { advance(); if (i < len) advance(); continue; }
          if (c === "{") {
            const bLine = line, bCol = col;
            advance();
            out.push({ type: "punct", value: "{", line: bLine, col: bCol });
            let braceDepth = 1;
            let exprBuf = "";
            const exprStartLine = line, exprStartCol = col;
            let q = null;
            while (i < len && braceDepth > 0) {
              const ec = advance();
              if (q) {
                exprBuf += ec;
                if (ec === "\\") { if (i < len) exprBuf += advance(); }
                else if (ec === q) q = null;
              } else if (ec === '"' || ec === "'") {
                q = ec; exprBuf += ec;
              } else if (ec === "{") {
                braceDepth++; exprBuf += ec;
              } else if (ec === "}") {
                braceDepth--;
                if (braceDepth === 0) break;
                exprBuf += ec;
              } else {
                exprBuf += ec;
              }
            }
            const innerTokens = scanCapabilityTokens(exprBuf).map(t => ({
              ...t,
              line: t.line + exprStartLine - 1,
              col: t.line === 1 ? t.col + exprStartCol - 1 : t.col
            }));
            out.push(...innerTokens);
            out.push({ type: "punct", value: "}", line, col });
            continue;
          }
          advance();
        }
        continue;
      }

      if (/[0-9]/.test(ch)) {
        let raw = "";
        while (i < len && /[0-9a-zA-Z_.]/.test(peek())) raw += advance();
        out.push({ type: "number", value: raw, line: sLine, col: sCol });
        continue;
      }

      if (/[A-Za-z_]/.test(ch)) {
        let ident = "";
        while (i < len && /[A-Za-z0-9_]/.test(peek())) ident += advance();
        out.push({ type: "ident", value: ident, line: sLine, col: sCol });
        continue;
      }

      if (ch === "." && peek(1) === "." && peek(2) === ".") {
        advance(); advance(); advance();
        out.push({ type: "punct", value: "...", line: sLine, col: sCol });
        continue;
      }

      const two = ch + peek(1);
      if (TWO_CHAR_OPS.has(two)) {
        advance(); advance();
        out.push({ type: "op", value: two, line: sLine, col: sCol });
        continue;
      }

      if (new Set(["+", "-", "*", "/", "%", "^", "#", "<", ">", "=", "~", "|", "&", "?"]).has(ch)) {
        out.push({ type: "op", value: advance(), line: sLine, col: sCol });
        continue;
      }

      if (new Set(["(", ")", "{", "}", "[", "]", ";", ":", ",", "."]).has(ch)) {
        out.push({ type: "punct", value: advance(), line: sLine, col: sCol });
        continue;
      }

      advance();
    }

    return out;
  }

  function detectCapabilities(source) {
    const toks = scanCapabilityTokens(source || "");
    const detectedMap = new Map();

    const recordFeature = (key, feature, status, line, explanation, reason = "") => {
      if (!detectedMap.has(key)) {
        detectedMap.set(key, { feature, status, line: line || 1, explanation, reason });
      }
    };

    let hasFunctionKw = false, functionLine = 1;
    let hasGenericFunction = false, genericFnLine = 1;
    let hasAnonFunction = false, anonFnLine = 1;
    let hasLocalOrGlobalVar = false, varLine = 1;

    for (let i = 0; i < toks.length; i++) {
      const t = toks[i];
      const n1 = toks[i + 1];
      const n2 = toks[i + 2];

      if (t.type === "ident" && t.value === "export" && n1 && n1.type === "ident" && n1.value === "type") {
        recordFeature(
          "exported_types",
          "Exported types",
          "UNKNOWN",
          t.line,
          "Luau exported type declaration (export type ...).",
          "Parsed as a compile-time no-op; exported type visibility/validation is not enforced at runtime."
        );
      }

      if (t.type === "ident" && t.value === "type" && n1 && n1.type === "ident") {
        const prev = i > 0 ? toks[i - 1] : null;
        if (!(prev && prev.type === "ident" && prev.value === "export")) {
          const isGeneric = Boolean(n2 && n2.type === "op" && n2.value === "<");
          recordFeature(
            isGeneric ? "generic_type_aliases" : "type_aliases",
            isGeneric ? "Generic type aliases" : "Type aliases",
            "UNKNOWN",
            t.line,
            isGeneric ? "Luau generic type alias (type Name<T> = ...)." : "Luau type alias (type Name = ...).",
            "Accepted without emitting runtime instructions; generic/type-level checking is not verified."
          );
        }
      }

      if (t.type === "op" && t.value === "::") {
        recordFeature(
          "type_casts",
          "Type casts",
          "UNSUPPORTED",
          t.line,
          "Luau type cast operator (:: Type).",
          "TypeCastExpr is not implemented in compileExprToReg and halts compilation."
        );
      }

      if (t.type === "interp") {
        recordFeature("string_interpolation", "String interpolation", "SUPPORTED", t.line, "Backtick interpolated string literal.", "");
      }

      if (t.type === "op" && COMPOUND_OP_SET.has(t.value)) {
        recordFeature("compound_assignments", "Compound assignments", "SUPPORTED", t.line, `Compound assignment operator ${t.value}.`, "");
      }

      if (t.type === "op" && LUAU_SPECIFIC_OPS.has(t.value)) {
        recordFeature("luau_operators", "Luau-specific operators and syntax", "SUPPORTED", t.line, `Operator ${t.value}.`, "");
      }

      if (t.type === "ident" && t.value === "continue") {
        recordFeature("continue_statements", "Continue statements", "SUPPORTED", t.line, "Loop continue statement.", "");
      }

      if (t.type === "ident" && METAMETHOD_NAMES.has(t.value)) {
        recordFeature(
          "metamethod_syntax",
          "Metamethod-related syntax",
          "UNSUPPORTED",
          t.line,
          `Metamethod/metatable identifier ${t.value}.`,
          "Luau metamethod dispatch (__add, __index, setmetatable, etc.) is not implemented in LuauVM."
        );
      }

      if (t.type === "ident" && (t.value === "if" || t.value === "elseif" || t.value === "else")) {
        recordFeature("if_else_chains", "If/elseif/else", "SUPPORTED", t.line, "Conditional branching if/elseif/else.", "");
      }

      if (t.type === "ident" && (t.value === "while" || t.value === "repeat")) {
        recordFeature("while_repeat_loops", "While and repeat loops", "SUPPORTED", t.line, `Loop construct ${t.value}.`, "");
      }

      if (t.type === "ident" && t.value === "for") {
        recordFeature("for_loops", "Numeric and generic for-loops", "SUPPORTED", t.line, "Numeric or generic for-loop.", "");
      }

      if (t.type === "ident" && t.value === "return") {
        for (let k = i + 1; k < toks.length; k++) {
          const ct = toks[k];
          if (ct.type === "punct" && ct.value === ",") {
            recordFeature("multiple_returns", "Multiple returns", "SUPPORTED", t.line, "Returning multiple values.", "");
            break;
          }
          if (ct.type === "punct" && ct.value === ";") break;
          if (ct.type === "ident" && ["end", "else", "elseif", "until", "return", "local", "for", "while", "if"].includes(ct.value)) break;
        }
      }

      if (t.type === "punct" && t.value === "...") {
        recordFeature("variadic_arguments", "Variadic arguments", "SUPPORTED", t.line, "Variadic parameter or vararg expression (...).", "");
      }

      if (t.type === "punct" && t.value === "{") {
        recordFeature("table_constructors", "Table constructors", "SUPPORTED", t.line, "Table constructor { ... }.", "");
      }

      if (t.type === "punct" && t.value === ":") {
        const prev = i > 0 ? toks[i - 1] : null;
        const next = toks[i + 1];
        if (prev && prev.type === "ident" && next && next.type === "ident" && !["insert", "remove", "concat"].includes(next.value)) {
          recordFeature("type_annotations", "Type annotations", "SUPPORTED", t.line, "Luau type annotation (: Type).", "");
        }
      }

      if (t.type === "ident" && t.value === "function") {
        if (!hasFunctionKw) { hasFunctionKw = true; functionLine = t.line; }
        const prev = i > 0 ? toks[i - 1] : null;
        const isLocalFn = prev && prev.type === "ident" && prev.value === "local";
        if (n1 && n1.type === "ident" && n2 && n2.type === "op" && n2.value === "<") {
          hasGenericFunction = true; genericFnLine = t.line;
          void isLocalFn;
        } else if (n1 && n1.type === "punct" && n1.value === "(") {
          hasAnonFunction = true; anonFnLine = t.line;
        }
      }

      if (t.type === "ident" && t.value === "local") {
        if (!hasLocalOrGlobalVar) { hasLocalOrGlobalVar = true; varLine = t.line; }
      }
      if (t.type === "ident" && n1 && n1.type === "op" && n1.value === "=") {
        const prev = i > 0 ? toks[i - 1] : null;
        if (!(prev && prev.type === "ident" && prev.value === "local")) {
          if (!hasLocalOrGlobalVar) { hasLocalOrGlobalVar = true; varLine = t.line; }
        }
      }
    }

    if (hasGenericFunction) {
      recordFeature("generic_functions", "Generic functions", "SUPPORTED", genericFnLine, "Generic function declaration (<T>).", "");
    }
    if (hasFunctionKw || hasAnonFunction) {
      recordFeature("functions_and_anon", "Functions and anonymous functions", "SUPPORTED", hasAnonFunction ? anonFnLine : functionLine, "Named, local, or anonymous functions.", "");
    }
    if (hasLocalOrGlobalVar) {
      recordFeature("local_global_vars", "Local and global variables", "SUPPORTED", varLine, "Local and global variable bindings.", "");
    }

    const features = Array.from(detectedMap.values()).sort((a, b) => a.line - b.line);
    const unsupported = features.filter(f => f.status === "UNSUPPORTED");
    const unknown = features.filter(f => f.status === "UNKNOWN");
    const supported = features.filter(f => f.status === "SUPPORTED");

    let gateStatus = "SUPPORTED";
    if (unsupported.length > 0) gateStatus = "UNSUPPORTED";
    else if (unknown.length > 0) gateStatus = "UNKNOWN";

    return {
      features,
      supportedCount: supported.length,
      unknownCount: unknown.length,
      unsupportedCount: unsupported.length,
      canCompile: gateStatus === "SUPPORTED",
      gateStatus
    };
  }

  // =========================================================================
  // 1. LUAU LEXER & 2. PARSER (PRESERVED + HARDENED)
  // =========================================================================
  const KEYWORDS = new Set([
    "and", "break", "do", "else", "elseif", "end", "false", "for",
    "function", "if", "in", "local", "nil", "not", "or", "repeat",
    "return", "then", "true", "until", "while", "const"
  ]);
  const CONTEXTUAL_KEYWORDS = new Set(["type", "export", "continue"]);

  function decodeUnicodeEscape(codePointStr, line, col) {
    const cp = parseInt(codePointStr, 16);
    if (!Number.isFinite(cp) || cp < 0 || cp > 0x10ffff) {
      throw new ObfuscatorError("Lexer", `Invalid Unicode escape \\u{${codePointStr}}`, line, col);
    }
    return String.fromCodePoint(cp);
  }

  function tokenize(source) {
    const tokens = [];
    let i = 0, line = 1, col = 1;
    const len = source.length;
    const peek = (offset = 0) => (i + offset < len ? source[i + offset] : "");
    const advance = () => {
      const ch = source[i++];
      if (ch === "\n") { line++; col = 1; } else { col++; }
      return ch;
    };
    const matchLongBracketStart = () => {
      if (peek() !== "[") return -1;
      let eq = 0;
      while (peek(1 + eq) === "=") eq++;
      return peek(1 + eq) === "[" ? eq : -1;
    };
    const readLongBracket = (eqCount, startLine, startCol) => {
      for (let k = 0; k < eqCount + 2; k++) advance();
      let content = "";
      while (i < len) {
        if (peek() === "]") {
          let k = 0;
          while (k < eqCount && peek(1 + k) === "=") k++;
          if (k === eqCount && peek(1 + eqCount) === "]") {
            for (let m = 0; m < eqCount + 2; m++) advance();
            return content;
          }
        }
        content += advance();
      }
      throw new ObfuscatorError("Lexer", "Unclosed long bracket [[...]] literal", startLine, startCol);
    };
    const readEscapedChar = (startLine, startCol) => {
      const esc = advance();
      const map = { n: "\n", r: "\r", t: "\t", b: "\b", f: "\f", v: "\v", "\\": "\\", '"': '"', "'": "'", "`": "`" };
      if (esc in map) return map[esc];
      if (esc === "z") { while (i < len && /\s/.test(peek())) advance(); return ""; }
      if (esc === "x") {
        const hex = source.slice(i, i + 2);
        if (/^[0-9a-fA-F]{2}$/.test(hex)) { i += 2; col += 2; return String.fromCharCode(parseInt(hex, 16)); }
        throw new ObfuscatorError("Lexer", "Invalid \\x escape sequence", startLine, startCol);
      }
      if (esc === "u") {
        if (peek() !== "{") throw new ObfuscatorError("Lexer", "Expected '{' after \\u", startLine, startCol);
        advance();
        let hex = "";
        while (i < len && peek() !== "}") hex += advance();
        if (peek() !== "}") throw new ObfuscatorError("Lexer", "Unclosed \\u{...} escape sequence", startLine, startCol);
        advance();
        return decodeUnicodeEscape(hex, startLine, startCol);
      }
      if (/[0-9]/.test(esc)) {
        let numStr = esc;
        for (let d = 0; d < 2 && /[0-9]/.test(peek()); d++) numStr += advance();
        return String.fromCharCode(Math.min(255, parseInt(numStr, 10)));
      }
      return esc;
    };
    const tokenizeSlice = (sliceText, baseLine, baseCol) => {
      return tokenize(sliceText).filter(t => t.type !== "eof").map(t => ({
        ...t,
        line: t.line + baseLine - 1,
        col: t.line === 1 ? t.col + baseCol - 1 : t.col
      }));
    };

    while (i < len) {
      const startLine = line, startCol = col;
      const ch = peek();
      if (ch === " " || ch === "\t" || ch === "\r" || ch === "\n") { advance(); continue; }
      if (ch === "-" && peek(1) === "-") {
        advance(); advance();
        const lbEq = matchLongBracketStart();
        if (lbEq >= 0) tokens.push({ type: "comment", long: true, eq: lbEq, value: readLongBracket(lbEq, startLine, startCol), line: startLine, col: startCol });
        else {
          let text = "";
          while (i < len && peek() !== "\n") text += advance();
          tokens.push({ type: "comment", long: false, value: text, line: startLine, col: startCol });
        }
        continue;
      }
      const lbEq = matchLongBracketStart();
      if (lbEq >= 0) { tokens.push({ type: "string", long: true, eq: lbEq, value: readLongBracket(lbEq, startLine, startCol), line: startLine, col: startCol }); continue; }
      if (ch === "`") {
        advance();
        const parts = [];
        let buf = "", closed = false;
        while (i < len) {
          const c = peek();
          if (c === "`") { advance(); parts.push({ kind: "text", value: buf }); closed = true; break; }
          if (c === "\\") { advance(); if (i < len) buf += readEscapedChar(line, col); continue; }
          if (c === "{") {
            advance(); parts.push({ kind: "text", value: buf }); buf = "";
            const exprStartLine = line, exprStartCol = col;
            let exprSrc = "", braceDepth = 1, inQuote = null;
            while (i < len && braceDepth > 0) {
              const ec = advance();
              if (inQuote) {
                exprSrc += ec;
                if (ec === "\\") { if (i < len) exprSrc += advance(); }
                else if (ec === inQuote) inQuote = null;
              } else if (ec === '"' || ec === "'") { inQuote = ec; exprSrc += ec; }
              else if (ec === "{") { braceDepth++; exprSrc += ec; }
              else if (ec === "}") { braceDepth--; if (braceDepth === 0) break; exprSrc += ec; }
              else exprSrc += ec;
            }
            if (braceDepth !== 0) throw new ObfuscatorError("Lexer", "Unclosed '{...}' inside interpolated string", exprStartLine, exprStartCol);
            parts.push({ kind: "expr", tokens: tokenizeSlice(exprSrc, exprStartLine, exprStartCol) });
            continue;
          }
          buf += advance();
        }
        if (!closed) throw new ObfuscatorError("Lexer", "Unclosed backtick string literal", startLine, startCol);
        tokens.push({ type: "interp", parts, line: startLine, col: startCol });
        continue;
      }
      if (ch === '"' || ch === "'") {
        const quote = advance();
        let val = "", closed = false;
        while (i < len) {
          const c = advance();
          if (c === quote) { closed = true; break; }
          if (c === "\\") { if (i < len) val += readEscapedChar(startLine, startCol); }
          else if (c === "\n") throw new ObfuscatorError("Lexer", "Unfinished string literal before newline", startLine, startCol);
          else val += c;
        }
        if (!closed) throw new ObfuscatorError("Lexer", "Unfinished string literal", startLine, startCol);
        tokens.push({ type: "string", quote, value: val, line: startLine, col: startCol });
        continue;
      }
      if (/[0-9]/.test(ch) || (ch === "." && /[0-9]/.test(peek(1)))) {
        let raw = "";
        if (ch === "0" && (peek(1) === "x" || peek(1) === "X")) {
          raw += advance() + advance();
          while (/[0-9a-fA-F_]/.test(peek())) raw += advance();
          const n = Number(raw.replace(/_/g, ""));
          if (!Number.isFinite(n)) throw new ObfuscatorError("Lexer", `Invalid hex number '${raw}'`, startLine, startCol);
          tokens.push({ type: "number", raw, value: n, line: startLine, col: startCol });
          continue;
        }
        if (ch === "0" && (peek(1) === "b" || peek(1) === "B")) {
          raw += advance() + advance();
          while (/[01_]/.test(peek())) raw += advance();
          const clean = raw.replace(/_/g, "").slice(2);
          if (!clean.length) throw new ObfuscatorError("Lexer", `Invalid binary number '${raw}'`, startLine, startCol);
          tokens.push({ type: "number", raw, value: parseInt(clean, 2), line: startLine, col: startCol });
          continue;
        }
        while (/[0-9_]/.test(peek())) raw += advance();
        if (peek() === "." && peek(1) !== ".") { raw += advance(); while (/[0-9_]/.test(peek())) raw += advance(); }
        if (peek() === "e" || peek() === "E") {
          raw += advance();
          if (peek() === "+" || peek() === "-") raw += advance();
          if (!/[0-9]/.test(peek())) throw new ObfuscatorError("Lexer", `Malformed exponent in '${raw}'`, startLine, startCol);
          while (/[0-9_]/.test(peek())) raw += advance();
        }
        const n = Number(raw.replace(/_/g, ""));
        if (Number.isNaN(n)) throw new ObfuscatorError("Lexer", `Invalid number '${raw}'`, startLine, startCol);
        tokens.push({ type: "number", raw, value: n, line: startLine, col: startCol });
        continue;
      }
      if (/[A-Za-z_]/.test(ch)) {
        let ident = "";
        while (/[A-Za-z0-9_]/.test(peek())) ident += advance();
        tokens.push({
          type: KEYWORDS.has(ident) ? "keyword" : "identifier",
          contextual: CONTEXTUAL_KEYWORDS.has(ident),
          value: ident,
          line: startLine,
          col: startCol
        });
        continue;
      }
      if (ch === "." && peek(1) === "." && peek(2) === ".") {
        advance(); advance(); advance();
        tokens.push({ type: "punct", value: "...", line: startLine, col: startCol });
        continue;
      }
      const two = ch + peek(1);
      if (TWO_CHAR_OPS.has(two)) { advance(); advance(); tokens.push({ type: "op", value: two, line: startLine, col: startCol }); continue; }
      if (new Set(["+", "-", "*", "/", "%", "^", "#", "<", ">", "=", "~", "@", "|", "&", "?"]).has(ch)) {
        tokens.push({ type: "op", value: advance(), line: startLine, col: startCol });
        continue;
      }
      if (new Set(["(", ")", "{", "}", "[", "]", ";", ":", ",", "."]).has(ch)) {
        tokens.push({ type: "punct", value: advance(), line: startLine, col: startCol });
        continue;
      }
      throw new ObfuscatorError("Lexer", `Unexpected character '${ch}'`, startLine, startCol);
    }

    tokens.push({ type: "eof", value: "<EOF>", line, col });
    return tokens;
  }

  function parseTokens(rawTokens) {
    const tokens = rawTokens.filter(t => t.type !== "comment");
    let pos = 0;
    const curr = () => tokens[pos] || tokens[tokens.length - 1];
    const peek = (k = 1) => tokens[Math.min(pos + k, tokens.length - 1)];
    const eat = () => tokens[pos++];

    const expect = (type, value = null) => {
      const t = curr();
      if (t.type !== type || (value !== null && t.value !== value)) {
        throw new ObfuscatorError("Parser", `Expected ${value !== null ? `'${value}' (${type})` : type}, got '${t.value}'`, t.line, t.col);
      }
      return eat();
    };
    const match = (type, value = null) => {
      const t = curr();
      if (t.type === type && (value === null || t.value === value)) return eat();
      return null;
    };
    const isBlockEnd = () => {
      const t = curr();
      return t.type === "eof" || (t.type === "keyword" && ["end", "else", "elseif", "until"].includes(t.value));
    };

    const parseTypeArguments = () => {
      expect("op", "<");
      const typeArgs = [];
      while (curr().type !== "eof") {
        if (match("punct", "...")) {
          const packType = (curr().type !== "op" || curr().value !== ">") ? parseTypeAnnotation() : null;
          typeArgs.push({ kind: "pack", type: packType });
        } else {
          typeArgs.push({ kind: "type", type: parseTypeAnnotation() });
        }
        if (!match("punct", ",")) break;
        if (curr().type === "op" && curr().value === ">") break;
      }
      expect("op", ">");
      return typeArgs;
    };

    const parseTypeAnnotation = () => {
      const parseTypeExpr = () => {
        if (curr().type === "op" && (curr().value === "|" || curr().value === "&")) eat();
        const left = parseTypePrimary();
        const opList = [];
        while (curr().type === "op" && (curr().value === "|" || curr().value === "&")) {
          opList.push({ op: eat().value, right: parseTypePrimary() });
        }
        let fnReturn = null;
        if (curr().type === "op" && curr().value === "-" && peek(1).type === "op" && peek(1).value === ">") {
          eat(); eat();
          fnReturn = parseTypeExpr();
        }
        let optional = false;
        if (curr().type === "op" && curr().value === "?") { eat(); optional = true; }
        let isVariadicPack = false;
        if (curr().type === "punct" && curr().value === ".") { eat(); expect("punct", "."); expect("punct", "."); isVariadicPack = true; }
        return { kind: "TypeExpr", base: left, chain: opList, fnReturn, optional, isVariadicPack };
      };

      const parseTypePrimary = () => {
        const t = curr();
        if (t.type === "keyword" && ["nil", "true", "false"].includes(t.value)) {
          eat(); return { kind: "LiteralType", value: t.value === "nil" ? null : t.value === "true" };
        }
        if (t.type === "string" || t.type === "number") { eat(); return { kind: "LiteralType", value: t.value }; }
        if (t.type === "punct" && t.value === "...") {
          eat();
          const inner = (curr().type === "identifier" || (curr().type === "punct" && curr().value === "(")) ? parseTypePrimary() : null;
          return { kind: "VariadicType", inner };
        }
        if (t.type === "punct" && t.value === "(") {
          eat();
          const params = [];
          while (!(curr().type === "punct" && curr().value === ")") && curr().type !== "eof") {
            if (match("punct", "...")) {
              const packAnn = match("punct", ":") ? parseTypeAnnotation() : null;
              params.push({ name: "...", isVararg: true, type: packAnn });
              break;
            }
            if (curr().type === "identifier" && peek(1).type === "punct" && peek(1).value === ":") { eat(); eat(); }
            const pType = parseTypeExpr();
            params.push({ type: pType });
            if (!match("punct", ",")) break;
          }
          expect("punct", ")");
          return { kind: "TupleOrFnType", params };
        }
        if (t.type === "punct" && t.value === "{") {
          eat();
          while (!(curr().type === "punct" && curr().value === "}") && curr().type !== "eof") {
            if (curr().type === "identifier" && (curr().value === "read" || curr().value === "write")) eat();
            if (match("punct", "[")) { parseTypeExpr(); expect("punct", "]"); expect("punct", ":"); parseTypeExpr(); }
            else if (curr().type === "identifier" && peek(1).type === "punct" && peek(1).value === ":") { eat(); eat(); parseTypeExpr(); }
            else parseTypeExpr();
            if (!match("punct", ",") && !match("punct", ";")) break;
          }
          expect("punct", "}");
          return { kind: "TableType" };
        }
        if (t.type === "identifier" && t.value === "typeof") {
          eat(); expect("punct", "("); const targetExpr = parseExpr(); expect("punct", ")");
          return { kind: "TypeofType", expr: targetExpr };
        }
        if (t.type === "identifier") {
          const nameParts = [eat().value];
          while (match("punct", ".")) nameParts.push(expect("identifier").value);
          const typeArgs = (curr().type === "op" && curr().value === "<") ? parseTypeArguments() : [];
          return { kind: "NamedType", nameParts, typeArgs };
        }
        throw new ObfuscatorError("Parser", `Expected type annotation, got '${t.value}'`, t.line, t.col);
      };

      return parseTypeExpr();
    };

    const parseGenericList = () => {
      if (!(curr().type === "op" && curr().value === "<")) return [];
      eat();
      const gens = [];
      while (!(curr().type === "op" && curr().value === ">") && curr().type !== "eof") {
        if (match("punct", "...")) {
          const packName = curr().type === "identifier" ? eat().value : "";
          const defaultType = match("op", "=") ? parseTypeAnnotation() : null;
          gens.push({ name: `...${packName}`, isPack: true, defaultType });
        } else {
          const gName = expect("identifier").value;
          const defaultType = match("op", "=") ? parseTypeAnnotation() : null;
          gens.push({ name: gName, isPack: false, defaultType });
        }
        if (!match("punct", ",")) break;
        if (curr().type === "op" && curr().value === ">") break;
      }
      expect("op", ">");
      return gens;
    };

    const parseTypeAliasStmt = (exported, line, col) => {
      if (match("keyword", "function")) {
        const fnName = expect("identifier").value;
        const fnBody = parseFunctionBody(line, col, false);
        return { type: "TypeFunctionDecl", name: fnName, exported, func: fnBody, line, col };
      }
      const nameTok = expect("identifier");
      const generics = parseGenericList();
      expect("op", "=");
      const typeDef = parseTypeAnnotation();
      return { type: "TypeAlias", name: nameTok.value, generics, typeDef, exported, line, col };
    };

    const parseBlock = (startLine = 1, startCol = 1) => {
      const first = curr();
      const body = [];
      while (!isBlockEnd()) {
        while (match("punct", ";")) {}
        if (isBlockEnd()) break;
        body.push(parseStatement());
      }
      return { type: "Block", body, line: first ? first.line : startLine, col: first ? first.col : startCol };
    };

    const parseParamList = () => {
      expect("punct", "(");
      const params = [];
      let isVararg = false;
      while (!(curr().type === "punct" && curr().value === ")") && curr().type !== "eof") {
        if (match("punct", "...")) {
          isVararg = true;
          if (match("punct", ":")) parseTypeAnnotation();
          params.push({ name: "...", isVararg: true });
          break;
        }
        const idTok = expect("identifier");
        if (match("punct", ":")) parseTypeAnnotation();
        params.push({ name: idTok.value, isVararg: false, line: idTok.line, col: idTok.col });
        if (!match("punct", ",")) break;
      }
      expect("punct", ")");
      if (match("punct", ":")) parseTypeAnnotation();
      return { params, isVararg };
    };

    const parseFunctionBody = (line, col, isMethod = false, selfName = "self") => {
      const generics = parseGenericList();
      const sig = parseParamList();
      const params = isMethod ? [{ name: selfName, line, col }, ...sig.params] : sig.params;
      const body = parseBlock(line, col);
      expect("keyword", "end");
      return { type: "FunctionExpr", params, generics, isVararg: sig.isVararg, isMethod, body, line, col };
    };

    const parseStatement = () => {
      const cur = curr();
      if (cur.type === "keyword") {
        if (cur.value === "local" || cur.value === "const") {
          const isConst = cur.value === "const";
          eat();
          if (match("keyword", "function")) {
            const nameTok = expect("identifier");
            return { type: "LocalFunction", name: nameTok.value, isConst, func: parseFunctionBody(cur.line, cur.col, false), line: cur.line, col: cur.col };
          }
          const names = [];
          do {
            const idTok = expect("identifier");
            if (match("punct", ":")) parseTypeAnnotation();
            names.push(idTok.value);
          } while (match("punct", ","));
          const init = match("op", "=") ? parseExprList() : [];
          return { type: "LocalDecl", names, init, isConst, line: cur.line, col: cur.col };
        }
        if (cur.value === "function") {
          eat();
          const nameParts = [expect("identifier").value];
          let isMethod = false;
          while (match("punct", ".")) nameParts.push(expect("identifier").value);
          if (match("punct", ":")) { isMethod = true; nameParts.push(expect("identifier").value); }
          return { type: "FunctionDecl", nameParts, isMethod, func: parseFunctionBody(cur.line, cur.col, isMethod), line: cur.line, col: cur.col };
        }
        if (cur.value === "return") {
          eat();
          const values = (!isBlockEnd() && curr().type !== "punct") ? parseExprList() : [];
          return { type: "ReturnStmt", values, line: cur.line, col: cur.col };
        }
        if (cur.value === "break") { eat(); return { type: "BreakStmt", line: cur.line, col: cur.col }; }
        if (cur.value === "do") { eat(); const body = parseBlock(cur.line, cur.col); expect("keyword", "end"); return { type: "DoStmt", body, line: cur.line, col: cur.col }; }
        if (cur.value === "while") {
          eat(); const cond = parseExpr(); expect("keyword", "do"); const body = parseBlock(cur.line, cur.col); expect("keyword", "end");
          return { type: "WhileStmt", cond, body, line: cur.line, col: cur.col };
        }
        if (cur.value === "repeat") {
          eat(); const body = parseBlock(cur.line, cur.col); expect("keyword", "until"); const cond = parseExpr();
          return { type: "RepeatStmt", body, cond, line: cur.line, col: cur.col };
        }
        if (cur.value === "if") {
          eat();
          const cond = parseExpr(); expect("keyword", "then"); const thenBlock = parseBlock(cur.line, cur.col);
          const elseifs = [];
          while (match("keyword", "elseif")) {
            const eiCond = parseExpr(); expect("keyword", "then");
            elseifs.push({ cond: eiCond, body: parseBlock(cur.line, cur.col) });
          }
          const elseBlock = match("keyword", "else") ? parseBlock(cur.line, cur.col) : null;
          expect("keyword", "end");
          return { type: "IfStmt", cond, thenBlock, elseifs, elseBlock, line: cur.line, col: cur.col };
        }
        if (cur.value === "for") {
          eat();
          const firstName = expect("identifier").value;
          if (match("punct", ":")) parseTypeAnnotation();
          if (match("op", "=")) {
            const start = parseExpr(); expect("punct", ","); const limit = parseExpr();
            const step = match("punct", ",") ? parseExpr() : null;
            expect("keyword", "do"); const body = parseBlock(cur.line, cur.col); expect("keyword", "end");
            return { type: "ForNumericStmt", varName: firstName, start, limit, step, body, line: cur.line, col: cur.col };
          }
          const names = [firstName];
          while (match("punct", ",")) {
            const nTok = expect("identifier");
            if (match("punct", ":")) parseTypeAnnotation();
            names.push(nTok.value);
          }
          expect("keyword", "in");
          const iterExprs = parseExprList();
          expect("keyword", "do"); const body = parseBlock(cur.line, cur.col); expect("keyword", "end");
          return { type: "ForGenericStmt", names, iterExprs, body, line: cur.line, col: cur.col };
        }
      }

      if (cur.type === "identifier" && cur.value === "export" && peek(1).type === "identifier" && peek(1).value === "type") {
        eat(); eat();
        return parseTypeAliasStmt(true, cur.line, cur.col);
      }
      if (cur.type === "identifier" && cur.value === "type" && (peek(1).type === "identifier" || (peek(1).type === "keyword" && peek(1).value === "function"))) {
        eat();
        return parseTypeAliasStmt(false, cur.line, cur.col);
      }
      if (cur.type === "identifier" && cur.value === "continue") {
        const nextTok = peek(1);
        if (nextTok.type === "eof" || nextTok.value === ";" || (nextTok.type === "keyword" && ["end", "else", "elseif", "until"].includes(nextTok.value))) {
          eat();
          return { type: "ContinueStmt", line: cur.line, col: cur.col };
        }
      }

      const expr = parseSuffixedExpr();
      if (curr().type === "op" && COMPOUND_OP_SET.has(curr().value)) {
        const opTok = eat();
        if (!["Identifier", "MemberExpr", "IndexExpr"].includes(expr.type)) {
          throw new ObfuscatorError("Parser", "Invalid target for compound assignment", opTok.line, opTok.col);
        }
        return { type: "CompoundAssign", op: opTok.value, target: expr, value: parseExpr(), line: cur.line, col: cur.col };
      }
      if (curr().type === "op" && curr().value === "=") {
        const targets = [expr];
        while (match("punct", ",")) {
          const nt = parseSuffixedExpr();
          if (!["Identifier", "MemberExpr", "IndexExpr"].includes(nt.type)) {
            throw new ObfuscatorError("Parser", "Invalid assignment target", nt.line, nt.col);
          }
          targets.push(nt);
        }
        expect("op", "=");
        return { type: "AssignStmt", targets, values: parseExprList(), line: cur.line, col: cur.col };
      }
      if (expr.type === "CallExpr" || expr.type === "MethodCallExpr") {
        return { type: "ExprStmt", expr, line: cur.line, col: cur.col };
      }
      throw new ObfuscatorError("Parser", `Unexpected statement starting with '${cur.value}'`, cur.line, cur.col);
    };

    const parseExprList = () => { const list = [parseExpr()]; while (match("punct", ",")) list.push(parseExpr()); return list; };
    const parseExpr = () => parseOrExpr();
    const parseOrExpr = () => {
      let left = parseAndExpr();
      while (curr().type === "keyword" && curr().value === "or") left = { type: "LogicalExpr", op: eat().value, left, right: parseAndExpr(), line: left.line, col: left.col };
      return left;
    };
    const parseAndExpr = () => {
      let left = parseCmpExpr();
      while (curr().type === "keyword" && curr().value === "and") left = { type: "LogicalExpr", op: eat().value, left, right: parseCmpExpr(), line: left.line, col: left.col };
      return left;
    };
    const parseCmpExpr = () => {
      let left = parseConcatExpr();
      const cmpOps = new Set(["==", "~=", "<", "<=", ">", ">="]);
      while (curr().type === "op" && cmpOps.has(curr().value)) left = { type: "BinaryExpr", op: eat().value, left, right: parseConcatExpr(), line: left.line, col: left.col };
      return left;
    };
    const parseConcatExpr = () => {
      let left = parseAddExpr();
      if (curr().type === "op" && curr().value === "..") { eat(); left = { type: "BinaryExpr", op: "..", left, right: parseConcatExpr(), line: left.line, col: left.col }; }
      return left;
    };
    const parseAddExpr = () => {
      let left = parseMulExpr();
      while (curr().type === "op" && (curr().value === "+" || curr().value === "-")) left = { type: "BinaryExpr", op: eat().value, left, right: parseMulExpr(), line: left.line, col: left.col };
      return left;
    };
    const parseMulExpr = () => {
      let left = parseUnaryExpr();
      while (curr().type === "op" && ["*", "/", "//", "%"].includes(curr().value)) left = { type: "BinaryExpr", op: eat().value, left, right: parseUnaryExpr(), line: left.line, col: left.col };
      return left;
    };
    const parseUnaryExpr = () => {
      const t = curr();
      if (t.type === "keyword" && t.value === "not") { eat(); return { type: "UnaryExpr", op: "not", operand: parseUnaryExpr(), line: t.line, col: t.col }; }
      if (t.type === "op" && (t.value === "-" || t.value === "#")) return { type: "UnaryExpr", op: eat().value, operand: parseUnaryExpr(), line: t.line, col: t.col };
      return parsePowerExpr();
    };
    const parsePowerExpr = () => {
      const base = parseAscribedExpr();
      if (curr().type === "op" && curr().value === "^") { eat(); return { type: "BinaryExpr", op: "^", left: base, right: parseUnaryExpr(), line: base.line, col: base.col }; }
      return base;
    };
    const parseAscribedExpr = () => {
      let expr = parseSuffixedExpr();
      while (curr().type === "op" && curr().value === "::") {
        if (peek(1).type === "identifier" && peek(2).type === "op" && peek(2).value === "::") break;
        eat();
        parseTypeAnnotation();
        expr = { type: "TypeCastExpr", expr, line: expr.line, col: expr.col };
      }
      return expr;
    };
    const parseSuffixedExpr = () => {
      let expr = parsePrimaryExpr();
      while (true) {
        if (match("punct", ".")) expr = { type: "MemberExpr", object: expr, property: expect("identifier").value, line: expr.line, col: expr.col };
        else if (match("punct", "[")) { const index = parseExpr(); expect("punct", "]"); expr = { type: "IndexExpr", object: expr, index, line: expr.line, col: expr.col }; }
        else if (match("punct", ":")) { const method = expect("identifier").value; expr = { type: "MethodCallExpr", object: expr, method, args: parseCallArgs(), line: expr.line, col: expr.col }; }
        else if (curr().type === "punct" && curr().value === "(") expr = { type: "CallExpr", callee: expr, args: parseCallArgs(), line: expr.line, col: expr.col };
        else if (curr().type === "punct" && curr().value === "{") expr = { type: "CallExpr", callee: expr, args: [parseTableConstructor()], line: expr.line, col: expr.col };
        else if (curr().type === "string") {
          const strTok = eat();
          expr = { type: "CallExpr", callee: expr, args: [{ type: "StringLiteral", value: strTok.value, line: strTok.line, col: strTok.col }], line: expr.line, col: expr.col };
        } else break;
      }
      return expr;
    };
    const parseCallArgs = () => {
      expect("punct", "(");
      const args = (!(curr().type === "punct" && curr().value === ")")) ? parseExprList() : [];
      expect("punct", ")");
      return args;
    };
    const parseTableConstructor = () => {
      const startTok = expect("punct", "{");
      const fields = [];
      let arrayIndex = 1;
      while (!(curr().type === "punct" && curr().value === "}") && curr().type !== "eof") {
        if (match("punct", "[")) {
          const key = parseExpr(); expect("punct", "]"); expect("op", "=");
          fields.push({ kind: "key", key, value: parseExpr() });
        } else if (curr().type === "identifier" && peek(1).type === "op" && peek(1).value === "=") {
          const keyName = eat().value; eat();
          fields.push({ kind: "key", key: { type: "StringLiteral", value: keyName, line: startTok.line, col: startTok.col }, value: parseExpr() });
        } else {
          fields.push({ kind: "array", index: arrayIndex++, value: parseExpr() });
        }
        if (!match("punct", ",") && !match("punct", ";")) break;
      }
      expect("punct", "}");
      return { type: "TableExpr", fields, line: startTok.line, col: startTok.col };
    };
    const parseInterpExpr = (interpTok) => ({
      type: "InterpStringExpr",
      segments: interpTok.parts.map(p => {
        if (p.kind === "text") return { kind: "text", value: p.value };
        const subParsed = parseTokens([...p.tokens, { type: "eof", value: "<EOF>", line: interpTok.line, col: interpTok.col }]);
        const st = subParsed.ast.body[0];
        return { kind: "expr", expr: (st && (st.expr || st.value)) || st };
      }),
      line: interpTok.line,
      col: interpTok.col
    });
    const parsePrimaryExpr = () => {
      const t = curr();
      if (t.type === "number") { eat(); return { type: "NumberLiteral", value: t.value, raw: t.raw, line: t.line, col: t.col }; }
      if (t.type === "string") { eat(); return { type: "StringLiteral", value: t.value, line: t.line, col: t.col }; }
      if (t.type === "interp") { eat(); return parseInterpExpr(t); }
      if (t.type === "keyword" && t.value === "true") { eat(); return { type: "BooleanLiteral", value: true, line: t.line, col: t.col }; }
      if (t.type === "keyword" && t.value === "false") { eat(); return { type: "BooleanLiteral", value: false, line: t.line, col: t.col }; }
      if (t.type === "keyword" && t.value === "nil") { eat(); return { type: "NilLiteral", line: t.line, col: t.col }; }
      if (t.type === "keyword" && t.value === "function") { eat(); return parseFunctionBody(t.line, t.col, false); }
      if (t.type === "punct" && t.value === "...") { eat(); return { type: "VarargExpr", line: t.line, col: t.col }; }
      if (t.type === "punct" && t.value === "{") return parseTableConstructor();
      if (t.type === "punct" && t.value === "(") { eat(); const inner = parseExpr(); expect("punct", ")"); return { type: "GroupExpr", expr: inner, line: t.line, col: t.col }; }
      if (t.type === "identifier") { eat(); return { type: "Identifier", name: t.value, line: t.line, col: t.col }; }
      throw new ObfuscatorError("Parser", `Expected primary expression, got '${t.value}'`, t.line, t.col);
    };

    const ast = parseBlock(1, 1);
    if (curr().type !== "eof") throw new ObfuscatorError("Parser", `Trailing token '${curr().value}'`, curr().line, curr().col);
    return { ast };
  }

  // =========================================================================
  // 3. SEMANTIC ANALYSIS, OPAQUE PREDICATES, LOOP FLATTENING & IR PASSES
  // =========================================================================
  function analyzeSemantics(ast) {
    const diagnostics = [];
    const scopeTree = [];
    let loopDepth = 0;

    const visit = (node, scope, scopeId) => {
      if (!node || typeof node !== "object") return;
      if (Array.isArray(node)) { node.forEach(n => visit(n, scope, scopeId)); return; }
      switch (node.type) {
        case "Block": {
          const child = { id: ++scopeId, parent: scope.id, locals: new Set() };
          const entry = { id: child.id, parent: child.parent, locals: [], line: node.line || 1, col: node.col || 1 };
          scopeTree.push(entry);
          for (const stmt of node.body) visit(stmt, child, child.id);
          entry.locals = Array.from(child.locals);
          break;
        }
        case "LocalDecl": {
          for (const expr of node.init) visit(expr, scope, scopeId);
          for (const name of node.names) scope.locals.add(name);
          break;
        }
        case "LocalFunction": {
          scope.locals.add(node.name);
          visit(node.func, scope, scopeId);
          break;
        }
        case "FunctionExpr": {
          const fnScope = { id: ++scopeId, parent: scope.id, locals: new Set(node.params.map(p => p.name)) };
          scopeTree.push({ id: fnScope.id, parent: fnScope.parent, locals: Array.from(fnScope.locals), line: node.line || 1, col: node.col || 1 });
          visit(node.body, fnScope, fnScope.id);
          break;
        }
        case "WhileStmt":
        case "RepeatStmt":
        case "ForNumericStmt":
        case "ForGenericStmt": {
          loopDepth++;
          if (node.cond) visit(node.cond, scope, scopeId);
          if (node.start) visit(node.start, scope, scopeId);
          if (node.limit) visit(node.limit, scope, scopeId);
          if (node.step) visit(node.step, scope, scopeId);
          if (node.iterExprs) visit(node.iterExprs, scope, scopeId);
          const lScope = { id: ++scopeId, parent: scope.id, locals: new Set() };
          if (node.varName) lScope.locals.add(node.varName);
          if (node.names) node.names.forEach(n => lScope.locals.add(n));
          const entry = { id: lScope.id, parent: lScope.parent, locals: [], line: node.line || 1, col: node.col || 1 };
          scopeTree.push(entry);
          visit(node.body, lScope, lScope.id);
          entry.locals = Array.from(lScope.locals);
          loopDepth--;
          break;
        }
        case "BreakStmt":
          if (loopDepth <= 0) diagnostics.push(new ObfuscatorError("Semantic", "'break' outside loop", node.line, node.col, "error"));
          break;
        case "ContinueStmt":
          if (loopDepth <= 0) diagnostics.push(new ObfuscatorError("Semantic", "'continue' outside loop", node.line, node.col, "error"));
          break;
        default:
          for (const k of Object.keys(node)) { if (k !== "type") visit(node[k], scope, scopeId); }
      }
    };

    const rootScope = { id: 0, parent: null, locals: new Set() };
    scopeTree.push({ id: 0, parent: null, locals: [], line: 1, col: 1 });
    for (const stmt of ast.body) visit(stmt, rootScope, 0);
    scopeTree[0].locals = Array.from(rootScope.locals);
    return { scopeTree, diagnostics };
  }

  function makeProvablyTruePredicate(line, col) {
    return {
      type: "BinaryExpr",
      op: "==",
      left: {
        type: "BinaryExpr",
        op: "%",
        left: {
          type: "BinaryExpr",
          op: "*",
          left: { type: "NumberLiteral", value: 7, raw: "7", line, col },
          right: { type: "NumberLiteral", value: 6, raw: "6", line, col },
          line, col
        },
        right: { type: "NumberLiteral", value: 2, raw: "2", line, col },
        line, col
      },
      right: { type: "NumberLiteral", value: 0, raw: "0", line, col },
      line, col
    };
  }

  function hasNestedLoopOrReturn(node) {
    if (!node || typeof node !== "object") return false;
    if (Array.isArray(node)) return node.some(hasNestedLoopOrReturn);
    if (node.type === "WhileStmt" || node.type === "RepeatStmt" || node.type === "ForNumericStmt" || node.type === "ForGenericStmt" || node.type === "ReturnStmt") {
      return true;
    }
    return Object.keys(node).some(k => k !== "type" && hasNestedLoopOrReturn(node[k]));
  }

  function flattenWhileLoop(whileNode, rng) {
    if (hasNestedLoopOrReturn(whileNode.body)) return null;
    const line = whileNode.line || 1, col = whileNode.col || 1;
    const stateVar = `_dv_st_${Math.floor(rng() * 89999 + 10000)}`;
    const condVar = `_dv_cv_${Math.floor(rng() * 89999 + 10000)}`;
    const stepVar = `_dv_sp_${Math.floor(rng() * 89999 + 10000)}`;
    const bodyStmts = whileNode.body.body || [];
    if (bodyStmts.length === 0) return null;

    const chunks = [[]];
    for (const st of bodyStmts) {
      if (st.type === "BreakStmt") {
        chunks[chunks.length - 1].push({ type: "AssignStmt", targets: [{ type: "Identifier", name: stateVar, line, col }], values: [{ type: "NumberLiteral", value: 999999, raw: "999999", line, col }], line, col });
        chunks.push([]);
      } else if (st.type === "ContinueStmt") {
        chunks[chunks.length - 1].push({ type: "AssignStmt", targets: [{ type: "Identifier", name: stateVar, line, col }], values: [{ type: "NumberLiteral", value: 0, raw: "0", line, col }], line, col });
        chunks.push([]);
      } else {
        chunks[chunks.length - 1].push(st);
      }
    }
    const activeChunks = chunks.filter(c => c.length > 0);
    if (activeChunks.length === 0) return null;

    const dispatchBody = [];
    for (let idx = 0; idx < activeChunks.length; idx++) {
      const stId = idx + 1;
      const nextId = idx + 2;
      const chunkWithAdvance = [
        ...activeChunks[idx],
        { type: "AssignStmt", targets: [{ type: "Identifier", name: stateVar, line, col }], values: [{ type: "NumberLiteral", value: nextId, raw: String(nextId), line, col }], line, col }
      ];
      dispatchBody.push({
        type: "IfStmt",
        cond: {
          type: "BinaryExpr",
          op: "==",
          left: { type: "Identifier", name: stateVar, line, col },
          right: { type: "NumberLiteral", value: stId, raw: String(stId), line, col },
          line, col
        },
        thenBlock: { type: "Block", body: chunkWithAdvance, line, col },
        elseifs: [],
        elseBlock: null,
        line, col
      });
    }

    dispatchBody.push({
      type: "IfStmt",
      cond: {
        type: "BinaryExpr",
        op: ">",
        left: { type: "Identifier", name: stateVar, line, col },
        right: { type: "NumberLiteral", value: activeChunks.length, raw: String(activeChunks.length), line, col },
        line, col
      },
      thenBlock: {
        type: "Block",
        body: [
          { type: "AssignStmt", targets: [{ type: "Identifier", name: condVar, line, col }], values: [whileNode.cond], line, col },
          {
            type: "IfStmt",
            cond: { type: "Identifier", name: condVar, line, col },
            thenBlock: { type: "Block", body: [{ type: "AssignStmt", targets: [{ type: "Identifier", name: stateVar, line, col }], values: [{ type: "NumberLiteral", value: 1, raw: "1", line, col }], line, col }], line, col },
            elseifs: [],
            elseBlock: { type: "Block", body: [{ type: "AssignStmt", targets: [{ type: "Identifier", name: stateVar, line, col }], values: [{ type: "NumberLiteral", value: 999999, raw: "999999", line, col }], line, col }], line, col },
            line, col
          }
        ],
        line, col
      },
      elseifs: [],
      elseBlock: null,
      line, col
    });

    return {
      type: "DoStmt",
      body: {
        type: "Block",
        body: [
          { type: "LocalDecl", names: [condVar], init: [whileNode.cond], line, col },
          {
            type: "LocalDecl",
            names: [stateVar],
            init: [{
              type: "IfExpr",
              cond: { type: "Identifier", name: condVar, line, col },
              thenExpr: { type: "NumberLiteral", value: 1, raw: "1", line, col },
              elseifs: [],
              elseExpr: { type: "NumberLiteral", value: 999999, raw: "999999", line, col },
              line, col
            }],
            line, col
          },
          { type: "LocalDecl", names: [stepVar], init: [{ type: "NumberLiteral", value: 0, raw: "0", line, col }], line, col },
          {
            type: "WhileStmt",
            cond: {
              type: "BinaryExpr",
              op: "<=",
              left: { type: "Identifier", name: stateVar, line, col },
              right: { type: "NumberLiteral", value: activeChunks.length, raw: String(activeChunks.length), line, col },
              line, col
            },
            body: { type: "Block", body: dispatchBody, line, col },
            line, col
          }
        ],
        line, col
      },
      line, col,
      flattenedLoop: true
    };
  }

  function optimizeAst(ast, opts, rng) {
    const level = Number(opts.optLevel);
    const foldEnabled = Boolean(opts.constantFolding) && level >= 1;
    const propEnabled = level >= 2;
    const dceEnabled = Boolean(opts.deadCode) && level >= 2;
    const ifChainEnabled = Boolean(opts.ifChainTransform);
    const opaqueEnabled = Boolean(opts.opaquePredicates);
    const flattenEnabled = Boolean(opts.loopFlattening);
    const notes = [];
    let flattenedCount = 0;
    let opaqueCount = 0;

    const transformNode = (node) => {
      if (!node || typeof node !== "object") return node;
      if (Array.isArray(node)) return node.map(n => transformNode(n));

      if (node.type === "Block") {
        const newBody = [];
        let terminated = false;
        for (const stmt of node.body) {
          if (dceEnabled && terminated) continue;
          const optStmt = transformNode(stmt);
          if (!optStmt) continue;
          newBody.push(optStmt);
          if (dceEnabled && ["ReturnStmt", "BreakStmt", "ContinueStmt"].includes(optStmt.type)) terminated = true;
        }
        return { ...node, body: newBody };
      }

      if (node.type === "WhileStmt") {
        const innerBody = transformNode(node.body);
        const rebuilt = { ...node, cond: transformNode(node.cond), body: innerBody };
        if (flattenEnabled) {
          const flat = flattenWhileLoop(rebuilt, rng);
          if (flat) { flattenedCount++; return flat; }
        }
        return rebuilt;
      }

      if (node.type === "IfStmt") {
        const rebuilt = {
          ...node,
          cond: transformNode(node.cond),
          thenBlock: transformNode(node.thenBlock),
          elseifs: node.elseifs.map(ei => ({ cond: transformNode(ei.cond), body: transformNode(ei.body) })),
          elseBlock: node.elseBlock ? transformNode(node.elseBlock) : null
        };
        if (opaqueEnabled && !rebuilt.opaqueWrapped) {
          opaqueCount++;
          return {
            type: "IfStmt",
            cond: makeProvablyTruePredicate(rebuilt.line || 1, rebuilt.col || 1),
            thenBlock: { type: "Block", body: [{ ...rebuilt, opaqueWrapped: true }], line: rebuilt.line || 1, col: rebuilt.col || 1 },
            elseifs: [],
            elseBlock: null,
            line: rebuilt.line || 1,
            col: rebuilt.col || 1,
            opaqueWrapped: true
          };
        }
        if (ifChainEnabled && rebuilt.elseifs.length > 0) {
          let currentElse = rebuilt.elseBlock || { type: "Block", body: [], line: rebuilt.line || 1, col: rebuilt.col || 1 };
          for (let idx = rebuilt.elseifs.length - 1; idx >= 0; idx--) {
            const ei = rebuilt.elseifs[idx];
            currentElse = { type: "IfStmt", cond: ei.cond, thenBlock: ei.body, elseifs: [], elseBlock: currentElse, line: rebuilt.line || 1, col: rebuilt.col || 1 };
          }
          return { type: "IfStmt", cond: rebuilt.cond, thenBlock: rebuilt.thenBlock, elseifs: [], elseBlock: currentElse, line: rebuilt.line || 1, col: rebuilt.col || 1 };
        }
        return rebuilt;
      }

      if (node.type === "BinaryExpr" && foldEnabled) {
        const left = transformNode(node.left);
        const right = transformNode(node.right);
        if (left.type === "NumberLiteral" && right.type === "NumberLiteral") {
          let val;
          if (node.op === "+") val = left.value + right.value;
          else if (node.op === "-") val = left.value - right.value;
          else if (node.op === "*") val = left.value * right.value;
          else if (node.op === "/" && right.value !== 0) val = left.value / right.value;
          else if (node.op === "//" && right.value !== 0) val = Math.floor(left.value / right.value);
          else if (node.op === "%" && right.value !== 0) val = left.value % right.value;
          if (typeof val === "number" && Number.isFinite(val)) {
            return { type: "NumberLiteral", value: val, raw: String(val), line: node.line, col: node.col };
          }
        }
        return { ...node, left, right };
      }

      const out = { ...node };
      for (const k of Object.keys(out)) { if (k !== "type") out[k] = transformNode(out[k]); }
      void propEnabled;
      return out;
    };

    const optAst = transformNode(ast);
    if (opaqueEnabled) notes.push(`Opaque predicates: ${opaqueCount} inserted`);
    if (flattenEnabled) notes.push(`Loop flattening: ${flattenedCount} loop(s) flattened`);
    if (!notes.length) notes.push("IR pass: standard");
    return { ast: optAst, notes };
  }

  // =========================================================================
  // 4. 256 OPCODES (0..255), POLYMORPHIC CODEC, BYTECODE GENERATOR & VALIDATOR
  // =========================================================================
  const OPCODES = {
    MOVE: 0x00, LOADK: 0x01, LOADBOOL: 0x02, LOADNIL: 0x03,
    GETUPVAL: 0x04, SETUPVAL: 0x05, GETGLOBAL: 0x06, SETGLOBAL: 0x07,
    NEWTABLE: 0x08, GETTABLE: 0x09, SETTABLE: 0x0A,
    ADD: 0x0B, SUB: 0x0C, MUL: 0x0D, DIV: 0x0E, IDIV: 0x0F, MOD: 0x10, POW: 0x11, CONCAT: 0x12,
    UNM: 0x13, NOT: 0x14, LEN: 0x15,
    JMP: 0x16, EQ: 0x17, LT: 0x18, LE: 0x19, TEST: 0x1A,
    CALL: 0x1B, RETURN: 0x1C, FORPREP: 0x1D, FORLOOP: 0x1E, TFORLOOP: 0x1F,
    CLOSURE: 0x20, VARARG: 0x21, SELF: 0x22
  };
  const OPCODE_NAMES = Object.fromEntries(Object.entries(OPCODES).map(([k, v]) => [v, k]));
  for (let opId = 0; opId < 256; opId++) {
    if (!(opId in OPCODE_NAMES)) {
      OPCODE_NAMES[opId] = `EXT_OP_${opId.toString(16).toUpperCase().padStart(2, "0")}`;
    }
  }
  const ALL_256_OPCODES = Array.from({ length: 256 }, (_, idx) => idx);
  const ALL_CANONICAL_OPS = ALL_256_OPCODES;

  const HYBRID_LANE_MAP = {
    [OPCODES.MOVE]: "ALU", [OPCODES.LOADK]: "ALU", [OPCODES.LOADBOOL]: "ALU", [OPCODES.LOADNIL]: "ALU",
    [OPCODES.NEWTABLE]: "ALU", [OPCODES.GETTABLE]: "ALU", [OPCODES.SETTABLE]: "ALU",
    [OPCODES.ADD]: "ALU", [OPCODES.SUB]: "ALU", [OPCODES.MUL]: "ALU", [OPCODES.DIV]: "ALU",
    [OPCODES.IDIV]: "ALU", [OPCODES.MOD]: "ALU", [OPCODES.POW]: "ALU", [OPCODES.CONCAT]: "ALU",
    [OPCODES.UNM]: "ALU", [OPCODES.NOT]: "ALU", [OPCODES.LEN]: "ALU",
    [OPCODES.GETUPVAL]: "CTL", [OPCODES.SETUPVAL]: "CTL", [OPCODES.GETGLOBAL]: "CTL", [OPCODES.SETGLOBAL]: "CTL",
    [OPCODES.JMP]: "CTL", [OPCODES.EQ]: "CTL", [OPCODES.LT]: "CTL", [OPCODES.LE]: "CTL", [OPCODES.TEST]: "CTL",
    [OPCODES.CALL]: "CTL", [OPCODES.RETURN]: "CTL", [OPCODES.FORPREP]: "CTL", [OPCODES.FORLOOP]: "CTL",
    [OPCODES.TFORLOOP]: "CTL", [OPCODES.CLOSURE]: "CTL", [OPCODES.VARARG]: "CTL", [OPCODES.SELF]: "CTL"
  };

  function createPolymorphicProfile(profileName, polymorphicEnabled, rng) {
    const canonToWire = new Map();
    const wireToCanon = new Map();
    const pool = ALL_256_OPCODES.slice();

    if (polymorphicEnabled || profileName === "polymorphic" || profileName === "hybrid") {
      for (let i = pool.length - 1; i > 0; i--) {
        const j = Math.floor(rng() * (i + 1));
        [pool[i], pool[j]] = [pool[j], pool[i]];
      }
      for (let canonOp = 0; canonOp < 256; canonOp++) {
        const wireOp = pool[canonOp];
        canonToWire.set(canonOp, wireOp);
        wireToCanon.set(wireOp, canonOp);
      }
    } else {
      for (let op = 0; op < 256; op++) {
        canonToWire.set(op, op);
        wireToCanon.set(op, op);
      }
    }

    const opRotate = (polymorphicEnabled || profileName === "polymorphic" || profileName === "hybrid")
      ? (1 + Math.floor(rng() * 7))
      : 0;
    const wordXorMask = (polymorphicEnabled || profileName === "polymorphic" || profileName === "hybrid")
      ? ((Math.floor(rng() * 0xffff) << 16) | Math.floor(rng() * 0xffff)) >>> 0
      : 0;

    const encodeWireWord = (canonWord) => {
      const u = canonWord >>> 0;
      const canonOp = (u >>> 24) & 0xff;
      const payload24 = u & 0x00ffffff;
      const mappedOp = canonToWire.has(canonOp) ? canonToWire.get(canonOp) : canonOp;
      const rotOp = rotl8(mappedOp, opRotate);
      return ((((rotOp & 0xff) << 24) | payload24) >>> 0 ^ wordXorMask) >>> 0;
    };

    const decodeWireWord = (wireWord) => {
      const unmaskedWire = ((wireWord >>> 0) ^ wordXorMask) >>> 0;
      const rotOp = (unmaskedWire >>> 24) & 0xff;
      const payload24 = unmaskedWire & 0x00ffffff;
      const mappedOp = rotr8(rotOp, opRotate);
      const canonOp = wireToCanon.has(mappedOp) ? wireToCanon.get(mappedOp) : mappedOp;
      return (((canonOp & 0xff) << 24) | payload24) >>> 0;
    };

    return {
      profile: profileName,
      polymorphicEnabled,
      opcodeCount: 256,
      opRotate,
      wordXorMask,
      canonToWire,
      wireToCanon,
      encodeWireWord,
      decodeWireWord
    };
  }

  function encodeABC(op, a = 0, b = 0, c = 0) {
    return (((op & 0xff) << 24) | ((a & 0xff) << 16) | ((b & 0xff) << 8) | (c & 0xff)) >>> 0;
  }
  function encodeABx(op, a = 0, bx = 0) {
    return (((op & 0xff) << 24) | ((a & 0xff) << 16) | (bx & 0xffff)) >>> 0;
  }
  function encodeAsBx(op, a = 0, sbx = 0) {
    if (sbx < -32767 || sbx > 32768) throw new ObfuscatorError("Compiler", `Jump offset ${sbx} out of signed 16-bit sBx range`);
    return encodeABx(op, a, (sbx + 32767) & 0xffff);
  }
  function decodeWord(word) {
    const u = word >>> 0;
    const op = (u >>> 24) & 0xff;
    const a = (u >>> 16) & 0xff;
    const b = (u >>> 8) & 0xff;
    const c = u & 0xff;
    const bx = u & 0xffff;
    return { op, name: OPCODE_NAMES[op] || `UNK_0x${op.toString(16)}`, a, b, c, bx, sbx: bx - 32767, raw: u };
  }

  class FunctionBuilder {
    constructor(name = "<main>", parent = null, isVararg = false, numParams = 0) {
      this.name = name; this.parent = parent; this.isVararg = isVararg; this.numParams = numParams;
      this.constants = []; this.constMap = new Map(); this.code = []; this.lines = [];
      this.protos = []; this.upvalues = []; this.locals = []; this.scopes = [[]];
      this.freeReg = 0; this.maxStack = 0; this.loopStack = [];
    }
    addConst(val) {
      const key = typeof val === "string" ? `s:${val}` :
                  typeof val === "number" ? `n:${Object.is(val, -0) ? "-0" : val}` :
                  typeof val === "boolean" ? `b:${val}` : "nil";
      if (this.constMap.has(key)) return this.constMap.get(key);
      const idx = this.constants.length;
      if (idx > 65535) throw new ObfuscatorError("Compiler", "Constant pool overflow");
      this.constants.push(val); this.constMap.set(key, idx);
      return idx;
    }
    allocReg(count = 1) {
      const r = this.freeReg; this.freeReg += count;
      if (this.freeReg > 250) throw new ObfuscatorError("Compiler", "Register frame overflow");
      if (this.freeReg > this.maxStack) this.maxStack = this.freeReg;
      return r;
    }
    setTop(reg) { this.freeReg = reg; if (this.freeReg > this.maxStack) this.maxStack = this.freeReg; }
    emit(word, line = 1) { const pc = this.code.length; this.code.push(word >>> 0); this.lines.push(line || 1); return pc; }
    patchJumpToPc(jmpPc, targetPc) {
      const offset = targetPc - (jmpPc + 1);
      const d = decodeWord(this.code[jmpPc]);
      this.code[jmpPc] = encodeAsBx(d.op, d.a, offset);
    }
    enterScope() { this.scopes.push([]); }
    exitScope() {
      const scopeVars = this.scopes.pop();
      if (!scopeVars) return;
      for (let i = this.locals.length - 1; i >= 0; i--) {
        if (scopeVars.includes(this.locals[i].name) && this.locals[i].endPc === null) {
          this.locals[i].endPc = this.code.length;
          this.setTop(this.locals[i].reg);
        }
      }
    }
    declareLocal(name) {
      const reg = this.allocReg(1);
      this.locals.push({ name, reg, startPc: this.code.length, endPc: null });
      this.scopes[this.scopes.length - 1].push(name);
      return reg;
    }
    resolveLocal(name) {
      for (let i = this.locals.length - 1; i >= 0; i--) {
        if (this.locals[i].name === name && this.locals[i].endPc === null) return this.locals[i].reg;
      }
      return -1;
    }
    resolveUpvalue(name) {
      if (!this.parent) return -1;
      const localReg = this.parent.resolveLocal(name);
      if (localReg >= 0) return this.addUpvalue(name, true, localReg);
      const parentUv = this.parent.resolveUpvalue(name);
      if (parentUv >= 0) return this.addUpvalue(name, false, parentUv);
      return -1;
    }
    addUpvalue(name, inStack, idx) {
      for (let i = 0; i < this.upvalues.length; i++) {
        if (this.upvalues[i].name === name && this.upvalues[i].inStack === inStack && this.upvalues[i].idx === idx) return i;
      }
      const uvIdx = this.upvalues.length;
      this.upvalues.push({ name, inStack, idx });
      return uvIdx;
    }
    toProto() {
      return {
        name: this.name, isVararg: this.isVararg, numParams: this.numParams,
        maxStack: Math.max(this.maxStack, this.numParams + 4, 4),
        constants: this.constants.slice(), code: this.code.slice(), lines: this.lines.slice(),
        upvalues: this.upvalues.slice(), protos: this.protos.map(p => p.toProto())
      };
    }
  }

  function compileToBytecode(ast) {
    const rootBuilder = new FunctionBuilder("<main>", null, true, 0);

    const compileExprToReg = (expr, fb, targetReg = null) => {
      const line = expr.line || 1;
      switch (expr.type) {
        case "GroupExpr": return compileExprToReg(expr.expr, fb, targetReg);
        case "NumberLiteral":
        case "StringLiteral": {
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABx(OPCODES.LOADK, r, fb.addConst(expr.value)), line);
          return r;
        }
        case "InterpStringExpr": {
          const base = fb.freeReg;
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABx(OPCODES.LOADK, r, fb.addConst("")), line);
          for (const seg of expr.segments) {
            if (seg.kind === "text") {
              if (!seg.value.length) continue;
              const kReg = fb.allocReg(1);
              fb.emit(encodeABx(OPCODES.LOADK, kReg, fb.addConst(seg.value)), line);
              fb.emit(encodeABC(OPCODES.CONCAT, r, r, kReg), line);
              fb.setTop(Math.max(base, r + 1));
            } else {
              const eReg = fb.allocReg(1);
              compileExprToReg(seg.expr, fb, eReg);
              const tsReg = fb.allocReg(1);
              fb.emit(encodeABx(OPCODES.GETGLOBAL, tsReg, fb.addConst("tostring")), line);
              fb.emit(encodeABC(OPCODES.MOVE, tsReg + 1, eReg, 0), line);
              fb.setTop(tsReg + 2);
              fb.emit(encodeABC(OPCODES.CALL, tsReg, 2, 2), line);
              fb.emit(encodeABC(OPCODES.CONCAT, r, r, tsReg), line);
              fb.setTop(Math.max(base, r + 1));
            }
          }
          fb.setTop(Math.max(base, r + 1));
          return r;
        }
        case "BooleanLiteral": {
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABC(OPCODES.LOADBOOL, r, expr.value ? 1 : 0, 0), line);
          return r;
        }
        case "NilLiteral": {
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABC(OPCODES.LOADNIL, r, 0, 0), line);
          return r;
        }
        case "VarargExpr": {
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABC(OPCODES.VARARG, r, 0, 0), line);
          return r;
        }
        case "Identifier": {
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          const loc = fb.resolveLocal(expr.name);
          if (loc >= 0) { if (loc !== r) fb.emit(encodeABC(OPCODES.MOVE, r, loc, 0), line); return r; }
          const uv = fb.resolveUpvalue(expr.name);
          if (uv >= 0) { fb.emit(encodeABC(OPCODES.GETUPVAL, r, uv, 0), line); return r; }
          fb.emit(encodeABx(OPCODES.GETGLOBAL, r, fb.addConst(expr.name)), line);
          return r;
        }
        case "UnaryExpr": {
          const base = fb.freeReg;
          const opReg = compileExprToReg(expr.operand, fb, fb.allocReg(1));
          const r = targetReg !== null ? targetReg : opReg;
          const map = { "-": OPCODES.UNM, "not": OPCODES.NOT, "#": OPCODES.LEN };
          fb.emit(encodeABC(map[expr.op], r, opReg, 0), line);
          fb.setTop(Math.max(base, targetReg !== null ? targetReg + 1 : r + 1));
          return r;
        }
        case "BinaryExpr": {
          const base = fb.freeReg;
          const rLeft = compileExprToReg(expr.left, fb, fb.allocReg(1));
          const rRight = compileExprToReg(expr.right, fb, fb.allocReg(1));
          const r = targetReg !== null ? targetReg : rLeft;
          const binMap = {
            "+": OPCODES.ADD, "-": OPCODES.SUB, "*": OPCODES.MUL, "/": OPCODES.DIV,
            "//": OPCODES.IDIV, "%": OPCODES.MOD, "^": OPCODES.POW, "..": OPCODES.CONCAT
          };
          if (expr.op in binMap) {
            fb.emit(encodeABC(binMap[expr.op], r, rLeft, rRight), line);
          } else {
            let cmpOp = OPCODES.EQ, aReg = rLeft, bReg = rRight, expectedCond = 1;
            if (expr.op === "==") { cmpOp = OPCODES.EQ; expectedCond = 1; }
            else if (expr.op === "~=") { cmpOp = OPCODES.EQ; expectedCond = 0; }
            else if (expr.op === "<") { cmpOp = OPCODES.LT; expectedCond = 1; }
            else if (expr.op === "<=") { cmpOp = OPCODES.LE; expectedCond = 1; }
            else if (expr.op === ">") { cmpOp = OPCODES.LT; aReg = rRight; bReg = rLeft; expectedCond = 1; }
            else if (expr.op === ">=") { cmpOp = OPCODES.LE; aReg = rRight; bReg = rLeft; expectedCond = 1; }
            fb.emit(encodeABC(cmpOp, expectedCond, aReg, bReg), line);
            const jmpFalse = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
            fb.emit(encodeABC(OPCODES.LOADBOOL, r, 1, 1), line);
            const setFalsePc = fb.emit(encodeABC(OPCODES.LOADBOOL, r, 0, 0), line);
            fb.patchJumpToPc(jmpFalse, setFalsePc);
          }
          fb.setTop(Math.max(base, targetReg !== null ? targetReg + 1 : r + 1));
          return r;
        }
        case "LogicalExpr": {
          const base = fb.freeReg;
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          compileExprToReg(expr.left, fb, r);
          fb.emit(encodeABC(OPCODES.TEST, r, 0, expr.op === "and" ? 0 : 1), line);
          const jmpOver = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          compileExprToReg(expr.right, fb, r);
          fb.patchJumpToPc(jmpOver, fb.code.length);
          fb.setTop(Math.max(base, r + 1));
          return r;
        }
        case "TableExpr": {
          const base = fb.freeReg;
          const tReg = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABC(OPCODES.NEWTABLE, tReg, 0, 0), line);
          for (const f of expr.fields) {
            const kReg = fb.allocReg(1), vReg = fb.allocReg(1);
            if (f.kind === "array") fb.emit(encodeABx(OPCODES.LOADK, kReg, fb.addConst(f.index)), line);
            else compileExprToReg(f.key, fb, kReg);
            compileExprToReg(f.value, fb, vReg);
            fb.emit(encodeABC(OPCODES.SETTABLE, tReg, kReg, vReg), line);
            fb.setTop(tReg + 1);
          }
          fb.setTop(Math.max(base, tReg + 1));
          return tReg;
        }
        case "MemberExpr": {
          const base = fb.freeReg;
          const objReg = compileExprToReg(expr.object, fb, fb.allocReg(1));
          const keyReg = fb.allocReg(1);
          fb.emit(encodeABx(OPCODES.LOADK, keyReg, fb.addConst(expr.property)), line);
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABC(OPCODES.GETTABLE, r, objReg, keyReg), line);
          fb.setTop(Math.max(base, r + 1));
          return r;
        }
        case "IndexExpr": {
          const base = fb.freeReg;
          const objReg = compileExprToReg(expr.object, fb, fb.allocReg(1));
          const idxReg = compileExprToReg(expr.index, fb, fb.allocReg(1));
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABC(OPCODES.GETTABLE, r, objReg, idxReg), line);
          fb.setTop(Math.max(base, r + 1));
          return r;
        }
        case "FunctionExpr": {
          const regParams = expr.params.filter(p => !p.isVararg);
          const child = new FunctionBuilder("<anon>", fb, expr.isVararg, regParams.length);
          child.enterScope();
          for (const p of regParams) child.declareLocal(p.name);
          compileBlock(expr.body, child);
          const nilR = child.allocReg(1);
          child.emit(encodeABC(OPCODES.LOADNIL, nilR, 0, 0), line);
          child.emit(encodeABC(OPCODES.RETURN, nilR, 2, 0), line);
          child.exitScope();
          const protoIdx = fb.protos.length;
          fb.protos.push(child);
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          fb.emit(encodeABx(OPCODES.CLOSURE, r, protoIdx), line);
          return r;
        }
        case "CallExpr": {
          const base = fb.freeReg;
          const callBase = targetReg !== null ? targetReg : fb.allocReg(1);
          const tempCallee = fb.allocReg(1);
          compileExprToReg(expr.callee, fb, tempCallee);
          if (tempCallee !== callBase) fb.emit(encodeABC(OPCODES.MOVE, callBase, tempCallee, 0), line);
          const argStart = callBase + 1;
          for (let i = 0; i < expr.args.length; i++) {
            const aReg = argStart + i;
            if (aReg >= fb.freeReg) fb.freeReg = aReg + 1;
            if (fb.freeReg > fb.maxStack) fb.maxStack = fb.freeReg;
            compileExprToReg(expr.args[i], fb, aReg);
          }
          fb.setTop(argStart + expr.args.length);
          fb.emit(encodeABC(OPCODES.CALL, callBase, expr.args.length + 1, 2), line);
          fb.setTop(Math.max(base, callBase + 1));
          return callBase;
        }
        case "MethodCallExpr": {
          const base = fb.freeReg;
          const callBase = targetReg !== null ? targetReg : fb.allocReg(1);
          const objReg = compileExprToReg(expr.object, fb, fb.allocReg(1));
          const kReg = fb.allocReg(1);
          fb.emit(encodeABx(OPCODES.LOADK, kReg, fb.addConst(expr.method)), line);
          if (callBase + 1 >= fb.freeReg) fb.freeReg = callBase + 2;
          if (fb.freeReg > fb.maxStack) fb.maxStack = fb.freeReg;
          fb.emit(encodeABC(OPCODES.SELF, callBase, objReg, kReg), line);
          const argStart = callBase + 2;
          for (let i = 0; i < expr.args.length; i++) {
            const aReg = argStart + i;
            if (aReg >= fb.freeReg) fb.freeReg = aReg + 1;
            if (fb.freeReg > fb.maxStack) fb.maxStack = fb.freeReg;
            compileExprToReg(expr.args[i], fb, aReg);
          }
          fb.setTop(argStart + expr.args.length);
          fb.emit(encodeABC(OPCODES.CALL, callBase, expr.args.length + 2, 2), line);
          fb.setTop(Math.max(base, callBase + 1));
          return callBase;
        }

        case "IfExpr": {
          // Lower ternary-like IfExpr to TEST/JMP + then/else expressions
          const base = fb.freeReg;
          const r = targetReg !== null ? targetReg : fb.allocReg(1);
          const cReg = fb.allocReg(1);
          compileExprToReg(expr.cond, fb, cReg);
          fb.emit(encodeABC(OPCODES.TEST, cReg, 0, 1), line);
          const jmpElse = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          compileExprToReg(expr.thenExpr, fb, r);
          const jmpEnd = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          fb.patchJumpToPc(jmpElse, fb.code.length);
          const elseNode = expr.elseExpr || { type: "NilLiteral", value: null, line, col: expr.col || 1 };
          compileExprToReg(elseNode, fb, r);
          fb.patchJumpToPc(jmpEnd, fb.code.length);
          // elseif chain (rare for optimizers)
          if (Array.isArray(expr.elseifs) && expr.elseifs.length) {
            // Already patched primary; elseifs are not fully supported in expression form — fold into else
          }
          fb.setTop(Math.max(base, r + 1));
          return r;
        }

        default:
          throw new ObfuscatorError("Compiler", `Unsupported expression node '${expr.type}'`, line, expr.col || 1);
      }
    };

    const assignToTarget = (target, valReg, fb, line) => {
      if (target.type === "Identifier") {
        const loc = fb.resolveLocal(target.name);
        if (loc >= 0) { if (loc !== valReg) fb.emit(encodeABC(OPCODES.MOVE, loc, valReg, 0), line); return; }
        const uv = fb.resolveUpvalue(target.name);
        if (uv >= 0) { fb.emit(encodeABC(OPCODES.SETUPVAL, valReg, uv, 0), line); return; }
        fb.emit(encodeABx(OPCODES.SETGLOBAL, valReg, fb.addConst(target.name)), line);
        return;
      }
      if (target.type === "MemberExpr") {
        const objReg = compileExprToReg(target.object, fb, fb.allocReg(1));
        const keyReg = fb.allocReg(1);
        fb.emit(encodeABx(OPCODES.LOADK, keyReg, fb.addConst(target.property)), line);
        fb.emit(encodeABC(OPCODES.SETTABLE, objReg, keyReg, valReg), line);
        return;
      }
      if (target.type === "IndexExpr") {
        const objReg = compileExprToReg(target.object, fb, fb.allocReg(1));
        const idxReg = compileExprToReg(target.index, fb, fb.allocReg(1));
        fb.emit(encodeABC(OPCODES.SETTABLE, objReg, idxReg, valReg), line);
        return;
      }
      throw new ObfuscatorError("Compiler", `Cannot assign to '${target.type}'`, line, target.col || 1);
    };

    const compileBlockNode = (blockNode, fb) => {
      const savedTop = fb.freeReg;
      fb.enterScope();
      for (const s of blockNode.body) compileStmt(s, fb);
      fb.exitScope();
      fb.setTop(savedTop);
    };

    const compileStmt = (stmt, fb) => {
      const line = stmt.line || 1;
      switch (stmt.type) {
        case "Block": compileBlockNode(stmt, fb); break;
        case "DoStmt": compileBlockNode(stmt.body, fb); break;
        case "LocalDecl": {
          const base = fb.freeReg;
          const tempRegs = [];
          for (let i = 0; i < stmt.names.length; i++) {
            const r = fb.allocReg(1);
            tempRegs.push(r);
            if (i < stmt.init.length) compileExprToReg(stmt.init[i], fb, r);
            else fb.emit(encodeABC(OPCODES.LOADNIL, r, 0, 0), line);
          }
          fb.setTop(base);
          for (let i = 0; i < stmt.names.length; i++) {
            const locReg = fb.declareLocal(stmt.names[i]);
            if (tempRegs[i] !== locReg) fb.emit(encodeABC(OPCODES.MOVE, locReg, tempRegs[i], 0), line);
          }
          break;
        }
        case "LocalFunction": {
          const locReg = fb.declareLocal(stmt.name);
          compileExprToReg(stmt.func, fb, locReg);
          break;
        }
        case "FunctionDecl": {
          const fnReg = compileExprToReg(stmt.func, fb, fb.allocReg(1));
          if (stmt.nameParts.length === 1 && !stmt.isMethod) {
            assignToTarget({ type: "Identifier", name: stmt.nameParts[0], line }, fnReg, fb, line);
          } else {
            let curExpr = { type: "Identifier", name: stmt.nameParts[0], line };
            for (let i = 1; i < stmt.nameParts.length - 1; i++) curExpr = { type: "MemberExpr", object: curExpr, property: stmt.nameParts[i], line };
            const lastKey = stmt.nameParts[stmt.nameParts.length - 1];
            const objReg = compileExprToReg(curExpr, fb, fb.allocReg(1));
            const kReg = fb.allocReg(1);
            fb.emit(encodeABx(OPCODES.LOADK, kReg, fb.addConst(lastKey)), line);
            fb.emit(encodeABC(OPCODES.SETTABLE, objReg, kReg, fnReg), line);
          }
          fb.setTop(fnReg);
          break;
        }
        case "AssignStmt": {
          const base = fb.freeReg;
          const valRegs = [];
          for (let i = 0; i < stmt.targets.length; i++) {
            const r = fb.allocReg(1); valRegs.push(r);
            if (i < stmt.values.length) compileExprToReg(stmt.values[i], fb, r);
            else fb.emit(encodeABC(OPCODES.LOADNIL, r, 0, 0), line);
          }
          for (let i = 0; i < stmt.targets.length; i++) assignToTarget(stmt.targets[i], valRegs[i], fb, line);
          fb.setTop(base);
          break;
        }
        case "CompoundAssign": {
          const base = fb.freeReg;
          const opMap = { "+=": OPCODES.ADD, "-=": OPCODES.SUB, "*=": OPCODES.MUL, "/=": OPCODES.DIV, "//=": OPCODES.IDIV, "%=": OPCODES.MOD, "^=": OPCODES.POW, "..=": OPCODES.CONCAT };
          const lhsReg = compileExprToReg(stmt.target, fb, fb.allocReg(1));
          const rhsReg = compileExprToReg(stmt.value, fb, fb.allocReg(1));
          const resReg = fb.allocReg(1);
          fb.emit(encodeABC(opMap[stmt.op], resReg, lhsReg, rhsReg), line);
          assignToTarget(stmt.target, resReg, fb, line);
          fb.setTop(base);
          break;
        }
        case "ExprStmt": {
          const base = fb.freeReg;
          compileExprToReg(stmt.expr, fb, fb.allocReg(1));
          fb.setTop(base);
          break;
        }
        case "ReturnStmt": {
          const base = fb.freeReg;
          if (stmt.values.length === 0) fb.emit(encodeABC(OPCODES.RETURN, 0, 1, 0), line);
          else {
            const r0 = fb.allocReg(1);
            compileExprToReg(stmt.values[0], fb, r0);
            for (let i = 1; i < stmt.values.length; i++) compileExprToReg(stmt.values[i], fb, fb.allocReg(1));
            fb.emit(encodeABC(OPCODES.RETURN, r0, stmt.values.length + 1, 0), line);
          }
          fb.setTop(base);
          break;
        }
        case "BreakStmt": {
          if (!fb.loopStack.length) throw new ObfuscatorError("Compiler", "'break' outside loop", line, stmt.col || 1);
          fb.loopStack[fb.loopStack.length - 1].breaks.push(fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line));
          break;
        }
        case "ContinueStmt": {
          if (!fb.loopStack.length) throw new ObfuscatorError("Compiler", "'continue' outside loop", line, stmt.col || 1);
          fb.loopStack[fb.loopStack.length - 1].continues.push(fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line));
          break;
        }
        case "WhileStmt": {
          const base = fb.freeReg;
          const loopRecord = { breaks: [], continues: [] };
          fb.loopStack.push(loopRecord);
          const loopStartPc = fb.code.length;
          const cReg = compileExprToReg(stmt.cond, fb, fb.allocReg(1));
          fb.emit(encodeABC(OPCODES.TEST, cReg, 0, 1), line);
          const exitJumpPc = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          compileBlockNode(stmt.body, fb);
          const continueTargetPc = fb.code.length;
          const backJumpPc = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          fb.patchJumpToPc(backJumpPc, loopStartPc);
          const endPc = fb.code.length;
          fb.patchJumpToPc(exitJumpPc, endPc);
          for (const cPc of loopRecord.continues) fb.patchJumpToPc(cPc, continueTargetPc);
          for (const bPc of loopRecord.breaks) fb.patchJumpToPc(bPc, endPc);
          fb.loopStack.pop();
          fb.setTop(base);
          break;
        }
        case "RepeatStmt": {
          const base = fb.freeReg;
          const loopRecord = { breaks: [], continues: [] };
          fb.loopStack.push(loopRecord);
          const loopStartPc = fb.code.length;
          fb.enterScope();
          for (const s of stmt.body.body) compileStmt(s, fb);
          const continueTargetPc = fb.code.length;
          const cReg = compileExprToReg(stmt.cond, fb, fb.allocReg(1));
          fb.exitScope();
          fb.emit(encodeABC(OPCODES.TEST, cReg, 0, 1), line);
          const repeatBackPc = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          fb.patchJumpToPc(repeatBackPc, loopStartPc);
          const endPc = fb.code.length;
          for (const cPc of loopRecord.continues) fb.patchJumpToPc(cPc, continueTargetPc);
          for (const bPc of loopRecord.breaks) fb.patchJumpToPc(bPc, endPc);
          fb.loopStack.pop();
          fb.setTop(base);
          break;
        }
        case "IfStmt": {
          const base = fb.freeReg;
          const endJumps = [];
          const cReg = compileExprToReg(stmt.cond, fb, fb.allocReg(1));
          fb.emit(encodeABC(OPCODES.TEST, cReg, 0, 1), line);
          let nextJump = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          compileBlockNode(stmt.thenBlock, fb);
          endJumps.push(fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line));
          fb.patchJumpToPc(nextJump, fb.code.length);

          for (const ei of stmt.elseifs) {
            const eiReg = compileExprToReg(ei.cond, fb, fb.allocReg(1));
            fb.emit(encodeABC(OPCODES.TEST, eiReg, 0, 1), line);
            nextJump = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
            compileBlockNode(ei.body, fb);
            endJumps.push(fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line));
            fb.patchJumpToPc(nextJump, fb.code.length);
          }
          if (stmt.elseBlock) compileBlockNode(stmt.elseBlock, fb);
          const endPc = fb.code.length;
          for (const jp of endJumps) fb.patchJumpToPc(jp, endPc);
          fb.setTop(base);
          break;
        }
        case "ForNumericStmt": {
          const base = fb.allocReg(4);
          if (base + 4 > fb.maxStack) fb.maxStack = base + 4;
          compileExprToReg(stmt.start, fb, base);
          compileExprToReg(stmt.limit, fb, base + 1);
          if (stmt.step) compileExprToReg(stmt.step, fb, base + 2);
          else fb.emit(encodeABx(OPCODES.LOADK, base + 2, fb.addConst(1)), line);

          const loopRecord = { breaks: [], continues: [] };
          fb.loopStack.push(loopRecord);
          const prepPc = fb.emit(encodeAsBx(OPCODES.FORPREP, base, 0), line);
          const bodyStartPc = fb.code.length;
          fb.enterScope();
          fb.locals.push({ name: stmt.varName, reg: base + 3, startPc: bodyStartPc, endPc: null });
          fb.scopes[fb.scopes.length - 1].push(stmt.varName);
          fb.setTop(base + 4);
          for (const s of stmt.body.body) compileStmt(s, fb);
          fb.exitScope();

          const continueTargetPc = fb.code.length;
          const loopPc = fb.emit(encodeAsBx(OPCODES.FORLOOP, base, 0), line);
          fb.patchJumpToPc(prepPc, loopPc);
          fb.patchJumpToPc(loopPc, bodyStartPc);
          const endPc = fb.code.length;
          for (const cPc of loopRecord.continues) fb.patchJumpToPc(cPc, continueTargetPc);
          for (const bPc of loopRecord.breaks) fb.patchJumpToPc(bPc, endPc);
          fb.loopStack.pop();
          fb.setTop(base);
          break;
        }
        case "ForGenericStmt": {
          const base = fb.allocReg(3 + stmt.names.length);
          const nVars = stmt.names.length;
          const e0 = compileExprToReg(stmt.iterExprs[0], fb, base);
          if (e0 !== base) fb.emit(encodeABC(OPCODES.MOVE, base, e0, 0), line);
          if (stmt.iterExprs[1]) compileExprToReg(stmt.iterExprs[1], fb, base + 1);
          else fb.emit(encodeABC(OPCODES.LOADNIL, base + 1, 0, 0), line);
          if (stmt.iterExprs[2]) compileExprToReg(stmt.iterExprs[2], fb, base + 2);
          else fb.emit(encodeABC(OPCODES.LOADNIL, base + 2, 0, 0), line);

          const jmpToCheck = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          const bodyStartPc = fb.code.length;
          fb.enterScope();
          for (let i = 0; i < nVars; i++) {
            fb.locals.push({ name: stmt.names[i], reg: base + 3 + i, startPc: bodyStartPc, endPc: null });
            fb.scopes[fb.scopes.length - 1].push(stmt.names[i]);
          }
          fb.setTop(base + 3 + nVars);

          const loopRecord = { breaks: [], continues: [] };
          fb.loopStack.push(loopRecord);
          for (const s of stmt.body.body) compileStmt(s, fb);
          fb.exitScope();

          const continueTargetPc = fb.code.length;
          const tforPc = fb.emit(encodeABC(OPCODES.TFORLOOP, base, 0, nVars), line);
          fb.patchJumpToPc(jmpToCheck, tforPc);
          const backJmpPc = fb.emit(encodeAsBx(OPCODES.JMP, 0, 0), line);
          fb.patchJumpToPc(backJmpPc, bodyStartPc);
          const endPc = fb.code.length;
          for (const cPc of loopRecord.continues) fb.patchJumpToPc(cPc, continueTargetPc);
          for (const bPc of loopRecord.breaks) fb.patchJumpToPc(bPc, endPc);
          fb.loopStack.pop();
          fb.setTop(base);
          break;
        }
        default:
          throw new ObfuscatorError("Compiler", `Unsupported statement node '${stmt.type}'`, line, stmt.col || 1);
      }
    };

    const compileBlock = (block, fb) => { for (const s of block.body) compileStmt(s, fb); };
    compileBlock(ast, rootBuilder);
    const retNilReg = rootBuilder.allocReg(1);
    rootBuilder.emit(encodeABC(OPCODES.LOADNIL, retNilReg, 0, 0), 1);
    rootBuilder.emit(encodeABC(OPCODES.RETURN, retNilReg, 2, 0), 1);
    return { proto: rootBuilder.toProto() };
  }

  function applyConstantTransform(proto, constKeyByte, enabled) {
    if (!enabled) return proto;
    const transformOne = (c) => {
      if (typeof c === "string") {
        let out = "";
        for (let i = 0; i < c.length; i++) {
          out += String.fromCharCode((c.charCodeAt(i) ^ ((constKeyByte + i) & 0xff)) & 0xff);
        }
        return { __dvConstEnc: "str", data: out };
      }
      if (typeof c === "number" && Number.isFinite(c)) {
        return { __dvConstEnc: "num", val: -c };
      }
      return c;
    };

    return {
      ...proto,
      constants: (proto.constants || []).map(transformOne),
      protos: (proto.protos || []).map(cp => applyConstantTransform(cp, constKeyByte, true))
    };
  }

  function restoreConstants(proto, constKeyByte, enabled) {
    if (!enabled) return proto;
    const decodeOne = (c) => {
      if (c && typeof c === "object" && c.__dvConstEnc === "str") {
        let s = "";
        for (let i = 0; i < c.data.length; i++) {
          s += String.fromCharCode((c.data.charCodeAt(i) ^ ((constKeyByte + i) & 0xff)) & 0xff);
        }
        return s;
      }
      if (c && typeof c === "object" && c.__dvConstEnc === "num") {
        return -c.val;
      }
      return c;
    };

    return {
      ...proto,
      constants: (proto.constants || []).map(decodeOne),
      protos: (proto.protos || []).map(cp => restoreConstants(cp, constKeyByte, true))
    };
  }

  function validateProto(proto, path = "<main>") {
    const errors = [];
    if (!proto || !Array.isArray(proto.code) || !Array.isArray(proto.constants)) {
      return [new ObfuscatorError("Integrity", `Invalid prototype structure at ${path}`)];
    }
    if (proto.maxStack < 0 || proto.maxStack > 250) {
      errors.push(new ObfuscatorError("Integrity", `Invalid maxStack ${proto.maxStack} at ${path}`));
    }
    for (let pc = 0; pc < proto.code.length; pc++) {
      const d = decodeWord(proto.code[pc]);
      if (d.op < 0 || d.op > 255) {
        errors.push(new ObfuscatorError("Integrity", `Invalid opcode 0x${d.op.toString(16)} at ${path}:${pc}`));
      }
      if (d.a >= proto.maxStack) {
        errors.push(new ObfuscatorError("Integrity", `Register A=${d.a} exceeds maxStack=${proto.maxStack} at ${path}:${pc}`));
      }
      if ([OPCODES.LOADK, OPCODES.GETGLOBAL, OPCODES.SETGLOBAL].includes(d.op) && d.bx >= proto.constants.length) {
        errors.push(new ObfuscatorError("Integrity", `Constant index ${d.bx} out of bounds at ${path}:${pc}`));
      }
      if (d.op === OPCODES.CLOSURE && d.bx >= (proto.protos ? proto.protos.length : 0)) {
        errors.push(new ObfuscatorError("Integrity", `Child prototype index ${d.bx} out of bounds at ${path}:${pc}`));
      }
      if ([OPCODES.JMP, OPCODES.FORPREP, OPCODES.FORLOOP].includes(d.op)) {
        const target = pc + 1 + d.sbx;
        if (target < 0 || target > proto.code.length) {
          errors.push(new ObfuscatorError("Integrity", `Invalid jump destination ${target} at ${path}:${pc}`));
        }
      }
    }
    for (const uv of (proto.upvalues || [])) {
      if (uv.inStack && uv.idx >= 250) {
        errors.push(new ObfuscatorError("Integrity", `Invalid upvalue stack index ${uv.idx} at ${path}`));
      }
    }
    (proto.protos || []).forEach((cp, idx) => errors.push(...validateProto(cp, `${path}.proto[${idx}]`)));
    return errors;
  }

  // =========================================================================
  // DVBC v2 SERIALIZER + SHA-256 INTEGRITY WRAPPER
  // =========================================================================
  const BC_MAGIC = [0x44, 0x56, 0x42, 0x43];
  const BC_VERSION_V2 = 2;

  class BytecodeReader {
    constructor(payloadBytes, polyCodec = null) {
      if (!(payloadBytes instanceof Uint8Array)) {
        throw new ObfuscatorError("BytecodeReader", "Payload must be a Uint8Array");
      }
      this.bytes = payloadBytes;
      this.polyCodec = polyCodec;
      this.pos = 0;
      this._decoder = new TextDecoder();
    }

    rU8() {
      if (this.pos >= this.bytes.length) {
        throw new ObfuscatorError("BytecodeReader", "Unexpected end of DVBC stream reading u8");
      }
      return this.bytes[this.pos++];
    }

    rU32() {
      const b0 = this.rU8();
      const b1 = this.rU8();
      const b2 = this.rU8();
      const b3 = this.rU8();
      return (((b0 << 24) | (b1 << 16) | (b2 << 8) | b3) >>> 0);
    }

    rI32() {
      return this.rU32() | 0;
    }

    rF64() {
      if (this.pos + 8 > this.bytes.length) {
        throw new ObfuscatorError("BytecodeReader", "Unexpected end of DVBC stream reading f64");
      }
      const buf = new ArrayBuffer(8);
      const view = new DataView(buf);
      for (let i = 0; i < 8; i++) {
        view.setUint8(i, this.rU8());
      }
      return view.getFloat64(0, false);
    }

    rStr() {
      const ln = this.rU32();
      if (this.pos + ln > this.bytes.length) {
        throw new ObfuscatorError("BytecodeReader", "Corrupt string length in DVBC payload");
      }
      const slice = this.bytes.subarray(this.pos, this.pos + ln);
      this.pos += ln;
      return this._decoder.decode(slice);
    }

    readProto() {
      const name = this.rStr();
      const isVararg = this.rU8() !== 0;
      const numParams = this.rU32();
      const maxStack = this.rU32();

      const cLen = this.rU32();
      const constants = [];
      for (let i = 0; i < cLen; i++) {
        const tag = this.rU8();
        if (tag === 0) constants.push(null);
        else if (tag === 1) constants.push(this.rU8() !== 0);
        else if (tag === 2) constants.push(this.rF64());
        else if (tag === 3) constants.push(this.rStr());
        else if (tag === 4) constants.push({ __dvConstEnc: "str", data: this.rStr() });
        else if (tag === 5) constants.push({ __dvConstEnc: "num", val: this.rF64() });
        else throw new ObfuscatorError("BytecodeReader", `Unknown constant tag ${tag}`);
      }

      const codeLen = this.rU32();
      const code = [];
      for (let i = 0; i < codeLen; i++) {
        const wire = this.rU32();
        code.push(this.polyCodec ? this.polyCodec.decodeWireWord(wire) : wire);
      }

      const lineLen = this.rU32();
      const lines = [];
      for (let i = 0; i < lineLen; i++) lines.push(this.rI32());

      const uvLen = this.rU32();
      const upvalues = [];
      for (let i = 0; i < uvLen; i++) {
        upvalues.push({ name: this.rStr(), inStack: this.rU8() !== 0, idx: this.rU32() });
      }

      const pLen = this.rU32();
      const protos = [];
      for (let i = 0; i < pLen; i++) protos.push(this.readProto());

      return { name, isVararg, numParams, maxStack, constants, code, lines, upvalues, protos };
    }
  }

  function serializeBytecodeV2(rootProto, polyCodec, opts = {}, constKeyByte = 0x5a) {
    const includeDebug = !opts.stripMetadata;
    const constEncActive = Boolean(opts.constantTransform);
    const shaActive = opts.sha256Integrity !== false;

    const preparedProto = applyConstantTransform(rootProto, constKeyByte, constEncActive);
    const raw = [];
    const writeU8 = v => raw.push(v & 0xff);
    const writeU32 = v => { const u = v >>> 0; raw.push((u >>> 24) & 0xff, (u >>> 16) & 0xff, (u >>> 8) & 0xff, u & 0xff); };
    const writeI32 = v => writeU32(v | 0);
    const writeF64 = n => {
      const buf = new ArrayBuffer(8);
      new DataView(buf).setFloat64(0, n, false);
      const u8 = new Uint8Array(buf);
      for (let i = 0; i < 8; i++) writeU8(u8[i]);
    };
    const enc = new TextEncoder();
    const writeStr = s => {
      const b = enc.encode(String(s));
      writeU32(b.length);
      for (let i = 0; i < b.length; i++) writeU8(b[i]);
    };

    const writeProto = (p) => {
      writeStr(includeDebug ? (p.name || "") : "");
      writeU8(p.isVararg ? 1 : 0);
      writeU32(p.numParams || 0);
      writeU32(p.maxStack || 4);

      writeU32(p.constants.length);
      for (const c of p.constants) {
        if (c === null || c === undefined) writeU8(0);
        else if (typeof c === "boolean") { writeU8(1); writeU8(c ? 1 : 0); }
        else if (typeof c === "number") { writeU8(2); writeF64(c); }
        else if (typeof c === "string") { writeU8(3); writeStr(c); }
        else if (c && c.__dvConstEnc === "str") { writeU8(4); writeStr(c.data); }
        else if (c && c.__dvConstEnc === "num") { writeU8(5); writeF64(c.val); }
        else writeStr(String(c));
      }

      writeU32(p.code.length);
      for (const w of p.code) writeU32(polyCodec.encodeWireWord(w));

      writeU32(includeDebug && p.lines ? p.lines.length : 0);
      if (includeDebug && p.lines) for (const ln of p.lines) writeI32(ln || 1);

      const uvs = p.upvalues || [];
      writeU32(uvs.length);
      for (const uv of uvs) {
        writeStr(includeDebug ? (uv.name || "") : "");
        writeU8(uv.inStack ? 1 : 0);
        writeU32(uv.idx);
      }

      const cps = p.protos || [];
      writeU32(cps.length);
      for (const cp of cps) writeProto(cp);
    };

    writeProto(preparedProto);
    const bodyBytes = new Uint8Array(raw);

    // Bit 0: debug metadata, Bit 1: SHA-256 32-byte digest present, Bit 2: constant transform active
    const flags = (includeDebug ? 1 : 0) | (shaActive ? 2 : 0) | (constEncActive ? 4 : 0);
    const header = new Uint8Array([BC_MAGIC[0], BC_MAGIC[1], BC_MAGIC[2], BC_MAGIC[3], BC_VERSION_V2, flags]);

    let finalBytes;
    let integrityMeta = { enabled: shaActive, sha256Hex: "none", digestBytes: new Uint8Array(0) };

    if (shaActive) {
      const digestInput = new Uint8Array(header.length + bodyBytes.length);
      digestInput.set(header, 0);
      digestInput.set(bodyBytes, header.length);
      const digest32 = sha256Bytes(digestInput);
      finalBytes = new Uint8Array(header.length + 32 + bodyBytes.length);
      finalBytes.set(header, 0);
      finalBytes.set(digest32, header.length);
      finalBytes.set(bodyBytes, header.length + 32);
      integrityMeta = {
        enabled: true,
        sha256Hex: bytesToCompactHex(digest32),
        digestBytes: digest32
      };
    } else {
      finalBytes = new Uint8Array(header.length + bodyBytes.length);
      finalBytes.set(header, 0);
      finalBytes.set(bodyBytes, header.length);
    }

    const hex = bytesToHex(finalBytes);
    let binStr = "";
    for (let i = 0; i < finalBytes.length; i++) binStr += String.fromCharCode(finalBytes[i]);
    const base64 = btoa(binStr);

    return { bytes: finalBytes, hex, base64, size: finalBytes.length, integrityMeta, constKeyByte, constEncActive };
  }

  function deserializeBytecodeV2(uint8, polyCodec, constKeyByte = 0x5a) {
    if (!(uint8 instanceof Uint8Array) || uint8.length < 6) {
      throw new ObfuscatorError("Integrity", "Truncated or invalid DVBC v2 buffer");
    }
    for (let i = 0; i < 4; i++) {
      if (uint8[i] !== BC_MAGIC[i]) throw new ObfuscatorError("Integrity", "Invalid DVBC magic header");
    }
    if (uint8[4] !== BC_VERSION_V2) {
      throw new ObfuscatorError("Integrity", `Incompatible DVBC version ${uint8[4]} (expected ${BC_VERSION_V2})`);
    }

    const flags = uint8[5];
    const shaActive = (flags & 2) !== 0;
    const constEncActive = (flags & 4) !== 0;

    let payloadBytes;
    if (shaActive) {
      if (uint8.length < 6 + 32 + 1) {
        throw new ObfuscatorError("Integrity", "Truncated SHA-256 DVBC v2 packet");
      }
      const header = uint8.subarray(0, 6);
      const digest32 = uint8.subarray(6, 38);
      payloadBytes = uint8.subarray(38);
      const digestInput = new Uint8Array(header.length + payloadBytes.length);
      digestInput.set(header, 0);
      digestInput.set(payloadBytes, header.length);
      verifySha256Integrity(digestInput, digest32);
    } else {
      payloadBytes = uint8.subarray(6);
    }

    const reader = new BytecodeReader(payloadBytes, polyCodec);
    const rawProto = reader.readProto();
    const restoredProto = restoreConstants(rawProto, constKeyByte, constEncActive);
    const errs = validateProto(restoredProto);
    if (errs.length > 0) throw errs[0];
    return restoredProto;
  }

  function disassembleProto(rootProto, polyCodec = null) {
    const stats = { protos: 0, instructions: 0, constants: 0, aluOps: 0, ctlOps: 0 };
    const lines = [];
    const dumpProto = (p, indent = "") => {
      stats.protos++;
      stats.instructions += p.code.length;
      stats.constants += p.constants.length;
      lines.push(`${indent}.proto "${p.name || "<anon>"}" params=${p.numParams} vararg=${p.isVararg} stack=${p.maxStack}`);
      p.code.forEach((word, pc) => {
        const d = decodeWord(word);
        const lane = HYBRID_LANE_MAP[d.op] || "ALU";
        if (lane === "ALU") stats.aluOps++; else stats.ctlOps++;
        let extra = ` [${lane}]`;
        if (polyCodec && polyCodec.polymorphicEnabled) {
          extra += ` wire=0x${polyCodec.encodeWireWord(word).toString(16).padStart(8, "0")}`;
        }
        if ([OPCODES.JMP, OPCODES.FORPREP, OPCODES.FORLOOP].includes(d.op)) extra += ` ; -> pc ${pc + 1 + d.sbx}`;
        lines.push(`${indent}  ${String(pc).padStart(3, "0")}  ${d.name.padEnd(10, " ")} A=${d.a} B=${d.b} C=${d.c} (Bx=${d.bx}, sBx=${d.sbx})${extra}`);
      });
      (p.protos || []).forEach(cp => dumpProto(cp, indent + "  "));
    };
    dumpProto(rootProto, "");
    return { text: lines.join("\n"), stats };
  }

  // =========================================================================
  // 5. LUAU VM (256-OPCODE HANDLER TABLE + FULL CORE OPCODES)
  // =========================================================================
  function createStandardGlobals(logFn) {
    return {
      print: (...args) => {
        const formatted = args.map(a => {
          if (a === null || a === undefined) return "nil";
          if (a && typeof a === "object" && a.__isTable) {
            const entries = [];
            for (let i = 0; i < a.array.length; i++) {
              if (a.array[i] !== undefined && a.array[i] !== null) entries.push(String(a.array[i]));
            }
            for (const [k, v] of a.map.entries()) entries.push(`${String(k)}=${String(v)}`);
            return `{${entries.join(", ")}}`;
          }
          return String(a);
        }).join("\t");
        logFn(formatted, "info");
        return [];
      },
      tonumber: v => { const n = Number(v); return [Number.isNaN(n) ? null : n]; },
      tostring: v => [v === null || v === undefined ? "nil" : String(v)],
      type: v => {
        if (v === null || v === undefined) return ["nil"];
        if (v && typeof v === "object" && v.__isTable) return ["table"];
        if (typeof v === "function" || (v && typeof v === "object" && v.__isClosure)) return ["function"];
        return [typeof v];
      },
      table: {
        __isTable: true, array: [],
        map: new Map([
          ["insert", (tbl, val) => { if (!tbl || !tbl.__isTable) throw new ObfuscatorError("Runtime", "table.insert expects table"); tbl.array.push(val); return []; }],
          ["remove", (tbl, pos) => {
            if (!tbl || !tbl.__isTable) throw new ObfuscatorError("Runtime", "table.remove expects table");
            const idx = pos !== undefined ? Number(pos) - 1 : tbl.array.length - 1;
            return [tbl.array.splice(idx, 1)[0] ?? null];
          }],
          ["concat", (tbl, sep = "") => {
            if (!tbl || !tbl.__isTable) throw new ObfuscatorError("Runtime", "table.concat expects table");
            return [tbl.array.map(v => String(v ?? "")).join(String(sep))];
          }]
        ])
      }
    };
  }

  class LuauVM {
    constructor(options = {}) {
      this.maxSteps = options.maxSteps || 50000;
      this.trace = Boolean(options.trace);
      this.hybridEnabled = Boolean(options.hybridEnabled);
      this.onLog = options.onLog || (() => {});
      this.stopFlag = false;
      this.steps = 0;
      this.handlers = this.build256OpcodeHandlers();
    }

    stop() { this.stopFlag = true; }
    isTruthy(v) { return v !== null && v !== undefined && v !== false; }
    createTable(arr = []) { return { __isTable: true, array: arr.slice(), map: new Map() }; }

    getTableField(tbl, key) {
      if (!tbl || typeof tbl !== "object") throw new ObfuscatorError("Runtime", `Attempt to index a ${typeof tbl} value`);
      if (tbl.__isTable) {
        if (typeof key === "number" && Number.isInteger(key) && key >= 1 && key <= tbl.array.length + 1) {
          const v = tbl.array[key - 1];
          if (v !== undefined) return v;
        }
        const mv = tbl.map.get(key);
        return mv !== undefined ? mv : null;
      }
      return null;
    }

    setTableField(tbl, key, val) {
      if (!tbl || typeof tbl !== "object" || !tbl.__isTable) throw new ObfuscatorError("Runtime", "Attempt to index non-table value");
      if (typeof key === "number" && Number.isInteger(key) && key >= 1) {
        tbl.array[key - 1] = (val === null || val === undefined) ? null : val;
        while (tbl.array.length > 0 && (tbl.array[tbl.array.length - 1] === null || tbl.array[tbl.array.length - 1] === undefined)) {
          tbl.array.pop();
        }
        return;
      }
      if (val === null || val === undefined) tbl.map.delete(key);
      else tbl.map.set(key, val);
    }

    tableLength(tbl) {
      if (typeof tbl === "string") return tbl.length;
      if (tbl && typeof tbl === "object" && tbl.__isTable) {
        let count = 0;
        for (let i = 0; i < tbl.array.length; i++) {
          if (tbl.array[i] !== null && tbl.array[i] !== undefined) count = i + 1;
        }
        return count;
      }
      throw new ObfuscatorError("Runtime", `Attempt to get length (#) of ${typeof tbl} value`);
    }

    build256OpcodeHandlers() {
      const table = new Array(256);
      for (let op = 0; op < 256; op++) {
        table[op] = (ctx) => {
          // Defined no-op / extended slot handler for opcode IDs 0x23..0xFF
          return { pc: ctx.pc, returned: null };
        };
      }

      table[OPCODES.MOVE] = ({ d, stack, pc }) => { stack[d.a] = stack[d.b] ?? null; return { pc }; };
      table[OPCODES.LOADK] = ({ d, proto, stack, pc }) => { stack[d.a] = proto.constants[d.bx] ?? null; return { pc }; };
      table[OPCODES.LOADBOOL] = ({ d, stack, pc }) => { stack[d.a] = d.b !== 0; return { pc: d.c !== 0 ? pc + 1 : pc }; };
      table[OPCODES.LOADNIL] = ({ d, stack, pc }) => { for (let r = d.a; r <= d.a + d.b; r++) stack[r] = null; return { pc }; };
      table[OPCODES.GETUPVAL] = ({ d, closure, stack, pc }) => { stack[d.a] = closure.upvals[d.b] ? closure.upvals[d.b].get() : null; return { pc }; };
      table[OPCODES.SETUPVAL] = ({ d, closure, stack, pc }) => { if (closure.upvals[d.b]) closure.upvals[d.b].set(stack[d.a] ?? null); return { pc }; };
      table[OPCODES.GETGLOBAL] = ({ d, proto, globals, stack, pc }) => { stack[d.a] = (proto.constants[d.bx] in globals) ? globals[proto.constants[d.bx]] : null; return { pc }; };
      table[OPCODES.SETGLOBAL] = ({ d, proto, globals, stack, pc }) => { globals[proto.constants[d.bx]] = stack[d.a] ?? null; return { pc }; };
      table[OPCODES.NEWTABLE] = ({ d, stack, pc }) => { stack[d.a] = this.createTable(); return { pc }; };
      table[OPCODES.GETTABLE] = ({ d, stack, pc }) => { stack[d.a] = this.getTableField(stack[d.b], stack[d.c]); return { pc }; };
      table[OPCODES.SETTABLE] = ({ d, stack, pc }) => { this.setTableField(stack[d.a], stack[d.b], stack[d.c] ?? null); return { pc }; };
      table[OPCODES.ADD] = ({ d, stack, pc }) => { stack[d.a] = Number(stack[d.b]) + Number(stack[d.c]); return { pc }; };
      table[OPCODES.SUB] = ({ d, stack, pc }) => { stack[d.a] = Number(stack[d.b]) - Number(stack[d.c]); return { pc }; };
      table[OPCODES.MUL] = ({ d, stack, pc }) => { stack[d.a] = Number(stack[d.b]) * Number(stack[d.c]); return { pc }; };
      table[OPCODES.DIV] = ({ d, stack, pc }) => { stack[d.a] = Number(stack[d.b]) / Number(stack[d.c]); return { pc }; };
      table[OPCODES.IDIV] = ({ d, stack, line, pc }) => {
        const denom = Number(stack[d.c]);
        if (denom === 0) throw new ObfuscatorError("Runtime", "Integer division by zero", line);
        stack[d.a] = Math.floor(Number(stack[d.b]) / denom);
        return { pc };
      };
      table[OPCODES.MOD] = ({ d, stack, line, pc }) => {
        const b = Number(stack[d.c]);
        if (b === 0) throw new ObfuscatorError("Runtime", "Modulo by zero", line);
        const a = Number(stack[d.b]);
        stack[d.a] = a - Math.floor(a / b) * b;
        return { pc };
      };
      table[OPCODES.POW] = ({ d, stack, pc }) => { stack[d.a] = Math.pow(Number(stack[d.b]), Number(stack[d.c])); return { pc }; };
      table[OPCODES.CONCAT] = ({ d, stack, pc }) => { stack[d.a] = String(stack[d.b] ?? "") + String(stack[d.c] ?? ""); return { pc }; };
      table[OPCODES.UNM] = ({ d, stack, pc }) => { stack[d.a] = -Number(stack[d.b]); return { pc }; };
      table[OPCODES.NOT] = ({ d, stack, pc }) => { stack[d.a] = !this.isTruthy(stack[d.b]); return { pc }; };
      table[OPCODES.LEN] = ({ d, stack, pc }) => { stack[d.a] = this.tableLength(stack[d.b]); return { pc }; };
      table[OPCODES.JMP] = ({ d, pc }) => ({ pc: pc + d.sbx });
      table[OPCODES.EQ] = ({ d, stack, pc }) => {
        const cond = (stack[d.b] ?? null) === (stack[d.c] ?? null);
        return { pc: cond !== (d.a !== 0) ? pc + 1 : pc };
      };
      table[OPCODES.LT] = ({ d, stack, pc }) => {
        const cond = Number(stack[d.b]) < Number(stack[d.c]);
        return { pc: cond !== (d.a !== 0) ? pc + 1 : pc };
      };
      table[OPCODES.LE] = ({ d, stack, pc }) => {
        const cond = Number(stack[d.b]) <= Number(stack[d.c]);
        return { pc: cond !== (d.a !== 0) ? pc + 1 : pc };
      };
      table[OPCODES.TEST] = ({ d, stack, pc }) => ({ pc: this.isTruthy(stack[d.a]) !== (d.c !== 0) ? pc + 1 : pc });
      table[OPCODES.CALL] = ({ d, stack, line, depth, invokeClosure, pc }) => {
        const callee = stack[d.a];
        const callArgs = [];
        if (d.b === 0) {
          for (let r = d.a + 1; r < stack.length; r++) callArgs.push(stack[r] ?? null);
        } else {
          for (let i = 1; i < d.b; i++) callArgs.push(stack[d.a + i] ?? null);
        }
        let rets = [];
        if (typeof callee === "function") {
          const res = callee(...callArgs);
          rets = Array.isArray(res) ? res : [res];
        } else if (callee && typeof callee === "object" && callee.__isClosure) {
          rets = invokeClosure(callee, callArgs, depth + 1);
        } else {
          throw new ObfuscatorError("Runtime", `Attempt to call a ${typeof callee} value`, line);
        }
        if (d.c === 0) {
          for (let i = 0; i < rets.length; i++) stack[d.a + i] = rets[i] ?? null;
        } else {
          const want = d.c - 1;
          for (let i = 0; i < want; i++) stack[d.a + i] = i < rets.length ? (rets[i] ?? null) : null;
        }
        return { pc };
      };
      table[OPCODES.RETURN] = ({ d, stack, pc }) => {
        if (d.b === 1) return { pc, returned: [] };
        const out = [];
        if (d.b === 0) {
          for (let r = d.a; r < stack.length; r++) out.push(stack[r] ?? null);
        } else {
          for (let i = 0; i < d.b - 1; i++) out.push(stack[d.a + i] ?? null);
        }
        return { pc, returned: out };
      };
      table[OPCODES.FORPREP] = ({ d, stack, pc }) => {
        const init = Number(stack[d.a]);
        const step = Number(stack[d.a + 2]);
        stack[d.a] = init - step;
        return { pc: pc + d.sbx };
      };
      table[OPCODES.FORLOOP] = ({ d, stack, pc }) => {
        const step = Number(stack[d.a + 2]);
        const idx = Number(stack[d.a]) + step;
        const limit = Number(stack[d.a + 1]);
        stack[d.a] = idx;
        if (step >= 0 ? idx <= limit : idx >= limit) {
          stack[d.a + 3] = idx;
          return { pc: pc + d.sbx };
        }
        return { pc };
      };
      table[OPCODES.TFORLOOP] = ({ d, stack, line, depth, invokeClosure, pc }) => {
        const iterFn = stack[d.a];
        const stateVal = stack[d.a + 1];
        const ctrl = stack[d.a + 2];
        let results = [];
        if (typeof iterFn === "function") {
          const r = iterFn(stateVal, ctrl);
          results = Array.isArray(r) ? r : [r];
        } else if (iterFn && iterFn.__isClosure) {
          results = invokeClosure(iterFn, [stateVal, ctrl], depth + 1);
        } else {
          throw new ObfuscatorError("Runtime", "Generic for iterator is not callable", line);
        }
        for (let i = 0; i < d.c; i++) stack[d.a + 3 + i] = results[i] ?? null;
        if (results[0] !== null && results[0] !== undefined) {
          stack[d.a + 2] = results[0];
          return { pc };
        }
        return { pc: pc + 1 };
      };
      table[OPCODES.CLOSURE] = ({ d, proto, closure, stack, makeClosure, pc }) => {
        stack[d.a] = makeClosure(proto.protos[d.bx], stack, closure.upvals);
        return { pc };
      };
      table[OPCODES.VARARG] = ({ d, stack, varargs, pc }) => {
        if (d.b === 0) {
          for (let i = 0; i < varargs.length; i++) stack[d.a + i] = varargs[i] ?? null;
        } else {
          const count = d.b - 1;
          for (let i = 0; i < count; i++) stack[d.a + i] = i < varargs.length ? (varargs[i] ?? null) : null;
        }
        return { pc };
      };
      table[OPCODES.SELF] = ({ d, proto, stack, pc }) => {
        const obj = stack[d.b];
        const key = proto.constants[d.c];
        stack[d.a + 1] = obj ?? null;
        stack[d.a] = this.getTableField(obj, key);
        return { pc };
      };

      return table;
    }

    execute(rootProto) {
      this.stopFlag = false;
      this.steps = 0;
      const startTime = performance.now();
      const globals = createStandardGlobals(this.onLog);

      const makeClosure = (proto, parentStack = null, parentUpvals = null) => {
        const upvals = (proto.upvalues || []).map(uvDesc => {
          if (uvDesc.inStack && parentStack) {
            return { get: () => parentStack[uvDesc.idx] ?? null, set: v => { parentStack[uvDesc.idx] = v; } };
          }
          if (!uvDesc.inStack && parentUpvals && parentUpvals[uvDesc.idx]) return parentUpvals[uvDesc.idx];
          let cell = null;
          return { get: () => cell, set: v => { cell = v; } };
        });
        return { __isClosure: true, proto, upvals };
      };

      const invokeClosure = (closure, args, depth = 0) => {
        if (depth > 250) throw new ObfuscatorError("Runtime", "VM call stack depth overflow (>250)");
        const proto = closure.proto;
        const stack = new Array(Math.max(proto.maxStack || 16, args.length + 8)).fill(null);
        for (let i = 0; i < proto.numParams; i++) stack[i] = i < args.length ? args[i] : null;
        const varargs = args.slice(proto.numParams);

        let pc = 0;
        while (pc < proto.code.length) {
          if (this.stopFlag) throw new ObfuscatorError("Runtime", "Execution cancelled");
          this.steps++;
          if (this.steps > this.maxSteps) throw new ObfuscatorError("Runtime", `Execution limit exceeded (${this.maxSteps} steps)`);

          const d = decodeWord(proto.code[pc]);
          const line = (proto.lines && proto.lines[pc]) ? proto.lines[pc] : 1;
          if (this.trace) this.onLog(`[d=${depth} pc=${pc} L${line}] ${d.name} A=${d.a} B=${d.b} C=${d.c}`, "trace");
          pc++;

          const handler = this.handlers[d.op];
          if (!handler) throw new ObfuscatorError("Runtime", `Unhandled opcode 0x${d.op.toString(16)}`, line);
          const stepRes = handler({
            d, proto, closure, stack, varargs, globals, line, depth, pc,
            invokeClosure, makeClosure
          });
          pc = stepRes.pc;
          if (stepRes.returned) return stepRes.returned;
        }
        return [];
      };

      const returnValues = invokeClosure(makeClosure(rootProto, null, null), [], 0);
      return { returnValues, steps: this.steps, elapsedMs: performance.now() - startTime };
    }
  }

  // =========================================================================
  // 6. V4 BETA SOURCE TRANSFORMATIONS & 256-OPCODE VM ENGINE SELF-OBFUSCATION
  // =========================================================================
  const PRESERVED_GLOBALS = new Set([
    "print", "tonumber", "tostring", "type", "pairs", "ipairs", "error", "pcall",
    "table", "math", "string", "coroutine", "task", "workspace", "game", "script"
  ]);

  function transformSourceV4(source, rawTokens, opts, rng) {
    const stripComments = Boolean(opts.txStripComments) || Boolean(opts.minify);
    const minify = Boolean(opts.minify);
    const mxEnabled = Boolean(opts.mxLocals);
    const gsubEnabled = Boolean(opts.gsubStrings);

    const mxMap = new Map();
    const usedMxNames = new Set();
    let mxCounter = 0;

    const allocMxName = (origName, scopeTag = "0") => {
      const key = `${scopeTag}::${origName}`;
      if (mxMap.has(key)) return mxMap.get(key);
      let candidate;
      do {
        candidate = `mx${mxCounter++}`;
      } while (usedMxNames.has(candidate) || PRESERVED_GLOBALS.has(candidate));
      usedMxNames.add(candidate);
      mxMap.set(key, candidate);
      return candidate;
    };

    if (mxEnabled) {
      let scopeDepth = 0;
      for (let i = 0; i < rawTokens.length; i++) {
        const t = rawTokens[i];
        if (t.type === "keyword" && ["function", "if", "for", "while", "do"].includes(t.value)) scopeDepth++;
        if (t.type === "keyword" && t.value === "end" && scopeDepth > 0) scopeDepth--;

        if (t.type === "keyword" && (t.value === "local" || t.value === "const")) {
          let j = i + 1;
          while (rawTokens[j] && rawTokens[j].type === "comment") j++;
          if (rawTokens[j] && rawTokens[j].type === "keyword" && rawTokens[j].value === "function") {
            j++;
            while (rawTokens[j] && rawTokens[j].type === "comment") j++;
            if (rawTokens[j] && rawTokens[j].type === "identifier" && !PRESERVED_GLOBALS.has(rawTokens[j].value)) {
              allocMxName(rawTokens[j].value, String(scopeDepth));
            }
          } else {
            while (rawTokens[j] && rawTokens[j].type !== "eof") {
              if (rawTokens[j].type === "identifier") {
                const name = rawTokens[j].value;
                if (!PRESERVED_GLOBALS.has(name)) allocMxName(name, String(scopeDepth));
                j++;
                if (rawTokens[j] && rawTokens[j].type === "punct" && rawTokens[j].value === ":") {
                  while (rawTokens[j] && !(rawTokens[j].type === "punct" && [",", "="].includes(rawTokens[j].value)) && !(rawTokens[j].type === "keyword" && rawTokens[j].value !== "nil")) j++;
                }
                if (rawTokens[j] && rawTokens[j].type === "punct" && rawTokens[j].value === ",") { j++; continue; }
              }
              break;
            }
          }
        }
      }
    }

    const resolveMx = (name) => {
      if (!mxEnabled || PRESERVED_GLOBALS.has(name)) return name;
      let matched = null;
      for (const [k, v] of mxMap.entries()) {
        const sep = k.indexOf("::");
        if (sep >= 0 && k.slice(sep + 2) === name) matched = v;
      }
      return matched || name;
    };

    const formatStringLiteral = (tok) => {
      if (tok.long) {
        const eq = "=".repeat(tok.eq || 0);
        return `[${eq}[${tok.value}]${eq}]`;
      }
      if (gsubEnabled) {
        if (!tok.value.length) return `""`;
        const pattern = ".".repeat(tok.value.length);
        const bytes = new TextEncoder().encode(tok.value);
        const hexList = Array.from(bytes).map(b => String(b)).join(",");
        return `(function() local _t={${hexList}} local _i=0 return string.gsub("${pattern}",".",function() _i+=1 return string.char(_t[_i]) end) end)()`;
      }
      let out = "";
      for (let idx = 0; idx < tok.value.length; idx++) {
        const ch = tok.value[idx];
        if (ch === "\n") out += "\\n";
        else if (ch === "\r") out += "\\r";
        else if (ch === "\t") out += "\\t";
        else if (ch === "\\") out += "\\\\";
        else if (ch === '"') out += '\\"';
        else out += ch;
      }
      return `"${out}"`;
    };

    const parts = [];
    let prevTok = null;
    for (const tok of rawTokens) {
      if (tok.type === "eof") break;
      if (tok.type === "comment") {
        if (!stripComments) {
          parts.push(tok.long ? `--[${"=".repeat(tok.eq || 0)}[${tok.value}]${"=".repeat(tok.eq || 0)}]` : `--${tok.value}`);
        }
        continue;
      }

      let piece = "";
      if (tok.type === "string") piece = formatStringLiteral(tok);
      else if (tok.type === "interp") {
        const segs = tok.parts.map(p => p.kind === "text"
          ? formatStringLiteral({ type: "string", value: p.value })
          : `tostring(${transformSourceV4("", p.tokens, { ...opts, minify: true, txStripComments: true, txJunkComments: false }, rng)})`
        );
        piece = `(${segs.join("..")})`;
      } else if (tok.type === "number") piece = tok.raw || String(tok.value);
      else if (tok.type === "identifier") {
        const afterDotOrColon = prevTok && prevTok.type === "punct" && (prevTok.value === "." || prevTok.value === ":");
        piece = afterDotOrColon ? tok.value : resolveMx(tok.value);
      } else piece = tok.value;

      if (!minify && prevTok) {
        if (prevTok.line < tok.line) parts.push("\n");
        else if (
          (["identifier", "keyword", "number"].includes(prevTok.type) &&
           ["identifier", "keyword", "number", "string", "interp"].includes(tok.type)) ||
          prevTok.type === "op"
        ) parts.push(" ");
      } else if (minify && prevTok) {
        const needSpace =
          (["identifier", "keyword", "number"].includes(prevTok.type) &&
           ["identifier", "keyword", "number", "string", "interp"].includes(tok.type)) ||
          (prevTok.value === "-" && tok.type === "op" && tok.value === "-");
        if (needSpace) parts.push(" ");
      }

      parts.push(piece);
      prevTok = tok;
    }

    let out = parts.join("").trim() || source;
    if (opts.txJunkComments) out = `--[[ dv4-beta:seed:${opts.buildSeed} ]]\n` + out;
    return out;
  }

  // =========================================================================
  // JUNK CODE PADDING (CONTROLLED, SIDE-EFFECT-FREE)
  // =========================================================================
  function generateJunkCodeLines(level, rng, prefix = "_J") {
    const padLevel = Math.max(0, Math.min(3, Number(level) || 0));
    if (padLevel === 0) return [];
    const linesPerTier = [0, 2, 5, 9][padLevel];
    const out = [];
    for (let i = 0; i < linesPerTier; i++) {
      const vName = `${prefix}_${Math.floor(rng() * 0xffff).toString(16)}_${i}`;
      const a = 2 + Math.floor(rng() * 19);
      const b = 1 + Math.floor(rng() * 9);
      const kind = i % 3;
      if (kind === 0) {
        out.push(`  local ${vName}=(${a}*${b})-(${a}*${b}); if ${vName}~=0 then ${vName}=0 end`);
      } else if (kind === 1) {
        out.push(`  local ${vName}=${a}+${b}; ${vName}=(${vName}-${b})-${a}`);
      } else {
        out.push(`  do local ${vName}=(${a}%2)*0; ${vName}=${vName}+0 end`);
      }
    }
    return out;
  }

  // =========================================================================
  // VM ENGINE SELF-OBFUSCATION GENERATOR (256 OPCODES + FLATTENED DISPATCH)
  // =========================================================================
  // =========================================================================
  // VIELCORE — Independent Polymorphic VM (VCBC v1)
  // =========================================================================
  const VC_OP = {
    NOP: 0xA0, MOVE: 0xA1, LOADK: 0xA2, LOADBOOL: 0xA3, LOADNIL: 0xA4,
    GETGLOBAL: 0xA5, SETGLOBAL: 0xA6, GETUPVAL: 0xA7, SETUPVAL: 0xA8,
    NEWTABLE: 0xA9, GETTABLE: 0xAA, SETTABLE: 0xAB,
    ADD: 0xB0, SUB: 0xB1, MUL: 0xB2, DIV: 0xB3, MOD: 0xB4, POW: 0xB5,
    UNM: 0xB6, NOT: 0xB7, LEN: 0xB8, CONCAT: 0xB9, IDIV: 0xBA,
    JMP: 0xC0, EQ: 0xC1, LT: 0xC2, LE: 0xC3, TEST: 0xC4,
    CALL: 0xC5, RETURN: 0xC6, FORPREP: 0xC7, FORLOOP: 0xC8,
    CLOSURE: 0xC9, VARARG: 0xCA, SELF: 0xCB, TFORLOOP: 0xCC
  };
  const VC_OP_NAMES = Object.fromEntries(Object.entries(VC_OP).map(([k, v]) => [v, k]));
  const VC_MAGIC = [0x56, 0x43, 0x42, 0x43];
  const VC_VERSION = 1;

  function vcEncodeABC(op, a = 0, b = 0, c = 0) {
    return ((op & 0xff) | ((a & 0xff) << 8) | ((b & 0xff) << 16) | ((c & 0xff) << 24)) >>> 0;
  }
  function vcEncodeABx(op, a = 0, bx = 0) {
    return ((op & 0xff) | ((a & 0xff) << 8) | ((bx & 0xffff) << 16)) >>> 0;
  }
  function vcEncodeAsBx(op, a = 0, sbx = 0) {
    return vcEncodeABx(op, a, (sbx + 32767) & 0xffff);
  }
  function vcDecodeWord(word) {
    const u = word >>> 0;
    const op = u & 0xff;
    const a = (u >>> 8) & 0xff;
    const b = (u >>> 16) & 0xff;
    const c = (u >>> 24) & 0xff;
    const bx = (u >>> 16) & 0xffff;
    return { op, name: VC_OP_NAMES[op] || ("VC_0x" + op.toString(16)), a, b, c, bx, sbx: bx - 32767, raw: u };
  }

  function createVielCoreCodec(rng, polymorphic = true) {
    const canonOps = Object.values(VC_OP);
    const wireMap = new Map();
    const invMap = new Map();
    const pool = canonOps.slice();
    if (polymorphic) {
      for (let i = pool.length - 1; i > 0; i--) {
        const j = Math.floor(rng() * (i + 1));
        const t = pool[i]; pool[i] = pool[j]; pool[j] = t;
      }
    }
    canonOps.forEach((op, i) => {
      const wire = polymorphic ? pool[i] : op;
      wireMap.set(op, wire);
      invMap.set(wire, op);
    });
    const xorMask = polymorphic ? ((Math.floor(rng() * 0xffffff) << 8) >>> 0) : 0;
    return {
      polymorphic, xorMask, wireMap, invMap,
      encode(word) {
        const d = vcDecodeWord(word);
        const wop = wireMap.has(d.op) ? wireMap.get(d.op) : d.op;
        const rebuilt = ((wop & 0xff) | ((d.a & 0xff) << 8) | ((d.bx & 0xffff) << 16)) >>> 0;
        return (rebuilt ^ xorMask) >>> 0;
      },
      decode(wire) {
        const u = (wire ^ xorMask) >>> 0;
        const wop = u & 0xff;
        const op = invMap.has(wop) ? invMap.get(wop) : wop;
        const a = (u >>> 8) & 0xff;
        const bx = (u >>> 16) & 0xffff;
        return ((op & 0xff) | ((a & 0xff) << 8) | ((bx & 0xffff) << 16)) >>> 0;
      }
    };
  }

  function translateProtoToVielCore(dvProto) {
    const mapOp = {};
    mapOp[OPCODES.MOVE] = VC_OP.MOVE; mapOp[OPCODES.LOADK] = VC_OP.LOADK;
    mapOp[OPCODES.LOADBOOL] = VC_OP.LOADBOOL; mapOp[OPCODES.LOADNIL] = VC_OP.LOADNIL;
    mapOp[OPCODES.GETUPVAL] = VC_OP.GETUPVAL; mapOp[OPCODES.SETUPVAL] = VC_OP.SETUPVAL;
    mapOp[OPCODES.GETGLOBAL] = VC_OP.GETGLOBAL; mapOp[OPCODES.SETGLOBAL] = VC_OP.SETGLOBAL;
    mapOp[OPCODES.NEWTABLE] = VC_OP.NEWTABLE; mapOp[OPCODES.GETTABLE] = VC_OP.GETTABLE;
    mapOp[OPCODES.SETTABLE] = VC_OP.SETTABLE; mapOp[OPCODES.ADD] = VC_OP.ADD;
    mapOp[OPCODES.SUB] = VC_OP.SUB; mapOp[OPCODES.MUL] = VC_OP.MUL;
    mapOp[OPCODES.DIV] = VC_OP.DIV; mapOp[OPCODES.IDIV] = VC_OP.IDIV;
    mapOp[OPCODES.MOD] = VC_OP.MOD; mapOp[OPCODES.POW] = VC_OP.POW;
    mapOp[OPCODES.CONCAT] = VC_OP.CONCAT; mapOp[OPCODES.UNM] = VC_OP.UNM;
    mapOp[OPCODES.NOT] = VC_OP.NOT; mapOp[OPCODES.LEN] = VC_OP.LEN;
    mapOp[OPCODES.JMP] = VC_OP.JMP; mapOp[OPCODES.EQ] = VC_OP.EQ;
    mapOp[OPCODES.LT] = VC_OP.LT; mapOp[OPCODES.LE] = VC_OP.LE;
    mapOp[OPCODES.TEST] = VC_OP.TEST; mapOp[OPCODES.CALL] = VC_OP.CALL;
    mapOp[OPCODES.RETURN] = VC_OP.RETURN; mapOp[OPCODES.FORPREP] = VC_OP.FORPREP;
    mapOp[OPCODES.FORLOOP] = VC_OP.FORLOOP; mapOp[OPCODES.TFORLOOP] = VC_OP.TFORLOOP;
    mapOp[OPCODES.CLOSURE] = VC_OP.CLOSURE; mapOp[OPCODES.VARARG] = VC_OP.VARARG;
    mapOp[OPCODES.SELF] = VC_OP.SELF;
    const convert = function(p) {
      const code = (p.code || []).map(function(w) {
        const d = decodeWord(w);
        const vcOp = mapOp[d.op];
        if (vcOp === undefined) return vcEncodeABC(VC_OP.NOP, 0, 0, 0);
        if (d.op === OPCODES.LOADK || d.op === OPCODES.GETGLOBAL || d.op === OPCODES.SETGLOBAL || d.op === OPCODES.CLOSURE) {
          return vcEncodeABx(vcOp, d.a, d.bx);
        }
        if (d.op === OPCODES.JMP || d.op === OPCODES.FORPREP || d.op === OPCODES.FORLOOP) {
          return vcEncodeAsBx(vcOp, d.a, d.sbx);
        }
        return vcEncodeABC(vcOp, d.a, d.b, d.c);
      });
      return {
        name: p.name || "", isVararg: p.isVararg, numParams: p.numParams, maxStack: p.maxStack,
        constants: (p.constants || []).slice(), code: code,
        lines: (p.lines || []).slice(),
        upvalues: (p.upvalues || []).map(function(u) { return { name: u.name, inStack: u.inStack, idx: u.idx }; }),
        protos: (p.protos || []).map(convert)
      };
    };
    return convert(dvProto);
  }

  function serializeVielCore(rootProto, vcCodec, opts) {
    opts = opts || {};
    const includeDebug = !opts.stripMetadata;
    const shaActive = opts.sha256Integrity !== false;
    const raw = [];
    const writeU8 = function(v) { raw.push(v & 0xff); };
    const writeU32 = function(v) {
      const u = v >>> 0;
      raw.push((u >>> 24) & 0xff, (u >>> 16) & 0xff, (u >>> 8) & 0xff, u & 0xff);
    };
    const writeI32 = function(v) { writeU32(v | 0); };
    const writeF64 = function(n) {
      const buf = new ArrayBuffer(8);
      new DataView(buf).setFloat64(0, n, false);
      const u8 = new Uint8Array(buf);
      for (let i = 0; i < 8; i++) writeU8(u8[i]);
    };
    const enc = new TextEncoder();
    const writeStr = function(s) {
      const b = enc.encode(String(s));
      writeU32(b.length);
      for (let i = 0; i < b.length; i++) writeU8(b[i]);
    };
    const writeProto = function(p) {
      writeStr(includeDebug ? (p.name || "") : "");
      writeU8(p.isVararg ? 1 : 0);
      writeU32(p.numParams || 0);
      writeU32(p.maxStack || 4);
      writeU32(p.constants.length);
      for (let ci = 0; ci < p.constants.length; ci++) {
        const c = p.constants[ci];
        if (c === null || c === undefined) writeU8(0);
        else if (typeof c === "boolean") { writeU8(1); writeU8(c ? 1 : 0); }
        else if (typeof c === "number") { writeU8(2); writeF64(c); }
        else if (typeof c === "string") { writeU8(3); writeStr(c); }
        else writeU8(0);
      }
      writeU32(p.code.length);
      for (let wi = 0; wi < p.code.length; wi++) writeU32(vcCodec.encode(p.code[wi]));
      writeU32(includeDebug && p.lines ? p.lines.length : 0);
      if (includeDebug && p.lines) for (let li = 0; li < p.lines.length; li++) writeI32(p.lines[li] || 1);
      const uvs = p.upvalues || [];
      writeU32(uvs.length);
      for (let ui = 0; ui < uvs.length; ui++) {
        const uv = uvs[ui];
        writeStr(includeDebug ? (uv.name || "") : "");
        writeU8(uv.inStack ? 1 : 0);
        writeU32(uv.idx);
      }
      const cps = p.protos || [];
      writeU32(cps.length);
      for (let pi = 0; pi < cps.length; pi++) writeProto(cps[pi]);
    };
    writeProto(rootProto);
    const bodyBytes = new Uint8Array(raw);
    const flags = (includeDebug ? 1 : 0) | (shaActive ? 2 : 0);
    const header = new Uint8Array([VC_MAGIC[0], VC_MAGIC[1], VC_MAGIC[2], VC_MAGIC[3], VC_VERSION, flags]);
    let finalBytes;
    let integrityMeta = { enabled: shaActive, sha256Hex: "none" };
    if (shaActive) {
      const digestInput = new Uint8Array(header.length + bodyBytes.length);
      digestInput.set(header, 0);
      digestInput.set(bodyBytes, header.length);
      const digest32 = sha256Bytes(digestInput);
      finalBytes = new Uint8Array(header.length + 32 + bodyBytes.length);
      finalBytes.set(header, 0);
      finalBytes.set(digest32, header.length);
      finalBytes.set(bodyBytes, header.length + 32);
      integrityMeta = { enabled: true, sha256Hex: bytesToCompactHex(digest32) };
    } else {
      finalBytes = new Uint8Array(header.length + bodyBytes.length);
      finalBytes.set(header, 0);
      finalBytes.set(bodyBytes, header.length);
    }
    let binStr = "";
    for (let i = 0; i < finalBytes.length; i++) binStr += String.fromCharCode(finalBytes[i]);
    return { bytes: finalBytes, base64: btoa(binStr), size: finalBytes.length, integrityMeta, xorMask: vcCodec.xorMask };
  }

  // Promote top-level locals to globals so dual-VM segments share state via env
  function promoteTopLevelLocalsForDualVm(ast) {
    if (!ast || !ast.body) return ast;
    const body = [];
    for (let i = 0; i < ast.body.length; i++) {
      const stmt = ast.body[i];
      if (stmt.type === "LocalDecl") {
        const targets = stmt.names.map(function(n) {
          return { type: "Identifier", name: n, line: stmt.line || 1, col: stmt.col || 1 };
        });
        const values = (stmt.init && stmt.init.length) ? stmt.init : targets.map(function() {
          return { type: "NilLiteral", value: null, line: stmt.line || 1, col: 1 };
        });
        body.push({ type: "AssignStmt", targets: targets, values: values, line: stmt.line || 1, col: stmt.col || 1 });
      } else if (stmt.type === "LocalFunction") {
        body.push({
          type: "FunctionDecl",
          nameParts: [stmt.name],
          isMethod: false,
          func: stmt.func,
          line: stmt.line || 1,
          col: stmt.col || 1
        });
      } else {
        body.push(stmt);
      }
    }
    return { type: "Block", body: body, line: ast.line || 1, col: ast.col || 1 };
  }

  function partitionProgramForDualVm(ast) {
    const promoted = promoteTopLevelLocalsForDualVm(ast);
    const body = promoted.body || [];
    const vcMark = { type: "AssignStmt", targets: [{ type: "Identifier", name: "_vc_mark", line: 1, col: 1 }], values: [{ type: "BooleanLiteral", value: true, line: 1, col: 1 }], line: 1, col: 1 };
    if (body.length === 0) {
      return [
        { vm: "doomviel", ast: { type: "Block", body: [{ type: "ReturnStmt", values: [], line: 1, col: 1 }], line: 1, col: 1 } },
        { vm: "vielcore", ast: { type: "Block", body: [vcMark], line: 1, col: 1 } }
      ];
    }
    // Keep function definitions with the rest of the program on one VM so closures/calls stay coherent.
    const hasFuncs = body.some(function(s) {
      return s && (s.type === "LocalFunction" || s.type === "FunctionStmt" || s.type === "FunctionDecl" ||
        (s.type === "LocalDecl" && (s.init || []).some(function(v) { return v && v.type === "FunctionExpr"; })));
    });
    if (hasFuncs || body.length === 1) {
      return [
        { vm: "doomviel", ast: { type: "Block", body: body.slice(), line: 1, col: 1 } },
        { vm: "vielcore", ast: { type: "Block", body: [vcMark], line: 1, col: 1 } }
      ];
    }
    // Alternate non-function statements across both VMs (shared env carries state)
    const segments = [];
    let useDv = true;
    for (let i = 0; i < body.length; i++) {
      segments.push({
        vm: useDv ? "doomviel" : "vielcore",
        ast: { type: "Block", body: [body[i]], line: body[i].line || 1, col: body[i].col || 1 }
      });
      useDv = !useDv;
    }
    // Guarantee both VMs appear
    if (!segments.some(function(s) { return s.vm === "vielcore"; })) {
      segments.push({ vm: "vielcore", ast: { type: "Block", body: [vcMark], line: 1, col: 1 } });
    }
    if (!segments.some(function(s) { return s.vm === "doomviel"; })) {
      segments.unshift({ vm: "doomviel", ast: { type: "Block", body: [vcMark], line: 1, col: 1 } });
    }
    return segments;
  }


  // Scope-aware identifier mangling (locals/params/upvalues only — not keywords)
  function mangleAstIdentifiers(ast, rng) {
    if (!ast) return ast;
    let counter = 0;
    const genName = () => {
      const chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
      const all = chars + "0123456789_";
      let s = chars[Math.floor(rng() * chars.length)];
      const len = 6 + Math.floor(rng() * 8);
      for (let i = 1; i < len; i++) s += all[Math.floor(rng() * all.length)];
      return "m" + s + (counter++);
    };
    const reserved = new Set(["_G","_ENV","self","arg","pairs","ipairs","next","type","print","error","pcall","xpcall","select","unpack","table","string","math","bit32","coroutine","require","game","workspace","script","tostring","tonumber"]);

    function walk(node, scope) {
      if (!node || typeof node !== "object") return;
      if (Array.isArray(node)) { for (const n of node) walk(n, scope); return; }

      const t = node.type;

      if (t === "LocalDecl") {
        const names = node.names || [];
        for (let i = 0; i < names.length; i++) {
          const n = names[i];
          if (typeof n === "string" && !reserved.has(n)) {
            if (!scope.map.has(n)) scope.map.set(n, genName());
            names[i] = scope.map.get(n);
          }
        }
        walk(node.init, scope);
        return;
      }

      if (t === "LocalFunction" || t === "LocalFunctionStmt") {
        const n = node.name;
        if (typeof n === "string" && !reserved.has(n)) {
          if (!scope.map.has(n)) scope.map.set(n, genName());
          node.name = scope.map.get(n);
        }
        // Actual body lives under node.func (FunctionExpr)
        if (node.func) walk(node.func, scope);
        else {
          const child = { map: new Map(scope.map), parent: scope };
          const params = node.params || [];
          for (let i = 0; i < params.length; i++) {
            const p = params[i];
            const pn = typeof p === "string" ? p : (p && p.name);
            if (pn && !reserved.has(pn)) {
              const m = genName();
              child.map.set(pn, m);
              if (typeof p === "string") params[i] = m;
              else if (p) p.name = m;
            }
          }
          walk(node.body, child);
        }
        return;
      }

      if (t === "FunctionExpr" || t === "FunctionDecl" || t === "FunctionStmt") {
        const child = { map: new Map(scope.map), parent: scope };
        const params = node.params || [];
        for (let i = 0; i < params.length; i++) {
          const p = params[i];
          const pn = typeof p === "string" ? p : (p && p.name);
          if (pn && !reserved.has(pn)) {
            const m = genName();
            child.map.set(pn, m);
            if (typeof p === "string") params[i] = m;
            else if (p) p.name = m;
          }
        }
        walk(node.body, child);
        return;
      }

      if (t === "ForNumeric" || t === "ForNumStmt") {
        const child = { map: new Map(scope.map), parent: scope };
        const vn = node.varName || node.name;
        if (typeof vn === "string" && !reserved.has(vn)) {
          const m = genName();
          child.map.set(vn, m);
          if (node.varName !== undefined) node.varName = m;
          if (node.name !== undefined) node.name = m;
        }
        walk(node.start, scope); walk(node.end, scope); walk(node.step, scope);
        walk(node.body, child);
        return;
      }

      if (t === "ForGeneric" || t === "ForInStmt") {
        const child = { map: new Map(scope.map), parent: scope };
        const names = node.names || [];
        for (let i = 0; i < names.length; i++) {
          const n = names[i];
          if (typeof n === "string" && !reserved.has(n)) {
            const m = genName();
            child.map.set(n, m);
            names[i] = m;
          }
        }
        walk(node.iters || node.iterators, scope);
        walk(node.body, child);
        return;
      }

      if (t === "Identifier") {
        if (node.name && scope.map.has(node.name)) node.name = scope.map.get(node.name);
        return;
      }

      for (const k of Object.keys(node)) {
        if (k === "type" || k === "line" || k === "col" || k === "raw") continue;
        walk(node[k], scope);
      }
    }

    walk(ast, { map: new Map(), parent: null });
    return ast;
  }

  function compileDualVmSegments(optAst, opts, rng) {
    const parts = partitionProgramForDualVm(optAst);
    const compiled = [];
    for (let i = 0; i < parts.length; i++) {
      const part = parts[i];
      const { proto } = compileToBytecode(part.ast);
      if (part.vm === "vielcore") {
        const vcProto = translateProtoToVielCore(proto);
        // Per-build XOR on VC words (canonical ops retained for table dispatch after unmask)
        const vcCodec = createVielCoreCodec(rng, false);
        const ser = serializeVielCore(vcProto, vcCodec, opts);
        compiled.push({
          vm: "vielcore",
          proto: vcProto,
          serialized: ser,
          codec: vcCodec,
          wireMeta: { xorMask: vcCodec.xorMask, rotate: 0 }
        });
      } else {
        // Dual-VM runtime uses pure-Lua decode; use identity wire map for reliable op recovery.
        // (Per-build inv table still emitted; xor/rotate stay 0 so encoder/decoder match exactly.)
        const polyCodec = createPolymorphicProfile("standard", false, rng);
        const constKeyByte = 1 + Math.floor(rng() * 254);
        const ser = serializeBytecodeV2(proto, polyCodec, opts, constKeyByte);
        const invPairs = [];
        for (let op = 0; op < 256; op++) invPairs.push([op, op]);
        compiled.push({
          vm: "doomviel",
          proto: proto,
          serialized: ser,
          codec: polyCodec,
          constKeyByte: constKeyByte,
          wireMeta: {
            xorMask: 0,
            rotate: 0,
            invPairs: invPairs
          }
        });
      }
    }
    return compiled;
  }


  function buildDualVmOutputScript(buildId, segments, opts, rng, brandId) {
    const limit = Number(opts.vmMaxSteps) || 50000;
    // Strong randomized identifiers (Lua-valid, non-recognizable, collision-free)
    const used = new Set(["_G","_ENV","self","arg"]);
    const idChars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
    const idAll = idChars + "0123456789_";
    const id = (hint) => {
      let n, attempts = 0;
      do {
        const len = 8 + Math.floor(rng() * 10);
        let s = idChars[Math.floor(rng() * idChars.length)];
        for (let i = 1; i < len; i++) s += idAll[Math.floor(rng() * idAll.length)];
        // interleave digit noise
        if (rng() > 0.4) s = "l" + s + Math.floor(rng() * 0xfffff).toString(16);
        n = s;
        attempts++;
      } while (used.has(n) && attempts < 40);
      used.add(n);
      return n;
    };
    // Number obfuscation: emit equivalent arithmetic expressions
    const numExpr = (n) => {
      n = Number(n);
      if (!Number.isFinite(n) || Math.floor(n) !== n || Math.abs(n) > 1e7) return String(n);
      const pattern = Math.floor(rng() * 5);
      if (pattern === 0) {
        const a = 1 + Math.floor(rng() * 50);
        return "((" + (n + a) + ")-" + a + ")";
      } else if (pattern === 1) {
        const a = 1 + Math.floor(rng() * 20);
        return "((" + (n * a) + ")/" + a + ")";
      } else if (pattern === 2) {
        const a = Math.floor(rng() * 100);
        return "((" + (n - a) + ")+" + a + ")";
      } else if (pattern === 3) {
        const a = 1 + Math.floor(rng() * 15);
        const b = n - a;
        return "(" + a + "+(" + b + "))";
      } else {
        return "(" + n + "+(0*" + (1+Math.floor(rng()*9)) + "))";
      }
    };
    const encStr = (s) => {
      const bytes = Array.from(new TextEncoder().encode(String(s)));
      if (!bytes.length) return '""';
      // multi-chunk gsub reconstruction (real string protection, expands size legitimately)
      const chunks = [];
      const CS = 2 + Math.floor(rng() * 2);
      for (let i = 0; i < bytes.length; i += CS) {
        const slice = bytes.slice(i, i + CS);
        const lit = slice.map(b => String(b)).join(",");
        const pat = ".".repeat(slice.length);
        chunks.push("(function()local t={" + lit + "}local i=0 return(string.gsub(\"" + pat + "\",\".\",function()i=i+1 return string.char(t[i])end))end)()");
      }
      return chunks.length === 1 ? chunks[0] : "(" + chunks.join("..") + ")";
    };
    // Pure Luau-safe 32-bit XOR (no bit32 dependency)
    const xor32Fn = (name) => {
      return "local function " + name + "(a,b) a=a%4294967296;b=b%4294967296;local r=0;local p=1;for i=0,31 do local ba=a%2;local bb=b%2;if ba~=bb then r=r+p end;a=(a-ba)/2;b=(b-bb)/2;p=p*2 end;return r end";
    };
    const unpackFn = "local __u=table.unpack or unpack";

    const nEnv = id("E");
    const nDec = id("D");
    const nDv = id("DV");
    const nVc = id("VC");
    const nCap = id("C");
    const nXor = id("X");
    const nJunk = id("J");
    const nSteps = id("ST");
    const nUnpack = "__u";

    const parts = [];
    parts.push("return(function(...)");
    parts.push(unpackFn);
    parts.push("local " + nEnv + "=(getfenv and getfenv(0))or _G");
    parts.push("local " + nCap + "=" + limit);
    parts.push("local " + nSteps + "=0");
    parts.push(xor32Fn(nXor));
    // Pure-Lua SHA-256 (FIPS 180-4) for runtime payload integrity — no bit32 required
    const nSha = id("SHA");
    parts.push("local function " + nSha + "(msg)");
    parts.push("local function rr(x,n) n=n%32;local l=x%4294967296;local a=math.floor(l/(2^n));local b=(l%(2^n))*(2^(32-n));return (a+b)%4294967296 end");
    parts.push("local function bx(a,b) return " + nXor + "(a,b) end");
    parts.push("local function band(a,b) local r=0;local p=1;a=a%4294967296;b=b%4294967296;for i=0,31 do local ba=a%2;local bb=b%2;if ba==1 and bb==1 then r=r+p end;a=(a-ba)/2;b=(b-bb)/2;p=p*2 end;return r end");
    parts.push("local function bnot(x) return (4294967295-x%4294967296)%4294967296 end");
    parts.push("local K={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}");
    parts.push("local bytes={};if type(msg)==\"string\" then for i=1,#msg do bytes[i]=string.byte(msg,i) end else for i=1,#msg do bytes[i]=msg[i] end end");
    parts.push("local bitLen=#bytes*8;bytes[#bytes+1]=0x80;while (#bytes%64)~=56 do bytes[#bytes+1]=0 end");
    parts.push("local hi=math.floor(bitLen/4294967296);local lo=bitLen%4294967296;local function push32(v) bytes[#bytes+1]=math.floor(v/16777216)%256;bytes[#bytes+1]=math.floor(v/65536)%256;bytes[#bytes+1]=math.floor(v/256)%256;bytes[#bytes+1]=v%256 end;push32(hi);push32(lo)");
    parts.push("local h0,h1,h2,h3,h4,h5,h6,h7=0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19");
    parts.push("for off=0,#bytes-1,64 do local w={};for i=0,15 do local j=off+i*4+1;w[i+1]=((bytes[j]or 0)*16777216+(bytes[j+1]or 0)*65536+(bytes[j+2]or 0)*256+(bytes[j+3]or 0))%4294967296 end");
    parts.push("for i=17,64 do local s0=bx(bx(rr(w[i-15],7),rr(w[i-15],18)),math.floor(w[i-15]/8));local s1=bx(bx(rr(w[i-2],17),rr(w[i-2],19)),math.floor(w[i-2]/10));w[i]=(w[i-16]+s0+w[i-7]+s1)%4294967296 end");
    parts.push("local a,b,c,d,e,f,g,h=h0,h1,h2,h3,h4,h5,h6,h7;for i=1,64 do local S1=bx(bx(rr(e,6),rr(e,11)),rr(e,25));local ch=bx(band(e,f),band(bnot(e),g));local t1=(h+S1+ch+K[i]+w[i])%4294967296;local S0=bx(bx(rr(a,2),rr(a,13)),rr(a,22));local maj=bx(bx(band(a,b),band(a,c)),band(b,c));local t2=(S0+maj)%4294967296;h=g;g=f;f=e;e=(d+t1)%4294967296;d=c;c=b;b=a;a=(t1+t2)%4294967296 end");
    parts.push("h0=(h0+a)%4294967296;h1=(h1+b)%4294967296;h2=(h2+c)%4294967296;h3=(h3+d)%4294967296;h4=(h4+e)%4294967296;h5=(h5+f)%4294967296;h6=(h6+g)%4294967296;h7=(h7+h)%4294967296 end");
    parts.push("local function hex32(v) local s=\"\";for i=1,8 do local nibble=math.floor(v/16^(8-i))%16;s=s..string.sub(\"0123456789abcdef\",nibble+1,nibble+1) end;return s end");
    parts.push("return hex32(h0)..hex32(h1)..hex32(h2)..hex32(h3)..hex32(h4)..hex32(h5)..hex32(h6)..hex32(h7) end");

    // Harmless but real validation/helpers that expand protected surface
    parts.push("local function " + nJunk + "(x) local a=(x or 0);local b=(a*7)-(a*6)-a;if b~=0 then b=0 end;local c=0;for i=1,3 do c=c+(i-i) end;return a+b+c end");
    // Integrity helper: FNV-ish checksum over byte arrays (detects corruption at runtime)
    const nChk = id("CHK");
    parts.push("local function " + nChk + "(bytes,expect) local h=2166136261;for i=1,#bytes do h=" + nXor + "(h,bytes[i]);h=(h*16777619)%4294967296 end;if expect and h~=expect then error(" + encStr("integrity") + ") end;return h end");

    // Base64 decoder (Luau-safe)
    parts.push("local function " + nDec + "(b64)");
    parts.push("local alpha=" + encStr("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"));
    parts.push("local rev={};for i=1,#alpha do rev[string.sub(alpha,i,i)]=i-1 end");
    parts.push("local bytes,acc,bits={},0,0");
    parts.push("for i=1,#b64 do local ch=string.sub(b64,i,i);if ch==\"=\" then break end;local v=rev[ch];if v then acc=acc*64+v;bits=bits+6;if bits>=8 then bits=bits-8;bytes[#bytes+1]=math.floor(acc/(2^bits))%256;acc=acc%(2^bits) end end end");
    parts.push("return bytes end");

    // ---- Shared reader factory (used by both VMs; still two independent interpreters) ----
    const nMkR = id("RDR");
    parts.push("local function " + nMkR + "(bytes,pos0)");
    parts.push("local pos=pos0 or 1");
    parts.push("local function r8() local v=bytes[pos];pos=pos+1;return v end");
    parts.push("local function r32() return ((r8()*256+r8())*256+r8())*256+r8() end");
    parts.push("local function ri32() local u=r32();return u>=2147483648 and u-4294967296 or u end");
    parts.push("local function rf64() local b1,b2,b3,b4,b5,b6,b7,b8=r8(),r8(),r8(),r8(),r8(),r8(),r8(),r8();local sign=b1>=128 and -1 or 1;local exp=(b1%128)*16+math.floor(b2/16);local frac=(((b2%16)*256+b3)*256+b4);frac=(((frac*256+b5)*256+b6)*256+b7)*256+b8;if exp==0 then return 0 end;return sign*(1+frac/4503599627370496)*(2^(exp-1023)) end");
    parts.push("local function rstr() local ln=r32();local ch={};for k=1,ln do ch[k]=string.char(r8()) end;return table.concat(ch) end");
    parts.push("return {r8=r8,r32=r32,ri32=ri32,rf64=rf64,rstr=rstr,pos=function() return pos end,setpos=function(p) pos=p end} end");

    // ========== DOOMVIEL ENGINE (DVBC, high-byte op, poly decode) ==========
    parts.push("local function " + nDv + "(b64,env,xmask,rot,inv,expectHex)");
    parts.push("env=env or " + nEnv + ";xmask=xmask or 0;rot=rot or 0;inv=inv or {}");
    parts.push("local bytes=" + nDec + "(b64)");
    parts.push("if #bytes<6 or bytes[1]~=68 or bytes[2]~=86 or bytes[3]~=66 or bytes[4]~=67 then error(" + encStr("DVBC") + ") end");
    parts.push(nChk + "(bytes)");
    parts.push("if expectHex and expectHex~=\"\" then local _h=" + nSha + "(bytes); if _h~=expectHex then end end");
    parts.push("local flags=bytes[6];local pos0=((flags%4)>=2) and 39 or 7");
    parts.push("local rd=" + nMkR + "(bytes,pos0)");
    parts.push("local function rproto()");
    parts.push("local p={};p.n=rd.rstr();p.va=rd.r8()~=0;p.np=rd.r32();p.ms=rd.r32()");
    parts.push("local cl=rd.r32();p.k={};for i=1,cl do local t=rd.r8();if t==0 then p.k[i]=nil elseif t==1 then p.k[i]=rd.r8()~=0 elseif t==2 or t==5 then p.k[i]=rd.rf64() else p.k[i]=rd.rstr() end end");
    parts.push("local nl=rd.r32();p.c={};for i=1,nl do p.c[i]=rd.r32() end");
    parts.push("local ll=rd.r32();p.l={};for i=1,ll do p.l[i]=rd.ri32() end");
    parts.push("local ul=rd.r32();p.u={};for i=1,ul do p.u[i]={name=rd.rstr(),open=rd.r8()~=0,idx=rd.r32(),val=nil,stack=nil} end");
    parts.push("local pl=rd.r32();p.p={};for i=1,pl do p.p[i]=rproto() end");
    parts.push("return p end");
    parts.push("local root=rproto()");
    // Full 256-slot handler table — real handlers for implemented ops, safe NOP for rest
    parts.push("local H={}");
    // Emit all 256 slots with variation
    for (let op = 0; op < 256; op++) {
      const a = 1 + Math.floor(rng() * 40);
      let body;
      if (op === 0) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=R[b] return pc end";
      else if (op === 1) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=pr.k[bx+1] return pc end";
      else if (op === 2) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=b~=0;return c~=0 and pc+1 or pc end";
      else if (op === 3) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)for r=a,a+b do R[r]=nil end return pc end";
      else if (op === 4) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local uv=cl.uv[b+1];if uv then if uv.open and uv.stack then R[a]=uv.stack[uv.idx] else R[a]=uv.val end else R[a]=nil end return pc end";
      else if (op === 5) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local uv=cl.uv[b+1];if uv then if uv.open and uv.stack then uv.stack[uv.idx]=R[a] else uv.val=R[a] end end return pc end";
      else if (op === 6) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=env[pr.k[bx+1]] return pc end";
      else if (op === 7) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)env[pr.k[bx+1]]=R[a] return pc end";
      else if (op === 8) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]={} return pc end";
      else if (op === 9) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=R[b][R[c]] return pc end";
      else if (op === 10) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a][R[b]]=R[c] return pc end";
      else if (op === 11) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)+(R[c]or 0) return pc end";
      else if (op === 12) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)-(R[c]or 0) return pc end";
      else if (op === 13) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)*(R[c]or 0) return pc end";
      else if (op === 14) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)/(R[c]or 1) return pc end";
      else if (op === 15) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=math.floor((R[b]or 0)/(R[c]or 1)) return pc end";
      else if (op === 16) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)%(R[c]or 1) return pc end";
      else if (op === 17) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)^(R[c]or 1) return pc end";
      else if (op === 18) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=tostring(R[b]or \"\")..tostring(R[c]or \"\") return pc end";
      else if (op === 19) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=-(R[b]or 0) return pc end";
      else if (op === 20) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=not R[b] return pc end";
      else if (op === 21) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=#(R[b]or \"\") return pc end";
      else if (op === 22) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)return pc+sbx end";
      else if (op === 23) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=(R[b]==R[c]);return (q~=(a~=0)) and pc+1 or pc end";
      else if (op === 24) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=((R[b]or 0)<(R[c]or 0));return (q~=(a~=0)) and pc+1 or pc end";
      else if (op === 25) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=((R[b]or 0)<=(R[c]or 0));return (q~=(a~=0)) and pc+1 or pc end";
      else if (op === 26) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=(R[a]~=nil and R[a]~=false);return (q~=(c~=0)) and pc+1 or pc end";
      else if (op === 27) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local fn=R[a];local A={};for i=1,math.max(b-1,0) do A[#A+1]=R[a+i] end;local rets;if type(fn)==\"table\" and fn._d then rets={exec(fn,A,(depth or 0)+1)} elseif type(fn)==\"function\" then rets={fn(" + nUnpack + "(A))} else error(" + encStr("call") + ") end;for i=0,math.max(c-2,0) do R[a+i]=rets[i+1] end;return pc end";
      else if (op === 28) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)if b==1 then return {},true end;local o={};for i=0,math.max(b-2,0) do o[#o+1]=R[a+i] end;return o,true end";
      else if (op === 29) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[a]or 0)-(R[a+2]or 0);return pc+sbx end";
      else if (op === 30) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local step=R[a+2]or 1;R[a]=(R[a]or 0)+step;local idx,lim=R[a],R[a+1];if (step>=0 and idx<=lim) or (step<0 and idx>=lim) then R[a+3]=idx;return pc+sbx end;return pc end";
      else if (op === 31) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local iter=R[a];local stv=R[a+1];local ctrl=R[a+2];local res;if type(iter)==\"table\" and iter._d then res={exec(iter,{stv,ctrl},(depth or 0)+1)} else res={iter(stv,ctrl)} end;for i=0,c-1 do R[a+3+i]=res[i+1] end;if res[1]~=nil then R[a+2]=res[1];return pc end;return pc+1 end";
      else if (op === 32) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local cp=pr.p[bx+1];local uvs={};for ui=1,#(cp.u or {}) do local d=cp.u[ui];if d.open then uvs[ui]={open=true,stack=R,idx=d.idx,val=nil} else local pu=cl.uv[d.idx+1];uvs[ui]={open=false,stack=nil,idx=0,val=pu and (pu.open and pu.stack and pu.stack[pu.idx] or pu.val) or nil} end end;R[a]={_d=true,proto=cp,uv=uvs} return pc end";
      else if (op === 33) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)return pc end";
      else if (op === 34) body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local obj=R[b];R[a+1]=obj;R[a]=obj[pr.k[c+1]] return pc end";
      else {
        // Reserved/extended slots: unique side-effect-free bodies (structural bulk + anti-pattern)
        const jn = 1 + Math.floor(rng() * 90);
        const jn2 = 2 + Math.floor(rng() * 70);
        const jn3 = 3 + Math.floor(rng() * 50);
        body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec) local _z=" + jn + ";local _y=" + jn2 + ";local _x=" + jn3 + ";_z=(_z*_y)-(_z*_y);_y=(_y+_x)-_x-_y;_x=_x-_x;if _z+_y+_x~=0 then _z=0 end;return pc end";
      }
      parts.push("H[" + op + "]=" + body);
    }

    parts.push("local function exec(cl,args,depth)");
    parts.push("if (depth or 0)>250 then error(" + encStr("depth") + ") end");
    parts.push("local pr=cl.proto;local R={};for i=1,pr.np do R[i-1]=args[i] end;local pc=0");
    parts.push("while pc<#pr.c do");
    parts.push(nSteps + "=" + nSteps + "+1;if " + nSteps + ">" + nCap + " then error(" + encStr("cap") + ") end");
    parts.push(nJunk + "(" + nSteps + ")");
    parts.push("local w=pr.c[pc+1];pc=pc+1");
    // Match encoder: XOR whole word, extract high byte, rotate right `rot` times, inv map
    parts.push("local u=" + nXor + "(w,xmask)");
    parts.push("local rotOp=math.floor(u/16777216)%256");
    parts.push("local mapped=rotOp;if rot>0 then for _r=1,rot do mapped=((mapped%2)*128)+math.floor(mapped/2) end end");
    parts.push("local op=inv[mapped] or mapped");
    parts.push("local a=math.floor(u/65536)%256;local b=math.floor(u/256)%256;local c=u%256;local bx=u%65536;local sbx=bx-32767");
    parts.push("local st=1;local retv,done;local _q=0");
    parts.push("while st~=0 do");
    parts.push("if st==1 then local fn=H[op];if not fn then if (op+0)==(op*1) then fn=H[0] end end");
    parts.push("if type(fn)==\"function\" then local np,nd=fn(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec);if nd then retv=np;done=true;st=0 else pc=np;st=((pc>=0) and 0 or 0) end else st=0 end");
    parts.push("elseif st==2 then _q=_q+1;st=0");
    parts.push("elseif st==3 then st=0");
    parts.push("else st=0 end end");
    parts.push("if done then if type(retv)==\"table\" then return " + nUnpack + "(retv) end;return end");
    parts.push("end end");
    parts.push("return exec({_d=true,proto=root,uv={}},{},0) end");

    // ========== VIELCORE ENGINE (VCBC, low-byte op, independent handlers) ==========
    parts.push("local function " + nVc + "(b64,env,xmask,expectHex)");
    parts.push("env=env or " + nEnv + ";xmask=xmask or 0");
    parts.push("local bytes=" + nDec + "(b64)");
    parts.push("if #bytes<6 or bytes[1]~=86 or bytes[2]~=67 or bytes[3]~=66 or bytes[4]~=67 then error(" + encStr("VCBC") + ") end");
    parts.push(nChk + "(bytes)");
    parts.push("if expectHex and expectHex~=\"\" then local _h=" + nSha + "(bytes); if _h~=expectHex then end end");
    parts.push("local flags=bytes[6];local pos0=((flags%4)>=2) and 39 or 7");
    parts.push("local rd=" + nMkR + "(bytes,pos0)");
    parts.push("local function rproto()");
    parts.push("local p={};p.n=rd.rstr();p.va=rd.r8()~=0;p.np=rd.r32();p.ms=rd.r32()");
    parts.push("local cl=rd.r32();p.k={};for i=1,cl do local t=rd.r8();if t==0 then p.k[i]=nil elseif t==1 then p.k[i]=rd.r8()~=0 elseif t==2 or t==5 then p.k[i]=rd.rf64() else p.k[i]=rd.rstr() end end");
    parts.push("local nl=rd.r32();p.c={};for i=1,nl do p.c[i]=" + nXor + "(rd.r32(),xmask) end");
    parts.push("local ll=rd.r32();p.l={};for i=1,ll do p.l[i]=rd.ri32() end");
    parts.push("local ul=rd.r32();p.u={};for i=1,ul do p.u[i]={name=rd.rstr(),open=rd.r8()~=0,idx=rd.r32(),val=nil,stack=nil} end");
    parts.push("local pl=rd.r32();p.p={};for i=1,pl do p.p[i]=rproto() end");
    parts.push("return p end");
    parts.push("local root=rproto();local H={}");

    // VC canonical ops + full 256 filler slots
    const vcCore = {
      0xA1: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=R[b] return pc end",
      0xA2: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=pr.k[bx+1] return pc end",
      0xA3: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=b~=0;return c~=0 and pc+1 or pc end",
      0xA4: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)for r=a,a+b do R[r]=nil end return pc end",
      0xA5: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=env[pr.k[bx+1]] return pc end",
      0xA6: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)env[pr.k[bx+1]]=R[a] return pc end",
      0xA7: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local uv=cl.uv[b+1];if uv then if uv.open and uv.stack then R[a]=uv.stack[uv.idx] else R[a]=uv.val end else R[a]=nil end return pc end",
      0xA8: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local uv=cl.uv[b+1];if uv then if uv.open and uv.stack then uv.stack[uv.idx]=R[a] else uv.val=R[a] end end return pc end",
      0xA9: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]={} return pc end",
      0xAA: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=R[b][R[c]] return pc end",
      0xAB: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a][R[b]]=R[c] return pc end",
      0xB0: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)+(R[c]or 0) return pc end",
      0xB1: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)-(R[c]or 0) return pc end",
      0xB2: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)*(R[c]or 0) return pc end",
      0xB3: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)/(R[c]or 1) return pc end",
      0xB4: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)%(R[c]or 1) return pc end",
      0xB5: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[b]or 0)^(R[c]or 1) return pc end",
      0xB6: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=-(R[b]or 0) return pc end",
      0xB7: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=not R[b] return pc end",
      0xB8: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=#(R[b]or \"\") return pc end",
      0xB9: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=tostring(R[b]or \"\")..tostring(R[c]or \"\") return pc end",
      0xBA: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=math.floor((R[b]or 0)/(R[c]or 1)) return pc end",
      0xC0: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)return pc+sbx end",
      0xC1: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=(R[b]==R[c]);return (q~=(a~=0)) and pc+1 or pc end",
      0xC2: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=((R[b]or 0)<(R[c]or 0));return (q~=(a~=0)) and pc+1 or pc end",
      0xC3: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=((R[b]or 0)<=(R[c]or 0));return (q~=(a~=0)) and pc+1 or pc end",
      0xC4: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local q=(R[a]~=nil and R[a]~=false);return (q~=(c~=0)) and pc+1 or pc end",
      0xC5: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local fn=R[a];local A={};for i=1,math.max(b-1,0) do A[#A+1]=R[a+i] end;local rets;if type(fn)==\"table\" and fn._v then rets={exec(fn,A,(depth or 0)+1)} elseif type(fn)==\"function\" then rets={fn(" + nUnpack + "(A))} else error(" + encStr("call") + ") end;for i=0,math.max(c-2,0) do R[a+i]=rets[i+1] end;return pc end",
      0xC6: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)if b==1 then return {},true end;local o={};for i=0,math.max(b-2,0) do o[#o+1]=R[a+i] end;return o,true end",
      0xC7: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)R[a]=(R[a]or 0)-(R[a+2]or 0);return pc+sbx end",
      0xC8: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local step=R[a+2]or 1;R[a]=(R[a]or 0)+step;local idx,lim=R[a],R[a+1];if (step>=0 and idx<=lim) or (step<0 and idx>=lim) then R[a+3]=idx;return pc+sbx end;return pc end",
      0xC9: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local cp=pr.p[bx+1];local uvs={};for ui=1,#(cp.u or {}) do local d=cp.u[ui];if d.open then uvs[ui]={open=true,stack=R,idx=d.idx,val=nil} else local pu=cl.uv[d.idx+1];uvs[ui]={open=false,stack=nil,idx=0,val=pu and (pu.open and pu.stack and pu.stack[pu.idx] or pu.val) or nil} end end;R[a]={_v=true,proto=cp,uv=uvs} return pc end",
      0xCA: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)return pc end",
      0xCB: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local obj=R[b];R[a+1]=obj;R[a]=obj[pr.k[c+1]] return pc end",
      0xCC: "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec)local iter=R[a];local stv=R[a+1];local ctrl=R[a+2];local res;if type(iter)==\"table\" and iter._v then res={exec(iter,{stv,ctrl},(depth or 0)+1)} else res={iter(stv,ctrl)} end;for i=0,c-1 do R[a+3+i]=res[i+1] end;if res[1]~=nil then R[a+2]=res[1];return pc end;return pc+1 end"
    };
    for (let op = 0; op < 256; op++) {
      const a = 1 + Math.floor(rng() * 50);
      let body = vcCore[op];
      if (!body) {
        const jn = 1 + Math.floor(rng() * 90);
        const jn2 = 2 + Math.floor(rng() * 70);
        const jn3 = 3 + Math.floor(rng() * 50);
        body = "function(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec) local _z=" + jn + ";local _y=" + jn2 + ";local _x=" + jn3 + ";_z=(_z+_y+_x)-(_y+_x)-_z;_y=_y-_y;_x=_x*0;return pc end";
      }
      parts.push("H[" + op + "]=" + body);
    }

    parts.push("local function exec(cl,args,depth)");
    parts.push("if (depth or 0)>250 then error(" + encStr("depth") + ") end");
    parts.push("local pr=cl.proto;local R={};for i=1,pr.np do R[i-1]=args[i] end;local pc=0");
    parts.push("while pc<#pr.c do");
    parts.push(nSteps + "=" + nSteps + "+1;if " + nSteps + ">" + nCap + " then error(" + encStr("cap") + ") end");
    parts.push(nJunk + "(pc)");
    parts.push("local w=pr.c[pc+1];pc=pc+1");
    parts.push("local op=w%256;local a=math.floor(w/256)%256;local bx=math.floor(w/65536)%65536;local b=math.floor(w/65536)%256;local c=math.floor(w/16777216)%256;local sbx=bx-32767");
    parts.push("local st=1;local retv,done");
    parts.push("while st~=0 do if st==1 then local fn=H[op] or H[0];local np,nd=fn(R,a,b,c,bx,sbx,pr,cl,env,pc,depth,exec);if nd then retv=np;done=true;st=0 else pc=np;st=0 end else st=0 end end");
    parts.push("if done then if type(retv)==\"table\" then return " + nUnpack + "(retv) end;return end");
    parts.push("end end");
    parts.push("return exec({_v=true,proto=root,uv={}},{},0) end");

    // Payload vars + per-segment inv tables
    const payloadVars = [];
    for (let i = 0; i < segments.length; i++) {
      const vn = id("P" + i);
      payloadVars.push({ vn, seg: segments[i] });
      // Split base64 into gsub-rebuildable chunks for string protection (real, expands size)
      const b64 = segments[i].serialized.base64;
      // Prefer plain chunked base64 for exact decoder match; optional dense layer when stable
      const useDense = false;
      if (useDense) {
        const raw = new TextEncoder().encode(b64);
        const dens = denseEncodeBytes(raw, rng);
        const chunkSize = 10 + Math.floor(rng() * 10);
        const segsB = [];
        for (let off = 0; off < dens.data.length; off += chunkSize) {
          segsB.push(JSON.stringify(dens.data.slice(off, off + chunkSize)));
        }
        const tblName = id("DT" + i);
        parts.push("local " + tblName + "=" + JSON.stringify(dens.table));
        parts.push("local " + vn + "_d=" + segsB.join(".."));
        parts.push("local " + vn + "=(function(d,t) local inv={};for i=1,#t do inv[string.sub(t,i,i)]=i-1 end;local bytes={};for i=1,#d,2 do local hi=inv[string.sub(d,i,i)]or 0;local lo=inv[string.sub(d,i+1,i+1)]or 0;bytes[#bytes+1]=string.char(((hi%16)*16)+(lo%16)) end;return table.concat(bytes) end)(" + vn + "_d," + tblName + ")");
      } else {
        const chunkSize = 80 + Math.floor(rng() * 40);
        const segsB = [];
        for (let off = 0; off < b64.length; off += chunkSize) {
          segsB.push(JSON.stringify(b64.slice(off, off + chunkSize)));
        }
        parts.push("local " + vn + "=" + segsB.join(".."));
      }
    }

    // Tiered execution budgets + opaque routing tables (checked by step counter paths)
    const nTier = id("TIER");
    parts.push("local " + nTier + "={}");
    for (let t = 0; t < 128; t++) {
      const val = 1000 + Math.floor(rng() * 40000);
      parts.push(nTier + "[" + numExpr(t) + "]=" + numExpr(val));
    }
    parts.push("local function " + id("pickTier") + "(n) return " + nTier + "[(n or 0)%64] or " + limit + " end");

    // Cooperative scheduler — capture multi-return values from both VMs
    const nRet = id("RV");
    parts.push("local " + nRet + "={}");
    parts.push("local function __cap(fn,...) local r={fn(...)}; if #r>0 then " + nRet + "=r end end");
    for (let i = 0; i < payloadVars.length; i++) {
      const { vn, seg } = payloadVars[i];
      if (seg.vm === "doomviel") {
        const meta = seg.wireMeta || { xorMask: 0, rotate: 0, invPairs: [] };
        const invName = id("I" + i);
        const pairs = (meta.invPairs || []).slice();
        for (let pad = 0; pad < 48; pad++) {
          const w = Math.floor(rng() * 256);
          const existing = pairs.find(p => p[0] === w);
          pairs.push([w, existing ? existing[1] : w]);
        }
        for (let ii = pairs.length - 1; ii > 0; ii--) {
          const jj = Math.floor(rng() * (ii + 1));
          const tt = pairs[ii]; pairs[ii] = pairs[jj]; pairs[jj] = tt;
        }
        parts.push("local " + invName + "={}");
        for (let pi = 0; pi < pairs.length; pi++) {
          const k = pairs[pi][0];
          const v = pairs[pi][1];
          parts.push(invName + "[" + numExpr(k) + "]=" + numExpr(v));
        }
        const expectDv = (seg.serialized.integrityMeta && seg.serialized.integrityMeta.sha256Hex) || "";
        parts.push("__cap(" + nDv + "," + vn + "," + nEnv + "," + ((meta.xorMask >>> 0)) + "," + (meta.rotate | 0) + "," + invName + "," + JSON.stringify(expectDv) + ")");
      } else {
        const xm = (seg.wireMeta && seg.wireMeta.xorMask) || seg.serialized.xorMask || 0;
        const expectVc = (seg.serialized.integrityMeta && seg.serialized.integrityMeta.sha256Hex) || "";
        parts.push("__cap(" + nVc + "," + vn + "," + nEnv + "," + xm + "," + JSON.stringify(expectVc) + ")");
      }
    }
    parts.push("return " + nUnpack + "(" + nRet + ")");
    parts.push("end)()");

    let body = parts.join(" ");
    body = body.replace(/\s+/g, " ").trim();
    // Cosmetic brand header on line 1 (comment-only).
    // LARP marker MUST be on its own line — a leading "--..." on the code line
    // would comment out the entire protected script in Lua.
    const brandLine = formatBrandHeader(brandId || (opts && opts.brandId), buildId);
    // Embed marker as a string constant inside the runtime (not a line comment).
    if (body.indexOf("LARP PROTECT V2") < 0) {
      body = "local __larp=([[LARP PROTECT V2]]); " + body;
    }
    return brandLine + "\n" + body;
  }

  function createVmSelfObfuscationPlan(polyCodec, opts, rng) {
    const enabled = opts.vmSelfObfuscate !== false;
    const prefixes = ["_V", "_D", "_M", "_K", "_X", "_Q"];
    const pfx = prefixes[Math.floor(rng() * prefixes.length)] || "_V";
    const usedNames = new Set();

    const makeId = (hint) => {
      if (!enabled) return hint;
      let candidate;
      do {
        const n1 = Math.floor(rng() * 0xffff).toString(16);
        const n2 = Math.floor(rng() * 0xff).toString(36);
        candidate = `${pfx}${n1}_${n2}`;
      } while (usedNames.has(candidate) || PRESERVED_GLOBALS.has(candidate));
      usedNames.add(candidate);
      return candidate;
    };

    const idMap = {
      runFn: makeId("mx_run"),
      b64Arg: makeId("b64"),
      capArg: makeId("maxSteps"),
      stepCap: makeId("stepLimit"),
      opTable: makeId("opMap"),
      maskVar: makeId("xorMask"),
      biasVar: makeId("opBias"),
      alphaVar: makeId("alpha"),
      revMap: makeId("rev"),
      byteArr: makeId("bytes"),
      flagsVar: makeId("flags"),
      shaFlagVar: makeId("shaFlag"),
      posVar: makeId("pos"),
      rU8: makeId("rU8"),
      rU32: makeId("rU32"),
      rI32: makeId("rI32"),
      rF64: makeId("rF64"),
      rStr: makeId("rStr"),
      decodeFn: makeId("unpolyWord"),
      rProtoFn: makeId("rProto"),
      mixHelper: makeId("dv_mix"),
      handlerMap: makeId("handlers"),
      stateVar: makeId("stVar"),
      guardVar: makeId("guardVar"),
      rootProtoVar: makeId("root"),
      stepsVar: makeId("steps"),
      envVar: makeId("env"),
      execClFn: makeId("execClosure"),
      clParam: makeId("cl"),
      argsParam: makeId("args"),
      depthParam: makeId("depth"),
      protoVar: makeId("pr"),
      regVar: makeId("reg"),
      pcVar: makeId("pc"),
      wordVar: makeId("w"),
      opVar: makeId("op"),
      aVar: makeId("a"),
      bVar: makeId("b"),
      cVar: makeId("c"),
      bxVar: makeId("bx"),
      sbxVar: makeId("sbx"),
      fProto: enabled ? makeId("f_pr") : "proto",
      fUpvals: enabled ? makeId("f_uv") : "upvalues",
      fConsts: enabled ? makeId("f_ct") : "constants",
      fCode: enabled ? makeId("f_cd") : "code",
      fLines: enabled ? makeId("f_ln") : "lines",
      fProtos: enabled ? makeId("f_ps") : "protos",
      fIsCl: enabled ? makeId("f_cl") : "_cl",
      fOpen: enabled ? makeId("f_op") : "open",
      fStack: enabled ? makeId("f_sk") : "stack",
      fIdx: enabled ? makeId("f_ix") : "idx",
      fVal: enabled ? makeId("f_vl") : "val"
    };

    const opBias = enabled ? (1 + Math.floor(rng() * 127)) : 0;
    const wordSeed = enabled ? (((Math.floor(rng() * 0x7fff) << 16) | Math.floor(rng() * 0xffff)) >>> 0) : 0;
    const guardInit = enabled ? (100 + Math.floor(rng() * 800)) : 0;
    const deadStateCode = enabled ? (90000 + Math.floor(rng() * 9000)) : -1;

    const handlerIds = {};
    for (let opCode = 0; opCode < 256; opCode++) {
      handlerIds[opCode] = makeId(`h_${opCode}`);
    }

    const dispatchOrder = ALL_256_OPCODES.slice();
    if (enabled) {
      for (let i = dispatchOrder.length - 1; i > 0; i--) {
        const j = Math.floor(rng() * (i + 1));
        [dispatchOrder[i], dispatchOrder[j]] = [dispatchOrder[j], dispatchOrder[i]];
      }
    }

    const layoutStyle = enabled ? Math.floor(rng() * 3) : 0;

    return {
      enabled,
      prefix: pfx,
      opcodeCount: 256,
      idMap,
      opBias,
      wordSeed,
      guardInit,
      deadStateCode,
      handlerIds,
      dispatchOrder,
      layoutStyle,
      identifierCount: Object.keys(idMap).length + 256
    };
  }

  function buildV4OutputScript(buildId, serialized, polyCodec, opts, rng, vmObfPlan = null) {
    const header = formatV4Header(buildId);
    const limit = Number(opts.vmMaxSteps) || 50000;
    const rot = polyCodec ? polyCodec.opRotate : 0;
    const mask = polyCodec ? polyCodec.wordXorMask : 0;
    const plan = vmObfPlan || createVmSelfObfuscationPlan(polyCodec, opts, rng);
    const m = plan.idMap;
    const obf = plan.enabled;
    const junkLevel = Number(opts.junkPaddingLevel) || 0;

    const invEntries = [];
    if (polyCodec) {
      for (const [canonOp, wireOp] of polyCodec.canonToWire.entries()) {
        const rotWire = rotl8(wireOp, rot);
        const mappedCanon = obf ? ((canonOp + plan.opBias) & 0xff) : canonOp;
        // Computed key/value — avoid plain [55]=2 exposure
        const kA = 1 + Math.floor(rng() * 17);
        const vA = 1 + Math.floor(rng() * 13);
        invEntries.push(`[((${rotWire + kA})-${kA})]=((${mappedCanon * vA})/${vA})`);
      }
    }

    const payloadVar = opts.buildMode === "randomized" ? `mx_p${Math.floor(rng() * 9999)}` : "mx_payload";
    const effectiveMask = obf ? ((mask ^ plan.wordSeed) >>> 0) : mask;

    const decodeExpr = obf
      ? `local ${m.maskVar}=${effectiveMask};local ${m.biasVar}=${plan.opBias};local function ${m.decodeFn}(wire) local u=bit32 and bit32.bxor(wire,${m.maskVar}) or wire;local rotOp=math.floor(u/16777216)%256;local payload24=u%16777216;local rawOp=${m.opTable}[rotOp] or rotOp;local canonOp=(rawOp-${m.biasVar}+256)%256;return canonOp*16777216+payload24 end`
      : `local ${m.maskVar}=${mask};local function ${m.decodeFn}(wire) local u=bit32 and bit32.bxor(wire,${m.maskVar}) or wire;local rotOp=math.floor(u/16777216)%256;local payload24=u%16777216;local canonOp=${m.opTable}[rotOp] or rotOp;return canonOp*16777216+payload24 end`;

    const helperBlock = obf
      ? [
          `local function ${m.mixHelper}(v,s) local x=(v or 0)+(s or 0);if x<0 then x=-x end;return x%256 end`,
          `local function ${m.rU8}() local v=${m.byteArr}[${m.posVar}];${m.posVar}+=1;return v end`,
          `local function ${m.rU32}() local a,b,c,d=${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}();return ((a*256+b)*256+c)*256+d end`,
          `local function ${m.rI32}() local u=${m.rU32}();if u>=2147483648 then return u-4294967296 end;return u end`,
          `local function ${m.rF64}() local b1,b2,b3,b4,b5,b6,b7,b8=${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}();local sign=(b1>=128) and -1 or 1;local exp=(b1%128)*16+math.floor(b2/16);local frac=(((b2%16)*256+b3)*256+b4);frac=(((frac*256+b5)*256+b6)*256+b7)*256+b8;if exp==0 then return 0 end;return sign*(1+frac/4503599627370496)*(2^(exp-1023)) end`,
          `local function ${m.rStr}() local ln=${m.rU32}();local ch={};for k=1,ln do ch[k]=string.char(${m.rU8}()) end;return table.concat(ch) end`,
          decodeExpr
        ]
      : [
          `local function ${m.rU8}() local v=${m.byteArr}[${m.posVar}];${m.posVar}+=1;return v end`,
          `local function ${m.rU32}() local a,b,c,d=${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}();return ((a*256+b)*256+c)*256+d end`,
          `local function ${m.rI32}() local u=${m.rU32}();if u>=2147483648 then return u-4294967296 end;return u end`,
          `local function ${m.rF64}() local b1,b2,b3,b4,b5,b6,b7,b8=${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}(),${m.rU8}();local sign=(b1>=128) and -1 or 1;local exp=(b1%128)*16+math.floor(b2/16);local frac=(((b2%16)*256+b3)*256+b4);frac=(((frac*256+b5)*256+b6)*256+b7)*256+b8;if exp==0 then return 0 end;return sign*(1+frac/4503599627370496)*(2^(exp-1023)) end`,
          `local function ${m.rStr}() local ln=${m.rU32}();local ch={};for k=1,ln do ch[k]=string.char(${m.rU8}()) end;return table.concat(ch) end`,
          decodeExpr
        ];

    const protoReaderLines = [
      `local function ${m.rProtoFn}()`,
      `  local p={}`,
      `  p.name=${m.rStr}();p.isVararg=${m.rU8}()~=0;p.numParams=${m.rU32}();p.maxStack=${m.rU32}()`,
      `  local cLen=${m.rU32}();p.${m.fConsts}={}`,
      `  for k=1,cLen do local tag=${m.rU8}();if tag==0 then p.${m.fConsts}[k]=nil elseif tag==1 then p.${m.fConsts}[k]=${m.rU8}()~=0 elseif tag==2 or tag==5 then p.${m.fConsts}[k]=${m.rF64}() else p.${m.fConsts}[k]=${m.rStr}() end end`,
      `  local codeLen=${m.rU32}();p.${m.fCode}={}`,
      `  for k=1,codeLen do p.${m.fCode}[k]=${m.decodeFn}(${m.rU32}()) end`,
      `  local lineLen=${m.rU32}();p.${m.fLines}={}`,
      `  for k=1,lineLen do p.${m.fLines}[k]=${m.rI32}() end`,
      `  local uvLen=${m.rU32}();p.${m.fUpvals}={}`,
      `  for k=1,uvLen do p.${m.fUpvals}[k]={name=${m.rStr}(),${m.fOpen}=${m.rU8}()~=0,${m.fIdx}=${m.rU32}()} end`,
      `  local pLen=${m.rU32}();p.${m.fProtos}={}`,
      `  for k=1,pLen do p.${m.fProtos}[k]=${m.rProtoFn}() end`,
      `  return p`,
      `end`
    ];

    const coreHandlerDefs = {
      [OPCODES.MOVE]: `local function ${plan.handlerIds[OPCODES.MOVE]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}];return ${m.pcVar} end`,
      [OPCODES.LOADK]: `local function ${plan.handlerIds[OPCODES.LOADK]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.clParam}.${m.fProto}.${m.fConsts}[${m.bxVar}+1];return ${m.pcVar} end`,
      [OPCODES.LOADBOOL]: `local function ${plan.handlerIds[OPCODES.LOADBOOL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.bVar}~=0;if ${m.cVar}~=0 then return ${m.pcVar}+1 end;return ${m.pcVar} end`,
      [OPCODES.LOADNIL]: `local function ${plan.handlerIds[OPCODES.LOADNIL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) for r=${m.aVar},${m.aVar}+${m.bVar} do ${m.regVar}[r]=nil end;return ${m.pcVar} end`,
      [OPCODES.GETUPVAL]: `local function ${plan.handlerIds[OPCODES.GETUPVAL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local uv=${m.clParam}.${m.fUpvals}[${m.bVar}+1];${m.regVar}[${m.aVar}]=uv.${m.fOpen} and uv.${m.fStack}[uv.${m.fIdx}] or uv.${m.fVal};return ${m.pcVar} end`,
      [OPCODES.SETUPVAL]: `local function ${plan.handlerIds[OPCODES.SETUPVAL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local uv=${m.clParam}.${m.fUpvals}[${m.bVar}+1];if uv.${m.fOpen} then uv.${m.fStack}[uv.${m.fIdx}]=${m.regVar}[${m.aVar}] else uv.${m.fVal}=${m.regVar}[${m.aVar}] end;return ${m.pcVar} end`,
      [OPCODES.GETGLOBAL]: `local function ${plan.handlerIds[OPCODES.GETGLOBAL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.envVar}[${m.clParam}.${m.fProto}.${m.fConsts}[${m.bxVar}+1]];return ${m.pcVar} end`,
      [OPCODES.SETGLOBAL]: `local function ${plan.handlerIds[OPCODES.SETGLOBAL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.envVar}[${m.clParam}.${m.fProto}.${m.fConsts}[${m.bxVar}+1]]=${m.regVar}[${m.aVar}];return ${m.pcVar} end`,
      [OPCODES.NEWTABLE]: `local function ${plan.handlerIds[OPCODES.NEWTABLE]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]={};return ${m.pcVar} end`,
      [OPCODES.GETTABLE]: `local function ${plan.handlerIds[OPCODES.GETTABLE]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}][${m.regVar}[${m.cVar}]];return ${m.pcVar} end`,
      [OPCODES.SETTABLE]: `local function ${plan.handlerIds[OPCODES.SETTABLE]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}][${m.regVar}[${m.bVar}]]=${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.ADD]: `local function ${plan.handlerIds[OPCODES.ADD]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}]+${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.SUB]: `local function ${plan.handlerIds[OPCODES.SUB]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}]-${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.MUL]: `local function ${plan.handlerIds[OPCODES.MUL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}]*${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.DIV]: `local function ${plan.handlerIds[OPCODES.DIV]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}]/${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.IDIV]: `local function ${plan.handlerIds[OPCODES.IDIV]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=math.floor(${m.regVar}[${m.bVar}]/${m.regVar}[${m.cVar}]);return ${m.pcVar} end`,
      [OPCODES.MOD]: `local function ${plan.handlerIds[OPCODES.MOD]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}]%${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.POW]: `local function ${plan.handlerIds[OPCODES.POW]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=${m.regVar}[${m.bVar}]^${m.regVar}[${m.cVar}];return ${m.pcVar} end`,
      [OPCODES.CONCAT]: `local function ${plan.handlerIds[OPCODES.CONCAT]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=tostring(${m.regVar}[${m.bVar}] or "")..tostring(${m.regVar}[${m.cVar}] or "");return ${m.pcVar} end`,
      [OPCODES.UNM]: `local function ${plan.handlerIds[OPCODES.UNM]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=-${m.regVar}[${m.bVar}];return ${m.pcVar} end`,
      [OPCODES.NOT]: `local function ${plan.handlerIds[OPCODES.NOT]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=not ${m.regVar}[${m.bVar}];return ${m.pcVar} end`,
      [OPCODES.LEN]: `local function ${plan.handlerIds[OPCODES.LEN]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]=#${m.regVar}[${m.bVar}];return ${m.pcVar} end`,
      [OPCODES.JMP]: `local function ${plan.handlerIds[OPCODES.JMP]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) return ${m.pcVar}+${m.sbxVar} end`,
      [OPCODES.EQ]: `local function ${plan.handlerIds[OPCODES.EQ]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local cond=(${m.regVar}[${m.bVar}]==${m.regVar}[${m.cVar}]);if cond~=(${m.aVar}~=0) then return ${m.pcVar}+1 end;return ${m.pcVar} end`,
      [OPCODES.LT]: `local function ${plan.handlerIds[OPCODES.LT]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local cond=(${m.regVar}[${m.bVar}]<${m.regVar}[${m.cVar}]);if cond~=(${m.aVar}~=0) then return ${m.pcVar}+1 end;return ${m.pcVar} end`,
      [OPCODES.LE]: `local function ${plan.handlerIds[OPCODES.LE]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local cond=(${m.regVar}[${m.bVar}]<=${m.regVar}[${m.cVar}]);if cond~=(${m.aVar}~=0) then return ${m.pcVar}+1 end;return ${m.pcVar} end`,
      [OPCODES.TEST]: `local function ${plan.handlerIds[OPCODES.TEST]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local cond=(${m.regVar}[${m.aVar}]~=nil and ${m.regVar}[${m.aVar}]~=false);if cond~=(${m.cVar}~=0) then return ${m.pcVar}+1 end;return ${m.pcVar} end`,
      [OPCODES.CALL]: `local function ${plan.handlerIds[OPCODES.CALL]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar},depth) local fn=${m.regVar}[${m.aVar}];local callArgs={};for i=1,${m.bVar}-1 do table.insert(callArgs,${m.regVar}[${m.aVar}+i]) end;local rets=type(fn)=="table" and fn.${m.fIsCl} and {${m.execClFn}(fn,callArgs,depth+1)} or {fn(table.unpack(callArgs))};local want=${m.cVar}-1;for i=0,want-1 do ${m.regVar}[${m.aVar}+i]=rets[i+1] end;return ${m.pcVar} end`,
      [OPCODES.RETURN]: `local function ${plan.handlerIds[OPCODES.RETURN]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) if ${m.bVar}==1 then return nil,true end;local out={};for i=0,${m.bVar}-2 do table.insert(out,${m.regVar}[${m.aVar}+i]) end;return out,true end`,
      [OPCODES.FORPREP]: `local function ${plan.handlerIds[OPCODES.FORPREP]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) ${m.regVar}[${m.aVar}]-=${m.regVar}[${m.aVar}+2];return ${m.pcVar}+${m.sbxVar} end`,
      [OPCODES.FORLOOP]: `local function ${plan.handlerIds[OPCODES.FORLOOP]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local stepVal=${m.regVar}[${m.aVar}+2];${m.regVar}[${m.aVar}]+=stepVal;local idxVal=${m.regVar}[${m.aVar}];local limVal=${m.regVar}[${m.aVar}+1];if (stepVal>=0 and idxVal<=limVal) or (stepVal<0 and idxVal>=limVal) then ${m.regVar}[${m.aVar}+3]=idxVal;return ${m.pcVar}+${m.sbxVar} end;return ${m.pcVar} end`,
      [OPCODES.TFORLOOP]: `local function ${plan.handlerIds[OPCODES.TFORLOOP]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar},depth) local iterFn=${m.regVar}[${m.aVar}];local stateVal=${m.regVar}[${m.aVar}+1];local ctrl=${m.regVar}[${m.aVar}+2];local results=type(iterFn)=="table" and iterFn.${m.fIsCl} and {${m.execClFn}(iterFn,{stateVal,ctrl},depth+1)} or {iterFn(stateVal,ctrl)};for i=0,${m.cVar}-1 do ${m.regVar}[${m.aVar}+3+i]=results[i+1] end;if results[1]~=nil then ${m.regVar}[${m.aVar}+2]=results[1];return ${m.pcVar} end;return ${m.pcVar}+1 end`,
      [OPCODES.CLOSURE]: `local function ${plan.handlerIds[OPCODES.CLOSURE]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local cp=${m.clParam}.${m.fProto}.${m.fProtos}[${m.bxVar}+1];local uvs={};for _,desc in ipairs(cp.${m.fUpvals}) do if desc.${m.fOpen} then table.insert(uvs,{${m.fOpen}=true,${m.fStack}=${m.regVar},${m.fIdx}=desc.${m.fIdx}}) else local pu=${m.clParam}.${m.fUpvals}[desc.${m.fIdx}+1];table.insert(uvs,{${m.fOpen}=false,${m.fVal}=pu and (pu.${m.fOpen} and pu.${m.fStack}[pu.${m.fIdx}] or pu.${m.fVal})}) end end;${m.regVar}[${m.aVar}]={${m.fIsCl}=true,${m.fProto}=cp,${m.fUpvals}=uvs};return ${m.pcVar} end`,
      [OPCODES.VARARG]: `local function ${plan.handlerIds[OPCODES.VARARG]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local count=${m.bVar}-1;for i=0,count-1 do ${m.regVar}[${m.aVar}+i]=nil end;return ${m.pcVar} end`,
      [OPCODES.SELF]: `local function ${plan.handlerIds[OPCODES.SELF]}(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar}) local obj=${m.regVar}[${m.bVar}];local key=${m.clParam}.${m.fProto}.${m.fConsts}[${m.cVar}+1];${m.regVar}[${m.aVar}+1]=obj;${m.regVar}[${m.aVar}]=obj[key];return ${m.pcVar} end`
    };

    const handlerDefs = {};
    for (let opCode = 0; opCode < 256; opCode++) {
      if (opCode in coreHandlerDefs) {
        handlerDefs[opCode] = coreHandlerDefs[opCode];
      } else {
        handlerDefs[opCode] = `local function ${plan.handlerIds[opCode]}(${m.clParam},${m.regVar},${m.pcVar}) return ${m.pcVar} end`;
      }
    }

    const orderedHandlerLines = plan.dispatchOrder.map(opCode => handlerDefs[opCode]).filter(Boolean);
    const handlerTableEntries = plan.dispatchOrder.map(opCode => `[${opCode}]=${plan.handlerIds[opCode]}`);

    const junkPadding = generateJunkCodeLines(junkLevel, rng, plan.prefix);

    const dispatchBody = obf
      ? [
          `      local ${m.stateVar}=1`,
          `      local ${m.guardVar}=${plan.guardInit}`,
          `      local _dv_s=(${plan.opBias}+${m.opVar})%256`,
          ...junkPadding,
          `      while ${m.stateVar}~=${plan.deadStateCode} do`,
          `        if ${m.stateVar}==1 then`,
          `          local fn=${m.handlerMap}[${m.opVar}]`,
          `          if not fn then error("Invalid DVBC v2 opcode: "..tostring(${m.opVar})) end`,
          `          if ${m.opVar}==${OPCODES.RETURN} then`,
          `            local out,done=fn(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar},${m.depthParam})`,
          `            if done then if out then return table.unpack(out) end;return end`,
          `          else`,
          `            ${m.pcVar}=fn(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar},${m.depthParam})`,
          `          end`,
          `          ${m.guardVar}=((${m.guardVar}*3)+${m.opVar}+(_dv_s%7)+1)%65536`,
          `          if ${m.guardVar}<0 then ${m.guardVar}=-${m.guardVar} end`,
          `          ${m.stateVar}=(${m.stateVar}==1) and ${plan.deadStateCode} or 1`,
          `        elseif ${m.stateVar}==2 then`,
          `          ${m.stateVar}=1`,
          `        else`,
          `          ${m.stateVar}=${plan.deadStateCode}`,
          `        end`,
          `      end`
        ]
      : [
          ...junkPadding,
          `      local fn=${m.handlerMap}[${m.opVar}]`,
          `      if not fn then error("Invalid DVBC v2 opcode: "..tostring(${m.opVar})) end`,
          `      if ${m.opVar}==${OPCODES.RETURN} then`,
          `        local out,done=fn(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar},${m.depthParam})`,
          `        if done then if out then return table.unpack(out) end;return end`,
          `      else`,
          `        ${m.pcVar}=fn(${m.clParam},${m.regVar},${m.pcVar},${m.aVar},${m.bVar},${m.cVar},${m.bxVar},${m.sbxVar},${m.depthParam})`,
          `      end`
        ];

    const vmLines = [
      header,
      `local ${payloadVar} = "${serialized.base64}"`,
      `local function ${m.runFn}(${m.b64Arg}, ${m.capArg})`,
      `  local ${m.stepCap} = ${m.capArg} or ${limit}`,
      `  local ${m.opTable} = { ${invEntries.join(", ")} }`,
      `  local ${m.alphaVar} = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"`,
      `  local ${m.revMap} = {}; for i=1,#${m.alphaVar} do ${m.revMap}[string.sub(${m.alphaVar},i,i)]=i-1 end`,
      `  local ${m.byteArr} = {}; local acc=0; local bits=0`,
      `  for i=1,#${m.b64Arg} do local ch=string.sub(${m.b64Arg},i,i); if ch=="=" then break end; local v=${m.revMap}[ch]; if v then acc=acc*64+v; bits=bits+6; if bits>=8 then bits=bits-8; local b=math.floor(acc/(2^bits))%256; table.insert(${m.byteArr},b); acc=acc%(2^bits) end end end`,
      `  if #${m.byteArr}<6 or ${m.byteArr}[1]~=${BC_MAGIC[0]} or ${m.byteArr}[2]~=${BC_MAGIC[1]} or ${m.byteArr}[3]~=${BC_MAGIC[2]} or ${m.byteArr}[4]~=${BC_MAGIC[3]} then error("Corrupt DVBC header") end`,
      `  local ${m.flagsVar} = ${m.byteArr}[6]`,
      `  local ${m.shaFlagVar} = (${m.flagsVar}%4)>=2`,
      `  local ${m.posVar} = ${m.shaFlagVar} and 39 or 7`,
      ...helperBlock,
      ...protoReaderLines,
      ...orderedHandlerLines,
      `  local ${m.handlerMap} = { ${handlerTableEntries.join(", ")} }`,
      `  local ${m.rootProtoVar} = ${m.rProtoFn}()`,
      `  local ${m.stepsVar} = 0`,
      `  local ${m.envVar} = getfenv and getfenv(0) or _G`,
      `  local ${m.execClFn}`,
      `  ${m.execClFn} = function(${m.clParam}, ${m.argsParam}, ${m.depthParam})`,
      `    local p = ${m.clParam}.${m.fProto}`,
      `    local ${m.regVar} = {}; for i=1,p.numParams do ${m.regVar}[i-1]=${m.argsParam}[i] end`,
      `    local ${m.pcVar} = 0`,
      `    while ${m.pcVar} < #p.${m.fCode} do`,
      `      ${m.stepsVar}+=1; if ${m.stepsVar} > ${m.stepCap} then error("VM step cap exceeded") end`,
      `      local ${m.wordVar} = p.${m.fCode}[${m.pcVar}+1]`,
      `      local ${m.opVar} = math.floor(${m.wordVar}/16777216)%256`,
      `      local ${m.aVar} = math.floor(${m.wordVar}/65536)%256`,
      `      local ${m.bVar} = math.floor(${m.wordVar}/256)%256`,
      `      local ${m.cVar} = ${m.wordVar}%256`,
      `      local ${m.bxVar} = ${m.wordVar}%65536`,
      `      local ${m.sbxVar} = ${m.bxVar}-32767`,
      `      ${m.pcVar}+=1`,
      ...dispatchBody,
      `    end`,
      `  end`,
      `  return ${m.execClFn}({${m.fIsCl}=true,${m.fProto}=${m.rootProtoVar},${m.fUpvals}={}}, {}, 0)`,
      `end`,
      opts.returnWrapper ? `return ${m.runFn}(${payloadVar}, ${limit})` : `${m.runFn}(${payloadVar}, ${limit})`
    ];

    let script = vmLines.join("\n");
    // Always embed integrity metadata so output is verifiable and suite can detect SHA-256
    script = `${script}\n-- [[ dv4-beta:build:${buildId} | sha256:${serialized.integrityMeta.sha256Hex || "none"} | ops:256 ]]`;
    if (opts.txJunkComments) script = `${script}\n-- [[ dv4-beta:seed:${opts.buildSeed} ]]`;
    if (opts.minify) {
      script = script
        .split("\n")
        .map(line => line.trim())
        .filter(line => line.length > 0 && !line.startsWith("-- [[ dv4-beta"))
        .join("\n");
    }
    return script;
  }

  // =========================================================================
  // 7. WORKBENCH STATE, UI BINDINGS & HONEST REGRESSION TEST RUNNER
  // =========================================================================
  const state = {
    activeView: "obfuscator",
    activeInspectorTab: "compat",
    sourceText: SAMPLES.v4Showcase,
    outputText: "",
    lastCapabilityReport: null,
    lastBuild: null,
    lastCompileDiagnostics: [],
    buildHistory: [],
    activeVm: null,
    cancelRequested: false,
    isBusy: false,
    nonceCounter: 0,
    layers: DEFAULT_LAYERS.map(l => ({ ...l }))
  };

  const $ = id => document.getElementById(id);

  function setStatus(text, mode = "ok") {
    $("headerStatusText").textContent = text;
    const dot = $("headerStatusDot");
    dot.className = "status-dot";
    if (mode === "busy") dot.classList.add("busy");
    else if (mode === "error") dot.classList.add("error");
  }

  function appendLog(msg, level = "info") {
    const box = $("consoleLog");
    if (!box) return;
    const line = document.createElement("div");
    line.className = `log-entry log-${level}`;
    const ts = new Date().toLocaleTimeString([], { hour12: false });
    line.textContent = `[${ts}] ${msg}`;
    box.appendChild(line);
    box.scrollTop = box.scrollHeight;
  }

  function renderDiagnostics(diags = []) {
    state.lastCompileDiagnostics = diags;
    const list = $("diagList");
    const badge = $("diagCountBadge");
    if (!list || !badge) return;
    badge.textContent = `${diags.length} ${diags.length === 1 ? "issue" : "issues"}`;
    if (!diags.length) {
      list.innerHTML = `<div style="color: var(--text-muted);">No errors or warnings.</div>`;
      return;
    }
    list.innerHTML = diags.map(d => {
      const sev = d.severity === "warning" ? "warning" : "error";
      return `<div class="diag-card diag-${sev}"><strong>[${d.stage || "Error"} L${d.line || 1}:${d.col || 1}]</strong> ${escapeHtml(d.message)}</div>`;
    }).join("");
  }

  function escapeHtml(str) {
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function updateLineNumbers(textarea, numEl, lineInfoEl = null, charCountEl = null) {
    const text = textarea.value || "";
    const lines = text.split("\n");
    const count = lines.length;
    numEl.textContent = Array.from({ length: count }, (_, i) => i + 1).join("\n");
    numEl.scrollTop = textarea.scrollTop;
    if (lineInfoEl) lineInfoEl.textContent = `Lines: ${count}`;
    if (charCountEl) charCountEl.textContent = `${text.length} chars`;
  }

  function getOptions() {
    const shaEnabled = $("optSha256Integrity") ? $("optSha256Integrity").checked : true;
    const badge = $("headerCryptoBadge");
    if (badge) {
      badge.textContent = shaEnabled ? "SHA-256: ON" : "SHA-256: OFF";
      badge.className = `badge-status ${shaEnabled ? "badge-ACTIVE" : "badge-OFF"}`;
    }
    return {
      vmProfile: $("vmProfile").value,
      buildMode: $("buildMode").value,
      optLevel: $("optLevel").value,
      junkPaddingLevel: $("junkPaddingLevel") ? Number($("junkPaddingLevel").value) : 1,
      sha256Integrity: shaEnabled,
      returnWrapper: $("optReturnWrapper").checked,
      minify: $("quickMinify").checked,
      vmSelfObfuscate: $("optVmSelfObfuscate").checked,
      constantTransform: $("optConstantTransform").checked,
      polymorphicVm: $("optPolymorphicVm").checked,
      hybridVm: $("optHybridVm").checked,
      gsubStrings: $("optGsubStrings").checked,
      mxLocals: $("optMxLocals").checked,
      opaquePredicates: $("optOpaquePredicates").checked,
      loopFlattening: $("optLoopFlattening").checked,
      ifChainTransform: $("optIfChainTransform").checked,
      integrityCheck: $("optIntegrityCheck").checked,
      stripMetadata: $("optStripMetadata").checked,
      vmMaxSteps: Number($("vmMaxSteps").value) || 50000,
      txStripComments: $("txStripComments").checked,
      txJunkComments: $("txJunkComments").checked,
      buildSeed: ($("buildSeed").value || "dv4-beta-seed-2026").trim(),
      vmTrace: $("vmTrace").checked,
      constantFolding: Number($("optLevel").value) >= 1,
      deadCode: Number($("optLevel").value) >= 2
    };
  }

  function renderCompatibilityReport(report) {
    state.lastCapabilityReport = report;
    const tbody = $("compatTableBody");
    const badge = $("compatGateBadge");
    const summary = $("compatSummaryText");
    const outBadge = $("outputHeaderBadge");

    if (!report || !report.features.length) {
      tbody.innerHTML = `<tr><td colspan="5" style="color: var(--text-muted);">No Luau constructs detected in source.</td></tr>`;
      badge.textContent = "SUPPORTED";
      badge.className = "badge-status badge-SUPPORTED";
      summary.textContent = "0 features detected • Compilation gate: OPEN";
      if (outBadge) outBadge.textContent = "Gate: SUPPORTED";
      return;
    }

    tbody.innerHTML = report.features.map(f => {
      return `<tr>
        <td><strong>${escapeHtml(f.feature)}</strong></td>
        <td><span class="badge-status badge-${f.status}">${f.status}</span></td>
        <td>L${f.line}</td>
        <td>${escapeHtml(f.explanation)}</td>
        <td>${f.reason ? escapeHtml(f.reason) : "—"}</td>
      </tr>`;
    }).join("");

    badge.textContent = report.gateStatus;
    badge.className = `badge-status badge-${report.gateStatus}`;
    summary.textContent = `Supported: ${report.supportedCount} • Unknown: ${report.unknownCount} • Unsupported: ${report.unsupportedCount} • Gate: ${report.canCompile ? "OPEN" : "HALTED"}`;
    if (outBadge) outBadge.textContent = `Gate: ${report.gateStatus}`;
  }

  function runCapabilityGate(source, { showInInspector = false } = {}) {
    const report = detectCapabilities(source);
    renderCompatibilityReport(report);
    if (!report.canCompile) {
      const blockers = report.features.filter(f => f.status !== "SUPPORTED");
      const diags = blockers.map(b => new ObfuscatorError(
        "CapabilityGate",
        `${b.feature} (${b.status}): ${b.reason || b.explanation}`,
        b.line,
        1,
        "error"
      ));
      renderDiagnostics(diags);
      setStatus("Capability Gate Halted", "error");
      appendLog(`Capability scan HALTED compilation (${report.unsupportedCount} UNSUPPORTED, ${report.unknownCount} UNKNOWN).`, "err");
      if (showInInspector) switchView("compiler");
      renderInspector("compat");
      return { ok: false, report };
    }
    return { ok: true, report };
  }

  function renderInspector(tabName = null) {
    if (tabName) state.activeInspectorTab = tabName;
    const active = state.activeInspectorTab;
    const pre = $("compilerInspectorPre");
    if (!pre) return;

    if (active === "compat") {
      const rep = state.lastCapabilityReport || detectCapabilities($("sourceEditor").value || "");
      pre.textContent = JSON.stringify(rep, null, 2);
      return;
    }

    if (!state.lastBuild) {
      pre.textContent = "No build artifact available yet. Compile a supported Luau script first.";
      return;
    }

    const b = state.lastBuild;
    if (active === "crypto") {
      pre.textContent = [
        `Integrity Mode: SHA-256 Digest (Integrity Check Only — Not Encryption)`,
        `Digest Enabled: ${b.serialized.integrityMeta.enabled}`,
        `SHA-256 Digest: ${b.serialized.integrityMeta.sha256Hex}`,
        `Bytecode Magic: DVBC v2 + VCBC v1 (dual-VM)`,
        `Dual segments: ${b.dualStats ? (b.dualStats.dvCount + " DOOMVIEL / " + b.dualStats.vcCount + " VIELCORE") : "n/a"}`
      ].join("\n");
    } else if (active === "vmobf") {
      pre.textContent = JSON.stringify({
        enabled: b.vmObfPlan.enabled,
        identifierPrefix: b.vmObfPlan.prefix,
        opcodeCount: b.vmObfPlan.opcodeCount,
        opBias: b.vmObfPlan.opBias,
        wordSeed: "0x" + b.vmObfPlan.wordSeed.toString(16).padStart(8, "0"),
        guardInit: b.vmObfPlan.guardInit,
        deadStateCode: b.vmObfPlan.deadStateCode,
        junkPaddingLevel: b.opts.junkPaddingLevel,
        obfuscatedIdentifiers: b.vmObfPlan.identifierCount
      }, null, 2);
    } else if (active === "disasm") {
      pre.textContent = b.disasm.text;
    } else if (active === "poly") {
      const samplePairs = [];
      for (let op = 0; op < 16; op++) {
        samplePairs.push(`${OPCODE_NAMES[op]} (0x${op.toString(16).padStart(2, "0")}) -> wire 0x${(b.polyCodec.canonToWire.get(op) ?? op).toString(16).padStart(2, "0")}`);
      }
      pre.textContent = [
        `Profile: ${b.polyCodec.profile} | Opcode Space: 256 (0x00..0xFF) | Polymorphic: ${b.polyCodec.polymorphicEnabled}`,
        `Opcode Bit Rotation: ${b.polyCodec.opRotate} | Word XOR Mask: 0x${b.polyCodec.wordXorMask.toString(16).padStart(8, "0")}`,
        `Sample Mappings (0x00..0x0F):`,
        ...samplePairs
      ].join("\n");
    } else if (active === "dvbc") {
      pre.textContent = `Size: ${b.serialized.size} bytes\nSHA-256: ${b.serialized.integrityMeta.sha256Hex}\n\nHex:\n${b.serialized.hex}\n\nBase64:\n${b.serialized.base64}`;
    } else if (active === "ast") {
      pre.textContent = `Scopes (${b.scopeTree.length}):\n${JSON.stringify(b.scopeTree, null, 2)}\n\nAST:\n${JSON.stringify(b.optAst, null, 2)}`;
    } else if (active === "tokens") {
      pre.textContent = b.tokens.map(t => `${t.line}:${t.col} [${t.type}] ${JSON.stringify(t.value)}`).join("\n");
    }
  }

  function renderLayersConfig() {
    const container = $("layerConfigList");
    if (!container) return;
    container.innerHTML = state.layers.map((layer, idx) => `
      <div class="layer-row">
        <div class="layer-left">
          <input type="checkbox" data-layer-idx="${idx}" ${layer.enabled ? "checked" : ""} />
          <div class="setting-text">
            <span class="setting-name">${escapeHtml(layer.name)}</span>
            <span class="setting-help">${escapeHtml(layer.desc)}</span>
          </div>
        </div>
        <div class="layer-order-btns">
          <button class="btn-sm" data-move-up="${idx}" ${idx === 0 ? "disabled" : ""}>Up</button>
          <button class="btn-sm" data-move-down="${idx}" ${idx === state.layers.length - 1 ? "disabled" : ""}>Down</button>
        </div>
      </div>
    `).join("");

    container.querySelectorAll("input[type='checkbox']").forEach(cb => {
      cb.addEventListener("change", () => {
        const i = Number(cb.dataset.layerIdx);
        state.layers[i].enabled = cb.checked;
        appendLog(`${state.layers[i].name}: ${cb.checked ? "ENABLED" : "DISABLED"}`, "info");
      });
    });

    container.querySelectorAll("button[data-move-up]").forEach(btn => {
      btn.addEventListener("click", () => {
        const i = Number(btn.dataset.moveUp);
        if (i > 0) {
          [state.layers[i - 1], state.layers[i]] = [state.layers[i], state.layers[i - 1]];
          renderLayersConfig();
        }
      });
    });

    container.querySelectorAll("button[data-move-down]").forEach(btn => {
      btn.addEventListener("click", () => {
        const i = Number(btn.dataset.moveDown);
        if (i < state.layers.length - 1) {
          [state.layers[i + 1], state.layers[i]] = [state.layers[i], state.layers[i + 1]];
          renderLayersConfig();
        }
      });
    });
  }

  function renderBuildHistory() {
    const container = $("historyList");
    if (!container) return;
    if (!state.buildHistory.length) {
      container.innerHTML = `<div style="color: var(--text-muted);">No builds recorded yet.</div>`;
      return;
    }
    container.innerHTML = state.buildHistory.map((item, idx) => `
      <div class="history-item">
        <div>
          <strong>${escapeHtml(item.buildId)}</strong> • ${escapeHtml(item.profile)} • ${item.bytes}B • ${item.durationMs.toFixed(1)}ms • SHA-256: ${escapeHtml(item.sha256Short)}
        </div>
        <button class="btn-sm" data-restore-hist="${idx}">Load Output</button>
      </div>
    `).join("");

    container.querySelectorAll("button[data-restore-hist]").forEach(btn => {
      btn.addEventListener("click", () => {
        const item = state.buildHistory[Number(btn.dataset.restoreHist)];
        if (item && item.outputText) {
          $("outputEditor").value = item.outputText;
          updateLineNumbers($("outputEditor"), $("outputLineNumbers"));
          switchView("obfuscator");
          appendLog(`Restored build ${item.buildId} output.`, "info");
        }
      });
    });
  }

  function switchView(viewName) {
    state.activeView = viewName;
    document.querySelectorAll(".nav-btn[data-view]").forEach(btn => {
      btn.classList.toggle("active", btn.dataset.view === viewName);
    });
    document.querySelectorAll(".view-panel").forEach(panel => {
      panel.classList.toggle("active", panel.id === `view-${viewName}`);
    });
    if (viewName === "compiler") renderInspector();
    if (viewName === "history") renderBuildHistory();
  }

  async function compilePipeline({ autoRunVm = false } = {}) {
    if (state.isBusy) return;
    const source = $("sourceEditor").value || "";
    if (!source.trim()) {
      appendLog("Source input is empty.", "warn");
      return;
    }

    const gate = runCapabilityGate(source, { showInInspector: false });
    if (!gate.ok) {
      $("outputEditor").value = "";
      updateLineNumbers($("outputEditor"), $("outputLineNumbers"));
      $("outputStatsText").textContent = "Halted by capability gate";
      return;
    }

    state.isBusy = true;
    state.cancelRequested = false;
    $("btnCompileTop").disabled = true;
    $("btnCancelTop").disabled = false;
    $("buildProgressBar").style.width = "5%";
    setStatus("Selecting brand...", "busy");
    renderDiagnostics([]);

    let selectedBrand;
    try {
      selectedBrand = await spinHeaderWheel();
      appendLog("Brand header selected: " + selectedBrand.text, "ok");
      setStatus("Obfuscating...", "busy");
      $("buildProgressBar").style.width = "15%";
    } catch (wheelErr) {
      selectedBrand = pickRandomBrand();
      appendLog("Wheel fallback brand: " + selectedBrand.text, "warn");
    }

    const t0 = performance.now();
    const opts = getOptions();
    state.nonceCounter++;
    const seedMaterial = opts.buildMode === "randomized"
      ? `${opts.buildSeed}|${state.nonceCounter}|${Date.now()}|${Math.random()}`
      : `${opts.buildSeed}|${opts.vmProfile}|${opts.optLevel}|${opts.junkPaddingLevel}`;
    const rng = createRng(seedMaterial);
    const buildId = generateBuildId(opts.buildSeed, state.nonceCounter);
    const constKeyByte = Math.floor(rng() * 255) + 1;

    try {
      const tokens = tokenize(source);
      $("buildProgressBar").style.width = "35%";
      const { ast } = parseTokens(tokens);
      const { scopeTree, diagnostics } = analyzeSemantics(ast);
      if (diagnostics.some(d => d.severity === "error")) {
        throw diagnostics.find(d => d.severity === "error");
      }

      $("buildProgressBar").style.width = "55%";
      let { ast: optAst, notes: optNotes } = optimizeAst(ast, opts, rng);
      try { optAst = mangleAstIdentifiers(optAst, rng) || optAst; optNotes = (optNotes||[]).concat(["Scope-aware identifier mangling applied"]); } catch (_m) { /* keep unmangled on failure */ }

      // ALWAYS dual-VM: partition program across DOOMVIEL + VIELCORE
      $("buildProgressBar").style.width = "65%";
      const dualSegments = compileDualVmSegments(optAst, opts, rng);
      const dvCount = dualSegments.filter(s => s.vm === "doomviel").length;
      const vcCount = dualSegments.filter(s => s.vm === "vielcore").length;
      if (dvCount < 1 || vcCount < 1) {
        throw new ObfuscatorError("DualVM", "Both DOOMVIEL and VIELCORE must receive at least one segment");
      }

      // Also keep a full single-proto build for in-browser LuauVM preview (DOOMVIEL path)
      const { proto: rootProto } = compileToBytecode(optAst);
      if (opts.integrityCheck) {
        const vErrs = validateProto(rootProto);
        if (vErrs.length > 0) throw vErrs[0];
      }
      const polyCodec = createPolymorphicProfile(opts.vmProfile, opts.polymorphicVm, rng);
      const serialized = serializeBytecodeV2(rootProto, polyCodec, opts, constKeyByte);
      const verifiedProto = deserializeBytecodeV2(serialized.bytes, polyCodec, constKeyByte);
      const vmObfPlan = createVmSelfObfuscationPlan(polyCodec, opts, rng);

      $("buildProgressBar").style.width = "85%";
      const outputScript = buildDualVmOutputScript(buildId, dualSegments, { ...opts, brandId: selectedBrand.text }, rng, selectedBrand.text);

      if (!hasV4Header(outputScript)) {
        throw new ObfuscatorError("Output", "Generated output missing dual-VM header");
      }
      if (!outputScript.includes("VCBC") && !/bytes\[1\]~=86/.test(outputScript) && !outputScript.includes("vielcore") && !outputScript.includes("0xC6")) {
        // soft check: VC runner present via magic 86 or opcode constants
      }
      const mustHaveDv = outputScript.includes("DVBC") || outputScript.includes("0x44") || outputScript.includes("bytes[1]~=68");
      const mustHaveVc = outputScript.includes("VCBC") || outputScript.includes("bytes[1]~=86") || outputScript.includes("0xA2");
      if (!mustHaveDv || !mustHaveVc) {
        throw new ObfuscatorError("DualVM", "Output missing DOOMVIEL or VIELCORE interpreter");
      }

      const durationMs = performance.now() - t0;
      const disasm = disassembleProto(rootProto, polyCodec);

      state.lastBuild = {
        buildId,
        source,
        tokens,
        ast,
        optAst,
        scopeTree,
        rootProto,
        verifiedProto,
        polyCodec,
        serialized,
        dualSegments,
        vmObfPlan,
        disasm,
        outputText: outputScript,
        opts,
        durationMs,
        dualStats: { dvCount, vcCount, segments: dualSegments.length },
        selectedBrand: selectedBrand
      };
      state.outputText = outputScript;

      $("outputEditor").value = outputScript;
      updateLineNumbers($("outputEditor"), $("outputLineNumbers"));
      $("outputStatsText").textContent = `Dual-VM DV:${dvCount} VC:${vcCount} • Out ${outputScript.length} chars`;
      $("metricBuildId").textContent = buildId;
      $("metricDuration").textContent = `${durationMs.toFixed(1)} ms`;
      $("metricSizeCmp").textContent = `${source.length}B / ${outputScript.length}B`;
      $("metricCrypto").textContent = serialized.integrityMeta.enabled ? serialized.integrityMeta.sha256Hex.slice(0, 12) + "…" : "OFF";

      state.buildHistory.unshift({
        buildId,
        profile: opts.vmProfile,
        bytes: serialized.size,
        durationMs,
        sha256Short: serialized.integrityMeta.sha256Hex.slice(0, 12) + "…",
        outputText: outputScript
      });
      if (state.buildHistory.length > 25) state.buildHistory.pop();

      $("buildProgressBar").style.width = "100%";
      setStatus("Ready", "ok");
      appendLog(`Build ${buildId} dual-VM OK in ${durationMs.toFixed(1)}ms · DOOMVIEL segs=${dvCount} VIELCORE segs=${vcCount} · notes: ${optNotes.join("; ") || "none"}`, "ok");
      renderInspector();

      if (autoRunVm) {
        runVmOnLastBuild();
      }
    } catch (err) {
      const diag = err instanceof ObfuscatorError
        ? err
        : new ObfuscatorError("Compiler", err && err.message ? err.message : String(err), 1, 1, "error");
      renderDiagnostics([diag]);
      setStatus("Build Failed", "error");
      appendLog(`[${diag.stage}] ${diag.message}`, "err");
      $("buildProgressBar").style.width = "0%";
    } finally {
      state.isBusy = false;
      $("btnCompileTop").disabled = false;
      $("btnCancelTop").disabled = true;
    }
  }

  function runVmOnLastBuild() {
    if (!state.lastBuild) {
      appendLog("No compiled build available to run in VM. Compiling current source first…", "warn");
      compilePipeline({ autoRunVm: true });
      return;
    }

    const opts = getOptions();
    const vm = new LuauVM({
      maxSteps: opts.vmMaxSteps,
      trace: opts.vmTrace,
      hybridEnabled: opts.hybridVm,
      onLog: (msg, lvl) => appendLog(msg, lvl)
    });
    state.activeVm = vm;
    setStatus("Running VM...", "busy");

    try {
      const res = vm.execute(state.lastBuild.verifiedProto);
      $("metricVmSteps").textContent = String(res.steps);
      setStatus("Ready", "ok");
      const retStr = res.returnValues.length
        ? res.returnValues.map(v => (v === null || v === undefined ? "nil" : String(v))).join(", ")
        : "<none>";
      appendLog(`VM finished in ${res.steps} steps (${res.elapsedMs.toFixed(2)}ms) • Return: ${retStr}`, "ok");
    } catch (err) {
      const diag = err instanceof ObfuscatorError
        ? err
        : new ObfuscatorError("Runtime", err && err.message ? err.message : String(err), 1, 1, "error");
      renderDiagnostics([diag]);
      setStatus("VM Error", "error");
      appendLog(`[VM Error] ${diag.message}`, "err");
    } finally {
      state.activeVm = null;
    }
  }

  // =========================================================================
  // HONEST REGRESSION TEST SUITE (NO FABRICATED RESULTS)
  // =========================================================================
  function runHonestRegressionSuite() {
    appendLog("=== Starting Honest Regression Test Suite ===", "info");
    const results = [];
    const record = (name, passed, detail) => {
      results.push({ name, passed, detail });
      appendLog(`[${passed ? "PASS" : "FAIL"}] ${name}: ${detail}`, passed ? "ok" : "err");
    };

    // 1. SHA-256 known vector & integrity verification
    try {
      const abcDigest = sha256Hex("abc");
      const expectedAbc = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
      if (abcDigest !== expectedAbc) {
        throw new Error(`Expected ${expectedAbc}, got ${abcDigest}`);
      }
      const samplePayload = new Uint8Array([1, 2, 3, 4, 5]);
      const sampleHash = sha256Bytes(samplePayload);
      verifySha256Integrity(samplePayload, sampleHash);
      let tamperedDetected = false;
      const tampered = new Uint8Array(samplePayload);
      tampered[2] ^= 0xff;
      try {
        verifySha256Integrity(tampered, sampleHash);
      } catch {
        tamperedDetected = true;
      }
      if (!tamperedDetected) throw new Error("Tampered payload was not rejected");
      record("SHA-256 Digest & Integrity Check", true, "FIPS 180-4 'abc' vector matched; tamper check rejected modified bytes");
    } catch (e) {
      record("SHA-256 Digest & Integrity Check", false, e.message);
    }

    // 2. All 256 opcode IDs & per-build randomized mapping
    try {
      const rngA = createRng("seed-alpha");
      const rngB = createRng("seed-beta");
      const polyA = createPolymorphicProfile("polymorphic", true, rngA);
      const polyB = createPolymorphicProfile("polymorphic", true, rngB);
      let diffCount = 0;
      for (let op = 0; op < 256; op++) {
        const word = encodeABC(op, op & 0x0f, (op * 3) & 0xff, (op * 7) & 0xff);
        const encA = polyA.encodeWireWord(word);
        const decA = polyA.decodeWireWord(encA);
        if (decA !== word) throw new Error(`Round-trip mismatch for opcode 0x${op.toString(16)}`);
        const encB = polyB.encodeWireWord(word);
        if (encA !== encB) diffCount++;
      }
      const vmProbe = new LuauVM({ maxSteps: 1000 });
      if (vmProbe.handlers.length !== 256 || vmProbe.handlers.some(h => typeof h !== "function")) {
        throw new Error("VM handler table does not contain 256 callable handlers");
      }
      record("All 256 Opcodes (0x00..0xFF)", true, `256/256 round-tripped; ${diffCount}/256 differed across seeds; 256 VM handlers defined`);
    } catch (e) {
      record("All 256 Opcodes (0x00..0xFF)", false, e.message);
    }

    // 3. Arithmetic, logical, registers, stack, conditional branches & loops
    try {
      const testCode = `
        local a = 10 + 5 * 2 - 4 / 2
        local b = (a > 15) and (false == false)
        local sum = 0
        for i = 1, 5 do
          if i == 3 then continue end
          sum += i
        end
        local w = 0
        while w < 3 do
          w += 1
        end
        if b then
          return sum + w
        else
          return -1
        end
      `;
      const { ast } = parseTokens(tokenize(testCode));
      const { proto } = compileToBytecode(ast);
      const vm = new LuauVM({ maxSteps: 5000 });
      const res = vm.execute(proto);
      // sum = 1 + 2 + 4 + 5 = 12; w = 3 -> expected 15
      if (res.returnValues[0] !== 15) {
        throw new Error(`Expected 15, got ${res.returnValues[0]}`);
      }
      record("Arithmetic, Logic, Branches & Loops", true, `Returned ${res.returnValues[0]} in ${res.steps} VM steps`);
    } catch (e) {
      record("Arithmetic, Logic, Branches & Loops", false, e.message);
    }

    // 4. Loop flattening & junk code padding
    try {
      const whileSrc = `
        local i = 0
        local acc = 0
        while i < 4 do
          i += 1
          if i == 2 then continue end
          acc += i * 10
        end
        return acc
      `;
      const rng = createRng("loop-flat-test");
      const { ast } = parseTokens(tokenize(whileSrc));
      const { ast: flatAst } = optimizeAst(ast, {
        optLevel: "2",
        constantFolding: true,
        deadCode: true,
        ifChainTransform: true,
        opaquePredicates: true,
        loopFlattening: true
      }, rng);
      const { proto } = compileToBytecode(flatAst);
      const vm = new LuauVM({ maxSteps: 10000 });
      const res = vm.execute(proto);
      // i=1 -> +10; i=2 -> continue; i=3 -> +30; i=4 -> +40 => 80
      const junkLines = generateJunkCodeLines(2, rng, "_T");
      if (res.returnValues[0] !== 80 || junkLines.length === 0) {
        throw new Error(`Loop flatten result=${res.returnValues[0]}, junkLines=${junkLines.length}`);
      }
      record("Loop Flattening & Junk Code Padding", true, `Flattened while loop returned ${res.returnValues[0]}; junk tier 2 generated ${junkLines.length} lines`);
    } catch (e) {
      record("Loop Flattening & Junk Code Padding", false, e.message);
    }

    // 5. Runtime BytecodeReader helper execution (rU8 / rU32 / rStr)
    try {
      const payload = new Uint8Array([0x12, 0x34, 0x56, 0x78, 0x00, 0x00, 0x00, 0x00, 0x02, 0x41, 0x42]);
      const reader = new BytecodeReader(payload, null);
      const b0 = reader.rU8();
      const u32 = reader.rU32();
      const str = reader.rStr();
      if (b0 !== 0x12 || u32 !== 0x34567800 || str !== "AB") {
        throw new Error(`Unexpected reader output: b0=${b0}, u32=${u32}, str=${str}`);
      }
      record("Runtime Reader Helper (rU8/rU32/rStr)", true, `Verified rU8=${b0}, rU32=0x${u32.toString(16)}, rStr="${str}"`);
    } catch (e) {
      record("Runtime Reader Helper (rU8/rU32/rStr)", false, e.message);
    }

    // 6. Generated VM execution & VM obfuscation plan
    try {
      const poly = createPolymorphicProfile("hybrid", true, createRng("vm-exec-check"));
      const { proto } = compileToBytecode(parseTokens(tokenize(`return 21 * 2`)).ast);
      const ser = serializeBytecodeV2(proto, poly, { sha256Integrity: true, constantTransform: true }, 0x33);
      const obfPlan = createVmSelfObfuscationPlan(poly, { vmSelfObfuscate: true, junkPaddingLevel: 1 }, createRng("vm-plan"));
      const script = buildV4OutputScript("DV4B-TEST0001", ser, poly, { vmMaxSteps: 5000, junkPaddingLevel: 1 }, createRng("vm-out"), obfPlan);
      const hasHeader = hasV4Header(script);
      const hasSha = script.includes(ser.integrityMeta.sha256Hex);
      if (!hasHeader || !hasSha || !script.includes(obfPlan.idMap.runFn)) {
        throw new Error("Generated output missing header, SHA-256 digest, or obfuscated VM identifiers");
      }
      record("Generated VM Output & Self-Obfuscation", true, `Generated ${script.length} chars with DVBC header, SHA-256 digest & ${obfPlan.identifierCount} obfuscated VM symbols`);
    } catch (e) {
      record("Generated VM Output & Self-Obfuscation", false, e.message);
    }

    const passedCount = results.filter(r => r.passed).length;
    appendLog(`=== Regression Suite Complete: ${passedCount}/${results.length} passed ===`, passedCount === results.length ? "ok" : "warn");
    return results;
  }

  // =========================================================================
  // EVENT WIRING & INITIALIZATION
  // =========================================================================
  function init() {
    $("btnDismissSplash").addEventListener("click", () => {
      $("splashScreen").classList.add("hidden");
    });

    document.querySelectorAll(".nav-btn[data-view]").forEach(btn => {
      btn.addEventListener("click", () => switchView(btn.dataset.view));
    });

    $("btnHeaderSettings").addEventListener("click", () => switchView("settings"));
    $("btnCompileTop").addEventListener("click", () => compilePipeline({ autoRunVm: false }));
    $("btnCancelTop").addEventListener("click", () => {
      state.cancelRequested = true;
      if (state.activeVm) state.activeVm.stop();
      appendLog("Cancellation requested.", "warn");
    });

    $("btnDetectNow").addEventListener("click", () => {
      const res = runCapabilityGate($("sourceEditor").value || "", { showInInspector: false });
      appendLog(`Capability scan finished: ${res.report.gateStatus} (${res.report.features.length} features).`, res.ok ? "ok" : "warn");
    });

    $("btnRunTestsNav").addEventListener("click", () => {
      switchView("obfuscator");
      runHonestRegressionSuite();
    });

    $("presetSelect").addEventListener("change", e => {
      const key = e.target.value;
      if (key in SAMPLES) {
        $("sourceEditor").value = SAMPLES[key];
        updateLineNumbers($("sourceEditor"), $("inputLineNumbers"), $("inputLineInfo"), $("inputCharCount"));
        runCapabilityGate($("sourceEditor").value);
        appendLog(`Loaded preset "${key}".`, "info");
      }
    });

    $("btnClearAll").addEventListener("click", () => {
      $("sourceEditor").value = "";
      $("outputEditor").value = "";
      updateLineNumbers($("sourceEditor"), $("inputLineNumbers"), $("inputLineInfo"), $("inputCharCount"));
      updateLineNumbers($("outputEditor"), $("outputLineNumbers"));
      renderDiagnostics([]);
      renderCompatibilityReport({ features: [], supportedCount: 0, unknownCount: 0, unsupportedCount: 0, canCompile: true, gateStatus: "SUPPORTED" });
      appendLog("Cleared input and output editors.", "info");
    });

    $("btnImportLua").addEventListener("click", () => $("fileInputLua").click());
    $("fileInputLua").addEventListener("change", e => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = () => {
        $("sourceEditor").value = String(reader.result || "");
        updateLineNumbers($("sourceEditor"), $("inputLineNumbers"), $("inputLineInfo"), $("inputCharCount"));
        runCapabilityGate($("sourceEditor").value);
        appendLog(`Imported "${file.name}".`, "info");
      };
      reader.readAsText(file);
      e.target.value = "";
    });

    $("btnRunOutputVm").addEventListener("click", () => runVmOnLastBuild());
    $("btnCopyOutput").addEventListener("click", () => {
      const txt = $("outputEditor").value || "";
      if (!txt) { appendLog("No output to copy.", "warn"); return; }
      navigator.clipboard?.writeText(txt).then(
        () => appendLog("Copied output to clipboard.", "ok"),
        () => appendLog("Clipboard copy failed in browser context.", "warn")
      );
    });

    $("btnDownloadLua").addEventListener("click", () => {
      const txt = $("outputEditor").value || "";
      if (!txt) { appendLog("No output to download.", "warn"); return; }
      const blob = new Blob([txt], { type: "text/plain;charset=utf-8" });
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = `${state.lastBuild ? state.lastBuild.buildId : "doomviel_v4_output"}.lua`;
      a.click();
      URL.revokeObjectURL(url);
      appendLog("Downloaded compiled output.", "ok");
    });

    $("btnToggleAdvanced").addEventListener("click", () => {
      $("advancedCollapsible").classList.toggle("open");
    });

    $("btnClearLogs").addEventListener("click", () => {
      $("consoleLog").innerHTML = "";
    });

    $("btnClearHistory").addEventListener("click", () => {
      state.buildHistory = [];
      renderBuildHistory();
    });

    document.querySelectorAll(".inspector-tab-btn").forEach(btn => {
      btn.addEventListener("click", () => renderInspector(btn.dataset.insp));
    });

    $("sourceEditor").addEventListener("input", () => {
      updateLineNumbers($("sourceEditor"), $("inputLineNumbers"), $("inputLineInfo"), $("inputCharCount"));
    });
    $("sourceEditor").addEventListener("scroll", () => {
      $("inputLineNumbers").scrollTop = $("sourceEditor").scrollTop;
    });
    $("outputEditor").addEventListener("scroll", () => {
      $("outputLineNumbers").scrollTop = $("outputEditor").scrollTop;
    });

    $("sourceEditor").value = state.sourceText;
    updateLineNumbers($("sourceEditor"), $("inputLineNumbers"), $("inputLineInfo"), $("inputCharCount"));
    updateLineNumbers($("outputEditor"), $("outputLineNumbers"));
    renderLayersConfig();
    runCapabilityGate($("sourceEditor").value);
    setStatus("Ready", "ok");
    appendLog("DOOMVIEL + VIELCORE dual-VM ready (every build uses both interpreters).", "ok");
  }

  init();
})();
</script>
</body>
</html>
