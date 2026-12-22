@EndUserText.label: 'Extension Include View für Kunden'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#PROJECTION_LIST]

@AbapCatalog.extensibility: {
    extensible: true,
    allowNewDatasources: false,
    dataSources: ['Customer']
}

define view entity ZE_CS01_CUSTOMERS
  as select from zcs01_customers as Customer
{
    key Customer.customerid as Customerid
}
