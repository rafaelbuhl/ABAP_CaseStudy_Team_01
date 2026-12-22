@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Kundenstammdaten CDS View'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS01CUSTOMERS_T200
  provider contract TRANSACTIONAL_QUERY
  as projection on ZCS01CUSTOMERS_T200
  association [1..1] to ZCS01CUSTOMERS_T200 as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID
{
  @Endusertext: {
    Label: 'Kundennummer', 
    Quickinfo: 'Kundennummer'
  }
  key Customerid,
  @Endusertext: {
    Label: 'Anrede', 
    Quickinfo: 'Anrede'
  }
  Salutation,
  @Endusertext: {
    Label: 'Nachname', 
    Quickinfo: 'Nachname'
  }
  LastName,
  @Endusertext: {
    Label: 'Vorname', 
    Quickinfo: 'Vorname'
  }
  FirstName,
  @Endusertext: {
    Label: 'Unternehmen', 
    Quickinfo: 'Unternehmen'
  }
  Company,
  @Endusertext: {
    Label: 'Strasse', 
    Quickinfo: 'Straße'
  }
  Street,
  @Endusertext: {
    Label: 'Stadt', 
    Quickinfo: 'Stadt'
  }
  City,
  @Endusertext: {
    Label: 'Land/Region', 
    Quickinfo: 'Länder-/Regionenschlüssel'
  }
  Country,
  @Endusertext: {
    Label: 'Postleitzahl', 
    Quickinfo: 'Postleitzahl'
  }
  Postcode,
  @Endusertext: {
    Label: 'Wahrheitswert', 
    Quickinfo: 'Wahrheitswert: wahr/falsch'
  }
  AccLock,
  @Endusertext: {
    Label: 'Änderung Stammsatz', 
    Quickinfo: 'letzte Änderung des Stammsatzes'
  }
  LastDate,
  @Endusertext: {
    Label: 'Summe Gesamtumsatz', 
    Quickinfo: 'Summe des Gesamtumsatzes'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  SalesVolume,
  @Endusertext: {
    Label: 'Gesamtumsatz Zielwä.', 
    Quickinfo: 'Gesamtumsatz Zielwährung'
  }
  @Semantics: {
    Amount.Currencycode: 'CurrencyTarget'
  }
  SalesVolumeTarget,
  @Endusertext: {
    Label: 'Umrechnungsdatum', 
    Quickinfo: 'Umrechnungsdatum'
  }
  ChangeRateDate,
  @Endusertext: {
    Label: 'Fax', 
    Quickinfo: 'Fax'
  }
  Fax,
  @Endusertext: {
    Label: 'Telefonnummer', 
    Quickinfo: 'Telefonnummer'
  }
  Phone,
  @Endusertext: {
    Label: 'E-Mail', 
    Quickinfo: 'E-Mail'
  }
  Email,
  @Endusertext: {
    Label: 'URL', 
    Quickinfo: 'URL Adresse'
  }
  Url,
  @Endusertext: {
    Label: 'Währung', 
    Quickinfo: 'Währungsschlüssel'
  }
  Currency,
  @Endusertext: {
    Label: 'Währung', 
    Quickinfo: 'Währungsschlüssel'
  }
  CurrencyTarget,
  @Endusertext: {
    Label: 'Sprachenschlüssel', 
    Quickinfo: 'Sprachenschlüssel'
  }
  Language,
  @Endusertext: {
    Label: 'Allg. Informationen', 
    Quickinfo: 'Allgemeine Informationen'
  }
  Memo,
  @Endusertext: {
    Label: 'Angelegt von', 
    Quickinfo: 'Angelegt von Benutzer'
  }
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Endusertext: {
    Label: 'Angelegt am', 
    Quickinfo: 'Anlegedatum/-uhrzeit'
  }
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Endusertext: {
    Label: 'Geändert von (lokal)', 
    Quickinfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
  }
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  LocalLastChangedBy,
  @Endusertext: {
    Label: 'Geändert am (lokal)', 
    Quickinfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
  }
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  @Endusertext: {
    Label: 'Geändert am', 
    Quickinfo: 'Datum und Uhrzeit der letzten Änderung'
  }
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _Orders : redirected to composition child ZC_CS01CUST_ORDERS_T200,
  _BaseEntity
}
