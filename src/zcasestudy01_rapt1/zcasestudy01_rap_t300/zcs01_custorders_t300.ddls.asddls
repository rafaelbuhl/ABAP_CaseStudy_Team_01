@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kundenbestellungen CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZCS01_CUSTORDERS_T300
  as select from zcs01_custorders as Orders

  association to parent ZRS01_CUSTOMERS_T300 as _Customer
    on $projection.Customerid = _Customer.Customerid

  composition [0..*] of ZCS01_ORDERITEMS_T300 as _OrderItems

{
  key Orders.customerid            as Customerid,
  key Orders.orderid               as Orderid,
      Orders.order_date            as OrderDate,

      @Semantics.amount.currencyCode: 'Currency'
      Orders.order_total           as OrderTotal,

      Orders.discount              as Discount,
      Orders.info                  as Info,
      Orders.status                as Status,
      Orders.currency              as Currency,

      @Semantics.user.createdBy: true
      Orders.created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      Orders.created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      Orders.local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Orders.local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      Orders.last_changed_at       as LastChangedAt,

      _Customer,
      _OrderItems
}
