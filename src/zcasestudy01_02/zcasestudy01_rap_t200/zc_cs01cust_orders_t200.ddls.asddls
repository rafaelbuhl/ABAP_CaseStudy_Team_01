@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Kundenbestellungen CDS View'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS01CUST_ORDERS_T200
  as projection on ZCS01CUST_ORDERS_T200
  association [1..1] to ZCS01CUST_ORDERS_T200 as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID and $projection.ORDERID = _BaseEntity.ORDERID
{
  @Endusertext: {
    Label: 'Kundennummer', 
    Quickinfo: 'Kundennummer'
  }
  key Customerid,
  @Endusertext: {
    Label: 'Bestellnummer', 
    Quickinfo: 'Bestellnummer'
  }
  key Orderid,
  @Endusertext: {
    Label: 'Bestelldatum', 
    Quickinfo: 'Bestelldatum'
  }
  OrderDate,
  @Endusertext: {
    Label: 'Bestellsumme', 
    Quickinfo: 'Bestellsumme'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  OrderTotal,
  @Endusertext: {
    Label: 'Rabatt in %', 
    Quickinfo: 'Rabatt'
  }
  Discount,
  @Endusertext: {
    Label: 'Zusatzinformationen', 
    Quickinfo: 'Zusatzinformationen'
  }
  Info,
  @Endusertext: {
    Label: 'Bestellstatus', 
    Quickinfo: 'Bestellstatus'
  }
  Status,
  @Endusertext: {
    Label: 'Währung', 
    Quickinfo: 'Währungsschlüssel'
  }
  Currency,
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
  _Customer : redirected to parent ZC_CS01CUSTOMERS_T200,
  _BaseEntity
}
