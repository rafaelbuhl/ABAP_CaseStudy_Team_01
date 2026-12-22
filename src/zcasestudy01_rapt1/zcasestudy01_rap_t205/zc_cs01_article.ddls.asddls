@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_ARTICLE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_ARTICLE
  provider contract transactional_query
  as projection on ZR_CS01_ARTICLE
  association [1..1] to ZR_CS01_ARTICLE as _BaseEntity on $projection.Itemid = _BaseEntity.Itemid
{
      @EndUserText.label: 'Artikelnummer'
      @ObjectModel.text.element: ['Description']
  key Itemid,

      @EndUserText.label: 'Artikelbezeichnung'
      // Artikelbezeichnung über die Textkomposition lesen.
      _Texts.DescriptionLong as Description : localized,

      @EndUserText.label: 'Marke'
      Brand,

      @EndUserText.label: 'Modell'
      Model,
      @Semantics: {
        amount.currencyCode: 'Currency'
      }
      Price,
      @Consumption: {
        valueHelpDefinition: [ {
          entity.element: 'Currency',
          entity.name: 'I_CurrencyStdVH',
          useForValidation: true
        } ]
      }
      Currency,
      @Consumption: {
        valueHelpDefinition: [ {
          entity.element: 'UnitOfMeasure',
          entity.name: 'I_UnitOfMeasureStdVH',
          useForValidation: true
        } ]
      }
      Unit,
      @EndUserText.label: 'Aktiv'
      Active,
      // Produktbild als Vorschau statt als Dateilink darstellen.

      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: ['image/jpeg', 'image/png'],
        contentDispositionPreference: #INLINE
      }
      ImageData,

      @Semantics.mimeType: true
      MimeType,

      FileName,
      // Bildvorschau fuer die Artikelliste bereitstellen,
      // ohne die Upload-Funktion zu beeinflussen.
      @Semantics.imageUrl: true
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      ImageData              as ImagePreview,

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
      _BaseEntity,

      _Texts : redirected to composition child ZC_CS01_ARTICLET
}
