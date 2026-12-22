CLASS zcl_cs1_test_stat DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.


CLASS zcl_cs1_test_stat IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    CONSTANTS lc_customer TYPE zcustomeridt1 VALUE '000002'.
    CONSTANTS lc_year     TYPE gjahr         VALUE '2026'.

    DATA(lo_stat) = zcl_cs1_statistics_factory=>get_instance( ).

    IF lo_stat IS NOT BOUND.
      out->write( 'Keine Klasse gefunden (Eintrag, Aktiv-Kennzeichen oder Interface prüfen)'(001) ).
      RETURN.
    ENDIF.

    out->write( |{ 'Klasse:'(002) WIDTH = 25 }{ cl_abap_classdescr=>get_class_name( lo_stat ) }| ).
    out->write( |{ 'Durchschnitt:'(003) WIDTH = 25 }{ lo_stat->averagesales( iv_customerid = lc_customer iv_fiscal_year = lc_year ) }| ).
    out->write( |{ 'Max. Umsatz:'(004) WIDTH = 25 }{ lo_stat->maxsales( lc_customer ) }| ).
    out->write( |{ 'Umsatz pro Tag:'(005) WIDTH = 25 }{ lo_stat->daysales( lc_year ) }| ).

  ENDMETHOD.

ENDCLASS.
