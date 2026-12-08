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
#define DIALOG_SPAWNCHOICE 1009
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
new ScooterPickup, ScooterVehicle;
new JobBriefcasePickup[4], JobVehiclePickup[4];
new bool:HasSavedPosition[MAX_PLAYERS];
new Float:SavedX[MAX_PLAYERS], Float:SavedY[MAX_PLAYERS], Float:SavedZ[MAX_PLAYERS];
new bool:AwaitSpawnChoice[MAX_PLAYERS];
new bool:HasPhone[MAX_PLAYERS], bool:HasMP3[MAX_PLAYERS], bool:HasJBL[MAX_PLAYERS];
new bool:RadioPlaying[MAX_PLAYERS];
new PlayerText:PhoneBG[MAX_PLAYERS], PlayerText:PhoneTitle[MAX_PLAYERS], PlayerText:PhoneSpotify[MAX_PLAYERS], PlayerText:PhoneUber[MAX_PLAYERS], PlayerText:PhoneWhats[MAX_PLAYERS], PlayerText:PhoneCall[MAX_PLAYERS], PlayerText:PhoneClose[MAX_PLAYERS], PlayerText:PhoneOpen[MAX_PLAYERS];
new PlayerText:InvButton[MAX_PLAYERS], PlayerText:InvBG[MAX_PLAYERS], PlayerText:InvHeader[MAX_PLAYERS], PlayerText:InvPlayerInfo[MAX_PLAYERS], PlayerText:InvCapacity[MAX_PLAYERS], PlayerText:InvTrade[MAX_PLAYERS], PlayerText:InvTabs[MAX_PLAYERS], PlayerText:InvClose[MAX_PLAYERS], PlayerText:InvSlots[MAX_PLAYERS][15];
new bool:InventoryVisible[MAX_PLAYERS];
new Float:JobRouteX[4][5] = {{2080.0,1960.0,1830.0,1710.0,1600.0},{2210.0,2300.0,2420.0,2510.0,2630.0},{2190.0,2100.0,1980.0,1880.0,1800.0},{1060.0,1200.0,1350.0,1500.0,1650.0}};
new Float:JobRouteY[4][5] = {{-1770.0,-1780.0,-1850.0,-1880.0,-1810.0},{-2260.0,-2150.0,-2050.0,-1900.0,-1800.0},{-1970.0,-1900.0,-1880.0,-1970.0,-2050.0},{-1300.0,-1350.0,-1400.0,-1450.0,-1500.0}};
new Float:JobSpawnX[4] = {2105.4,2160.0,2190.0,1060.0};
new Float:JobSpawnY[4] = {-1806.5,-2260.0,-1970.0,-1350.0};
new Float:JobSpawnZ[4] = {13.5,13.5,13.5,13.5};
new Float:JobSpawnAngle[4] = {90.0,0.0,90.0,90.0};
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
    ScooterVehicle = INVALID_VEHICLE_ID;
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(true);
    SetNameTagDrawDistance(35.0);
    DisableInteriorEnterExits();
    EnableStuntBonusForAll(false);
    AddPlayerClass(0, 1481.0028, -1772.1364, 18.7890, 0.0, 0, 0, 0, 0, 0, 0);
    CityEntrancePickup = CreatePickup(1318, 1, 1481.0028, -1772.1364, 18.7890, 0);
    CityExitPickup = CreatePickup(1318, 1, 288.70, 169.70, 1007.17, CITY_WORLD);
    Create3DTextLabel("PREFEITURA BLUE", COLOR_RED, 1481.0028, -1772.1364, 20.0, 25.0, 0, 0);
    ScooterPickup = CreatePickup(1318, 1, 1501.3404, -1744.9415, 13.5468, 0);
    Create3DTextLabel("SCOOTER GRATUITA - PRESSIONE F | UNICA NO SERVIDOR", COLOR_YELLOW, 1501.3404, -1744.9415, 15.0, 15.0, 0, 0);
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
    ShopActor = CreateActor(12, -21.8990, -186.8148, 1003.5468, 0.0);
    SetActorVirtualWorld(ShopActor, SHOP_WORLD);
    Create3DTextLabel("ATENDIMENTO 24/7 - pressione F", COLOR_WHITE, -21.8990, -185.5, 1004.3, 8.0, SHOP_WORLD, 0);
    Create3DTextLabel("BASE PIZZA - INICIO DAS ENTREGAS", COLOR_WHITE, 2105.4, -1806.5, 14.5, 18.0, 0, 0);
    Create3DTextLabel("CENTRAL DE ENCOMENDAS", COLOR_WHITE, 2160.0, -2260.0, 14.5, 18.0, 0, 0);
    Create3DTextLabel("GARAGEM DA COLETA DE LIXO", COLOR_WHITE, 2190.0, -1970.0, 14.5, 18.0, 0, 0);
    Create3DTextLabel("TERMINAL DE ONIBUS - GARAGEM", COLOR_WHITE, 1060.0, -1350.0, 14.5, 18.0, 0, 0);
    for (new j = 0; j < 4; j++)
    {
        JobBriefcasePickup[j] = CreatePickup(1210, 1, JobSpawnX[j], JobSpawnY[j], JobSpawnZ[j], 0);
        JobVehiclePickup[j] = CreatePickup(1318, 1, JobSpawnX[j] + 5.0, JobSpawnY[j] + 3.0, JobSpawnZ[j], 0);
    }
    Create3DTextLabel("MALETA - RETIRE SEU SERVICO", COLOR_YELLOW, 2105.4, -1806.5, 15.0, 12.0, 0, 0);
    Create3DTextLabel("MALETA - RETIRE SEU SERVICO", COLOR_YELLOW, 2160.0, -2260.0, 15.0, 12.0, 0, 0);
    Create3DTextLabel("MALETA - RETIRE SEU SERVICO", COLOR_YELLOW, 2190.0, -1970.0, 15.0, 12.0, 0, 0);
    Create3DTextLabel("MALETA - RETIRE SEU SERVICO", COLOR_YELLOW, 1060.0, -1350.0, 15.0, 12.0, 0, 0);
    Create3DTextLabel("SETA - VEICULO DE SERVICO | F", COLOR_RED, 2110.4, -1803.5, 15.0, 12.0, 0, 0);
    Create3DTextLabel("SETA - VEICULO DE SERVICO | F", COLOR_RED, 2165.0, -2257.0, 15.0, 12.0, 0, 0);
    Create3DTextLabel("SETA - VEICULO DE SERVICO | F", COLOR_RED, 2195.0, -1967.0, 15.0, 12.0, 0, 0);
    Create3DTextLabel("SETA - VEICULO DE SERVICO | F", COLOR_RED, 1065.0, -1347.0, 15.0, 12.0, 0, 0);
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
    HasSavedPosition[playerid] = false;
    AwaitSpawnChoice[playerid] = false;
    InsideCity[playerid] = false;
    PlayerJob[playerid] = 0;
    JobStep[playerid] = 0;
    JobVehicle[playerid] = INVALID_VEHICLE_ID;
    OriginalSkin[playerid] = GetPlayerSkin(playerid);
    HudTicks[playerid] = 0;
    HasPhone[playerid] = false; HasMP3[playerid] = false; HasJBL[playerid] = false;
    RadioPlaying[playerid] = false;
    CreatePhoneInterface(playerid);
    CreateInventoryInterface(playerid);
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
    SetPlayerMapIcon(playerid, 1, 1352.3205, -1759.2500, 13.5078, 50, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 3, 1501.3404, -1744.9415, 13.5468, 55, 0, MAPICON_GLOBAL);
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
    if (PlayerLogged[playerid]) { SavePlayerMoney(playerid); if (GetPlayerInterior(playerid) == 0 && GetPlayerVirtualWorld(playerid) == 0) SavePlayerPosition(playerid); }
    format(message, sizeof(message), "[BLUE RPG] %s desconectou. Motivo: %d", playerName, reason);
    print(message);
    PlayerLogged[playerid] = false;
    MapTeleportEnabled[playerid] = false;
    StopAudioStreamForPlayer(playerid);
    RadioPlaying[playerid] = false;
    TextDrawDestroy(VehicleHud[playerid]);
    DestroyPhoneInterface(playerid);
    DestroyInventoryInterface(playerid);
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
    if (AwaitSpawnChoice[playerid])
    {
        AwaitSpawnChoice[playerid] = false;
        if (HasSavedPosition[playerid])
            ShowPlayerDialog(playerid, DIALOG_SPAWNCHOICE, DIALOG_STYLE_MSGBOX, "BLUE RPG - Escolha seu local", "Deseja voltar ao ultimo local onde saiu ou comecar na Prefeitura?", "Ultimo local", "Prefeitura");
        else
            ShowPlayerDialog(playerid, DIALOG_SPAWNCHOICE, DIALOG_STYLE_MSGBOX, "BLUE RPG - Escolha seu local", "Esta conta ainda nao tem um local anterior salvo. Deseja iniciar na Prefeitura?", "Prefeitura", "Prefeitura");
    }
    else SendClientMessage(playerid, COLOR_GREEN, "Voce chegou a Los Santos. Bem-vindo ao BLUE RPG!");
    SelectTextDraw(playerid, COLOR_RED);
    return 1;
}


