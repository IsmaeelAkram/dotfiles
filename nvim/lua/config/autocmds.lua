-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- <leader>cP in markdown buffers: compile <file>.pdf next to the .md (pandoc + xelatex) and open it
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(ev)
    vim.keymap.set("n", "<leader>cP", function()
      vim.cmd("write")
      local f = vim.api.nvim_buf_get_name(ev.buf)
      local out = f:gsub("%.md$", "") .. ".pdf"
      local defaults = vim.fn.stdpath("config") .. "/pandoc/pdf.yaml" -- margins, fonts, header: see pandoc/
      -- cwd = the file's dir so relative image paths resolve
      vim.system({ "pandoc", f, "-o", out, "--defaults=" .. defaults }, { cwd = vim.fs.dirname(f) }, function(r)
        vim.schedule(function()
          if r.code == 0 then
            vim.ui.open(out)
          else
            vim.notify("pandoc failed:\n" .. r.stderr, vim.log.levels.ERROR)
          end
        end)
      end)
    end, { buffer = ev.buf, desc = "Compile Markdown to PDF" })
  end,
})
