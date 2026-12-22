CLASS zcl_cs1_nr_preview DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

    METHODS preview_next_number
      IMPORTING
        iv_object        TYPE cl_numberrange_runtime=>nr_object DEFAULT 'ZCS1_ORDNR'  "ZCS1_CUSNR
        iv_nr_range_nr   TYPE string DEFAULT '01'
      EXPORTING
        ev_next_number   TYPE string
        ev_current_level TYPE string
        ev_from_number   TYPE string
        ev_to_number     TYPE string
      RAISING
        cx_nr_object_not_found
        cx_number_ranges.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs1_nr_preview IMPLEMENTATION.

  METHOD preview_next_number.
    CLEAR: ev_next_number, ev_current_level, ev_from_number, ev_to_number.

    cl_numberrange_intervals=>read(
      EXPORTING
        nr_range_nr1 = CONV #( iv_nr_range_nr )
        object       = iv_object
      IMPORTING
        interval     = DATA(lt_intervals)
    ).

    IF lt_intervals IS INITIAL.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.

    READ TABLE lt_intervals INDEX 1 INTO DATA(ls_iv).

    ev_from_number   = |{ ls_iv-fromnumber ALPHA = IN WIDTH = 6 }|.
    ev_to_number     = |{ ls_iv-tonumber ALPHA = IN WIDTH = 6 }|.
    ev_current_level = |{ ls_iv-nrlevel ALPHA = IN WIDTH = 6 }|.

    DATA(lv_level_num) = CONV i( ls_iv-nrlevel ).
    DATA(lv_from_num)  = CONV i( ls_iv-fromnumber ).

    DATA(lv_next_num) = COND i(
      WHEN lv_level_num <= 0 THEN lv_from_num
      ELSE lv_level_num + 1
    ).

    DATA lv_next_c6 TYPE n LENGTH 6.
    lv_next_c6 = lv_next_num.
    ev_next_number = |{ lv_next_c6 }|.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    TRY.
        preview_next_number(
          IMPORTING
            ev_next_number   = DATA(lv_next)
            ev_current_level = DATA(lv_level)
            ev_from_number   = DATA(lv_from)
            ev_to_number     = DATA(lv_to)
        ).

        out->write( |{ 'Objekt'(001) }: ZCS1_ORDNR (01)| ).
        out->write( |{ 'Bereich'(002) }: { lv_from } - { lv_to }| ).
        out->write( |{ 'Aktueller Stand'(003) } (nrlevel): { lv_level }| ).
        out->write( |{ 'Voraussichtlich nächste Nummer'(004) }: { lv_next }| ).

      CATCH cx_nr_object_not_found INTO DATA(lx_obj).
        out->write( |{ 'Nummernkreisobjekt nicht gefunden'(005) }: { lx_obj->get_text( ) }| ).
      CATCH cx_number_ranges INTO DATA(lx_nr).
        out->write( |{ 'Fehler beim Lesen des Intervalls'(006) }: { lx_nr->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
