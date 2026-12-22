@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: false
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_ORDERLOG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_ORDERLOG
  provider contract transactional_query
  as projection on ZR_CS01_ORDERLOG
  association [1..1] to ZR_CS01_ORDERLOG as _BaseEntity on $projection.LogID = _BaseEntity.LogID
{
  @EndUserText.label: 'Protokoll-ID'
  key LogID,

  @EndUserText.label: 'Kundennummer'
  @Consumption.valueHelpDefinition: [{
    entity: {
      name: 'ZI_CS01_CUSTOMER_VH',
      element: 'Customerid'
    }
  }]
  Customerid,

  @EndUserText.label: 'Bestellnummer'
  @Consumption.valueHelpDefinition: [{
    entity: {
      name: 'ZI_CS01_ORDER_VH',
      element: 'Orderid'
    },
    additionalBinding: [{
      localElement: 'Customerid',
      element: 'Customerid',
      usage: #FILTER
    }]
  }]
  Orderid,

  @Consumption.valueHelpDefinition: [{
    entity: {
      name: 'ZI_CS01_STATUS_VH',
      element: 'Status'
    }
  }]
  OldStatus,

  @Consumption.valueHelpDefinition: [{
    entity: {
      name: 'ZI_CS01_STATUS_VH',
      element: 'Status'
    },
    additionalBinding: [{
      localElement: 'Reason',
      element: 'StatusText',
      usage: #RESULT
    }]
  }]
  NewStatus,

  @EndUserText.label: 'Grund'
  Reason,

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
