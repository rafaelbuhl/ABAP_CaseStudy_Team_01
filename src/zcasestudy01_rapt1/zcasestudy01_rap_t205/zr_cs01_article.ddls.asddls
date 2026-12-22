@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS01_ARTICLE'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CS01_ARTICLE
  as select from zcs01_article as Article

  composition [0..*] of ZR_CS01_ARTICLET as _Texts

  association [0..*] to ZI_CS01_ARTICLET as _Text on $projection.Itemid = _Text.ItemId

{
  key itemid                as Itemid,
      brand                 as Brand,
      model                 as Model,
      @Semantics.amount.currencyCode: 'Currency'
      price                 as Price,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      currency              as Currency,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      unit                  as Unit,
      active                as Active,
      // Produktbild als OData-Stream bereitstellen,
      // damit es direkt in der Fiori-App angezeigt werden kann.
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: ['image/jpeg', 'image/png'],
        contentDispositionPreference: #INLINE
      }
      image_data            as ImageData,

      // Dateiformat des Produktbildes festlegen.
      @Semantics.mimeType: true
      mime_type             as MimeType,

      // Originalen Dateinamen des Produktbildes bereitstellen.
      file_name             as FileName,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      _Text,
      _Texts
}
