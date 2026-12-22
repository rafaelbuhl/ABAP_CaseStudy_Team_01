@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kundenbestellungen CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZCS01CUST_ORDERS_T200
  as select from zcs01_custorder2 as Orders

  association to parent ZCS01CUSTOMERS_T200 as _Customer
    on $projection.Customerid = _Customer.Customerid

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

      _Customer
}
