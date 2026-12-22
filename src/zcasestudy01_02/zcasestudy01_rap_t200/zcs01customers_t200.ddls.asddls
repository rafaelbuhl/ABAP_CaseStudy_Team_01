@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kundenstammdaten CDS View'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true

define root view entity ZCS01CUSTOMERS_T200
  as select from zcs01_cust_200

  composition [0..*] of ZCS01CUST_ORDERS_T200 as _Orders

{
  key customerid            as Customerid,
      salutation            as Salutation,
      last_name             as LastName,
      first_name            as FirstName,
      company               as Company,
      street                as Street,
      city                  as City,
      country               as Country,      
      postcode              as Postcode,
      acc_lock              as AccLock,
      last_date             as LastDate,

      @Semantics.amount.currencyCode: 'Currency'
      sales_volume          as SalesVolume,

      @Semantics.amount.currencyCode: 'CurrencyTarget'
      sales_volume_target   as SalesVolumeTarget,

      change_rate_date      as ChangeRateDate,
      fax                   as Fax,
      phone                 as Phone,
      email                 as Email,
      url                   as Url,
      currency              as Currency,
      currency_target       as CurrencyTarget,
      language              as Language,
      memo                  as Memo,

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

      _Orders
}
