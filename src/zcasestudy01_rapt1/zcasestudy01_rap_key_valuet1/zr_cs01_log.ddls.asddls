@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS01_LOG'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CS01_LOG
  as select from ZCS01_LOG as log
{
  key log_id as LogID,
  customerid as Customerid,
  company as Company,
  row_number as RowNumber,
  field_name as FieldName,
  field_value as FieldValue,
  message_text as MessageText,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
}
