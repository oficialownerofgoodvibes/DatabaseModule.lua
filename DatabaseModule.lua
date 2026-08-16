local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local Database = {}

Database.SUPABASE_URL = "https://yqdkvjskunlsnarisamg.supabase.co/rest/v1/Logs"
Database.SUPABASE_MESSAGES_URL = "https://yqdkvjskunlsnarisamg.supabase.co/rest/v1/mensajes_globales"
Database.SUPABASE_ACTIVE_URL = "https://yqdkvjskunlsnarisamg.supabase.co/rest/v1/active_users"
Database.SUPABASE_ANIM_URL = "https://yqdkvjskunlsnarisamg.supabase.co/rest/v1/historial_animaciones"
Database.ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlxZGt2anNrdW5sc25hcmlzYW1nIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODY1OTQzMjksImV4cCI6MjEwMjE3MDMyOX0.nbvdSLvSMV3XFVlbgMEiy1TAI3lxnUeuqrM6VpJgfBk"

local httpRequest = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)

local function getExecutorName()
    local getExec = identifyexecutor or getexecutorname or function() return "Desconocido" end
    return getExec()
end

function Database.RegistrarLog()
    if not httpRequest then return end
    local payload = {
        username = LocalPlayer.Name,
        display_name = LocalPlayer.DisplayName,
        user_id = LocalPlayer.UserId,
        executor = getExecutorName(),
        place_id = game.PlaceId
    }
    local headers = {
        ["Content-Type"] = "application/json",
        ["apikey"] = Database.ANON_KEY,
        ["Authorization"] = "Bearer " .. Database.ANON_KEY,
        ["Prefer"] = "return=minimal"
    }
    task.spawn(function()
        pcall(function()
            httpRequest({
                Url = Database.SUPABASE_URL,
                Method = "POST",
                Headers = headers,
                Body = HttpService:JSONEncode(payload)
            })
        end)
    end)
end

function Database.IniciarHeartbeat()
    if not httpRequest then return end
    task.spawn(function()
        while true do
            local payload = {
                user_id = LocalPlayer.UserId,
                username = LocalPlayer.Name,
                display_name = LocalPlayer.DisplayName,
                executor = getExecutorName(),
                place_id = game.PlaceId,
                last_seen = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
            local headers = {
                ["Content-Type"] = "application/json",
                ["apikey"] = Database.ANON_KEY,
                ["Authorization"] = "Bearer " .. Database.ANON_KEY,
                ["Prefer"] = "resolution=merge-duplicates,return=minimal"
            }
            pcall(function()
                httpRequest({
                    Url = Database.SUPABASE_ACTIVE_URL,
                    Method = "POST",
                    Headers = headers,
                    Body = HttpService:JSONEncode(payload)
                })
            end)
            task.wait(15)
        end
    end)
end

function Database.RegistrarAnimacion(nombreAnim, conQuien)
    if not httpRequest then return end
    local payload = {
        usuario = LocalPlayer.Name,
        nombre_animacion = nombreAnim,
        juego = tostring(game.PlaceId),
        con_quien = (conQuien and conQuien ~= "") and conQuien or "Nadie / Solo"
    }
    local headers = {
        ["Content-Type"] = "application/json",
        ["apikey"] = Database.ANON_KEY,
        ["Authorization"] = "Bearer " .. Database.ANON_KEY,
        ["Prefer"] = "return=minimal"
    }
    task.spawn(function()
        pcall(function()
            httpRequest({
                Url = Database.SUPABASE_ANIM_URL,
                Method = "POST",
                Headers = headers,
                Body = HttpService:JSONEncode(payload)
            })
        end)
    end)
end

return Database

