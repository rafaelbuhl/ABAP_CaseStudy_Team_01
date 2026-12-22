@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_POSTCODES'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_POSTCODES
  provider contract transactional_query
  as projection on ZR_CS01_POSTCODES
  association [1..1] to ZR_CS01_POSTCODES as _BaseEntity on $projection.Country = _BaseEntity.Country and $projection.Postcode = _BaseEntity.Postcode
{
  key Country,
  @EndUserText.label: 'Postleitzahl'
  key Postcode,
  @EndUserText.label: 'Stadt'
  City,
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
