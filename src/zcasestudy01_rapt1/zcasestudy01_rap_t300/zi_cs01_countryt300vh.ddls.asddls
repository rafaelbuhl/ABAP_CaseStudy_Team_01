@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Land/Region'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define view entity ZI_CS01_COUNTRYT300VH 
  as select from I_Country
{
  @Search.defaultSearchElement: true
  @Search.fuzzinessThreshold: 1.0
  @UI.lineItem: [{ position: 10 }]
  key Country,
  /* Associations */
  @Search.defaultSearchElement: true
  @Search.fuzzinessThreshold: 0.8
  @UI.lineItem: [{ position: 20 }]
  _Text[ 1: Language = $session.system_language ].CountryName as CountryName
  
}
