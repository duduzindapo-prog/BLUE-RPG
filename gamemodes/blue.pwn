
#include <open.mp>

#define BLUE_VERSION "0.1.0"

#define COLOR_BLUE  0x3498DBFF
#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x2ECC71FF

new DB:BlueDatabase;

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

    AddPlayerClass(
        0,
        1481.0254, -1771.2046, 18.7958,
        0.0,
        WEAPON:0, 0,
        WEAPON:0, 0,
        WEAPON:0, 0
    );

    InitializeDatabase();

    print("[BLUE RPG] Gamemode iniciada.");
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
    new message[144];

    GetPlayerName(playerid, playerName, sizeof(playerName));

    SendClientMessage(playerid, COLOR_BLUE,
        "========================================");

    SendClientMessage(playerid, COLOR_WHITE,
        "          BEM-VINDO AO BLUE RPG");

    SendClientMessage(playerid, COLOR_WHITE,
        "       Brasil Ficticio | Los Santos");

    SendClientMessage(playerid, COLOR_BLUE,
        "========================================");

    format(message, sizeof(message),
        "Bem-vindo, %s! Prepare-se para viver sua historia.",
        playerName);

    SendClientMessage(playerid, COLOR_GREEN, message);

    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    new playerName[MAX_PLAYER_NAME + 1];
    new message[128];

    GetPlayerName(playerid, playerName, sizeof(playerName));

    format(message, sizeof(message),
        "[BLUE RPG] %s desconectou. Motivo: %d",
        playerName, reason);

    print(message);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerPos(playerid,
        1481.0254, -1771.2046, 18.7958);

    SetPlayerFacingAngle(playerid, 0.0);
    SetCameraBehindPlayer(playerid);

    SendClientMessage(playerid, COLOR_GREEN,
        "Voce chegou a Los Santos. Bem-vindo ao BLUE RPG!");

    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/blue", true))
    {
        SendClientMessage(playerid, COLOR_BLUE,
            "BLUE RPG | Brasil Ficticio | Versao 0.1.0");

        return 1;
    }

    if (!strcmp(cmdtext, "/ajuda", true))
    {
        SendClientMessage(playerid, COLOR_WHITE,
            "Comandos disponiveis: /blue e /ajuda.");

        return 1;
    }

    return 0;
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

    strcat(query,
        "CREATE TABLE IF NOT EXISTS players (",
        sizeof(query));

    strcat(query,
        "id INTEGER PRIMARY KEY AUTOINCREMENT,",
        sizeof(query));

    strcat(query,
        "name TEXT NOT NULL UNIQUE,",
        sizeof(query));

    strcat(query,
        "created_at TEXT DEFAULT CURRENT_TIMESTAMP);",
        sizeof(query));

    result = db_query(BlueDatabase, query);

    if (result != DBResult:0)
    {
        db_free_result(result);
    }

    print("[BLUE RPG] Banco SQLite inicializado.");

    return 1;
}
