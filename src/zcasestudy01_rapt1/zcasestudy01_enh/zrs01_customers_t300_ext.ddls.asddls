extend view entity ZRS01_CUSTOMERS_T300 with
{
    // VIP-Feld aus der bestehenden Erweiterung übernehmen.
    cast( _Extension.ZZVIP as abap_boolean preserving type ) as ZZVIP
}
