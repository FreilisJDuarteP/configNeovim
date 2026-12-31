-- Comandos de Study Tracker integrados en Neovim sin tocar init.lua.
-- :StudyNext    muestra .state/next_step.md en un buffer scratch
-- :StudyChat    abre el chat del plan en un terminal dividido
-- :StudyAgenda  abre .state/AGENDA_HOY.md
-- :StudyReview  ejecuta una revisión IA bajo demanda en un terminal

local M = {}

local HOME = vim.fn.expand("~")
local ESTUDIO = HOME .. "/Documentos/Estudio"
local PLUGIN_SCRIPTS = HOME .. "/Proyectos/noctalia-study-plugin/study-tracker/scripts"

local function read_file(path)
  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local content = f:read("*a")
  f:close()
  return content
end

local function show_scratch(title, path)
  local content = read_file(path)
  if not content then
    vim.notify("Study Tracker: no existe " .. path, vim.log.levels.WARN)
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(content, "\n", { plain = true }))
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].modifiable = false

  local win = vim.api.nvim_open_win(buf, true, {
    split = "below",
    height = math.min(14, math.max(6, #vim.split(content, "\n", { plain = true }) + 2)),
  })
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.api.nvim_buf_set_keymap(buf, "n", "q", "<cmd>close<cr>", { noremap = true, silent = true })
  vim.api.nvim_buf_set_name(buf, title)
end

local function run_in_terminal(script, args)
  local cmd = { "bash", PLUGIN_SCRIPTS .. "/" .. script }
  for _, arg in ipairs(args or {}) do
    table.insert(cmd, arg)
  end
  vim.cmd("below split")
  vim.fn.termopen(cmd, {
    on_exit = function(_, code)
      if code ~= 0 then
        vim.notify("Study Tracker: " .. script .. " terminó con código " .. code, vim.log.levels.WARN)
      end
    end,
  })
  vim.cmd("startinsert")
end

function M.next_step()
  show_scratch("StudyNext", ESTUDIO .. "/.state/next_step.md")
end

function M.agenda()
  show_scratch("StudyAgenda", ESTUDIO .. "/.state/AGENDA_HOY.md")
end

function M.chat()
  run_in_terminal("chat.sh", { "--interactive" })
end

function M.review()
  run_in_terminal("review.sh", {})
end

vim.api.nvim_create_user_command("StudyNext", M.next_step, { desc = "Muestra el siguiente paso de estudio" })
vim.api.nvim_create_user_command("StudyAgenda", M.agenda, { desc = "Muestra la agenda de hoy" })
vim.api.nvim_create_user_command("StudyChat", M.chat, { desc = "Chat con la IA sobre el plan de estudio" })
vim.api.nvim_create_user_command("StudyReview", M.review, { desc = "Ejecuta la revisión IA bajo demanda" })

return M
