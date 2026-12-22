@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_IMG_UPLOAD'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_IMG_UPLOAD
  provider contract transactional_query
  as projection on ZR_CS01_IMG_UPLOAD
  association [1..1] to ZR_CS01_IMG_UPLOAD as _BaseEntity on $projection.UploadID = _BaseEntity.UploadID
{
  key UploadID,
      // ZIP-Upload in der Fiori-Anwendung ermöglichen.
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: ['application/zip',
                              'application/x-zip-compressed'],
        contentDispositionPreference: #ATTACHMENT
      }
      ZipData,

      @Semantics.mimeType: true
      MimeType,

      FileName,
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      _BaseEntity
}
