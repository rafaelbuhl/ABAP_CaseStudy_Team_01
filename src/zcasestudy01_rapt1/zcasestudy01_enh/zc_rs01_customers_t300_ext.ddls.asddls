extend view entity ZC_RS01_CUSTOMERS_T300 with
{
  // VIP-Feld in der T300-Projektion bereitstellen.
  @EndUserText.label: 'VIP-Kunde'
  Customer.ZZVIP as ZZVIP
}