public OnPlayerPickUpPickup(playerid, pickupid)
{
    if (!PlayerLogged[playerid]) return 1;
    if (pickupid == CityEntrancePickup && !InsideCity[playerid])
        SendClientMessage(playerid, COLOR_WHITE, "PREFEITURA BLUE: pressione N para entrar.");
    if (pickupid == ScooterPickup)
        SendClientMessage(playerid, COLOR_YELLOW, "SCOOTER: pressione F para retirar. Existe apenas uma no servidor.");
    for (new j = 0; j < 4; j++)
    {
        if (pickupid == JobBriefcasePickup[j] && PlayerJob[playerid] == j + 1 && JobVehicle[playerid] == INVALID_VEHICLE_ID)
            SendClientMessage(playerid, COLOR_YELLOW, "Servico confirmado! Siga ate a seta proxima para retirar o veiculo e iniciar a rota.");
        if (pickupid == JobVehiclePickup[j] && PlayerJob[playerid] == j + 1 && JobVehicle[playerid] == INVALID_VEHICLE_ID)
            SendClientMessage(playerid, COLOR_YELLOW, "Pressione F para retirar seu veiculo de trabalho.");
    }
    return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if ((newkeys & KEY_YES) && PlayerLogged[playerid])
    {
        if (InventoryVisible[playerid]) HideInventory(playerid); else ShowInventory(playerid);
        return 1;
    }
    if ((newkeys & KEY_SECONDARY_ATTACK) && PlayerLogged[playerid] && IsPlayerInRangeOfPoint(playerid, 3.5, 1501.3404, -1744.9415, 13.5468))
    {
        if (ScooterVehicle != INVALID_VEHICLE_ID)
        {
            SendClientMessage(playerid, COLOR_RED, "A unica scooter ja esta no mundo. Aguarde ela ser destruida.");
            return 1;
        }
        ScooterVehicle = CreateVehicle(462, 1501.3404, -1744.9415, 13.5468, 90.0, 1, 1, -1);
        if (ScooterVehicle == INVALID_VEHICLE_ID)
        {
            SendClientMessage(playerid, COLOR_RED, "Nao foi possivel criar a scooter.");
            return 1;
        }
        SetVehicleVirtualWorld(ScooterVehicle, 0);
        SendClientMessage(playerid, COLOR_GREEN, "Scooter criada! Existe apenas uma no servidor.");
        return 1;
    }
    if ((newkeys & KEY_SECONDARY_ATTACK) && PlayerJob[playerid] > 0 && JobVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        new j = PlayerJob[playerid] - 1;
        if (IsPlayerInRangeOfPoint(playerid, 3.5, JobSpawnX[j] + 5.0, JobSpawnY[j] + 3.0, JobSpawnZ[j]))
        {
            SpawnJobVehicle(playerid, PlayerJob[playerid]);
            return 1;
        }
    }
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
    if ((newkeys & KEY_SECONDARY_ATTACK) && GetPlayerInterior(playerid) == SHOP_INTERIOR && GetPlayerVirtualWorld(playerid) == SHOP_WORLD && IsPlayerInRangeOfPoint(playerid, 3.5, -21.8990, -186.8148, 1003.5468))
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
            ResetPlayerMoney(playerid); GivePlayerMoney(playerid, 5000); SavePlayerMoney(playerid);
            SendClientMessage(playerid, COLOR_GREEN, "Conta registrada! Saldo inicial: $5000.");
            HasSavedPosition[playerid] = LoadPlayerPosition(playerid);
            AwaitSpawnChoice[playerid] = true;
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
            LoadPlayerMoney(playerid);
            SendClientMessage(playerid, COLOR_GREEN, "Login realizado com sucesso!");
            HasSavedPosition[playerid] = LoadPlayerPosition(playerid);
            AwaitSpawnChoice[playerid] = true;
            SpawnPlayer(playerid);
        }
        else
        {
            ShowAuthDialog(playerid, DIALOG_LOGIN, "Senha incorreta. Tente novamente.");
        }
        return 1;
    }

    if (dialogid == DIALOG_SPAWNCHOICE)
    {
        if (response && HasSavedPosition[playerid])
        {
            SetPlayerInterior(playerid, 0); SetPlayerVirtualWorld(playerid, 0);
            SetPlayerPos(playerid, SavedX[playerid], SavedY[playerid], SavedZ[playerid] + 0.5);
            SetPlayerFacingAngle(playerid, 0.0); SetCameraBehindPlayer(playerid);
            SendClientMessage(playerid, COLOR_GREEN, "Voce voltou ao ultimo local salvo.");
        }
        else SendClientMessage(playerid, COLOR_GREEN, "Voce iniciou na Prefeitura BLUE.");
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
        GivePlayerMoney(playerid, -price); SavePlayerMoney(playerid);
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
        HasSavedPosition[playerid] = LoadPlayerPosition(playerid);
        AwaitSpawnChoice[playerid] = true;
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

    if (!strcmp(cmdtext, "/inv", true)) { ShowInventory(playerid); return 1; }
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
    if (strfind(cmdtext, "/setmoney", true) == 0 && (cmdtext[9] == ' ' || cmdtext[9] == EOS))
    {
        new params[64], targetText[16], amountText[16];
        new split, targetid, amount;
        if (!IsPlayerAdminBlue(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Apenas o administrador lobo_blue pode usar este comando.");
            return 1;
        }
        if (cmdtext[9] != ' ')
        {
            SendClientMessage(playerid, COLOR_YELLOW, "Uso: /setmoney [id] [valor]");
            return 1;
        }
        strmid(params, cmdtext, 10, strlen(cmdtext), sizeof(params));
        split = strfind(params, " ", true);
        if (split == -1)
        {
            SendClientMessage(playerid, COLOR_YELLOW, "Uso: /setmoney [id] [valor]");
            return 1;
        }
        strmid(targetText, params, 0, split, sizeof(targetText));
        strmid(amountText, params, split + 1, strlen(params), sizeof(amountText));
        if (!IsNumericString(targetText) || !IsNumericString(amountText))
        {
            SendClientMessage(playerid, COLOR_RED, "Use apenas numeros. Exemplo: /setmoney 0 50000");
            return 1;
        }
        targetid = strval(targetText);
        amount = strval(amountText);
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || !PlayerLogged[targetid])
        {
            SendClientMessage(playerid, COLOR_RED, "ID invalido ou jogador ainda nao autenticado.");
            return 1;
        }
        if (amount < 0 || amount > 1000000000)
        {
            SendClientMessage(playerid, COLOR_RED, "O valor precisa ficar entre 0 e 1000000000.");
            return 1;
        }
        ResetPlayerMoney(targetid);
        GivePlayerMoney(targetid, amount); SavePlayerMoney(targetid);
        new moneyMessage[128], targetName[MAX_PLAYER_NAME + 1];
        GetPlayerName(targetid, targetName, sizeof(targetName));
        format(moneyMessage, sizeof(moneyMessage), "Admin: voce definiu $%d para %s (ID %d).", amount, targetName, targetid);
        SendClientMessage(playerid, COLOR_GREEN, moneyMessage);
        format(moneyMessage, sizeof(moneyMessage), "Seu saldo foi ajustado para $%d pelo administrador.", amount);
        SendClientMessage(targetid, COLOR_GREEN, moneyMessage);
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


public OnVehicleDeath(vehicleid, killerid)
{
    if (vehicleid == ScooterVehicle) ScooterVehicle = INVALID_VEHICLE_ID;
    return 1;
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
        SavePlayerMoney(playerid);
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
    if (jobid < 1 || jobid > 4) return 0;
    PlayerJob[playerid] = jobid;
    JobStep[playerid] = 0;
    JobVehicle[playerid] = INVALID_VEHICLE_ID;
    if (jobid == 1) SetPlayerSkin(playerid, 155);
    else if (jobid == 2) SetPlayerSkin(playerid, 16);
    else if (jobid == 3) SetPlayerSkin(playerid, 27);
    else SetPlayerSkin(playerid, 61);
    SetPlayerMapIcon(playerid, 2, JobSpawnX[jobid - 1], JobSpawnY[jobid - 1], JobSpawnZ[jobid - 1], 41, 0, MAPICON_GLOBAL);
    SendClientMessage(playerid, COLOR_GREEN, "Emprego selecionado! Sua skin foi equipada automaticamente.");
    SendClientMessage(playerid, COLOR_WHITE, "O local da base foi marcado no mapa. Va ate a maleta e depois siga a seta para retirar o veiculo.");
    return 1;
}

stock SpawnJobVehicle(playerid, jobid)
{
    new model;
    new Float:x, Float:y, Float:z, Float:angle;
    if (jobid < 1 || jobid > 4 || JobVehicle[playerid] != INVALID_VEHICLE_ID) return 0;
    if (jobid == 1) model = 448;
    else if (jobid == 2) model = 482;
    else if (jobid == 3) model = 408;
    else model = 431;
    x = JobSpawnX[jobid - 1] + 5.0;
    y = JobSpawnY[jobid - 1] + 3.0;
    z = JobSpawnZ[jobid - 1];
    angle = JobSpawnAngle[jobid - 1];
    JobVehicle[playerid] = CreateVehicle(model, x, y, z, angle, 1, 1, -1);
    if (JobVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Nao foi possivel liberar o veiculo. Tente novamente.");
        return 0;
    }
    SetVehicleVirtualWorld(JobVehicle[playerid], 0);
    VehicleFuel[JobVehicle[playerid]] = 100;
    PutPlayerInVehicle(playerid, JobVehicle[playerid], 0);
    SetPlayerCheckpoint(playerid, JobRouteX[jobid - 1][0], JobRouteY[jobid - 1][0], 13.5, 5.0);
    if (jobid == 1) SendClientMessage(playerid, COLOR_GREEN, "PIZZA: faca 5 entregas para receber $350.");
    else if (jobid == 2) SendClientMessage(playerid, COLOR_GREEN, "ENCOMENDAS: faca 5 entregas para receber $450.");
    else if (jobid == 3) SendClientMessage(playerid, COLOR_GREEN, "COLETA: faca 5 coletas para receber $500.");
    else SendClientMessage(playerid, COLOR_GREEN, "ONIBUS: cumpra 5 paradas para receber $600.");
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
    RemovePlayerMapIcon(playerid, 2);
    SetPlayerSkin(playerid, OriginalSkin[playerid]);
    if (!completed) SendClientMessage(playerid, COLOR_RED, "Emprego cancelado. Sem pagamento.");
    return 1;
}

stock IsNumericString(const value[])
{
    if (value[0] == EOS) return 0;
    for (new i = 0; value[i] != EOS; i++)
    {
        if (value[i] < '0' || value[i] > '9') return 0;
    }
    return 1;
}

stock SavePlayerPosition(playerid)
{
    new name[MAX_PLAYER_NAME + 1], path[80], value[32], File:fp;
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerPos(playerid, SavedX[playerid], SavedY[playerid], SavedZ[playerid]);
    format(path, sizeof(path), "BLUE_POSX_%s.txt", name); fp = fopen(path, io_write); if (fp) { format(value, sizeof(value), "%f", SavedX[playerid]); fwrite(fp, value); fclose(fp); }
    format(path, sizeof(path), "BLUE_POSY_%s.txt", name); fp = fopen(path, io_write); if (fp) { format(value, sizeof(value), "%f", SavedY[playerid]); fwrite(fp, value); fclose(fp); }
    format(path, sizeof(path), "BLUE_POSZ_%s.txt", name); fp = fopen(path, io_write); if (fp) { format(value, sizeof(value), "%f", SavedZ[playerid]); fwrite(fp, value); fclose(fp); }
    return 1;
}

stock LoadPlayerPosition(playerid)
{
    new name[MAX_PLAYER_NAME + 1], path[80], value[32], File:fp;
    GetPlayerName(playerid, name, sizeof(name));
    format(path, sizeof(path), "BLUE_POSX_%s.txt", name); if (!fexist(path)) return 0; fp = fopen(path, io_read); if (!fp) return 0; fread(fp, value, sizeof(value)); fclose(fp); StripLineEnd(value); SavedX[playerid] = floatstr(value);
    format(path, sizeof(path), "BLUE_POSY_%s.txt", name); if (!fexist(path)) return 0; fp = fopen(path, io_read); if (!fp) return 0; value[0] = EOS; fread(fp, value, sizeof(value)); fclose(fp); StripLineEnd(value); SavedY[playerid] = floatstr(value);
    format(path, sizeof(path), "BLUE_POSZ_%s.txt", name); if (!fexist(path)) return 0; fp = fopen(path, io_read); if (!fp) return 0; value[0] = EOS; fread(fp, value, sizeof(value)); fclose(fp); StripLineEnd(value); SavedZ[playerid] = floatstr(value);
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
    PhoneOpen[playerid] = CreatePlayerTextDraw(playerid, 435.0, 430.0, "CELULAR");
    PlayerTextDrawLetterSize(playerid, PhoneOpen[playerid], 0.22, 1.0); PlayerTextDrawColor(playerid, PhoneOpen[playerid], COLOR_WHITE); PlayerTextDrawUseBox(playerid, PhoneOpen[playerid], 1); PlayerTextDrawBoxColor(playerid, PhoneOpen[playerid], 0x172B40DD); PlayerTextDrawTextSize(playerid, PhoneOpen[playerid], 490.0, 447.0); PlayerTextDrawSetSelectable(playerid, PhoneOpen[playerid], 1); PlayerTextDrawShow(playerid, PhoneOpen[playerid]);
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
    PlayerTextDrawDestroy(playerid, PhoneWhats[playerid]); PlayerTextDrawDestroy(playerid, PhoneCall[playerid]); PlayerTextDrawDestroy(playerid, PhoneClose[playerid]); PlayerTextDrawDestroy(playerid, PhoneOpen[playerid]);
    return 1;
}
public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if (playertextid == InvButton[playerid]) { ShowInventory(playerid); return 1; }
    if (playertextid == PhoneOpen[playerid]) { if (!HasPhone[playerid]) SendClientMessage(playerid, COLOR_RED, "Compre um celular na BLUE 24/7 primeiro."); else ShowPhoneInterface(playerid); return 1; }
    if (playertextid == InvClose[playerid]) { HideInventory(playerid); return 1; }
    if (playertextid == InvTrade[playerid]) { SendClientMessage(playerid, COLOR_YELLOW, "TRADE: sistema de trocas sera ativado em uma proxima atualizacao."); return 1; }
    if (playertextid == InvTabs[playerid]) { SendClientMessage(playerid, COLOR_YELLOW, "Use GPS e VEICULOS pelos respectivos sistemas; outras abas estao em desenvolvimento."); return 1; }
    for (new slot = 0; slot < 15; slot++)
    {
        if (playertextid == InvSlots[playerid][slot])
        {
            if (slot == 0 && HasPhone[playerid]) { SendClientMessage(playerid, COLOR_GREEN, "CELULAR: use o botao CELULAR para abrir."); ShowPhoneInterface(playerid); }
            else if (slot == 1 && HasMP3[playerid]) SendClientMessage(playerid, COLOR_WHITE, "MP3 PLAYER: item adquirido.");
            else if (slot == 2 && HasJBL[playerid]) SendClientMessage(playerid, COLOR_WHITE, "CAIXA JBL: item adquirido.");
            else SendClientMessage(playerid, COLOR_YELLOW, "Este espaco esta vazio.");
            return 1;
        }
    }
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
        PlayerTextDrawHide(playerid, PhoneCall[playerid]); PlayerTextDrawHide(playerid, PhoneClose[playerid]); SelectTextDraw(playerid, COLOR_RED); return 1;
    }
    return 0;
}


