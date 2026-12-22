CLASS zcl_cs1_dataimport DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_split,
             firma   TYPE zcompanyt1,
             strasse TYPE zstreett1,
             plz     TYPE zpostcodet1,
             ort     TYPE zcityt1,
             medium  TYPE string,
             value1  TYPE string,
             value2  TYPE string,
           END OF ty_split,
           tt_split TYPE STANDARD TABLE OF ty_split WITH EMPTY KEY,
           tt_cust  TYPE STANDARD TABLE OF zcs01_customers WITH EMPTY KEY.

    TYPES: BEGIN OF ty_result,
             new_count     TYPE i,
             updated_count TYPE i,
             error_count   TYPE i,
           END OF ty_result.

    CLASS-METHODS get_next_customer_id
      IMPORTING
        iv_count         TYPE cl_numberrange_runtime=>nr_quantity DEFAULT 1
      RETURNING
        VALUE(rv_custid) TYPE zcustomeridt1
      RAISING
        cx_number_ranges.

    CLASS-METHODS set_nr_interval
      RETURNING
        VALUE(rv_subrc) TYPE i
      RAISING
        cx_nr_object_not_found cx_number_ranges.



    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS:
      gc_nr_object TYPE cl_numberrange_runtime=>nr_object VALUE 'ZCS1_CUSNR',
      gc_nr_range  TYPE c LENGTH 2 VALUE '01'.
ENDCLASS.

**********************************************************************

CLASS zcl_cs1_dataimport IMPLEMENTATION.

  METHOD get_next_customer_id.

    cl_numberrange_runtime=>number_get(
      EXPORTING
        nr_range_nr       = gc_nr_range
        object            = gc_nr_object
        quantity          = CONV #( iv_count )
      IMPORTING
        number            = DATA(lv_number)
        returncode        = DATA(lv_rc)
        returned_quantity = DATA(lv_ret_qty) ).

    IF lv_rc IS NOT INITIAL OR lv_ret_qty <> iv_count.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.

    rv_custid = |{ lv_number ALPHA = IN }|.
  ENDMETHOD.

**********************************************************************

  METHOD if_oo_adt_classrun~main.


    " Inveral einmalig setzen
    TRY.
        zcl_cs1_dataimport=>set_nr_interval(
          RECEIVING
            rv_subrc = DATA(lv_subrc_result)
        ).
      CATCH cx_nr_object_not_found.
      CATCH cx_number_ranges into DATA(lx_cx_number_ranges).
        out->write( lx_cx_number_ranges ).
    ENDTRY.

    out->write( lv_subrc_result ).


    DATA gt_import_split TYPE tt_split.

    " Annahme: Feld heißt IMPORT und enthält pro Zeile einen CSV-String
    SELECT import FROM ztl_00_casestudy INTO TABLE @DATA(lt_import).

    LOOP AT lt_import INTO DATA(ls_import).

      " Split in verschiedene Spalten
      SPLIT ls_import AT ';' INTO TABLE DATA(lt_parts).

      " Anführungszeichen entfernen und trimmen
      LOOP AT lt_parts ASSIGNING FIELD-SYMBOL(<part>).
        <part> = condense( replace( val = <part> sub = `"` with = `` occ = 0 ) ).
      ENDLOOP.

      DATA(ls_split) = VALUE ty_split(
        firma   = VALUE #( lt_parts[ 1 ] OPTIONAL )
        strasse = VALUE #( lt_parts[ 2 ] OPTIONAL )
        plz     = VALUE #( lt_parts[ 3 ] OPTIONAL )
        ort     = VALUE #( lt_parts[ 4 ] OPTIONAL )
        medium  = VALUE #( lt_parts[ 5 ] OPTIONAL )
        value1  = VALUE #( lt_parts[ 6 ] OPTIONAL )
        value2  = VALUE #( lt_parts[ 7 ] OPTIONAL ) ).


      APPEND ls_split TO gt_import_split.


    ENDLOOP.

*    out->write( gt_split ).


    DATA gt_kunde TYPE SORTED TABLE OF zcs01_customers WITH UNIQUE KEY company street postcode city.
    DATA gs_kunde LIKE LINE OF gt_kunde.


    LOOP AT gt_import_split INTO DATA(gs_import_split).

      DATA(ls_customer) = CORRESPONDING zcs01_customers(
        gs_import_split
        MAPPING
          company  = firma
          street   = strasse
          postcode = plz
          city     = ort ).



      INSERT ls_customer INTO TABLE gt_kunde.

      if sy-subrc <> 0.
        out->write( 'Duplikat' ).
      ELSE.
        out->write( 'Unikat' ).

      " Customer_Id vergeben und in gt_kunde ergänzen
        TRY.
            ls_customer-customerid = get_next_customer_id( ).
            MODIFY TABLE gt_kunde FROM ls_customer.
          CATCH cx_number_ranges INTO DATA(lx_cx_number_ranges2).
            out->write( lx_cx_number_ranges2->get_text( ) ).
        ENDTRY.


        " Customer_Id vergeben
*      TRY.
*          ls_customer-customerid = get_next_customer_id( ).
*        CATCH cx_number_ranges INTO DATA(lx_cx_number_ranges).
*          out->write( lx_cx_number_ranges->get_text( ) ).
*      ENDTRY.
      endif.



    ENDLOOP.

    out->write( gt_kunde ).



  ENDMETHOD.

**********************************************************************

  METHOD set_nr_interval.

*    " Prüfen, ob Intervall '01' bereits existiert
*    TRY.
*        cl_numberrange_intervals=>read(
*          EXPORTING
*            nr_range_nr1 = gc_nr_range
*            object       = gc_nr_object
*          IMPORTING
*            interval     = DATA(lt_intervals) ).
*
*        IF lt_intervals IS NOT INITIAL.
*          rv_subrc = 0.
*          RETURN.
*        ENDIF.
*
*      CATCH cx_nr_object_not_found.
*        rv_subrc = 8.
*        RETURN.
*      CATCH cx_number_ranges.
*        " Intervall existiert noch nicht -> weiter zum Anlegen
*    ENDTRY.

    " Intervall nur anlegen, wenn es noch nicht vorhanden ist
    cl_numberrange_intervals=>update(
      EXPORTING
        interval  = VALUE #( ( nrrangenr  = gc_nr_range
                               fromnumber = '000001'
                               tonumber   = '999999'
                               nrlevel    = '000000' ) )
        object    = gc_nr_object
      IMPORTING
        error     = DATA(lv_error)
        error_inf = DATA(ls_error_inf)
        error_iv  = DATA(lt_error_iv) ).

    rv_subrc = COND #( WHEN lv_error IS INITIAL THEN 0 ELSE 4 ).
  ENDMETHOD.

ENDCLASS.
