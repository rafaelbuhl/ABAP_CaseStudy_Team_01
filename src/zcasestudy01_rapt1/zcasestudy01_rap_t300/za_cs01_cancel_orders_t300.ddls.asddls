@EndUserText.label: 'Parameter: Bestellungen stornieren'
define abstract entity ZA_CS01_CANCEL_ORDERS_T300
{
    @EndUserText.label: 'Kundennummer'
  @Consumption.valueHelpDefinition: [{
    entity: {
      name: 'ZI_CS01_CUSTOMERVH',
      element: 'Customerid'
    }
  }]
  Customerid : zcustomeridt1;
    
}
