@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_LOG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_LOG
  provider contract transactional_query
  as projection on ZR_CS01_LOG
  association [1..1] to ZR_CS01_LOG as _BaseEntity on $projection.LogID = _BaseEntity.LogID
{
  @EndUserText.label: 'Protokoll-ID'
  key LogID,
  @EndUserText.label: 'Kundennummer'
  Customerid,
  @EndUserText.label: 'Unternehmen'
  Company,
  @EndUserText.label: 'Fehlerhafte Zeile'
  RowNumber,
  @EndUserText.label: 'Fehlerhaftes Feld'
  FieldName,
  @EndUserText.label: 'Fehlerhafter Wert'
  FieldValue,
  @EndUserText.label: 'Fehlermeldung'
  MessageText,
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
