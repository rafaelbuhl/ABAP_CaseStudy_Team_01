@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gesamtumsatz pro Kunde'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZCS01CUSTOMER_SALES_R
  as select from zcs01_custorders
{
  key customerid         as Customerid,
  key currency           as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      sum( order_total ) as TotalSales
}
group by
  customerid,
  currency
