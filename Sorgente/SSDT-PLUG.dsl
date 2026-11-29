/*
 * HP ProBook 450 G7 (i7-10610U): plugin-type = 1 su \_SB.PR00.
 * Sostituisce SSDT-PLUG-DRTNIA (che cercava 8 percorsi CPU diversi).
 */
DefinitionBlock ("", "SSDT", 2, "HPG7", "CpuPlug", 0x00001000)
{
    External (_SB_.PR00, ProcessorObj)

    Scope (\_SB.PR00)
    {
        Method (_DSM, 4, NotSerialized)
        {
            If ((Arg2 == Zero))
            {
                Return (Buffer (One) { 0x03 })
            }

            Return (Package (0x02) { "plugin-type", One })
        }
    }
}
