/*
 * HP ProBook 450 G7: il DSDT ha \_SB.PCI0.LPCB.EC0 (PNP0C09), che resta intatto.
 * Si aggiunge un EC finto solo per macOS e USBX con i limiti di corrente USB.
 * Sostituisce SSDT-EC-USBX-LAPTOP (stesso contenuto, senza i controlli generici).
 */
DefinitionBlock ("", "SSDT", 2, "HPG7", "SsdtEC", 0x00001000)
{
    Scope (\_SB)
    {
        Device (EC)
        {
            Name (_HID, "ACID0001")
            Method (_STA, 0, NotSerialized)
            {
                If (_OSI ("Darwin"))
                {
                    Return (0x0F)
                }

                Return (Zero)
            }
        }
    }

    Device (USBX)
    {
        Name (_ADR, Zero)
        Method (_DSM, 4, NotSerialized)
        {
            If ((Arg2 == Zero))
            {
                Return (Buffer (One) { 0x03 })
            }

            Return (Package (0x08)
            {
                "kUSBSleepPowerSupply", 0x13EC,
                "kUSBSleepPortCurrentLimit", 0x0834,
                "kUSBWakePowerSupply", 0x13EC,
                "kUSBWakePortCurrentLimit", 0x0834
            })
        }
    }
}
