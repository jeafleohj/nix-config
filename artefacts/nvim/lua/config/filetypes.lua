vim.filetype.add({
  extension = {
    gotmpl = "gotmpl",
    gohtml = "gotmpl",
  },
  pattern = {
    ["docker%-compose%.ya?ml"] = "yaml.docker-compose",
    [".*%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
    [".*/templates/.*%.ya?ml"] = "yaml.helm-values",
    [".*/helmfile%.d/.*%.ya?ml"] = "yaml.helm-values",
    ["values%.ya?ml"] = "yaml.helm-values",
  },
})
