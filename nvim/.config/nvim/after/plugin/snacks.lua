-- PageDown/PageUp: next/previous image in the same directory (wraps around)
local extensions = {
    png = true, jpg = true, jpeg = true, gif = true, bmp = true,
    webp = true, tiff = true, heic = true, avif = true, svg = true,
}

local function cycle_image(step)
    local current = vim.api.nvim_buf_get_name(0)
    local dir = vim.fs.dirname(current)
    local name = vim.fs.basename(current)

    local images = {}
    for file, type in vim.fs.dir(dir) do
        local ext = vim.fn.fnamemodify(file, ":e"):lower()
        if type ~= "directory" and extensions[ext] then
            table.insert(images, file)
        end
    end
    table.sort(images)

    local index
    for i, file in ipairs(images) do
        if file == name then
            index = i
        end
    end
    if not index or #images < 2 then
        vim.notify("No other images in this directory")
        return
    end

    local target = (index - 1 + step) % #images + 1
    vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(dir, images[target])))
    vim.api.nvim_echo({ { ("%s (%d/%d)"):format(images[target], target, #images) } }, false, {})
end

-- snacks.nvim gives image buffers the filetype "image"
vim.api.nvim_create_autocmd("FileType", {
    pattern = "image",
    callback = function(args)
        vim.keymap.set("n", "<PageDown>", function() cycle_image(vim.v.count1) end,
            { buffer = args.buf, desc = "Next image in directory" })
        vim.keymap.set("n", "<PageUp>", function() cycle_image(-vim.v.count1) end,
            { buffer = args.buf, desc = "Previous image in directory" })

        -- snacks changes the buffer text while loading, which marks it as edited
        local function clear_modified()
            vim.schedule(function()
                if vim.api.nvim_buf_is_valid(args.buf) and vim.bo[args.buf].filetype == "image" then
                    vim.bo[args.buf].modified = false
                end
            end)
        end
        vim.api.nvim_buf_attach(args.buf, false, { on_lines = clear_modified })
        clear_modified()
    end,
})
