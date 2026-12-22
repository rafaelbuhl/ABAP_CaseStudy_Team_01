CLASS zcl_cs1_fill_delete DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
ENDCLASS.


CLASS zcl_cs1_fill_delete IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

*    Constants: lc_table VALUE 'zcs01_casestudy' TYPE string.
    CONSTANTS: lc_table VALUE 'zcs01_customers' TYPE string.

    DELETE FROM (lc_table).
*
*    SELECT * FROM ztl_00_casestudy INTO TABLE @DATA(lt_data).
**
*    INSERT zcs01_casestudy FROM TABLE @lt_data ACCEPTING DUPLICATE KEYS.
    out->write( |{ sy-dbcnt } { 'Zeilen bearbeitet'(001) }| ).

  ENDMETHOD.

ENDCLASS.
