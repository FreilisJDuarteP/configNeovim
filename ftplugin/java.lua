local jdtls_ok, jdtls = pcall(require, 'jdtls')
if not jdtls_ok then return end

local home = vim.fn.expand '~'
local jdtls_dir = home .. '/.local/share/jdtls'

-- Toma el primer launcher encontrado (evita concatenar múltiples rutas si hay más de uno)
local launchers = vim.fn.glob(jdtls_dir .. '/plugins/org.eclipse.equinox.launcher_*.jar', false, true)
local launcher = launchers[1]
if not launcher or launcher == '' then return end

-- Busca un JDK 21+ para ejecutar jdtls (necesario por class file version 65.0)
local function resolve_jdtls_java()
  if vim.env.JAVA_21_HOME and vim.env.JAVA_21_HOME ~= '' then
    local candidate = vim.env.JAVA_21_HOME .. '/bin/java'
    if vim.fn.executable(candidate) == 1 then return candidate end
  end

  local sdk_java_dir = home .. '/.sdkman/candidates/java'
  local candidates = vim.fn.glob(sdk_java_dir .. '/2[1-9]*', false, true)
  table.sort(candidates)
  for i = #candidates, 1, -1 do
    local candidate = candidates[i] .. '/bin/java'
    if vim.fn.executable(candidate) == 1 then return candidate end
  end

  local current = sdk_java_dir .. '/current/bin/java'
  if vim.fn.executable(current) == 1 then return current end

  return 'java'
end

local root_markers = { 'mvnw', 'gradlew', 'pom.xml', 'build.gradle', 'build.gradle.kts', '.git' }
local root_dir = vim.fs.root(0, root_markers) or vim.fn.getcwd()

-- Evita colisiones de workspace en proyectos anidados (p. ej. repo/app)
local workspace_key = vim.fn.sha256(root_dir):sub(1, 12)
local project_name = vim.fn.fnamemodify(root_dir, ':t')
local workspace_dir = vim.fn.stdpath 'data' .. '/eclipse/' .. project_name .. '-' .. workspace_key

jdtls.start_or_attach {
  cmd = {
    resolve_jdtls_java(),
    '-Declipse.application=org.eclipse.jdt.ls.core.id1',
    '-Dosgi.bundles.defaultStartLevel=4',
    '-Declipse.product=org.eclipse.jdt.ls.core.product',
    '-Dlog.protocol=false',
    '-Dlog.level=WARNING',
    '-Xmx1g',
    '--add-modules=ALL-SYSTEM',
    '--add-opens',
    'java.base/java.util=ALL-UNNAMED',
    '--add-opens',
    'java.base/java.lang=ALL-UNNAMED',
    '-jar',
    launcher,
    '-configuration',
    jdtls_dir .. '/config_linux',
    '-data',
    workspace_dir,
  },
  root_dir = root_dir,
}
