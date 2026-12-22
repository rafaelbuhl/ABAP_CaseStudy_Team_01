@EndUserText.label: 'Produktbilder für Bestellpositionen'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_CS01_PRODUCT_IMG_T300
  as select from zcs01_article
{
  key itemid     as ItemId,

      // Produktbild über den OData-Service bereitstellen.
      @Semantics.imageUrl: true
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      image_data as ImageData,

      @Semantics.mimeType: true
      mime_type  as MimeType,

      file_name  as FileName,

      // Artikelabhängige Bild-URL erzeugen.
      @Semantics.imageUrl: true
      case
        when mime_type = '' then ''
        else concat(
          concat(
            '/sap/opu/odata4/sap/zui_zrs01_customers_t300_o4/srvd/sap/zui_zrs01_customers_t300_o4/0001/ProductImages(''',
            itemid
          ),
          ''')/ImageData'
        )
      end        as ImageUrl
}
