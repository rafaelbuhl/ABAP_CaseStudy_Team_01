@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Postleitzahlen'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define view entity ZI_CS01_POSTCODET300VH
  as select from zcs01_postcodes
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 1.0
  key country  as Country,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.9
  key postcode as Postcode,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      city     as City
}
