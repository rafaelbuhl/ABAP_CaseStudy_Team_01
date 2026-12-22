@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS01_ORDERITEMS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZC_CS01_ORDERITEMS
  provider contract transactional_query
  as projection on ZR_CS01_ORDERITEMS
{
      @EndUserText.label: 'Kundennummer'
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'ZI_CS01_CUSTOMER_VH',
          element: 'Customerid'
        }
      }]
  key Customerid,

      @EndUserText.label: 'Bestellnummer'
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'ZR_CS01_CUSTORDERS',
          element: 'Orderid'
        },
        additionalBinding: [{
          localElement: 'Customerid',
          element: 'Customerid',
          usage: #FILTER
        }]
      }]
  key Orderid,

      @EndUserText.label: 'Bestellposition'
  key Orderitem,
      @EndUserText.label: 'Leistungs-ID'
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'ZI_CS01_ARTICLE_VH',
          element: 'ItemId'
        },
        useForValidation: false,
        additionalBinding: [
          { localElement: 'Itemdescription',
            element: 'Description', usage: #RESULT },
          { localElement: 'Price',
            element: 'Price', usage: #RESULT },
          { localElement: 'Currency',
            element: 'Currency', usage: #RESULT },
          { localElement: 'Unit',
            element: 'Unit', usage: #RESULT }
        ]
      }]
      Itemid,
      @EndUserText.label: 'Beschreibung'
      Itemdescription,
      Quantity,
      @EndUserText.label: 'Einheit'
      Unit,
      @EndUserText.label: 'Preis'
      Price,
      @EndUserText.label: 'Gesamtpreis'
      ItemTotal,
      @EndUserText.label: 'Währung'
      Currency,
      @EndUserText.label: 'Info'
      Info,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt
}
