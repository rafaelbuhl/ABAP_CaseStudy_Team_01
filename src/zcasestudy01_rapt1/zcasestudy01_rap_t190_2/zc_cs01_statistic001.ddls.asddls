@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_STATISTIC000'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_STATISTIC001
  provider contract transactional_query
  as projection on ZR_CS01_STATISTIC001
  association [1..1] to ZR_CS01_STATISTIC001 as _BaseEntity on $projection.DataInterface = _BaseEntity.DataInterface and $projection.ClassName = _BaseEntity.ClassName
{
  @EndUserText.label: 'Schnittstelle'
  key DataInterface,
  @EndUserText.label: 'Klassenname'
  key ClassName,
  @EndUserText.label: 'Aktiv'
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
