@AbapCatalog.viewEnhancementCategory: [#PROJECTION_LIST]
@AbapCatalog.extensibility.extensible: true
@AbapCatalog.extensibility.dataSources: ['Customer']
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kundenstammdaten CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZCS01CUSTOMERS_R
  as select from zcs01_customers as Customer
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
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      local_last_changed_by as LocalLastChangedBy,
      local_last_changed_at as LocalLastChangedAt,
      last_changed_at       as LastChangedAt
}
