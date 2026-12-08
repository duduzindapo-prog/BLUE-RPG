#include <a_samp>

#define BLUE_VERSION "0.3.0"
#define COLOR_BLUE  0x3498DBFF
#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x2ECC71FF
#define COLOR_RED   0xE74C3CFF
#define DIALOG_LOGIN 1000
#define DIALOG_REGISTER 1001
#define DIALOG_ADMIN 1002
#define DIALOG_JOBS 1003
#define DIALOG_FORGOT 1004
#define DIALOG_RESET 1005
#define CITY_WORLD 77
#define CITY_INTERIOR 3
#define ADMIN_NAME "lobo_blue"

new bool:PlayerLogged[MAX_PLAYERS];
new bool:MapTeleportEnabled[MAX_PLAYERS];
new Float:LastLocX[MAX_PLAYERS], Float:LastLocY[MAX_PLAYERS], Float:LastLocZ[MAX_PLAYERS];
new bool:HasLastLoc[MAX_PLAYERS];
new CityEntrancePickup, CityExitPickup;
new JobActors[3];
new bool:InsideCity[MAX_PLAYERS];
new PlayerJob[MAX_PLAYERS], JobStep[MAX_PLAYERS], JobVehicle[MAX_PLAYERS];
new Float:RouteX[3][5] = {{2120.0,2240.0,2380.0,2460.0,2320.0},{1950.0,1810.0,1680.0,1570.0,1450.0},{1260.0,1100.0,950.0,820.0,680.0}};
new Float:RouteY[3][5] = {{-1780.0,-1660.0,-1780.0,-1900.0,-2020.0},{-1900.0,-1810.0,-1710.0,-1600.0,-1500.0},{-1300.0,-1200.0,-1100.0,-1000.0,-900.0}};

main()
{
    print("================================");
    print("       BLUE RPG v0.3.0");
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
    AddPlayerClass(0, 1481.0028, -1772.1364, 18.7890, 0.0, 0, 0, 0, 0, 0, 0);
    CityEntrancePickup = CreatePickup(1318, 1, 1481.0028, -1772.1364, 18.7890, 0);
    CityExitPickup = CreatePickup(1318, 1, 288.70, 169.70, 1007.17, CITY_WORLD);
    Create3DTextLabel("PREFEITURA BLUE", COLOR_RED, 1481.0028, -1772.1364, 20.0, 25.0, 0, 0);
    JobActors[0] = CreateActor(17, 286.9, 173.4, 1007.17, 180.0);
    JobActors[1] = CreateActor(17, 288.7, 173.4, 1007.17, 180.0);
    JobActors[2] = CreateActor(17, 290.5, 173.4, 1007.17, 180.0);
    for (new i = 0; i < 3; i++) SetActorVirtualWorld(JobActors[i], CITY_WORLD);
    Create3DTextLabel("ENTREGADOR\\nPressione F", COLOR_WHITE, 286.9, 171.7, 1008.0, 8.0, CITY_WORLD, 0);
    Create3DTextLabel("COLETOR DE LIXO\\nPressione F", COLOR_WHITE, 288.7, 171.7, 1008.0, 8.0, CITY_WORLD, 0);
    Create3DTextLabel("MOTORISTA\\nPressione F", COLOR_WHITE, 290.5, 171.7, 1008.0, 8.0, CITY_WORLD, 0);
    Create3DTextLabel("SAIDA - pressione N", COLOR_RED, 288.70, 169.70, 1008.0, 15.0, CITY_WORLD, 0);
    print("[BLUE RPG] Gamemode iniciado sem plugins ou SQLite.");
    print("[BLUE RPG] Contas em arquivos locais de scriptfiles.");
    return 1;
}

