/*
 * HP ProBook 450 G7, iGPU Comet Lake UHD (0x9B41, spoof 0x3E9B).
 * Per questi ID l'SSDT-PNLF generico di Acidanthera non scrive registri:
 * imposta solo LMAX = 0xFFFF e quindi _UID = 0x13 (19). Questo e' l'equivalente diretto.
 */
DefinitionBlock ("", "SSDT", 2, "HPG7", "PNLF", 0x00000000)
{
    External (_SB_.PCI0.GFX0, DeviceObj)

    If (_OSI ("Darwin"))
    {
        Scope (\_SB.PCI0.GFX0)
        {
            Device (PNLF)
            {
                Name (_HID, EisaId ("APP0002"))
                Name (_CID, "backlight")
                Name (_UID, 0x13)
                Name (_STA, 0x0B)
            }
        }
    }
}
