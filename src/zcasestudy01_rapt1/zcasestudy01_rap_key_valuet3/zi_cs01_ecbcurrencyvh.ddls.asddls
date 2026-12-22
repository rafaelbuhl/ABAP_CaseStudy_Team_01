@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help EZB-Zielwährungen'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CS01_EcbCurrencyVH 
  as select distinct from zcs01_exchrate as _Rate
    inner join I_Currency as _Curr
      on _Curr.Currency = _Rate.target_currency
{
  @Search.defaultSearchElement: true
      @ObjectModel.text.element: ['CurrencyName']
  key _Rate.target_currency as Currency,

      @Search.defaultSearchElement: true
      @Semantics.text: true
      _Curr._Text[ 1: Language = $session.system_language ].CurrencyName as CurrencyName
}
where _Rate.source_currency = 'EUR'
