INTERFACE zif_statistics01
  PUBLIC.

  " Durchschnittlicher Umsatz pro Bestellung / Kunde / Geschäftsjahr
  METHODS averagesales
    IMPORTING
      iv_customerid   TYPE zcustomeridt1
      iv_fiscal_year  TYPE gjahr
    RETURNING
      VALUE(rv_value) TYPE zsales_volumet1.

  " Maximaler Einzelumsatz pro Kunde
  METHODS maxsales
    IMPORTING
      iv_customerid   TYPE zcustomeridt1
    RETURNING
      VALUE(rv_value) TYPE zsales_volumet1.

  " Durchschnittlicher Umsatz pro Tag / Geschäftsjahr
  METHODS daysales
    IMPORTING
      iv_fiscal_year  TYPE gjahr
    RETURNING
      VALUE(rv_value) TYPE zsales_volumet1.

ENDINTERFACE.
