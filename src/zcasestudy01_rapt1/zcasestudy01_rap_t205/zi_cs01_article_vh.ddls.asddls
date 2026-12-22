@EndUserText.label: 'Suchhilfe für Artikel'
@AccessControl.authorizationCheck: #NOT_REQUIRED

define view entity ZI_CS01_ARTICLE_VH
  as select from zcs01_article

  association [0..1] to ZI_CS01_ARTICLET as _Text
    on  $projection.ItemId = _Text.ItemId
    and _Text.Language = $session.system_language

{
      @UI.lineItem: [{ position: 20 }]
      @ObjectModel.text.element: ['DescriptionLong']
      @UI.textArrangement: #TEXT_SEPARATE
  key itemid as ItemId,

      // Produktbild anzeigen und von der Sortierung ausschließen.
      @UI.lineItem: [{ position: 10 }]
      @ObjectModel.sort.enabled: false
      @EndUserText.label: 'Produktbild'
      @Semantics.imageUrl: true
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      image_data as ImagePreview,

      // Technische Bildinformationen ausblenden.
      @Semantics.mimeType: true
      @UI.hidden: true
      mime_type as MimeType,

      @UI.hidden: true
      file_name as FileName,

      // Kurzbezeichnung nur intern verwenden.
      @UI.hidden: true
      _Text.Description as Description,

      @UI.lineItem: [{ position: 30 }]
      @EndUserText.label: 'Marke'
      brand as Brand,

      // Vollständige Artikelbezeichnung anzeigen.
      @UI.lineItem: [{ position: 40 }]
      @EndUserText.label: 'Artikelbezeichnung'
      _Text.DisplayDescription as DescriptionLong,

      @UI.lineItem: [{ position: 50 }]
      @EndUserText.label: 'Modell'
      model as Model,

      @UI.lineItem: [{ position: 60 }]
      @Semantics.amount.currencyCode: 'Currency'
      price as Price,

      @UI.lineItem: [{ position: 70 }]
      currency as Currency,

      @UI.lineItem: [{ position: 80 }]
      unit as Unit,

      _Text
}
where
  active = 'X'
