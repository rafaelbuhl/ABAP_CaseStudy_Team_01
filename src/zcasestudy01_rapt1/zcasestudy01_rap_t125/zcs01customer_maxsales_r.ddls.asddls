@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Maximalumsatz pro Kunde'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZCS01CUSTOMER_MAXSALES_R
  as select from zcs01_custorders
{
  key customerid         as Customerid,
  key currency           as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      max( order_total ) as MaxSales
}
group by
  customerid,
  currency
