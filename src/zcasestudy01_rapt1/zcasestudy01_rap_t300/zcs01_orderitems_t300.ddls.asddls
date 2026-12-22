@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bestellpositionen CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZCS01_ORDERITEMS_T300
  as select from zcs01_orderitems as Items

  association        to parent ZCS01_CUSTORDERS_T300 as _Order       on  $projection.Customerid = _Order.Customerid
                                                                     and $projection.Orderid    = _Order.Orderid

  association [1..1] to ZRS01_CUSTOMERS_T300         as _Customer    on  $projection.Customerid = _Customer.Customerid

  // Produktbild und dynamische Bild-URL bereitstellen.
  association [0..1] to ZI_CS01_PRODUCT_IMG_T300     as _Product     on  $projection.Itemid = _Product.ItemId

  // Artikelbeschreibung in der Anmeldesprache bereitstellen.
  association [0..1] to ZI_CS01_ARTICLET             as _ArticleText on  $projection.Itemid    = _ArticleText.ItemId
                                                                     and _ArticleText.Language = $session.system_language

{
  key Items.customerid            as Customerid,
  key Items.orderid               as Orderid,
  key Items.orderitem             as Orderitem,

      Items.itemid                as Itemid,
      Items.itemdescription       as Itemdescription,

      @Semantics.quantity.unitOfMeasure: 'Unit'
      Items.quantity              as Quantity,

      Items.unit                  as Unit,

      @Semantics.amount.currencyCode: 'Currency'
      Items.price                 as Price,

      @Semantics.amount.currencyCode: 'Currency'
      Items.item_total            as ItemTotal,

      Items.currency              as Currency,
      Items.info                  as Info,

      @Semantics.user.createdBy: true
      Items.created_by            as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      Items.created_at            as CreatedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      Items.local_last_changed_by as LocalLastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Items.local_last_changed_at as LocalLastChangedAt,

      @Semantics.systemDateTime.lastChangedAt: true
      Items.last_changed_at       as LastChangedAt,

      _Order,
      _Customer,

      // Artikelassoziation für die Projektionssicht bereitstellen.
      _Product,
      _ArticleText
}
