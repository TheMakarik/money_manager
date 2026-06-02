
# Money Manager - помощник для финансового учета

## Команды

* #### /start - краткое сведенье о боте, и о записях пользователя
* #### /help - документация по боту
* #### /report - генерация отчета в csv о доходах и расходах в течении месяца
* #### + {сумма} {описание} сделать запись дохода
* #### - {сумма} {описание} сделать запись расхода


## Требования

1) Lua
2) Luarocks
3) telegram-bot-lua
4) sqlite
5) lsqlite
6) git

## Установка зависимостей

### Ubuntu/Debian/Mint/Astra Linux

```bash
sudo apt update
```

```bash
sudo apt install -y lua5.4 lua5.4-dev
```

```bash
sudo apt install -y luarocks
```

```bash
sudo apt install -y sqlite3 libsqlite3-dev
```

```bash
sudo apt install -y git
```

```bash
sudo luarocks install telegram-bot-lua
```

```bash
sudo luarocks install lsqlite3
```

### Fedora/CentOS/RHEL/РЕДОС

```bash
sudo dnf install -y lua lua-devel
```

```bash
sudo dnf install -y luarocks
```

```bash
sudo dnf install -y sqlite sqlite-devel
```

```bash
sudo dnf install -y git
```

```bash
sudo luarocks install telegram-bot-lua
```

```bash
sudo luarocks install lsqlite3
```

### Arch

```bash
sudo pacman -S lua
```

```bash
sudo pacman -S lua-luarocks
```

```bash
sudo pacman -S sqlite
```

```bash
sudo pacman -S git
```

```bash
sudo luarocks install telegram-bot-lua
```

```bash
sudo luarocks install lsqlite3
```

### Windows

#### Вариант 1: WSL2 (рекомендуется)

```bash
wsl --install
```

```bash
# После перезагрузки откройте Ubuntu
sudo apt update && sudo apt install -y lua5.4 lua5.4-dev luarocks sqlite3 libsqlite3-dev git
```

```bash
sudo luarocks install telegram-bot-lua
```

```bash
sudo luarocks install lsqlite3
```

#### Вариант 2: Родная Windows (сложнее)

```cmd
# Скачайте Git с https://git-scm.com/download/win и установите
```

```cmd
# Скачайте LuaBinaries с https://luabinaries.sourceforge.net/
# Распакуйте в C:\Lua и добавьте в PATH
```

```cmd
# Скачайте LuaRocks для Windows и установите
```

```cmd
# Скачайте sqlite3.dll и поместите в C:\Windows\System32\
```

```cmd
luarocks install telegram-bot-lua
```

```cmd
luarocks install lsqlite3
```

### macOS

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

```bash
brew install lua
```

```bash
brew install luarocks
```

```bash
brew install sqlite3
```

```bash
brew install git
```

```bash
luarocks install telegram-bot-lua
```

```bash
luarocks install lsqlite3
```

## Запуск бота


### 1. Клонирование репозитория

```bash
git clone https://github.com/TheMakarik/money_manager
```

```bash
cd money_manager
```

### 2. Подготовка к запуску

Создайте файл `src/secrets.lua`

```lua
return {
    TELEGRAM_BOT_TOKEN = '<YOUR_BOT_TOKEN>'
}
```
Вместо <YOUR_BOT_TOKEN> укажите токен у бота, который вы можете получить в @BotFather, введите команду /newbot и выполняйте дальнейшие действия по созданию бота, пока не получите токен, более подробно написано здесь: https://help.botman.pro/article/23763

После этого запустите из корневой директории проекта **(не из под src!)** файл

```bash
lua src/main.lua
```

**Готово!**