class net
{
    file = "z\tc2\addons\main\net";

    // Kurulum
    class netInitSettings {};

    // Saf yardimcilar
    class netRangeOf {};
    class netFreqOf {};
    class netRadioPos {};
    class netLinkCore {};
    class netDiffraction {};
    class netLink {};
    class netSanitize {};
    class netToUnit {};
    class netInfo {};

    // ACRE2 sinyal kancasi (ses ve veri ayni hesabi kullanir)
    class netAcreSignal {};
    class netAcreHook {};

    // Istemci
    class netGetRadioState {};
    class netReportState {};
    class netSend {};
    class netUiSend {};
    class netOnStatus {};
    class netOnAck {};
    class netReceive {};
    class netLog {};
    class netUiUpdate {};

    // Sunucu
    class netSenderOk {};
    class netServerSession {};
    class netServerPeers {};
    class netServerReport {};
    class netServerSend {};

    // Test
    class debugNetPeer {};
    class debugNetInfo {};
    class debugNetLink {};
    class debugNetProfile {};
    class debugNetCalib {};
    class netBaseKey {};
    class netBaseName {};
};
