@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_SALUTATION'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_SALUTATION
  provider contract transactional_query
  as projection on ZR_CS01_SALUTATION
  association [1..1] to ZR_CS01_SALUTATION as _BaseEntity on $projection.Salutation = _BaseEntity.Salutation
{
      @EndUserText.label: 'Anrede'
  key Salutation,
      @EndUserText.label: 'Beschreibung'
      Description,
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
