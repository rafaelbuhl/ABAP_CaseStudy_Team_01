@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS01_IMG_UPLOAD'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CS01_IMG_UPLOAD
  as select from zcs01_img_upload as ImageUpload
{
  key upload_id             as UploadID,
      // ZIP-Datei als OData-Stream zum Hochladen bereitstellen.
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: ['application/zip',
                              'application/x-zip-compressed'],
        contentDispositionPreference: #ATTACHMENT
      }
      zip_data              as ZipData,

      // Dateityp der ZIP-Datei kennzeichnen.
      @Semantics.mimeType: true
      mime_type             as MimeType,

      file_name             as FileName,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt
}
