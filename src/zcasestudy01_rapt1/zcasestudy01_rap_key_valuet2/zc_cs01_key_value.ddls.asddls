@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_KEY_VALUE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_KEY_VALUE
  provider contract transactional_query
  as projection on ZR_CS01_KEY_VALUE
  association [1..1] to ZR_CS01_KEY_VALUE as _BaseEntity on $projection.Datakey = _BaseEntity.Datakey
{
  key Datakey,
  Value,
  Active,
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
