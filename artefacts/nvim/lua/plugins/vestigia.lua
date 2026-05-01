return {
  "jeafleohj/vestigia",
  cmd = { "Vestigia", "VestigiaPrev", "VestigiaNext", "VestigiaMeta" },
  build = function()
    require("vestigia.install").install()
  end,
  config = function()
    require("vestigia").setup()
  end,
}
