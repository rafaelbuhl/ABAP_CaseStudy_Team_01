@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText.label: 'Bestellpositionen CDS View'
@AccessControl.authorizationCheck: #MANDATORY

define view entity ZC_CS01_ORDERITEMS_T300
  as projection on ZCS01_ORDERITEMS_T300

  association [1..1] to ZCS01_ORDERITEMS_T300 as _BaseEntity on  $projection.Customerid = _BaseEntity.Customerid
                                                             and $projection.Orderid    = _BaseEntity.Orderid
                                                             and $projection.Orderitem  = _BaseEntity.Orderitem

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
        label: 'Bestellposition',
        quickInfo: 'Bestellposition'
      }
  key Orderitem,

      @EndUserText: {
        label: 'Leistungs-ID',
        quickInfo: 'Leistungs-ID'
      }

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

      // Dynamisches Produktbild des ausgewählten Artikels anzeigen.
      @EndUserText.label: 'Produktbild'
      @Semantics.imageUrl: true
      @ObjectModel.sort.enabled: false
      _Product.ImageUrl               as ProductImageUrl,

      @EndUserText: {
      label: 'Beschreibung',
      quickInfo: 'Leistungsbeschreibung'
      }
      @ObjectModel.text.element: ['DisplayDescription']
      @UI.textArrangement: #TEXT_ONLY
      Itemdescription,

      // Vollständige Artikelbeschreibung anzeigen.
      @EndUserText.label: 'Vollständige Beschreibung'
      _ArticleText.DisplayDescription as DisplayDescription,

      @Semantics: {
        quantity.unitOfMeasure: 'Unit'
      }
      Quantity,

      @EndUserText: {
        label: 'Mengeneinheit',
        quickInfo: 'Mengeneinheit'
      }
      Unit,

      @EndUserText: {
        label: 'Preis',
        quickInfo: 'Preis'
      }
      @Semantics: {
        amount.currencyCode: 'Currency'
      }
      Price,

      @EndUserText: {
        label: 'Positionssumme',
        quickInfo: 'Positionssumme'
      }
      @Semantics: {
        amount.currencyCode: 'Currency'
      }
      ItemTotal,

      @EndUserText: {
        label: 'Währung',
        quickInfo: 'Währungsschlüssel'
      }
      Currency,

      @EndUserText: {
        label: 'Zusatzinformationen',
        quickInfo: 'Zusatzinformationen'
      }
      Info,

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

      _Order    : redirected to parent ZC_CS01_CUSTORDERS_T300,
      _Customer : redirected to ZC_RS01_CUSTOMERS_T300,
      _BaseEntity
}
