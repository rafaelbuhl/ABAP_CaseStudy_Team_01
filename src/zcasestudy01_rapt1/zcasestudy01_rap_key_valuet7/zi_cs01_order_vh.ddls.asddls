@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Bestellungen'
define view entity ZI_CS01_ORDER_VH
  as select from zcs01_custorders
{
  key customerid  as Customerid,
  key orderid     as Orderid,
      order_date  as OrderDate,
      status      as Status
}
