@AbapCatalog.viewEnhancementCategory: [#PROJECTION_LIST]
@AbapCatalog.extensibility: {
    extensible: true,
    allowNewDatasources: false,
    dataSources: ['Customer']
}
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Kundenstammdaten CDS View'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_RS01_CUSTOMERS_T300
  provider contract transactional_query
  as projection on ZRS01_CUSTOMERS_T300 as Customer
  association [1..1] to ZRS01_CUSTOMERS_T300 as _BaseEntity on $projection.Customerid = _BaseEntity.Customerid
{
          @EndUserText: {
            label: 'Kundennummer',
            quickInfo: 'Kundennummer'
          }
  key     Customerid,
          @EndUserText: {
            label: 'Anrede',
            quickInfo: 'Anrede'
          }
          @Consumption.valueHelpDefinition: [{
          entity: {
          name: 'ZI_CS01_SALUTATIONT300VH',
          element: 'Salutation'
          }
          }]
          Salutation,
          @EndUserText: {
            label: 'Nachname',
            quickInfo: 'Nachname'
          }
          LastName,
          @EndUserText: {
            label: 'Vorname',
            quickInfo: 'Vorname'
          }
          FirstName,
          @EndUserText: {
            label: 'Unternehmen',
            quickInfo: 'Unternehmen'
          }
          Company,
          @EndUserText: {
            label: 'Straße',
            quickInfo: 'Straße'
          }
          Street,
          @EndUserText: {
            label: 'Stadt',
            quickInfo: 'Stadt'
          }
          @Consumption.valueHelpDefinition: [{
          entity: {
          name:    'ZI_CS01_PostcodeVH',
          element: 'City'
          }
          }]
          City,
          @EndUserText: {
            label: 'Land/Region',
            quickInfo: 'Länder-/Regionenschlüssel'
          }
          @Consumption.valueHelpDefinition: [{
                    entity: {
                      name:    'ZI_CS01_CountryT300VH',
                      element: 'Country'
                    },
                    useForValidation: true
                  }]
          Country,
          @EndUserText: {
            label: 'Postleitzahl',
            quickInfo: 'Postleitzahl'
          }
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
          @EndUserText: {
            label: 'Buchhalterische Sperre',
            quickInfo: 'Buchhalterische Sperre'
          }
          AccLock,
          @EndUserText: {
            label: 'Letzte Änderung des Stammsatzes',
            quickInfo: 'letzte Änderung des Stammsatzes'
          }
          LastDate,
          @EndUserText: {
            label: 'Summe Gesamtumsatz',
            quickInfo: 'Summe des Gesamtumsatzes'
          }
          @Semantics: {
            amount.currencyCode: 'Currency'
          }
          SalesVolume,
          @EndUserText: {
            label: 'Gesamtumsatz Zielwährung',
            quickInfo: 'Gesamtumsatz Zielwährung'
          }
          @Semantics: {
            amount.currencyCode: 'CurrencyTarget'
          }
          SalesVolumeTarget,
          @EndUserText: {
            label: 'Umrechnungsdatum',
            quickInfo: 'Umrechnungsdatum'
          }
          ChangeRateDate,
          @EndUserText: {
            label: 'Fax',
            quickInfo: 'Fax'
          }
          Fax,
          @EndUserText: {
            label: 'Telefonnummer',
            quickInfo: 'Telefonnummer'
          }
          Phone,
          @EndUserText: {
            label: 'E-Mail',
            quickInfo: 'E-Mail'
          }
          Email,
          @EndUserText: {
            label: 'URL',
            quickInfo: 'URL Adresse'
          }
          Url,
          @EndUserText: {
            label: 'Währung',
            quickInfo: 'Währungsschlüssel'
          }
          @Consumption: {
                valueHelpDefinition: [ {
                  entity.element: 'Currency',
                  entity.name: 'ZI_CS01_EcbCurrencyT300VH',
                  useForValidation: true
                } ]
              }
          Currency,
          @EndUserText: {
            label: 'Währung',
            quickInfo: 'Währungsschlüssel'
          }
          @Consumption: {
                valueHelpDefinition: [ {
                  entity.element: 'Currency',
                  entity.name: 'ZI_CS01_EcbCurrencyVH',
                  useForValidation: true
                } ]
              }
          CurrencyTarget,
          @EndUserText: {
            label: 'Kommunikationssprache',
            quickInfo: 'Kommunikationssprache'
          }
          Language,
          @EndUserText: {
          label: 'Web-Login',
          quickInfo: 'Web-Login'
          }
          WebLogin,
          @EndUserText: {
            label: 'Web-Passwort',
            quickInfo: 'Web-Passwort'
          }
          WebPw,
          @EndUserText: {
            label: 'Allg. Informationen',
            quickInfo: 'Allgemeine Informationen'
          }
          Memo,
          @EndUserText.label: 'Anzahl der Bestellungen'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS01_CUST_ORDER_COUNT'
  virtual OrderCount : abap.int4,
          @EndUserText: {
            label: 'Angelegt von',
            quickInfo: 'Angelegt von Benutzer'
          }
          @Semantics: {
            user.createdBy: true
          }
          CreatedBy,
          @EndUserText: {
            label: 'Angelegt am',
            quickInfo: 'Anlegedatum/-uhrzeit'
          }
          @Semantics: {
            systemDateTime.createdAt: true
          }
          CreatedAt,
          @EndUserText: {
            label: 'Geändert von (lokal)',
            quickInfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
          }
          @Semantics: {
            user.localInstanceLastChangedBy: true
          }
          LocalLastChangedBy,
          @EndUserText: {
            label: 'Geändert am (lokal)',
            quickInfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
          }
          @Semantics: {
            systemDateTime.localInstanceLastChangedAt: true
          }
          LocalLastChangedAt,
          @EndUserText: {
            label: 'Geändert am',
            quickInfo: 'Datum und Uhrzeit der letzten Änderung'
          }
          @Semantics: {
            systemDateTime.lastChangedAt: true
          }
          LastChangedAt,
          _Orders : redirected to composition child ZC_CS01_CUSTORDERS_T300,
          _BaseEntity
}
