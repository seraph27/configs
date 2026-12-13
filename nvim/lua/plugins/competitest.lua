-- CompetiTest plugin for competitive programming
local function notify_submit_page(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "CompetiTest" })
end

local function current_problem_url()
  local limit = math.min(vim.api.nvim_buf_line_count(0), 80)
  local lines = vim.api.nvim_buf_get_lines(0, 0, limit, false)

  for _, line in ipairs(lines) do
    local url = line:match("https?://%S+")
    if url and not url:find("%$%(URL%)", 1, false) then
      return url:gsub("[%)%]%},;]+$", "")
    end
  end
end

local function submission_url(problem_url)
  local group, contest = problem_url:match("codeforces%.com/group/([^/]+)/contest/(%d+)/problem/")
  if group and contest then
    return ("https://codeforces.com/group/%s/contest/%s/submit"):format(group, contest)
  end

  contest = problem_url:match("codeforces%.com/contest/(%d+)/problem/")
  if contest then
    return ("https://codeforces.com/contest/%s/submit"):format(contest)
  end

  contest = problem_url:match("codeforces%.com/problemset/problem/(%d+)/")
  if contest then
    return ("https://codeforces.com/contest/%s/submit"):format(contest)
  end

  contest = problem_url:match("codeforces%.com/gym/(%d+)/problem/")
  if contest then
    return ("https://codeforces.com/gym/%s/submit"):format(contest)
  end

  local atcoder_contest, task = problem_url:match("atcoder%.jp/contests/([^/]+)/tasks/([^/?#]+)")
  if atcoder_contest and task then
    return ("https://atcoder.jp/contests/%s/submit?taskScreenName=%s"):format(atcoder_contest, task)
  end
end

local function open_submission_page()
  local problem_url = current_problem_url()
  if not problem_url then
    notify_submit_page("No problem URL found in the first 80 lines", vim.log.levels.ERROR)
    return
  end

  local url = submission_url(problem_url)
  if not url then
    notify_submit_page("No submit page rule for " .. problem_url, vim.log.levels.ERROR)
    return
  end

  vim.fn.jobstart({ "open", url }, { detach = true })
end

