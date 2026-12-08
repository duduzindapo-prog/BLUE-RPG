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
#define DIALOG_SHOP 1006
#define DIALOG_PHONE_SPOTIFY 1007
#define DIALOG_PHONE_RESULTS 1008
#define SHOP_WORLD 78
#define SHOP_INTERIOR 17
#define COLOR_YELLOW 0xF1C40FFF
#define CITY_WORLD 77
#define CITY_INTERIOR 3
#define ADMIN_NAME "lobo_blue"

new bool:PlayerLogged[MAX_PLAYERS];
new bool:MapTeleportEnabled[MAX_PLAYERS];
new Float:LastLocX[MAX_PLAYERS], Float:LastLocY[MAX_PLAYERS], Float:LastLocZ[MAX_PLAYERS];
new bool:HasLastLoc[MAX_PLAYERS];
new CityEntrancePickup, CityExitPickup;
new JobActor, ShopActor;
new bool:HasPhone[MAX_PLAYERS], bool:HasMP3[MAX_PLAYERS], bool:HasJBL[MAX_PLAYERS];
new bool:RadioPlaying[MAX_PLAYERS];
new PlayerText:PhoneBG[MAX_PLAYERS], PlayerText:PhoneTitle[MAX_PLAYERS], PlayerText:PhoneSpotify[MAX_PLAYERS], PlayerText:PhoneUber[MAX_PLAYERS], PlayerText:PhoneWhats[MAX_PLAYERS], PlayerText:PhoneCall[MAX_PLAYERS], PlayerText:PhoneClose[MAX_PLAYERS];
new Float:JobRouteX[4][5] = {{1350.0,1420.0,1490.0,1560.0,1630.0},{1620.0,1680.0,1750.0,1810.0,1740.0},{2480.0,2420.0,2360.0,2300.0,2380.0},{1450.0,1510.0,1570.0,1630.0,1550.0}};
new Float:JobRouteY[4][5] = {{-1750.0,-1710.0,-1680.0,-1720.0,-1780.0},{-1700.0,-1650.0,-1600.0,-1660.0,-1740.0},{-1660.0,-1590.0,-1530.0,-1600.0,-1710.0},{-1020.0,-1080.0,-1140.0,-1200.0,-1120.0}};
new bool:InsideCity[MAX_PLAYERS];
new PlayerJob[MAX_PLAYERS], JobStep[MAX_PLAYERS], JobVehicle[MAX_PLAYERS];
new OriginalSkin[MAX_PLAYERS], VehicleFuel[MAX_VEHICLES], HudTicks[MAX_PLAYERS];
new Text:VehicleHud[MAX_PLAYERS];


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
    // Decoracao de Natal na area externa indicada pelo administrador.
    CreateObject(19076, 1479.8259, -1674.1934, 13.35, 0.0, 0.0, 0.0);
    CreateObject(19054, 1477.9, -1674.2, 13.45, 0.0, 0.0, 15.0);
    CreateObject(19055, 1481.7, -1674.2, 13.45, 0.0, 0.0, 330.0);
    CreateObject(19056, 1479.8, -1676.1, 13.45, 0.0, 0.0, 0.0);
    JobActor = CreateActor(17, 298.7850, 181.3721, 1007.1718, 180.0);
    SetActorVirtualWorld(JobActor, CITY_WORLD);
    Create3DTextLabel("CENTRAL DE EMPREGOS - Pressione F", COLOR_WHITE, 298.7850, 181.3721, 1008.0, 8.0, CITY_WORLD, 0);
    Create3DTextLabel("SAIDA - pressione N", COLOR_RED, 288.70, 169.70, 1008.0, 15.0, CITY_WORLD, 0);
    Create3DTextLabel("BLUE 24/7 - pressione N para entrar", COLOR_WHITE, 1352.3205, -1759.2500, 14.5, 15.0, 0, 0);
    ShopActor = CreateActor(12, -26.0, -184.2, 1003.5469, 0.0);
    SetActorVirtualWorld(ShopActor, SHOP_WORLD);
    Create3DTextLabel("ATENDIMENTO 24/7 - pressione F", COLOR_WHITE, -26.0, -182.8, 1004.3, 8.0, SHOP_WORLD, 0);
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
    OriginalSkin[playerid] = GetPlayerSkin(playerid);
    HudTicks[playerid] = 0;
    HasPhone[playerid] = false; HasMP3[playerid] = false; HasJBL[playerid] = false;
    RadioPlaying[playerid] = false;
    CreatePhoneInterface(playerid);
    VehicleHud[playerid] = TextDrawCreate(475.0, 355.0, "BLUE MOTOR~n~KM/H: 0  |  GAS: 100%~n~DURABILIDADE: 100%");
    TextDrawLetterSize(VehicleHud[playerid], 0.22, 1.05);
    TextDrawColor(VehicleHud[playerid], COLOR_WHITE);
    TextDrawSetOutline(VehicleHud[playerid], 1);
    TextDrawBackgroundColor(VehicleHud[playerid], 0x071426CC);
    TextDrawFont(VehicleHud[playerid], 1);
    TextDrawSetProportional(VehicleHud[playerid], 1);
    TextDrawUseBox(VehicleHud[playerid], 1);
    TextDrawBoxColor(VehicleHud[playerid], 0x071426CC);
    TextDrawTextSize(VehicleHud[playerid], 630.0, 0.0);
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
    StopAudioStreamForPlayer(playerid);
    RadioPlaying[playerid] = false;
    TextDrawDestroy(VehicleHud[playerid]);
    DestroyPhoneInterface(playerid);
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
        SendClientMessage(playerid, COLOR_WHITE, "PREFEITURA BLUE: pressione N para entrar.");
    return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if ((newkeys & KEY_NO) && GetPlayerInterior(playerid) == 0 && IsPlayerInRangeOfPoint(playerid, 3.5, 1352.3205, -1759.2500, 13.5078))
    {
        SetPlayerInterior(playerid, SHOP_INTERIOR); SetPlayerVirtualWorld(playerid, SHOP_WORLD);
        SetPlayerPos(playerid, -26.0, -186.5, 1003.5469); SetPlayerFacingAngle(playerid, 0.0); SetCameraBehindPlayer(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Voce entrou na BLUE 24/7. Fale com a atendente usando F."); return 1;
    }
    if ((newkeys & KEY_NO) && GetPlayerInterior(playerid) == SHOP_INTERIOR && GetPlayerVirtualWorld(playerid) == SHOP_WORLD && IsPlayerInRangeOfPoint(playerid, 3.0, -26.0, -186.5, 1003.5469))
    {
        SetPlayerInterior(playerid, 0); SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, 1352.3205, -1759.2500, 13.5078); SetCameraBehindPlayer(playerid); return 1;
    }
    if ((newkeys & KEY_NO) && !InsideCity[playerid] && IsPlayerInRangeOfPoint(playerid, 3.5, 1481.0028, -1772.1364, 18.7890))
    {
        SetPlayerInterior(playerid, CITY_INTERIOR);
        SetPlayerVirtualWorld(playerid, CITY_WORLD);
        SetPlayerPos(playerid, 288.70, 169.70, 1007.17);
        SetPlayerFacingAngle(playerid, 180.0);
        SetCameraBehindPlayer(playerid);
        InsideCity[playerid] = true;
        SendClientMessage(playerid, COLOR_GREEN, "Bem-vindo a Prefeitura BLUE. Para sair, pressione N perto da saida.");
        SendClientMessage(playerid, COLOR_WHITE, "Aproxime-se do NPC atras do balcao e pressione F para escolher seu trabalho.");
        return 1;
    }
    if ((newkeys & KEY_SECONDARY_ATTACK) && GetPlayerInterior(playerid) == SHOP_INTERIOR && GetPlayerVirtualWorld(playerid) == SHOP_WORLD && IsPlayerInRangeOfPoint(playerid, 3.5, -26.0, -182.8, 1003.5469))
    {
        ShowPlayerDialog(playerid, DIALOG_SHOP, DIALOG_STYLE_LIST, "BLUE 24/7 - Eletronicos", "Celular smartphone - $1.200\nMP3 Player - $500\nCaixa JBL - $800", "Comprar", "Sair"); return 1;
    }
    if ((newkeys & KEY_SECONDARY_ATTACK) && InsideCity[playerid])
    {
        if (PlayerJob[playerid] != 0)
        {
            SendClientMessage(playerid, COLOR_RED, "Voce ja esta empregado. Termine sua rota antes de escolher outro trabalho.");
            return 1;
        }
        if (IsPlayerInRangeOfPoint(playerid, 3.5, 298.7850, 181.3721, 1007.1718))
        {
            ShowPlayerDialog(playerid, DIALOG_JOBS, DIALOG_STYLE_LIST,
                "Central de Empregos BLUE",
                "Entregador de Pizza - $350 por rota\nEntregador de Encomendas - $450 por rota\nColetor de Lixo - $500 por rota\nMotorista de Onibus - $600 por rota",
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
        if (response && InsideCity[playerid] && PlayerJob[playerid] == 0 && listitem >= 0 && listitem < 4) StartJob(playerid, listitem + 1);
        return 1;
    }
    if (dialogid == DIALOG_SHOP)
    {
        if (!response) return 1;
        new price = listitem == 0 ? 1200 : (listitem == 1 ? 500 : 800);
        if (listitem < 0 || listitem > 2) return 1;
        if (GetPlayerMoney(playerid) < price) { SendClientMessage(playerid, COLOR_RED, "Dinheiro insuficiente. Trabalhe para conseguir."); return 1; }
        if ((listitem == 0 && HasPhone[playerid]) || (listitem == 1 && HasMP3[playerid]) || (listitem == 2 && HasJBL[playerid])) { SendClientMessage(playerid, COLOR_RED, "Voce ja possui esse item."); return 1; }
        GivePlayerMoney(playerid, -price);
        if (listitem == 0) HasPhone[playerid] = true; else if (listitem == 1) HasMP3[playerid] = true; else HasJBL[playerid] = true;
        SendClientMessage(playerid, COLOR_GREEN, "Compra realizada! Item adicionado ao inventario desta sessao."); return 1;
    }
    if (dialogid == DIALOG_PHONE_SPOTIFY)
    {
        if (!response) return 1;
        ShowPlayerDialog(playerid, DIALOG_PHONE_RESULTS, DIALOG_STYLE_LIST,
            "RADIO FUNK - SUCESSO FM 88.3",
            "Tocar radio\nParar radio",
            "Selecionar", "Voltar");
        return 1;
    }
    if (dialogid == DIALOG_PHONE_RESULTS)
    {
        if (!response) return 1;
        if (listitem == 0)
        {
            PlayAudioStreamForPlayer(playerid, "https://servidor36.brlogic.com:8300/live?1696916321806");
            RadioPlaying[playerid] = true;
            SendClientMessage(playerid, COLOR_GREEN, "Radio Sucesso FM 88.3 iniciada! Use RADIO FUNK no celular para parar.");
        }
        else if (listitem == 1)
        {
            StopAudioStreamForPlayer(playerid);
            RadioPlaying[playerid] = false;
            SendClientMessage(playerid, COLOR_YELLOW, "Radio desligada.");
        }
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

    if (!strcmp(cmdtext, "/cel", true))
    {
        if (!HasPhone[playerid]) { SendClientMessage(playerid, COLOR_RED, "Compre um celular na BLUE 24/7 primeiro."); return 1; }
        ShowPhoneInterface(playerid); return 1;
    }
    if (!strcmp(cmdtext, "/cancelar", true))
    {
        if (PlayerJob[playerid] == 0) { SendClientMessage(playerid, COLOR_RED, "Voce nao esta trabalhando."); return 1; }
        FinishJob(playerid, false); return 1;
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


public OnVehicleSpawn(vehicleid)
{
    VehicleFuel[vehicleid] = 100;
    return 1;
}

public OnPlayerStateChange(playerid, newstate, oldstate)
{
    if (newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER)
        TextDrawShowForPlayer(playerid, VehicleHud[playerid]);
    else
        TextDrawHideForPlayer(playerid, VehicleHud[playerid]);
    return 1;
}

public OnPlayerUpdate(playerid)
{
    new vehicleid, Float:vx, Float:vy, Float:vz, Float:health, speed, fuel, durability;
    new panel[144];
    if (!PlayerLogged[playerid] || GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 1;
    vehicleid = GetPlayerVehicleID(playerid);
    if (vehicleid == INVALID_VEHICLE_ID) return 1;
    GetVehicleVelocity(vehicleid, vx, vy, vz);
    speed = floatround(floatsqroot(vx*vx + vy*vy + vz*vz) * 180.0);
    HudTicks[playerid]++;
    if (HudTicks[playerid] >= 100)
    {
        HudTicks[playerid] = 0;
        if (speed > 5 && VehicleFuel[vehicleid] > 0) VehicleFuel[vehicleid]--;
    }
    fuel = VehicleFuel[vehicleid];
    GetVehicleHealth(vehicleid, health);
    durability = floatround(health / 10.0);
    if (durability > 100) durability = 100;
    format(panel, sizeof(panel), "BLUE MOTOR~n~KM/H: %d  |  GAS: %d%%~n~DURABILIDADE: %d%%", speed, fuel, durability);
    TextDrawSetString(VehicleHud[playerid], panel);
    if (fuel == 0) SetVehicleVelocity(vehicleid, 0.0, 0.0, 0.0);
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    if (PlayerJob[playerid] == 0) return 1;
    JobStep[playerid]++;
    if (JobStep[playerid] >= 5)
    {
        GivePlayerMoney(playerid, PlayerJob[playerid] == 1 ? 350 : (PlayerJob[playerid] == 2 ? 450 : (PlayerJob[playerid] == 3 ? 500 : 600)));
        SendClientMessage(playerid, COLOR_GREEN, "Rota concluida! Pagamento recebido.");
        FinishJob(playerid, true);
        return 1;
    }
    SetPlayerCheckpoint(playerid, JobRouteX[PlayerJob[playerid]-1][JobStep[playerid]], JobRouteY[PlayerJob[playerid]-1][JobStep[playerid]], 13.0, 5.0);
    SendClientMessage(playerid, COLOR_WHITE, "Checkpoint concluido. Siga para o proximo destino.");
    return 1;
}

stock StartJob(playerid, jobid)
{
    new model;
    new Float:x, Float:y, Float:z = 14.0;
    if (jobid == 1) { model = 448; x = 1340.0; y = -1759.0; }
    else if (jobid == 2) { model = 482; x = 1360.0; y = -1759.0; }
    else if (jobid == 3) { model = 408; x = 1380.0; y = -1759.0; }
    else { model = 431; x = 1400.0; y = -1759.0; }
    PlayerJob[playerid] = jobid;
    JobStep[playerid] = 0;
    if (jobid == 1) SetPlayerSkin(playerid, 155);
    else if (jobid == 2) SetPlayerSkin(playerid, 16);
    else if (jobid == 3) SetPlayerSkin(playerid, 27);
    else SetPlayerSkin(playerid, 61);
    JobVehicle[playerid] = CreateVehicle(model, x, y, z, 90.0, 1, 1, -1);
    if (JobVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        PlayerJob[playerid] = 0;
        SetPlayerSkin(playerid, OriginalSkin[playerid]);
        SendClientMessage(playerid, COLOR_RED, "Nao foi possivel criar o veiculo. Tente novamente.");
        return 1;
    }
    VehicleFuel[JobVehicle[playerid]] = 100;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, x + 2.0, y, z + 0.5);
    PutPlayerInVehicle(playerid, JobVehicle[playerid], 0);
    InsideCity[playerid] = false;
    SetPlayerCheckpoint(playerid, JobRouteX[jobid-1][0], JobRouteY[jobid-1][0], 14.0, 5.0);
    if (jobid == 1) SendClientMessage(playerid, COLOR_GREEN, "Entregador de pizza: leve 5 pedidos. Pagamento: $350.");
    else if (jobid == 2) SendClientMessage(playerid, COLOR_GREEN, "Entregador: complete 5 encomendas. Pagamento: $450.");
    else if (jobid == 3) SendClientMessage(playerid, COLOR_GREEN, "Coletor: complete 5 coletas. Pagamento: $500.");
    else SendClientMessage(playerid, COLOR_GREEN, "Motorista: complete 5 paradas. Pagamento: $600.");
    return 1;
}

stock FinishJob(playerid, bool:completed)
{
    DisablePlayerCheckpoint(playerid);
    if (JobVehicle[playerid] != INVALID_VEHICLE_ID)
    {
        TextDrawHideForPlayer(playerid, VehicleHud[playerid]);
        RemovePlayerFromVehicle(playerid);
        DestroyVehicle(JobVehicle[playerid]);
        JobVehicle[playerid] = INVALID_VEHICLE_ID;
    }
    PlayerJob[playerid] = 0;
    JobStep[playerid] = 0;
    SetPlayerSkin(playerid, OriginalSkin[playerid]);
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


stock CreatePhoneInterface(playerid)
{
    PhoneBG[playerid] = CreatePlayerTextDraw(playerid, 500.0, 250.0, "_");
    PlayerTextDrawUseBox(playerid, PhoneBG[playerid], 1); PlayerTextDrawBoxColor(playerid, PhoneBG[playerid], 0x101820EE);
    PlayerTextDrawTextSize(playerid, PhoneBG[playerid], 635.0, 0.0); PlayerTextDrawLetterSize(playerid, PhoneBG[playerid], 0.0, 18.0);
    PhoneTitle[playerid] = CreatePlayerTextDraw(playerid, 510.0, 258.0, "BLUE PHONE");
    PlayerTextDrawFont(playerid, PhoneTitle[playerid], 2); PlayerTextDrawLetterSize(playerid, PhoneTitle[playerid], 0.25, 1.2); PlayerTextDrawColor(playerid, PhoneTitle[playerid], COLOR_WHITE);
    PhoneSpotify[playerid] = CreatePlayerTextDraw(playerid, 510.0, 285.0, "RADIO FUNK");
    PhoneUber[playerid] = CreatePlayerTextDraw(playerid, 510.0, 310.0, "UBER");
    PhoneWhats[playerid] = CreatePlayerTextDraw(playerid, 510.0, 335.0, "WHATSAPP");
    PhoneCall[playerid] = CreatePlayerTextDraw(playerid, 510.0, 360.0, "LIGACAO");
    PhoneClose[playerid] = CreatePlayerTextDraw(playerid, 590.0, 390.0, "FECHAR");
    PlayerTextDrawTextSize(playerid, PhoneSpotify[playerid], 625.0, 303.0);
    PlayerTextDrawTextSize(playerid, PhoneUber[playerid], 625.0, 328.0);
    PlayerTextDrawTextSize(playerid, PhoneWhats[playerid], 625.0, 353.0);
    PlayerTextDrawTextSize(playerid, PhoneCall[playerid], 625.0, 378.0);
    PlayerTextDrawTextSize(playerid, PhoneClose[playerid], 630.0, 408.0);
    new PlayerText:items[5]; items[0]=PhoneSpotify[playerid]; items[1]=PhoneUber[playerid]; items[2]=PhoneWhats[playerid]; items[3]=PhoneCall[playerid]; items[4]=PhoneClose[playerid];
    for (new i=0; i<5; i++) { PlayerTextDrawFont(playerid, items[i], 2); PlayerTextDrawLetterSize(playerid, items[i], 0.22, 1.0); PlayerTextDrawColor(playerid, items[i], COLOR_WHITE); PlayerTextDrawSetSelectable(playerid, items[i], 1); }
    return 1;
}
stock ShowPhoneInterface(playerid)
{
    PlayerTextDrawShow(playerid, PhoneBG[playerid]); PlayerTextDrawShow(playerid, PhoneTitle[playerid]);
    PlayerTextDrawShow(playerid, PhoneSpotify[playerid]); PlayerTextDrawShow(playerid, PhoneUber[playerid]);
    PlayerTextDrawShow(playerid, PhoneWhats[playerid]); PlayerTextDrawShow(playerid, PhoneCall[playerid]); PlayerTextDrawShow(playerid, PhoneClose[playerid]);
    SelectTextDraw(playerid, COLOR_BLUE); return 1;
}
stock DestroyPhoneInterface(playerid)
{
    PlayerTextDrawDestroy(playerid, PhoneBG[playerid]); PlayerTextDrawDestroy(playerid, PhoneTitle[playerid]);
    PlayerTextDrawDestroy(playerid, PhoneSpotify[playerid]); PlayerTextDrawDestroy(playerid, PhoneUber[playerid]);
    PlayerTextDrawDestroy(playerid, PhoneWhats[playerid]); PlayerTextDrawDestroy(playerid, PhoneCall[playerid]); PlayerTextDrawDestroy(playerid, PhoneClose[playerid]);
    return 1;
}
public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if (playertextid == PhoneSpotify[playerid])
    {
        if (!HasPhone[playerid]) { SendClientMessage(playerid, COLOR_RED, "Voce precisa ter um celular."); return 1; }
        ShowPlayerDialog(playerid, DIALOG_PHONE_SPOTIFY, DIALOG_STYLE_MSGBOX, "RADIO FUNK", "Radio Sucesso FM 88.3\nToque em OK para abrir os controles.", "Abrir", "Voltar"); return 1;
    }
    if (playertextid == PhoneUber[playerid]) { SendClientMessage(playerid, COLOR_YELLOW, "Uber BLUE: aplicativo em desenvolvimento."); return 1; }
    if (playertextid == PhoneWhats[playerid]) { SendClientMessage(playerid, COLOR_YELLOW, "WhatsApp BLUE: aplicativo em desenvolvimento."); return 1; }
    if (playertextid == PhoneCall[playerid]) { SendClientMessage(playerid, COLOR_YELLOW, "Ligacoes BLUE: aplicativo em desenvolvimento."); return 1; }
    if (playertextid == PhoneClose[playerid])
    {
        CancelSelectTextDraw(playerid); PlayerTextDrawHide(playerid, PhoneBG[playerid]); PlayerTextDrawHide(playerid, PhoneTitle[playerid]);
        PlayerTextDrawHide(playerid, PhoneSpotify[playerid]); PlayerTextDrawHide(playerid, PhoneUber[playerid]); PlayerTextDrawHide(playerid, PhoneWhats[playerid]);
        PlayerTextDrawHide(playerid, PhoneCall[playerid]); PlayerTextDrawHide(playerid, PhoneClose[playerid]); return 1;
    }
    return 0;
}