public OnGameModeExit()
{
    print("[BLUE RPG] Servidor encerrado.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    new playerName[MAX_PLAYER_NAME + 1];
    new path[64];

    PlayerLogged[playerid] = false;
    MapTeleportEnabled[playerid] = false;
    HasLastLoc[playerid] = false;
    InsideCity[playerid] = false;
    PlayerJob[playerid] = 0;
    JobStep[playerid] = 0;
    JobVehicle[playerid] = INVALID_VEHICLE_ID;
    TogglePlayerControllable(playerid, false);
    SetPlayerMapIcon(playerid, 0, 1481.0028, -1772.1364, 18.7890, 53, 0, MAPICON_LOCAL);
    GetPlayerName(playerid, playerName, sizeof(playerName));

    SendClientMessage(playerid, COLOR_BLUE, "========================================");
    SendClientMessage(playerid, COLOR_WHITE, "          BEM-VINDO AO BLUE RPG");
    SendClientMessage(playerid, COLOR_WHITE, "       Brasil Ficticio | Los Santos");
    SendClientMessage(playerid, COLOR_BLUE, "========================================");

    GetAccountPath(playerName, path, sizeof(path));
    if (fexist(path))
    {
        ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
            "BLUE RPG - Login", "Sua conta ja existe. Digite sua senha:\\n\\nSe esqueceu, toque em Esqueci.", "Entrar", "Esqueci");
    }
    else
    {
        ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD,
            "BLUE RPG - Registro", "Bem-vindo! Crie uma senha para registrar sua conta:", "Registrar", "Sair");
    }
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    new playerName[MAX_PLAYER_NAME + 1];
    new message[128];
    GetPlayerName(playerid, playerName, sizeof(playerName));
    format(message, sizeof(message), "[BLUE RPG] %s desconectou. Motivo: %d", playerName, reason);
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
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, 1481.0028, -1772.1364, 18.7890);
    SetPlayerFacingAngle(playerid, 0.0);
    SetCameraBehindPlayer(playerid);
    TogglePlayerControllable(playerid, true);
    SendClientMessage(playerid, COLOR_GREEN, "Voce chegou a Los Santos. Bem-vindo ao BLUE RPG!");
    return 1;
}


