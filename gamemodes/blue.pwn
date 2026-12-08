#include <a_samp>

#define BLUE_VERSION "0.2.0"

#define COLOR_BLUE  0x3498DBFF
#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x2ECC71FF
#define COLOR_RED   0xE74C3CFF
#define DIALOG_LOGIN 1000
#define DIALOG_REGISTER 1001
#define DIALOG_ADMIN 1002

#define ADMIN_NAME "lobo_blue"
#define PASSWORD_SALT "BLUE_RPG_LOCAL_SALT_2026"

new DB:BlueDatabase;
new bool:PlayerLogged[MAX_PLAYERS];
new bool:MapTeleportEnabled[MAX_PLAYERS];
new Float:LastLocX[MAX_PLAYERS], Float:LastLocY[MAX_PLAYERS], Float:LastLocZ[MAX_PLAYERS];
new bool:HasLastLoc[MAX_PLAYERS];

main()
{
    print("================================");
    print("       BLUE RPG");
    print("    Brasil Ficticio");
    print("================================");
}

public OnGameModeInit()
{
    SetGameModeText("BLUE RPG | Brasil Ficticio");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(true);
    SetNameTagDrawDistance(35.0);
    DisableInteriorEnterExits();
    EnableStuntBonusForAll(false);

    AddPlayerClass(0, 1481.0254, -1771.2046, 18.7958, 0.0,
        0, 0, 0, 0, 0, 0);

    InitializeDatabase();
    print("[BLUE RPG] Gamemode SA-MP iniciada.");
    return 1;
}

public OnGameModeExit()
{
    if (BlueDatabase != DB:0)
    {
        db_close(BlueDatabase);
        BlueDatabase = DB:0;
    }
    print("[BLUE RPG] Servidor encerrado.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    new playerName[MAX_PLAYER_NAME + 1];
    new query[256];
    new DBResult:result;

    PlayerLogged[playerid] = false;
    MapTeleportEnabled[playerid] = false;
    HasLastLoc[playerid] = false;
    TogglePlayerControllable(playerid, false);

    GetPlayerName(playerid, playerName, sizeof(playerName));
    SendClientMessage(playerid, COLOR_BLUE, "========================================");
    SendClientMessage(playerid, COLOR_WHITE, "          BEM-VINDO AO BLUE RPG");
    SendClientMessage(playerid, COLOR_WHITE, "       Brasil Ficticio | Los Santos");
    SendClientMessage(playerid, COLOR_BLUE, "========================================");

    if (BlueDatabase == DB:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Banco de dados indisponivel. Avise a administracao.");
        return 1;
    }

    format(query, sizeof(query), "SELECT password FROM players WHERE name='%s' LIMIT 1", playerName);
    result = db_query(BlueDatabase, query);

    if (db_num_rows(result) > 0)
    {
        ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
            "BLUE RPG - Login", "Esta conta ja existe. Digite sua senha:", "Entrar", "Sair");
    }
    else
    {
        ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD,
            "BLUE RPG - Registro", "Bem-vindo! Crie uma senha para registrar sua conta:", "Registrar", "Sair");
    }
    db_free_result(result);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    new playerName[MAX_PLAYER_NAME + 1];
    new message[128];
    GetPlayerName(playerid, playerName, sizeof(playerName));
    format(message, sizeof(message),
        "[BLUE RPG] %s desconectou. Motivo: %d", playerName, reason);
    print(message);
    PlayerLogged[playerid] = false;
    MapTeleportEnabled[playerid] = false;
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (!PlayerLogged[playerid])
    {
        TogglePlayerControllable(playerid, false);
        return 1;
    }

    SetPlayerPos(playerid, 1481.0254, -1771.2046, 18.7958);
    SetPlayerFacingAngle(playerid, 0.0);
    SetCameraBehindPlayer(playerid);
    TogglePlayerControllable(playerid, true);
    SendClientMessage(playerid, COLOR_GREEN,
        "Voce chegou a Los Santos. Bem-vindo ao BLUE RPG!");
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    new playerName[MAX_PLAYER_NAME + 1];
    new query[512];
    new hash[65];
    new DBResult:result;

    if (dialogid == DIALOG_LOGIN || dialogid == DIALOG_REGISTER)
    {
        if (!response)
        {
            Kick(playerid);
            return 1;
        }
        if (strlen(inputtext) < 4 || strlen(inputtext) > 32)
        {
            ShowAuthDialog(playerid, dialogid, "A senha precisa ter entre 4 e 32 caracteres.");
            return 1;
        }

        GetPlayerName(playerid, playerName, sizeof(playerName));
        SHA256_PassHash(inputtext, PASSWORD_SALT, hash, sizeof(hash));

        if (dialogid == DIALOG_REGISTER)
        {
            format(query, sizeof(query),
                "INSERT INTO players (name, password) VALUES ('%s', '%s')",
                playerName, hash);
            result = db_query(BlueDatabase, query);
            db_free_result(result);
            PlayerLogged[playerid] = true;
            SendClientMessage(playerid, COLOR_GREEN, "Conta registrada com sucesso!");
            SpawnPlayer(playerid);
            return 1;
        }

        format(query, sizeof(query),
            "SELECT id FROM players WHERE name='%s' AND password='%s' LIMIT 1",
            playerName, hash);
        result = db_query(BlueDatabase, query);
        if (db_num_rows(result) > 0)
        {
            PlayerLogged[playerid] = true;
            db_free_result(result);
            SendClientMessage(playerid, COLOR_GREEN, "Login realizado com sucesso!");
            SpawnPlayer(playerid);
        }
        else
        {
            db_free_result(result);
            ShowAuthDialog(playerid, DIALOG_LOGIN, "Senha incorreta. Tente novamente.");
        }
        return 1;
    }

    if (dialogid == DIALOG_ADMIN)
    {
        if (!response) return 1;
        if (!IsPlayerAdminBlue(playerid)) return 1;

        switch (listitem)
        {
            case 0:
            {
                MapTeleportEnabled[playerid] = true;
                SendClientMessage(playerid, COLOR_GREEN,
                    "Abra o mapa e clique no destino para teleportar.");
            }
            case 1:
            {
                SaveCurrentLocation(playerid);
            }
            case 2:
            {
                if (HasLastLoc[playerid])
                {
                    new coords[144];
                    format(coords, sizeof(coords), "Ultima posicao: X %.4f | Y %.4f | Z %.4f",
                        LastLocX[playerid], LastLocY[playerid], LastLocZ[playerid]);
                    SendClientMessage(playerid, COLOR_WHITE, coords);
                }
                else SendClientMessage(playerid, COLOR_RED, "Nenhuma posicao marcada ainda. Use /setloc.");
            }
        }
        return 1;
    }
    return 0;
}

public OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ)
{
    if (MapTeleportEnabled[playerid] && PlayerLogged[playerid] && IsPlayerAdminBlue(playerid))
    {
        MapTeleportEnabled[playerid] = false;
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, fX, fY, fZ + 2.0);
        SetPlayerFacingAngle(playerid, 0.0);
        SetCameraBehindPlayer(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Teleportado para o ponto marcado no mapa.");
        return 1;
    }
    return 0;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!PlayerLogged[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Faca login primeiro.");
        return 1;
    }

    if (!strcmp(cmdtext, "/blue", true))
    {
        SendClientMessage(playerid, COLOR_BLUE,
            "BLUE RPG | Brasil Ficticio | Versao "BLUE_VERSION);
        return 1;
    }
    if (!strcmp(cmdtext, "/ajuda", true))
    {
        SendClientMessage(playerid, COLOR_WHITE,
            "Comandos: /blue, /ajuda. Administrador: /admin, /setloc.");
        return 1;
    }
    if (!strcmp(cmdtext, "/admin", true))
    {
        if (!IsPlayerAdminBlue(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Voce nao tem permissao.");
            return 1;
        }
        ShowPlayerDialog(playerid, DIALOG_ADMIN, DIALOG_STYLE_LIST,
            "BLUE RPG - Painel Admin",
            "Teleportar clicando no mapa\nMarcar coordenadas desta posicao\nVer ultima coordenada marcada",
            "Selecionar", "Fechar");
        return 1;
    }
    if (!strcmp(cmdtext, "/setloc", true))
    {
        if (!IsPlayerAdminBlue(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Voce nao tem permissao.");
            return 1;
        }
        SaveCurrentLocation(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/getloc", true))
    {
        if (!IsPlayerAdminBlue(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Voce nao tem permissao.");
            return 1;
        }
        if (HasLastLoc[playerid])
        {
            new coords[144];
            format(coords, sizeof(coords), "X %.4f | Y %.4f | Z %.4f",
                LastLocX[playerid], LastLocY[playerid], LastLocZ[playerid]);
            SendClientMessage(playerid, COLOR_WHITE, coords);
        }
        else SendClientMessage(playerid, COLOR_RED, "Use /setloc primeiro.");
        return 1;
    }
    return 0;
}

stock ShowAuthDialog(playerid, dialogid, const errorMessage[])
{
    if (dialogid == DIALOG_LOGIN)
        ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
            "BLUE RPG - Login", errorMessage, "Entrar", "Sair");
    else
        ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD,
            "BLUE RPG - Registro", errorMessage, "Registrar", "Sair");
    return 1;
}

stock IsPlayerAdminBlue(playerid)
{
    new playerName[MAX_PLAYER_NAME + 1];
    GetPlayerName(playerid, playerName, sizeof(playerName));
    return (PlayerLogged[playerid] && !strcmp(playerName, ADMIN_NAME, true));
}

stock SaveCurrentLocation(playerid)
{
    new coords[160];
    GetPlayerPos(playerid, LastLocX[playerid], LastLocY[playerid], LastLocZ[playerid]);
    HasLastLoc[playerid] = true;
    format(coords, sizeof(coords), "LOCAL SALVO: X %.4f | Y %.4f | Z %.4f",
        LastLocX[playerid], LastLocY[playerid], LastLocZ[playerid]);
    SendClientMessage(playerid, COLOR_GREEN, coords);
    SendClientMessage(playerid, COLOR_WHITE, "Envie esses tres valores para ajustar esse local no mapa.");
    return 1;
}

stock InitializeDatabase()
{
    new DBResult:result;
    new query[512];

    BlueDatabase = db_open("blue_rpg.db");
    if (BlueDatabase == DB:0)
    {
        print("[BLUE RPG] Erro ao abrir banco SQLite.");
        return 0;
    }

    query[0] = '\0';
    strcat(query, "CREATE TABLE IF NOT EXISTS players (", sizeof(query));
    strcat(query, "id INTEGER PRIMARY KEY AUTOINCREMENT,", sizeof(query));
    strcat(query, "name TEXT NOT NULL UNIQUE,", sizeof(query));
    strcat(query, "password TEXT NOT NULL,", sizeof(query));
    strcat(query, "created_at TEXT DEFAULT CURRENT_TIMESTAMP);", sizeof(query));

    result = db_query(BlueDatabase, query);
    if (result != DBResult:0) db_free_result(result);

    print("[BLUE RPG] Banco SQLite inicializado.");
    return 1;
}
