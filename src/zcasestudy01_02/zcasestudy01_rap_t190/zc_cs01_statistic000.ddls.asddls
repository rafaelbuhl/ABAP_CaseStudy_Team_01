@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_STATISTIC000'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZC_CS01_STATISTIC000
  provider contract transactional_query
  as projection on ZR_CS01_STATISTIC000
  association [1..1] to ZR_CS01_STATISTIC000 as _BaseEntity on $projection.DataInterface = _BaseEntity.DataInterface and $projection.ClassName = _BaseEntity.ClassName
{
  key DataInterface,
  key ClassName,
  Active,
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
