@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kundenbestellungen CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZCS01CUST_ORDERS_R
  with parameters
    p_customerid : zcustomeridt1

  as select from zcs01_custorders as Orders

  association [1..1] to ZCS01CUSTOMERS_R as _Customer on $projection.Customerid = _Customer.Customerid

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

      Orders.created_by            as CreatedBy,
      Orders.created_at            as CreatedAt,
      Orders.local_last_changed_by as LocalLastChangedBy,
      Orders.local_last_changed_at as LocalLastChangedAt,
      Orders.last_changed_at       as LastChangedAt,

      _Customer
}
where
  Orders.customerid = $parameters.p_customerid
