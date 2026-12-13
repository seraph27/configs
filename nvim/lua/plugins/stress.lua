-- Stress test runner: :Stress  /  :StressNew
-- Pattern: solution = <name>.cpp, brute = <name>_brute.cpp, gen = <name>_gen.cpp
-- All three live in same dir as solution.
return {
  "nvim-lua/plenary.nvim",
  lazy = false,
  keys = {
    { "<leader>cs", "<cmd>Stress<CR>", desc = "Stress test current file" },
    { "<leader>cS", "<cmd>StressNew<CR>", desc = "Scaffold brute/gen from templates" },
  },
  config = function()
    local SCRIPT = vim.fn.expand("~/Documents/GitHub/competitve-programming/scripts/stress.sh")
    local TEMPLATE_DIR = vim.fn.expand("~/Documents/GitHub/competitve-programming/templates")

    local function resolve_targets()
      local cur = vim.api.nvim_buf_get_name(0)
      if cur == "" then return nil, "no file in buffer" end
      local dir = vim.fn.fnamemodify(cur, ":h")
      local stem = vim.fn.fnamemodify(cur, ":t:r")
      -- strip _brute/_gen if user invoked from brute/gen file
      stem = stem:gsub("_brute$", ""):gsub("_gen$", "")
      local sol = dir .. "/" .. stem .. ".cpp"
      local brute = dir .. "/" .. stem .. "_brute.cpp"
      local gen = dir .. "/" .. stem .. "_gen.cpp"
      return { sol = sol, brute = brute, gen = gen, dir = dir, stem = stem }, nil
    end

    local function open_float(title)
      local buf = vim.api.nvim_create_buf(false, true)
      local w = math.floor(vim.o.columns * 0.8)
      local h = math.floor(vim.o.lines * 0.8)
      local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = w,
        height = h,
        row = math.floor((vim.o.lines - h) / 2),
        col = math.floor((vim.o.columns - w) / 2),
        style = "minimal",
        border = "rounded",
        title = " " .. title .. " ",
        title_pos = "center",
      })
      vim.api.nvim_set_option_value("filetype", "stresstest", { buf = buf })
      vim.api.nvim_set_option_value("wrap", false, { win = win })
      vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, silent = true })
      vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", { buffer = buf, silent = true })
      return buf, win
    end

    local function append(buf, lines)
      if not vim.api.nvim_buf_is_valid(buf) then return end
      vim.api.nvim_buf_set_lines(buf, -1, -1, false, lines)
    end

    local function highlight_buf(buf)
      if not vim.api.nvim_buf_is_valid(buf) then return end
      local ns = vim.api.nvim_create_namespace("stress")
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      for i, line in ipairs(lines) do
        local hl
        if line:match("MISMATCH") or line:match("FAILED") or line:match("crashed") then
          hl = "DiagnosticError"
        elseif line:match("^%[stress%] OK") then
          hl = "DiagnosticOk"
        elseif line:match("^===") then
          hl = "Title"
        elseif line:match("^%[stress%]") then
          hl = "Comment"
        end
        if hl then
          vim.api.nvim_buf_add_highlight(buf, ns, hl, i - 1, 0, -1)
        end
      end
    end

    local function copy_template(src, dst)
      if vim.fn.filereadable(dst) == 1 then return false end
      local lines = vim.fn.readfile(src)
      vim.fn.writefile(lines, dst)
      return true
    end

    vim.api.nvim_create_user_command("Stress", function(opts)
      local t, err = resolve_targets()
      if err then
        vim.notify("Stress: " .. err, vim.log.levels.ERROR)
        return
      end
      if vim.fn.filereadable(t.sol) == 0 then
        vim.notify("Stress: solution missing: " .. t.sol, vim.log.levels.ERROR)
        return
      end
      local created = {}
      if copy_template(TEMPLATE_DIR .. "/multitest.cpp", t.brute) then table.insert(created, t.brute) end
      if copy_template(TEMPLATE_DIR .. "/gen.cpp", t.gen) then table.insert(created, t.gen) end
      if #created > 0 then
        vim.notify("Stress: scaffolded " .. table.concat(created, ", ") .. ". fill in brute and re-run :Stress", vim.log.levels.WARN)
        vim.cmd("edit " .. vim.fn.fnameescape(t.brute))
        return
      end
      local iters = opts.args ~= "" and opts.args or "1000"
      local buf, _ = open_float("stress: " .. t.stem .. " (" .. iters .. " iters)")
      append(buf, { "[stress] " .. t.stem .. ".cpp vs " .. t.stem .. "_brute.cpp", "" })

      local cmd = { SCRIPT, t.sol, t.brute, t.gen, iters }
      vim.fn.jobstart(cmd, {
        stdout_buffered = false,
        stderr_buffered = false,
        on_stdout = function(_, data)
          if data then
            local clean = {}
            for _, l in ipairs(data) do
              if l ~= "" or #clean > 0 then table.insert(clean, l) end
            end
            if #clean > 0 then
              vim.schedule(function()
                append(buf, clean)
                highlight_buf(buf)
                if vim.api.nvim_buf_is_valid(buf) then
                  local n = vim.api.nvim_buf_line_count(buf)
                  local wins = vim.fn.win_findbuf(buf)
                  for _, w in ipairs(wins) do
                    vim.api.nvim_win_set_cursor(w, { n, 0 })
                  end
                end
              end)
            end
          end
        end,
        on_stderr = function(_, data)
          if data then
            local clean = {}
            for _, l in ipairs(data) do
              if l ~= "" then table.insert(clean, "[stderr] " .. l) end
            end
            if #clean > 0 then
              vim.schedule(function()
                append(buf, clean)
                highlight_buf(buf)
              end)
            end
          end
        end,
        on_exit = function(_, code)
          vim.schedule(function()
            append(buf, { "", "[stress] exit code: " .. code })
            highlight_buf(buf)
          end)
        end,
      })
    end, { nargs = "?", desc = "Stress test current file (arg: iter count)" })

    vim.api.nvim_create_user_command("StressNew", function()
      local t, err = resolve_targets()
      if err then
        vim.notify("StressNew: " .. err, vim.log.levels.ERROR)
        return
      end
      for _, p in ipairs({ { TEMPLATE_DIR .. "/multitest.cpp", t.brute }, { TEMPLATE_DIR .. "/gen.cpp", t.gen } }) do
        if copy_template(p[1], p[2]) then
          vim.notify("StressNew: created " .. p[2], vim.log.levels.INFO)
        else
          vim.notify("StressNew: exists, skip " .. p[2], vim.log.levels.WARN)
        end
      end
    end, { desc = "Scaffold <name>_brute.cpp and <name>_gen.cpp from templates" })
  end,
}
