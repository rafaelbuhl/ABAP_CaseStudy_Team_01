@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Wertehilfe Bestellstatus'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CS01_STATUS_VH
  as select from zcs01_status
{
      @EndUserText.label: 'Status'
      @ObjectModel.text.element: [ 'StatusText' ]
  key status     as Status,

//      @EndUserText.label: 'Sprache'
//      @Semantics.language: true
//  language   as Language,

      @EndUserText.label: 'Bezeichnung'
      @Semantics.text: true
      statustext as StatusText
}
where
  language = $session.system_language
