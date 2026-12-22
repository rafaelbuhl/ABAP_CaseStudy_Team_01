@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS01_CUSTORDERS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CS01_CUSTORDERS
  as select from zcs01_custorders as custorders

  association [0..1] to ZI_CS01_STATUS_VH as _Status on $projection.Status = _Status.Status
{
  key customerid            as Customerid,
  key orderid               as Orderid,
      order_date            as OrderDate,
      @Semantics.amount.currencyCode: 'Currency'
      order_total           as OrderTotal,
            @Semantics.amount.currencyCode: 'Currency'
      net_total             as NetTotal,
      discount              as Discount,
      info                  as Info,
      status                as Status,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      currency              as Currency,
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

      _Status
}