stock CreateInventoryInterface(playerid)
{
    InvButton[playerid] = CreatePlayerTextDraw(playerid, 500.0, 430.0, "Y - INVENTARIO");
    PlayerTextDrawLetterSize(playerid, InvButton[playerid], 0.22, 1.0);
    PlayerTextDrawColor(playerid, InvButton[playerid], COLOR_WHITE);
    PlayerTextDrawUseBox(playerid, InvButton[playerid], 1);
    PlayerTextDrawBoxColor(playerid, InvButton[playerid], 0x7A1717DD);
    PlayerTextDrawTextSize(playerid, InvButton[playerid], 575.0, 447.0);
    PlayerTextDrawSetSelectable(playerid, InvButton[playerid], 1);
    PlayerTextDrawShow(playerid, InvButton[playerid]);

    InvBG[playerid] = CreatePlayerTextDraw(playerid, 85.0, 65.0, "_");
    PlayerTextDrawUseBox(playerid, InvBG[playerid], 1);
    PlayerTextDrawBoxColor(playerid, InvBG[playerid], 0x080A0DEE);
    PlayerTextDrawTextSize(playerid, InvBG[playerid], 555.0, 0.0);
    PlayerTextDrawLetterSize(playerid, InvBG[playerid], 0.0, 29.0);

    InvHeader[playerid] = CreatePlayerTextDraw(playerid, 95.0, 70.0, "BLUE INVENTARIO");
    InvPlayerInfo[playerid] = CreatePlayerTextDraw(playerid, 100.0, 112.0, "NASCIMENTO~n~VIDA: 100  COLETE: 100~n~SKIN: 0~n~EQUIPAMENTOS");
    InvCapacity[playerid] = CreatePlayerTextDraw(playerid, 290.0, 112.0, "INVENTARIO 22/75");
    InvTrade[playerid] = CreatePlayerTextDraw(playerid, 480.0, 112.0, "TRADE");
    InvTabs[playerid] = CreatePlayerTextDraw(playerid, 100.0, 370.0, "CONFIG   MENU BPS   LOJA VIP   GPS   VEICULOS   TITULOS");
    InvClose[playerid] = CreatePlayerTextDraw(playerid, 500.0, 70.0, "FECHAR");
    new PlayerText:labels[6];
    labels[0] = InvHeader[playerid]; labels[1] = InvPlayerInfo[playerid]; labels[2] = InvCapacity[playerid];
    labels[3] = InvTrade[playerid]; labels[4] = InvTabs[playerid]; labels[5] = InvClose[playerid];
    for (new k = 0; k < 6; k++)
    {
        PlayerTextDrawFont(playerid, labels[k], 2);
        PlayerTextDrawLetterSize(playerid, labels[k], 0.22, 1.0);
        PlayerTextDrawColor(playerid, labels[k], COLOR_WHITE);
        PlayerTextDrawSetOutline(playerid, labels[k], 1);
    }
    PlayerTextDrawColor(playerid, InvHeader[playerid], 0xE74C3CFF);
    PlayerTextDrawTextSize(playerid, InvTrade[playerid], 525.0, 130.0);
    PlayerTextDrawSetSelectable(playerid, InvTrade[playerid], 1);
    PlayerTextDrawTextSize(playerid, InvTabs[playerid], 535.0, 390.0);
    PlayerTextDrawSetSelectable(playerid, InvTabs[playerid], 1);
    PlayerTextDrawTextSize(playerid, InvClose[playerid], 540.0, 88.0);
    PlayerTextDrawSetSelectable(playerid, InvClose[playerid], 1);
    for (new slot = 0; slot < 15; slot++)
    {
        new Float:x = 290.0 + float(slot % 5) * 49.0;
        new Float:y = 155.0 + float(slot / 5) * 62.0;
        InvSlots[playerid][slot] = CreatePlayerTextDraw(playerid, x, y, "VAZIO");
        PlayerTextDrawFont(playerid, InvSlots[playerid][slot], 1);
        PlayerTextDrawLetterSize(playerid, InvSlots[playerid][slot], 0.16, 0.9);
        PlayerTextDrawColor(playerid, InvSlots[playerid][slot], COLOR_WHITE);
        PlayerTextDrawUseBox(playerid, InvSlots[playerid][slot], 1);
        PlayerTextDrawBoxColor(playerid, InvSlots[playerid][slot], 0x24272DDD);
        PlayerTextDrawTextSize(playerid, InvSlots[playerid][slot], x + 43.0, y + 42.0);
        PlayerTextDrawSetSelectable(playerid, InvSlots[playerid][slot], 1);
    }
    return 1;
}
stock ShowInventory(playerid)
{
    new Float:health, Float:armour, info[160];
    GetPlayerHealth(playerid, health); GetPlayerArmour(playerid, armour);
    format(info, sizeof(info), "NASCIMENTO~n~VIDA: %d  COLETE: %d~n~SKIN: %d~n~DINHEIRO: $%d~n~EQUIPAMENTOS", floatround(health), floatround(armour), GetPlayerSkin(playerid), GetPlayerMoney(playerid));
    PlayerTextDrawSetString(playerid, InvPlayerInfo[playerid], info);
    PlayerTextDrawSetString(playerid, InvSlots[playerid][0], HasPhone[playerid] ? "CELULAR" : "VAZIO");
    PlayerTextDrawSetString(playerid, InvSlots[playerid][1], HasMP3[playerid] ? "MP3 PLAYER" : "VAZIO");
    PlayerTextDrawSetString(playerid, InvSlots[playerid][2], HasJBL[playerid] ? "CAIXA JBL" : "VAZIO");
    for (new slot = 0; slot < 15; slot++) PlayerTextDrawShow(playerid, InvSlots[playerid][slot]);
    PlayerTextDrawShow(playerid, InvBG[playerid]); PlayerTextDrawShow(playerid, InvHeader[playerid]);
    PlayerTextDrawShow(playerid, InvPlayerInfo[playerid]); PlayerTextDrawShow(playerid, InvCapacity[playerid]);
    PlayerTextDrawShow(playerid, InvTrade[playerid]); PlayerTextDrawShow(playerid, InvTabs[playerid]); PlayerTextDrawShow(playerid, InvClose[playerid]);
    InventoryVisible[playerid] = true;
    SelectTextDraw(playerid, COLOR_RED);
    return 1;
}
stock HideInventory(playerid)
{
    PlayerTextDrawHide(playerid, InvBG[playerid]); PlayerTextDrawHide(playerid, InvHeader[playerid]);
    PlayerTextDrawHide(playerid, InvPlayerInfo[playerid]); PlayerTextDrawHide(playerid, InvCapacity[playerid]);
    PlayerTextDrawHide(playerid, InvTrade[playerid]); PlayerTextDrawHide(playerid, InvTabs[playerid]); PlayerTextDrawHide(playerid, InvClose[playerid]);
    for (new slot = 0; slot < 15; slot++) PlayerTextDrawHide(playerid, InvSlots[playerid][slot]);
    InventoryVisible[playerid] = false;
    SelectTextDraw(playerid, COLOR_RED);
    return 1;
}
stock DestroyInventoryInterface(playerid)
{
    PlayerTextDrawDestroy(playerid, InvButton[playerid]); PlayerTextDrawDestroy(playerid, InvBG[playerid]);
    PlayerTextDrawDestroy(playerid, InvHeader[playerid]); PlayerTextDrawDestroy(playerid, InvPlayerInfo[playerid]);
    PlayerTextDrawDestroy(playerid, InvCapacity[playerid]); PlayerTextDrawDestroy(playerid, InvTrade[playerid]);
    PlayerTextDrawDestroy(playerid, InvTabs[playerid]); PlayerTextDrawDestroy(playerid, InvClose[playerid]);
    for (new slot = 0; slot < 15; slot++) PlayerTextDrawDestroy(playerid, InvSlots[playerid][slot]);
    return 1;
}


