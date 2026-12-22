@EndUserText.label: 'Artikeltexte'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.dataCategory: #TEXT

define view entity ZI_CS01_ARTICLET
  as select from zcs01_articlet
{
  key itemid           as ItemId,

      @Semantics.language: true
  key language         as Language,

      @Semantics.text: true
      description      as Description,

      @EndUserText.label: 'Vollständige Artikelbezeichnung'
      description_long as DescriptionLong,

      // Vollständige Bezeichnung bevorzugen.
      // Falls kein Langtext vorhanden ist, den Kurztext verwenden.
      @EndUserText.label: 'Artikelbezeichnung'
      case
        when description_long = ''
          then cast( description as abap.char(100) )
        else description_long
      end              as DisplayDescription
}
