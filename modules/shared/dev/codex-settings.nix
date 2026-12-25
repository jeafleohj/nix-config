{
  model = "gpt-6.3-astra";
  model_reasoning_effort = "high";
  personality = "pragmatic";
  service_tier = "default";

  sandbox_mode = "workspace-write";
  sandbox_workspace_write.network_access = true;

  tui = {
    theme = "dracula";
    session_picker_view = "dense";
    vim_mode_default = true;
    status_line = [
      "model-with-reasoning"
      "current-dir"
      "git-branch"
      "context-remaining"
      "five-hour-limit"
      "weekly-limit"
      "context-window-size"
      "total-input-tokens"
      "total-output-tokens"
      "session-id"
    ];
  };

  desktop = {
    appearanceTheme = "system";
    appearanceLightCodeThemeId = "codex";
    appearanceDarkCodeThemeId = "dracula";
    sansFontSize = 13;
    usePointerCursors = true;
    conversationDetailMode = "STEPS_COMMANDS";
    open-link-in-target-preference = "in-app-browser";
    git-branch-prefix = "";
  };
}