return {
  "xeluxee/competitest.nvim",
  dependencies = "MunifTanjim/nui.nvim",
  cmd = "CompetiTest",
  keys = {
    { "<leader>j", open_submission_page, desc = "Open submit page" },
    { "<leader>cr", "<cmd>CompetiTest run<CR>", desc = "CompetiTest Run" },
    { "<leader>ca", "<cmd>CompetiTest add_testcase<CR>", desc = "CompetiTest Add testcase" },
    { "<leader>ce", "<cmd>CompetiTest edit_testcase<CR>", desc = "CompetiTest Edit testcase" },
  },
  opts = {
    local_config_file_name = ".competitest.lua",
    floating_border = "rounded",
    floating_border_highlight = "FloatBorder",
    picker_ui = {
      width = 0.2,
      height = 0.3,
      mappings = {
        focus_next = { "j", "<down>", "<Tab>" },
        focus_prev = { "k", "<up>", "<S-Tab>" },
        close = { "<esc>", "<C-c>", "q", "Q" },
        submit = { "<cr>" },
      },
    },
    editor_ui = {
      popup_width = 0.4,
      popup_height = 0.6,
      show_nu = true,
      show_rnu = false,
      normal_mode_mappings = {
        switch_window = { "<Tab>", "<S-Tab>", "<C-i>" },
        save_and_close = {  "<leader>s" },
        cancel = { "q", "Q" },
      },
      insert_mode_mappings = {
        switch_window = { "<Tab>", "<S-Tab>", "<C-i>" },
        save_and_close = { "<C-w>", "<C-]>" },
        cancel = "<C-q>",
      },
    },
    runner_ui = {
      interface = "popup",
      selector_show_nu = true,
      selector_show_rnu = false,
      show_nu = true,
      show_rnu = false,
      mappings = {
        run_again = "R",
        run_all_again = "<C-r>",
        kill = "K",
        kill_all = "<C-k>",
        view_input = { "i", "I" },
        view_output = { "a", "A" },
        view_stdout = { "o", "O" },
        view_stderr = { "e", "E" },
        toggle_diff = { "d", "D" },
        close = { "q", "Q" },
      },
      viewer = {
        width = 0.5,
        height = 0.5,
        show_nu = true,
        show_rnu = false,
        open_when_compilation_fails = false,
        close = { "q", "Q" },
      },
    },
    popup_ui = {
      total_width = 0.9,
      total_height = 0.9,
      layout = {
        {
          1,
          {
            {
              1,
              {
                { 2, "so" },
                { 2, "eo" },
                { 3, "si" },
                { 3, "tc" },
              },
            },
            { 1, "se" },
          },
        },
      },
    },
    split_ui = {
      position = "right",
      relative_to_editor = true,
      total_width = 0.3,
      vertical_layout = {
        { 1, "tc" },
        { 1, { { 1, "so" }, { 1, "eo" } } },
        { 1 },
      },
      total_height = 0.4,
      horizontal_layout = {
        { 2, "tc" },
        { 3, { { 1, "so" }, { 1, "si" } } },
        { 3, { { 1, "eo" }, { 1, "se" } } },
      },
    },
    save_current_file = true,
    save_all_files = false,
    compile_directory = ".",
    compile_command = {
      cpp = {
        exec = "/opt/homebrew/bin/g++-15",
        args = {
          "-Wall",
          "-Wextra",
          "-Wshadow",
          "-o",
          "a",
          "-std=c++23",
          "-DMISAKA",
          "-g",
          "-I",
          "$(HOME)/Documents/GitHub/competitve-programming/lib/ac-library/",
          "-include",
          "$(HOME)/Documents/GitHub/competitve-programming/lib/precompiled/stdc++.h",
          "./$(FNAME)",
        },
      },
      rust = {
        exec = "/Users/seraph/.cargo/bin/rustc",
        args = { "-o", "$(FNOEXT)", "$(FNAME)" },
      },
      typescript = {
        exec = "$(HOME)/Documents/GitHub/competitve-programming/node_modules/.bin/tsc",
        args = {
          "$(FNAME)",
          "--target",
          "ESNext",
          "--moduleResolution",
          "nodenext",
          "--module",
          "NodeNext",
          "--noEmitOnError",
          "--pretty",
          "true",
          "--outDir",
          ".tsbuild",
        },
      },
    },
    running_directory = ".",
    run_command = {
      cpp = { exec = "./a" },
      python = { exec = "python3", args = { "$(FNAME)" } },
      rust = { exec = "./$(FNOEXT)" },
      typescript = { exec = "node", args = { ".tsbuild/$(FNOEXT).js" } },
    },
    multiple_testing = -1,
    maximum_time = tonumber("$(TIMELIM)"),
    output_compare_method = "squish",
    view_output_diff = false,
    testcases_directory = "testcase",
    testcases_use_single_file = false,
    testcases_auto_detect_storage = true,
    testcases_single_file_format = "$(FNOEXT).testcases",
    testcases_input_file_format = "$(FNOEXT)_input$(TCNUM).txt",
    testcases_output_file_format = "$(FNOEXT)_output$(TCNUM).txt",
    companion_port = 27121,
    receive_print_message = true,
    template_file = {
      cpp = "~/Documents/GitHub/competitve-programming/templates/multitest.cpp",
      py = "~/Documents/GitHub/competitve-programming/templates/py_template.py",
      rs = "~/Documents/GitHub/competitve-programming/templates/rust_template.rs",
      ts = "~/Documents/GitHub/competitve-programming/templates/atcoder.ts",
    },
    evaluate_template_modifiers = true,
    date_format = "%c",
    received_files_extension = "cpp",
    received_problems_path = function(task, file_extension)
      local problem_letter = string.match(task.name, "^%u%d?")
      if not problem_letter then
        problem_letter = task.name
      else
        problem_letter = string.lower(problem_letter)
      end
      return string.format("%s.%s", problem_letter, file_extension)
    end,
    received_problems_prompt_path = true,
    received_contests_directory = function(task, file_extension)
      local hyphen = string.find(task.group, " - ", 1, true)
      local judge = hyphen and string.sub(task.group, 1, hyphen - 1):lower() or ""
      local contest = hyphen and string.sub(task.group, hyphen + 3) or task.group
      contest = contest:gsub('[<>:"/\\|?*]', "_")
      if judge:find("atcoder") then
        return "atcoder/" .. contest
      end
      return contest
    end,
    received_contests_problems_path = function(task, file_extension)
      local problem_letter = string.match(task.name, "^%u%d?")
      if not problem_letter then
        problem_letter = task.name
      else
        problem_letter = string.lower(problem_letter)
      end
      return string.format("%s.%s", problem_letter, file_extension)
    end,
    received_contests_prompt_directory = true,
    received_contests_prompt_extension = false,
    open_received_problems = true,
    open_received_contests = true,
    replace_received_testcases = true,
    -- Close initial buffer after receiving problem
    received_problems_path_modifiers = { ":p" },
  },
}