public OnPlayerPickUpPickup(playerid, pickupid)
{
    if (!PlayerLogged[playerid]) return 1;
    if (pickupid == CityEntrancePickup && !InsideCity[playerid])
    {
        SetPlayerInterior(playerid, CITY_INTERIOR);
        SetPlayerVirtualWorld(playerid, CITY_WORLD);
        SetPlayerPos(playerid, 288.70, 169.70, 1007.17);
        SetPlayerFacingAngle(playerid, 180.0);
        SetCameraBehindPlayer(playerid);
        InsideCity[playerid] = true;
        SendClientMessage(playerid, COLOR_GREEN, "Bem-vindo a Prefeitura BLUE. Para sair, fique no circulo e pressione N.");
        SendClientMessage(playerid, COLOR_WHITE, "Aproxime-se de um atendente e pressione F para escolher seu trabalho.");
    }
    return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if ((newkeys & KEY_SECONDARY_ATTACK) && InsideCity[playerid])
    {
        if (PlayerJob[playerid] != 0)
        {
            SendClientMessage(playerid, COLOR_RED, "Voce ja esta empregado. Termine sua rota antes de escolher outro trabalho.");
            return 1;
        }
        if (IsPlayerInRangeOfPoint(playerid, 2.2, 286.9, 171.7, 1007.17) ||
            IsPlayerInRangeOfPoint(playerid, 2.2, 288.7, 171.7, 1007.17) ||
            IsPlayerInRangeOfPoint(playerid, 2.2, 290.5, 171.7, 1007.17))
        {
            ShowPlayerDialog(playerid, DIALOG_JOBS, DIALOG_STYLE_LIST,
                "Central de Empregos BLUE",
                "Entregador - $500 por rota\\nColetor de lixo - $700 por rota\\nMotorista de onibus - $900 por rota",
                "Selecionar", "Voltar");
            return 1;
        }
    }
    if ((newkeys & KEY_NO) && InsideCity[playerid] && IsPlayerInRangeOfPoint(playerid, 3.0, 288.70, 169.70, 1007.17))
    {
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, 1481.0028, -1772.1364, 18.7890);
        SetPlayerFacingAngle(playerid, 0.0);
        SetCameraBehindPlayer(playerid);
        InsideCity[playerid] = false;
        SendClientMessage(playerid, COLOR_GREEN, "Voce saiu da Prefeitura BLUE.");
    }
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    new playerName[MAX_PLAYER_NAME + 1];
    new path[64];
    new storedPassword[64];
    new File:accountFile;

    if (dialogid == DIALOG_LOGIN || dialogid == DIALOG_REGISTER)
    {
        if (!response)
        {
            if (dialogid == DIALOG_LOGIN)
            {
                ShowPlayerDialog(playerid, DIALOG_FORGOT, DIALOG_STYLE_MSGBOX,
                    "Recuperar senha", "A senha desta conta esta salva no arquivo da conta no servidor.\\nPeça ao administrador para consultar ou redefinir sua senha.", "Entendi", "Sair");
                return 1;
            }
            Kick(playerid);
            return 1;
        }
        if (strlen(inputtext) < 4 || strlen(inputtext) > 32)
        {
            ShowAuthDialog(playerid, dialogid, "A senha precisa ter entre 4 e 32 caracteres.");
            return 1;
        }

        GetPlayerName(playerid, playerName, sizeof(playerName));
        GetAccountPath(playerName, path, sizeof(path));

        if (dialogid == DIALOG_REGISTER)
        {
            if (fexist(path))
            {
                ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
                    "BLUE RPG - Login", "Essa conta ja existe. Digite sua senha:", "Entrar", "Sair");
                return 1;
            }
            accountFile = fopen(path, io_write);
            if (!accountFile)
            {
                SendClientMessage(playerid, COLOR_RED, "Nao foi possivel criar sua conta. Verifique scriptfiles.");
                Kick(playerid);
                return 1;
            }
            fwrite(accountFile, inputtext);
            fclose(accountFile);
            PlayerLogged[playerid] = true;
            SendClientMessage(playerid, COLOR_GREEN, "Conta registrada com sucesso!");
            SpawnPlayer(playerid);
            return 1;
        }

        if (!fexist(path))
        {
            ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD,
                "BLUE RPG - Registro", "Conta nao encontrada. Crie sua conta:", "Registrar", "Sair");
            return 1;
        }
        accountFile = fopen(path, io_read);
        if (!accountFile)
        {
            SendClientMessage(playerid, COLOR_RED, "Nao foi possivel ler sua conta.");
            Kick(playerid);
            return 1;
        }
        fread(accountFile, storedPassword, sizeof(storedPassword));
        fclose(accountFile);
        StripLineEnd(storedPassword);
        if (!strcmp(storedPassword, inputtext, false))
        {
            PlayerLogged[playerid] = true;
            SendClientMessage(playerid, COLOR_GREEN, "Login realizado com sucesso!");
            SpawnPlayer(playerid);
        }
        else
        {
            ShowAuthDialog(playerid, DIALOG_LOGIN, "Senha incorreta. Tente novamente.");
        }
        return 1;
    }

    if (dialogid == DIALOG_JOBS)
    {
        if (response && InsideCity[playerid] && PlayerJob[playerid] == 0) StartJob(playerid, listitem + 1);
        return 1;
    }
    if (dialogid == DIALOG_FORGOT)
    {
        if (!response) Kick(playerid);
        else
        {
            GetPlayerName(playerid, playerName, sizeof(playerName));
            if (!strcmp(playerName, ADMIN_NAME, true))
                ShowPlayerDialog(playerid, DIALOG_RESET, DIALOG_STYLE_PASSWORD,
                    "BLUE RPG - Nova senha", "Digite sua nova senha (4 a 32 caracteres):", "Salvar", "Cancelar");
            else
                ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
                    "BLUE RPG - Login", "Fale com um administrador para redefinir sua senha.", "Entrar", "Esqueci");
        }
        return 1;
    }

    if (dialogid == DIALOG_RESET)
    {
        if (!response)
        {
            ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
                "BLUE RPG - Login", "Digite sua senha. Se nao lembrar, escolha Esqueci.", "Entrar", "Esqueci");
            return 1;
        }
        if (strlen(inputtext) < 4 || strlen(inputtext) > 32)
        {
            ShowPlayerDialog(playerid, DIALOG_RESET, DIALOG_STYLE_PASSWORD,
                "BLUE RPG - Nova senha", "A senha precisa ter entre 4 e 32 caracteres. Tente novamente:", "Salvar", "Cancelar");
            return 1;
        }
        GetPlayerName(playerid, playerName, sizeof(playerName));
        if (strcmp(playerName, ADMIN_NAME, true) != 0) return Kick(playerid);
        GetAccountPath(playerName, path, sizeof(path));
        accountFile = fopen(path, io_write);
        if (!accountFile)
        {
            SendClientMessage(playerid, COLOR_RED, "Nao foi possivel salvar a nova senha.");
            Kick(playerid);
            return 1;
        }
        fwrite(accountFile, inputtext);
        fclose(accountFile);
        PlayerLogged[playerid] = true;
        SendClientMessage(playerid, COLOR_GREEN, "Senha redefinida! Login realizado com sucesso.");
        SpawnPlayer(playerid);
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
                SendClientMessage(playerid, COLOR_GREEN, "Abra o mapa e clique no destino para teleportar.");
            }
            case 1: SaveCurrentLocation(playerid);
            case 2:
            {
                if (HasLastLoc[playerid])
                {
                    new coords[144];
                    format(coords, sizeof(coords), "Ultima posicao: X %.4f | Y %.4f | Z %.4f",
                        LastLocX[playerid], LastLocY[playerid], LastLocZ[playerid]);
                    SendClientMessage(playerid, COLOR_WHITE, coords);
                }
                else SendClientMessage(playerid, COLOR_RED, "Nenhuma posicao marcada. Use /setloc.");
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
        SendClientMessage(playerid, COLOR_BLUE, "BLUE RPG | Brasil Ficticio | Versao 0.3.0");
        return 1;
    }
    if (!strcmp(cmdtext, "/ajuda", true))
    {
        SendClientMessage(playerid, COLOR_WHITE, "Use os menus e botoes de interacao. Administrador: /admin, /setloc, /getloc.");
        return 1;
    }
    if (!strcmp(cmdtext, "/admin", true))
    {
        if (!IsPlayerAdminBlue(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Voce nao tem permissao.");
            return 1;
        }
        ShowPlayerDialog(playerid, DIALOG_ADMIN, DIALOG_STYLE_LIST, "BLUE RPG - Painel Admin",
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


public OnPlayerEnterCheckpoint(playerid)
{
    if (PlayerJob[playerid] == 0) return 1;
    JobStep[playerid]++;
    if (JobStep[playerid] >= 5)
    {
        GivePlayerMoney(playerid, PlayerJob[playerid] == 1 ? 500 : (PlayerJob[playerid] == 2 ? 700 : 900));
        SendClientMessage(playerid, COLOR_GREEN, "Rota concluida! Pagamento recebido.");
        FinishJob(playerid, true);
        return 1;
    }
    SetPlayerCheckpoint(playerid, RouteX[PlayerJob[playerid]-1][JobStep[playerid]], RouteY[PlayerJob[playerid]-1][JobStep[playerid]], 13.0, 5.0);
    SendClientMessage(playerid, COLOR_WHITE, "Checkpoint concluido. Siga para o proximo destino.");
    return 1;
}

stock StartJob(playerid, jobid)
{
    new model;
    new Float:x = 1488.0, Float:y = -1738.0, Float:z = 13.5;
    if (jobid == 1) model = 482;
    else if (jobid == 2) { model = 408; x = 1498.0; }
    else { model = 431; x = 1508.0; }
    PlayerJob[playerid] = jobid;
    JobStep[playerid] = 0;
    JobVehicle[playerid] = CreateVehicle(model, x, y, z, 90.0, 1, 1, -1);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, x + 2.0, y, z);
    PutPlayerInVehicle(playerid, JobVehicle[playerid], 0);
    InsideCity[playerid] = false;
    SetPlayerCheckpoint(playerid, RouteX[jobid-1][0], RouteY[jobid-1][0], 13.0, 5.0);
    if (jobid == 1) SendClientMessage(playerid, COLOR_GREEN, "Entregador: complete 5 entregas para receber $500.");
    else if (jobid == 2) SendClientMessage(playerid, COLOR_GREEN, "Coletor: complete 5 coletas para receber $700.");
    else SendClientMessage(playerid, COLOR_GREEN, "Motorista: complete 5 paradas para receber $900.");
    return 1;
}

stock FinishJob(playerid, bool:completed)
{
    DisablePlayerCheckpoint(playerid);
    if (JobVehicle[playerid] != INVALID_VEHICLE_ID)
    {
        RemovePlayerFromVehicle(playerid);
        DestroyVehicle(JobVehicle[playerid]);
        JobVehicle[playerid] = INVALID_VEHICLE_ID;
    }
    PlayerJob[playerid] = 0;
    JobStep[playerid] = 0;
    if (!completed) SendClientMessage(playerid, COLOR_RED, "Emprego cancelado. Sem pagamento.");
    return 1;
}

stock GetAccountPath(const playerName[], path[], size)
{
    format(path, size, "BLUE_%s.txt", playerName);
    return 1;
}

stock StripLineEnd(string[])
{
    new pos = strfind(string, "\r", true);
    if (pos != -1) string[pos] = EOS;
    pos = strfind(string, "\n", true);
    if (pos != -1) string[pos] = EOS;
    return 1;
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
    SendClientMessage(playerid, COLOR_WHITE, "Envie esses valores para ajustar esse local no mapa.");
    return 1;
}
