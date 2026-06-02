local _M = {};

function _M.write(path, separator, action)
    local file = assert(io.open(path, "w"));

    print("Создаю файл " .. path .. " Для записи csv...")

    local writer = {
        path = path;
        set_values_count = function (self, count)
            self.values_count = count;
        end,
        write_line = function (self, ...)
            local args = {...};
            if #args ~= self.values_count then
                error("To many values");
            end
            local string
            for _, v in ipairs(args) do
               if string == nil then
                    string = v
               else 
                    string = string .. separator .. v
               end 
            end
            file:write(string .. "\n");
        end
    }
    action(writer);
    file:flush();
    file:close();
    return path;
end

return _M;