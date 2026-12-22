@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Kundenbestellungen CDS View'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS01_CUSTORDERS_T300
  as projection on ZCS01_CUSTORDERS_T300
  association [1..1] to ZCS01_CUSTORDERS_T300 as _BaseEntity on  $projection.Customerid = _BaseEntity.Customerid
                                                             and $projection.Orderid    = _BaseEntity.Orderid
{
      @EndUserText: {
        label: 'Kundennummer',
        quickInfo: 'Kundennummer'
      }
  key Customerid,
      @EndUserText: {
        label: 'Bestellnummer',
        quickInfo: 'Bestellnummer'
      }
  key Orderid,
      @EndUserText: {
        label: 'Bestelldatum',
        quickInfo: 'Bestelldatum'
      }
      OrderDate,
      @EndUserText: {
        label: 'Bestellsumme',
        quickInfo: 'Bestellsumme'
      }
      @Semantics: {
        amount.currencyCode: 'Currency'
      }
      OrderTotal,
      @EndUserText: {
        label: 'Rabatt in %',
        quickInfo: 'Rabatt'
      }
      Discount,
      @EndUserText: {
        label: 'Zusatzinformationen',
        quickInfo: 'Zusatzinformationen'
      }
      Info,
      @EndUserText: {
        label: 'Bestellstatus',
        quickInfo: 'Bestellstatus'
      }
      @Consumption.valueHelpDefinition: [{
              entity: {
                  name: 'ZI_CS01_STATUST300VH',
                  element: 'Status'
              },
              useForValidation: true
          }]
      Status,
      @EndUserText: {
        label: 'Währung',
        quickInfo: 'Währungsschlüssel'
      }
      Currency,
      @EndUserText: {
        label: 'Angelegt von',
        quickInfo: 'Angelegt von Benutzer'
      }
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @EndUserText: {
        label: 'Angelegt am',
        quickInfo: 'Anlegedatum/-uhrzeit'
      }
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @EndUserText: {
        label: 'Geändert von (lokal)',
        quickInfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
      }
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @EndUserText: {
        label: 'Geändert am (lokal)',
        quickInfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
      }
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @EndUserText: {
        label: 'Geändert am',
        quickInfo: 'Datum und Uhrzeit der letzten Änderung'
      }
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      _Customer   : redirected to parent ZC_RS01_CUSTOMERS_T300,
      _OrderItems : redirected to composition child ZC_CS01_ORDERITEMS_T300,
      _BaseEntity
}
