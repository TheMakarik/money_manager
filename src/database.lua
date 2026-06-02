local _M = {};
local sqlite = require("lsqlite3");
_G.db = _G.db or sqlite.open("data.db")

function _M.ensure_exists()
    local result = db:exec([[
        CREATE TABLE IF NOT EXISTS records (
            id INTEGER PRIMARY KEY,
            telegram_id INTEGER,
            created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
            amount REAL NOT NULL,
            description TEXT NULL
        );
        
        CREATE INDEX IF NOT EXISTS idx_records_telegram_id ON records(telegram_id);
        CREATE INDEX IF NOT EXISTS idx_records_created_at ON records(created_at);   
    ]])
    
    if result ~= sqlite.OK then
        error("Failed to create tables: " .. db:errmsg())
    end
end

function _M.add_record(telegram_id, amount, description)
    assert(type(telegram_id) == "number", "telegram_id must be number")
    assert(type(amount) == "number", "amount must be number")
    assert(type(description or "") == "string", "description must be string or nil")
    
    local stmt = db:prepare([[
        INSERT INTO records (telegram_id, amount, description) 
        VALUES (?, ?, ?)
    ]])
    
    if not stmt then
        error("Failed to prepare statement: " .. db:errmsg())
    end
    
    stmt:bind_values(telegram_id, amount, description or "")
    local result = stmt:step()
    
    if result ~= sqlite.DONE then
        stmt:finalize()
        error("Failed to insert record: " .. db:errmsg())
    end
    
    stmt:finalize()
end

function _M.sum(telegram_id)
    assert(type(telegram_id) == "number", "telegram_id must be number")
    
    db:exec("SELECT COALESCE(SUM(amount), 0) as total FROM records WHERE telegram_id = " .. telegram_id, function(result)end)
    local stmt = db:prepare([[
        SELECT COALESCE(SUM(amount), 0) as total 
        FROM records 
        WHERE telegram_id = ?
    ]])
    
    if not stmt then
        error("Failed to prepare statement: " .. db:errmsg())
    end
    
    stmt:bind_values(telegram_id)
    
    local total = 0
    if stmt:step() == sqlite.ROW then
        total = stmt:get_value(0) 
    end
    
    stmt:finalize()
    
    total = tonumber(total) or 0
    return total
end

function _M.sum_month(telegram_id)
    assert(type(telegram_id) == "number", "telegram_id must be number")
    
    local stmt = db:prepare([[
        SELECT COALESCE(SUM(amount), 0) as total 
        FROM records 
        WHERE telegram_id = ? 
        AND strftime('%Y-%m', created_at) = strftime('%Y-%m', datetime('now', 'localtime'))
    ]])
    
    if not stmt then
        error("Failed to prepare statement: " .. db:errmsg())
    end
    
    stmt:bind_values(telegram_id)
    
    local total = 0
    if stmt:step() == sqlite.ROW then
        total = stmt:get_value(0) 
    end
    
    stmt:finalize()
    
    total = tonumber(total) or 0
    return total
end

function _M.enumerate(telegram_id)
    assert(type(telegram_id) == "number", "telegram_id must be number")
    
    local stmt = db:prepare([[
        SELECT id, created_at, amount, description 
        FROM records 
        WHERE telegram_id = ?
        ORDER BY created_at DESC
    ]])
    
    if not stmt then
        error("Failed to prepare statement: " .. db:errmsg())
    end
    
    stmt:bind_values(telegram_id)
    
    local function iterator()
        if stmt:step() == sqlite.ROW then
            return {
                id = stmt:get_value(0),
                created_at = stmt:get_value(1),
                amount = stmt:get_value(2),
                description = stmt:get_value(3)
            }
        else
            stmt:finalize()
            return nil
        end
    end
    
    return iterator
end
return _M;