stock SavePlayerMoney(playerid)
{
    new name[MAX_PLAYER_NAME + 1], path[80], value[24], File:fp;
    GetPlayerName(playerid, name, sizeof(name));
    format(path, sizeof(path), "BLUE_MONEY_%s.txt", name);
    fp = fopen(path, io_write);
    if (!fp) return 0;
    format(value, sizeof(value), "%d", GetPlayerMoney(playerid));
    fwrite(fp, value);
    fclose(fp);
    return 1;
}
stock LoadPlayerMoney(playerid)
{
    new name[MAX_PLAYER_NAME + 1], path[80], value[24], File:fp, cash;
    GetPlayerName(playerid, name, sizeof(name));
    format(path, sizeof(path), "BLUE_MONEY_%s.txt", name);
    if (!fexist(path)) { ResetPlayerMoney(playerid); GivePlayerMoney(playerid, 5000); SavePlayerMoney(playerid); return 1; }
    fp = fopen(path, io_read);
    if (!fp) return 0;
    value[0] = EOS; fread(fp, value, sizeof(value)); fclose(fp); StripLineEnd(value);
    cash = strval(value);
    if (cash < 0) cash = 0;
    ResetPlayerMoney(playerid); GivePlayerMoney(playerid, cash);
    return 1;
}
