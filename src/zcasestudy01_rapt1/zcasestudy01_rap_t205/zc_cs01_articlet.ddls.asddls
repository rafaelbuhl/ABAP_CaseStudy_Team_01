@EndUserText.label: 'Artikeltexte'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true

define view entity ZC_CS01_ARTICLET
  as projection on ZR_CS01_ARTICLET
{
  key Itemid,

      @EndUserText.label: 'Sprache'
  key Language,

      @EndUserText.label: 'Artikelbezeichnung'
      Description,
      DescriptionLong,

      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      _Article : redirected to parent ZC_CS01_ARTICLE
}
