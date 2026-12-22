@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_CUSTORDERS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_CUSTORDERS
  provider contract transactional_query
  as projection on ZR_CS01_CUSTORDERS
  association [1..1] to ZR_CS01_CUSTORDERS as _BaseEntity on  $projection.Customerid = _BaseEntity.Customerid
                                                          and $projection.Orderid    = _BaseEntity.Orderid
{
      @EndUserText.label: 'Kundennummer'
      @Consumption.valueHelpDefinition: [ {
          entity: {
            name: 'ZI_CS01_CUSTOMER_VH',
            element: 'Customerid'
          },
          useForValidation: true
        } ]
  key Customerid,
      @EndUserText.label: 'Bestellnummer'
  key Orderid,
      @EndUserText.label: 'Bestelldatum'
      OrderDate,
      @EndUserText.label: 'Bestellsumme'
      @Semantics: {
        amount.currencyCode: 'Currency'
      }
      OrderTotal,
      @EndUserText.label: 'Rabatt in %'
      Discount,
      @EndUserText.label: 'Zusatzinformationen'
      Info,
      @EndUserText.label: 'Status'
      @ObjectModel.text.element: ['StatusText']
      @UI.textArrangement: #TEXT_ONLY
      @Consumption.filter.multipleSelections: false
      @Consumption.valueHelpDefinition: [{
          entity: {
              name: 'ZI_CS01_STATUS_VH',
              element: 'Status'
          },
          useForValidation: true
      }]
      Status,

      @EndUserText.label: 'Statusbezeichnung'
      @Semantics.text: true
      @UI.hidden: true
      _Status.StatusText as StatusText,
      @EndUserText.label: 'Währung'
      @Consumption: {
        valueHelpDefinition: [ {
          entity.element: 'Currency',
          entity.name: 'I_CurrencyStdVH',
          useForValidation: true
        } ]
      }
      Currency,
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      _BaseEntity
}
