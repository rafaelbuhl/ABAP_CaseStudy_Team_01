@AbapCatalog.viewEnhancementCategory: [#PROJECTION_LIST]
@AbapCatalog.extensibility: {
    extensible: true,
    allowNewDatasources: false,
    dataSources: ['Customer']
}
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS01_CUSTOMERS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01_CUSTOMERS
  provider contract transactional_query
  as projection on ZR_CS01_CUSTOMERS as Customer
  association [1..1] to ZR_CS01_CUSTOMERS as _BaseEntity on $projection.Customerid = _BaseEntity.Customerid
{
          @EndUserText.label: 'Kundennummer'
  key     Customerid,
          @EndUserText.label: 'Anrede'
          @Consumption.valueHelpDefinition: [{
          entity: {
          name: 'ZI_CS01_SALUTATIONVH',
          element: 'Salutation'
          }
          }]
          Salutation,
          @EndUserText.label: 'Nachname'
          LastName,
          @EndUserText.label: 'Vorname'
          FirstName,
          @EndUserText.label: 'Unternehmen'
          Company,
          @EndUserText.label: 'Straße'
          Street,
          @EndUserText.label: 'Stadt'
          @Consumption.valueHelpDefinition: [{
          entity: {
          name:    'ZI_CS01_PostcodeVH',
          element: 'City'
          }
          }]
          City,
          @Consumption.valueHelpDefinition: [{
                entity: {
                  name:    'ZI_CS01_CountryVH',
                  element: 'Country'
                },
                useForValidation: true
              }]
          Country,
          @EndUserText.label: 'Postleitzahl'
          @Consumption.valueHelpDefinition: [{
                entity: {
                  name:    'ZI_CS01_PostcodeVH',
                  element: 'Postcode'
                },
                additionalBinding: [
                  {
                    localElement: 'City',
                    element:      'City',
                    usage:        #RESULT
                  },
                  {
                    localElement: 'Country',
                    element:      'Country',
                    usage:        #RESULT
                  }
                ]
              }]
          Postcode,
          @EndUserText.label: 'Buchhalterische Sperre'
          AccLock,
          @EndUserText: {
            label: 'Letzte Änderung des Stammsatzes',
            quickInfo: 'Letzte Änderung des Stammsatzes'
          }
          LastDate,
          @EndUserText.label: 'Summe Gesamtumsatz'
          @Semantics: {
            amount.currencyCode: 'Currency'
          }
          SalesVolume,
          @EndUserText.label: 'Gesamtumsatz Zielwährung'
          @Semantics: {
            amount.currencyCode: 'CurrencyTarget'
          }
          SalesVolumeTarget,
          @EndUserText.label: 'Umrechnungsdatum'
          ChangeRateDate,
          @EndUserText.label: 'Fax'
          Fax,
          @EndUserText.label: 'Telefon'
          Phone,
          @EndUserText.label: 'E-Mail'
          Email,
          @EndUserText.label: 'URL'
          Url,
          @Consumption: {
            valueHelpDefinition: [ {
              entity.element: 'Currency',
              entity.name: 'ZI_CS01_EcbCurrencyVH',
              useForValidation: true
            } ]
          }
          Currency,
          @Consumption: {
            valueHelpDefinition: [ {
              entity.element: 'Currency',
              entity.name: 'ZI_CS01_EcbCurrencyVH',
              useForValidation: true
            } ]
          }
          CurrencyTarget,
          @EndUserText.label: 'Kommunikationssprache'
          @Consumption.valueHelpDefinition: [ {
                entity.name: 'I_Language',
                entity.element: 'Language',
                useForValidation: true
              } ]
          Language,
          @EndUserText.label: 'Web-Login'
          Weblogin,
          @EndUserText.label: 'Web-Passwort'
          Webpw,
          @EndUserText.label: 'Allg. Informationen'
          Memo,
          @EndUserText.label: 'Anzahl der Bestellungen'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS01_CUST_ORDER_COUNT'
  virtual OrderCount     : abap.int4,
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
