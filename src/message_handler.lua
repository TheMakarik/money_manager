local _M = {};

local const csvlib = require "src.csvlib";
local const database = require "src.database";

function _M.__add_record(api, message, from, text, is_negative)
    local success, err = xpcall(function()
        assert(type(from.id) == "number");
        assert(type(text) == "string")
        assert(type(is_negative) == "boolean")
        print("Добавление записи:")
       
        local rest = text:sub(2)
        local amount_str = rest:match("^(%d+)")
        
        if not amount_str then
            api.send_message(from.id, "❌ Сумма должна быть числом. Пример: `+100`", {parse_mode = "Markdown"})
            return
        end
        
        local description = rest:match("^%d+%s*(.*)$")
        if description then
            description = description:match("^%s*(.-)%s*$")
            if description == "" then description = nil end
        end
        
        local amount = tonumber(amount_str)

        if is_negative then
            amount = amount * -1;
        end
        
        database.add_record(from.id, amount, description);
        print(string.format("Добавлена запись: id=%d, сумма=%d, описание=%s", from.id, amount, description or "нет"));
        
        api.send_message(from.id, string.format("✅ %s на сумму %d руб. успешно добавлен%s", 
            is_negative and "Расход" or "Доход", 
            math.abs(amount),
            description and " (" .. description .. ")" or ""), {parse_mode = "Markdown"})
    end, function(err)
        local trace = debug.traceback(tostring(err), 2)
        print("Ошибка в __add_record:\n" .. trace)
        api.send_message(from.id, "❌ Произошла внутренняя ошибка при добавлении записи", {})
    end)
end

function _M.handle(api, message)
    local text = message.text
    local from = message.from
    local chat_id = message.chat.id
    local message_id = message.message_id
    
    assert(type(text) == "string");
    assert(type(from) == "table");
    
    if type(_M[text]) == "function" then
        _M[text](api, message)
    elseif text:sub(1,1) == "+" or text:sub(1,1) == "-" then
        local cmd = text:sub(1,1)
        if type(_M[cmd]) == "function" then
            _M[cmd](api, message)
        else
            api.send_message(chat_id, "Команда не найдена :(", {})
        end
    else
        api.send_message(chat_id, "Команда не найдена :(", {})
    end
end

_M["/start"] = function (api, message)
    local from = message.from
    local chat_id = message.chat.id
    
    assert(type(from.id) == "number");
    
    local text = string.format([[
✨ *Здравствуйте, %s!* ✨
Я ваш персональный финансовый помощник
Я записываю информацию о всех ваших тратах, для формирования отчета
Используйте /help для получения справки 

Баланс: %d
Баланс в течении месяца: %d
    ]], from.first_name, database.sum(from.id), database.sum_month(from.id))
    
    api.send_message(chat_id, text, {parse_mode = "Markdown"})
    api.send_sticker(chat_id, "CAACAgIAAxkBAAEp5M1qG_lr-f0hbOQJFnijitmpZZzeLAACmkYAAnA18EjuxDR29kNoOTsE")
end

_M["/help"] = function (api, message)
    local chat_id = message.chat.id
    
    local text = [[
*Основные команды:*            
`/start` - запуск бота
`/report` - генерация отчета в виде электронной таблицы
`+ {cумма} {описание(необязательно)}` - записать доход
`- {cумма} {описание(необязательно)}` - записать расход
    ]]
    
    api.send_message(chat_id, text, {parse_mode = "Markdown"})
end

_M["+"] = function(api, message)
    _M.__add_record(api, message, message.from, message.text, false)
end

_M["-"] = function(api, message)
    _M.__add_record(api, message, message.from, message.text, true)
end

_M["/report"] = function (api, message)
    local chat_id = message.chat.id
    local waiting_msg = api.send_message(chat_id, "⏳ Начинаю генерацию отчета.. пожалуйста подождите", {})
    local path = tostring(message.chat.id) .. "__" .. tostring(os.time()) .. ".csv"

    local success, err = pcall(function()
        csvlib.write(path, ",", function (writer)
            writer:set_values_count(3)
            writer:write_line("Сумма", "Описание", "Дата")
            for v in database.enumerate(message.from.id) do
                print(("Пишем значение: {%d, %s, %s}"):format(v.amount, v.description or "", v.created_at))
                writer:write_line(v.amount, v.description or "", v.created_at)
            end
        end)
    end)
    
    if not success then
        api.send_message(chat_id, "❌ Ошибка при генерации отчета: " .. tostring(err), {})
        os.remove(path);
        return;
    end
  
    print("Отчет создан. Отправляю...")
    api.send_document(chat_id, path, {
        caption = "📊 Ваш финансовый отчет",
        filename = "financial_report.csv"
    });
    os.remove(path);
end

return _M;