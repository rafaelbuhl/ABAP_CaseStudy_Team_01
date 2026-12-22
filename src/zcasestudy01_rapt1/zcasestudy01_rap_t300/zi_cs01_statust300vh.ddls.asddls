@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Wertehilfe Bestellstatus'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CS01_STATUST300VH
  as select from zcs01_status
{
      @EndUserText.label: 'Status'
      @ObjectModel.text.element: [ 'StatusText' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 1.0
  key status     as Status,

      @EndUserText.label: 'Bezeichnung'
      @Semantics.text: true
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      statustext as StatusText
}
where
  language = $session.system_language
