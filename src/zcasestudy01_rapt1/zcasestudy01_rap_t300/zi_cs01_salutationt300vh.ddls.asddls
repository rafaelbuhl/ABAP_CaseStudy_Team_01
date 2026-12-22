@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Anrede'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define view entity ZI_CS01_SALUTATIONT300VH
  as select from zcs01_salutation
{
      @EndUserText.label: 'Anrede'
      @UI.lineItem: [{ position: 10, label: 'Anrede' }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 1.0
  key salutation  as Salutation,

      @EndUserText.label: 'Bezeichnung'
      @UI.lineItem: [{ position: 20, label: 'Beschreibung' }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      description as Description
}
