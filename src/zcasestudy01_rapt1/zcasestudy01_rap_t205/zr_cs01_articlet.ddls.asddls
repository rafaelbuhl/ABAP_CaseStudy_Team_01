@EndUserText.label: 'Artikeltexte'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true

define view entity ZR_CS01_ARTICLET
  as select from zcs01_articlet

  association to parent ZR_CS01_ARTICLE as _Article on $projection.Itemid = _Article.Itemid

{
  key itemid                as Itemid,

      @Semantics.language: true
  key language              as Language,

      description           as Description,
      @EndUserText.label: 'Vollständige Artikelbezeichnung'
      description_long      as DescriptionLong,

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

      _Article
}
