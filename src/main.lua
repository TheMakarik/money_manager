require "src.config";
local secrets = require(SECRETS_FILE_NAME);
local api = require('telegram-bot-lua').configure(secrets.TELEGRAM_BOT_TOKEN, DEBUG_LOGGING);
local message_handler = require "src.message_handler";
local database = require "src.database";

database.ensure_exists();

print(string.format([[
Бот успешно запущен
Краткая информация:
Telegram ID: %d
Юзернейм: @%s
Имя бота: %s
-------------------------
]], api.info.id, api.info.username, api.info.first_name))

function api.on_private_message(message)
    if not message.text then
        return;
    end
    
    xpcall(function()
        print(string.format([[
Новое сообщение от пользователя:
Telegram ID: %d
Юзернейм: @%s
Имя: %s
Текст: %s
-------------------------
]], message.from.id, message.from.username or "", message.from.first_name or "", message.text))
        
        message_handler.handle(api, message)
        
    end, function(err)
        local trace = debug.traceback(tostring(err), 2)
        print("Ошибка в обработчике:\n" .. trace)
        
        if message and message.chat and message.chat.id then
            api.send_message(message.chat.id, "❌ Произошла внутренняя ошибка.", {})
        end
    end)
end

api.run({ timeout = TIMEOUT })