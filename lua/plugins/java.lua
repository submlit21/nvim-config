-- lua/plugins/java.lua
return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
  },
  config = function()
    local lspconfig = require("lspconfig")

    -- Lombok jar 路径
    local lombok_jar = vim.fn.expand("~/.local/share/lombok/lombok.jar")

    -- mason 默认安装路径
    local mason_path = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
    local launcher_jar = vim.fn.glob(mason_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")

    -- 根据系统选择 config 目录
    local config_dir = "config_linux"
    if vim.fn.has("mac") == 1 then
      config_dir = "config_mac"
    elseif vim.fn.has("win32") == 1 then
      config_dir = "config_win"
    end

    local cmd = {
      "java",
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dlog.protocol=true",
      "-Dlog.level=ALL",
      "-javaagent:" .. lombok_jar,
      "-jar",
      launcher_jar,
      "-configuration",
      mason_path .. "/" .. config_dir,
      "-data",
      vim.fn.expand("~/.local/share/jdtls-workspace"),
    }

    lspconfig.jdtls.setup({
      cmd = cmd,
      root_dir = lspconfig.util.root_pattern(".git", "mvnw", "gradlew", "build.gradle", "pom.xml"),
      settings = {
        java = {
          eclipse = { downloadSources = true },
          maven = { downloadSources = true },
          implementationsCodeLens = { enabled = true },
          referencesCodeLens = { enabled = true },
          configuration = { updateBuildConfiguration = "interactive" },
        },
      },
      init_options = { bundles = {} },
    })
  end,
}
