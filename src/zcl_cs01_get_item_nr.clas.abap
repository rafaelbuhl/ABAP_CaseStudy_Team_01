CLASS zcl_cs01_get_item_nr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS gc_step         TYPE i VALUE 10.
    CONSTANTS gc_min_item_num TYPE i VALUE 10.
    CONSTANTS gc_max_item_num TYPE i VALUE 990.

    TYPES ty_item_id TYPE c LENGTH 3.

    " Setzt den Positionszähler für eine Bestellung zurück (nächste Position = 010)
    CLASS-METHODS reset_for_order
      IMPORTING
        iv_order_id TYPE string.

    " Vorschau der nächsten Positionsnummer (010, 020, ...) ohne Zähler zu ändern
    CLASS-METHODS preview_next_item_number
      IMPORTING
        iv_order_id    TYPE string OPTIONAL
      EXPORTING
        ev_next_item   TYPE ty_item_id
        ev_raw_counter TYPE string
      RAISING
        cx_number_ranges.

    " Liefert die nächste Positionsnummer (010, 020, ... bis 990) für eine Bestellung
    CLASS-METHODS get_next_item_number
      IMPORTING
        iv_order_id    TYPE string OPTIONAL
        iv_start_after TYPE ty_item_id OPTIONAL
        iv_reset_first TYPE abap_bool DEFAULT abap_false
      EXPORTING
        ev_item_id     TYPE ty_item_id
      RAISING
        cx_number_ranges.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_order_seq,
             order_id TYPE string,
             last_seq TYPE i,
           END OF ty_order_seq.

    CLASS-DATA gt_order_seqs TYPE HASHED TABLE OF ty_order_seq WITH UNIQUE KEY order_id.

    CLASS-METHODS format_item_id
      IMPORTING
        iv_num     TYPE i
      EXPORTING
        ev_item_id TYPE ty_item_id
      RAISING
        cx_number_ranges.
ENDCLASS.

CLASS zcl_cs01_get_item_nr IMPLEMENTATION.

  METHOD reset_for_order.
    DELETE TABLE gt_order_seqs WITH TABLE KEY order_id = iv_order_id.
  ENDMETHOD.

  METHOD format_item_id.
    IF iv_num < gc_min_item_num OR iv_num > gc_max_item_num.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.

    DATA lv_numc TYPE n LENGTH 3.
    lv_numc = iv_num.
    ev_item_id = lv_numc.
  ENDMETHOD.

  METHOD preview_next_item_number.
    CLEAR: ev_next_item, ev_raw_counter.

    DATA(lv_key) = COND string(
      WHEN iv_order_id IS NOT INITIAL THEN iv_order_id
      ELSE '__DEFAULT__' ).

    READ TABLE gt_order_seqs INTO DATA(ls_seq) WITH TABLE KEY order_id = lv_key.

    DATA(lv_next_seq) = COND i( WHEN sy-subrc = 0 THEN ls_seq-last_seq + 1 ELSE 1 ).
    DATA(lv_item_num) = lv_next_seq * gc_step.

    ev_raw_counter = |{ lv_next_seq }|.
    format_item_id(
      EXPORTING iv_num     = lv_item_num
      IMPORTING ev_item_id = ev_next_item
    ).
  ENDMETHOD.

  METHOD get_next_item_number.
    CLEAR ev_item_id.

    DATA(lv_key) = COND string(
      WHEN iv_order_id IS NOT INITIAL THEN iv_order_id
      ELSE '__DEFAULT__' ).

    IF iv_reset_first = abap_true.
      reset_for_order( lv_key ).
    ENDIF.

    DATA(lv_base_seq) = 0.
    IF iv_start_after IS NOT INITIAL.
      DATA(lv_max_num) = CONV i( iv_start_after ).
      lv_base_seq = lv_max_num DIV gc_step.
    ENDIF.

    READ TABLE gt_order_seqs ASSIGNING FIELD-SYMBOL(<ls_seq>) WITH TABLE KEY order_id = lv_key.
    IF sy-subrc = 0.
      IF <ls_seq>-last_seq < lv_base_seq.
        <ls_seq>-last_seq = lv_base_seq.
      ENDIF.
      <ls_seq>-last_seq += 1.
    ELSE.
      INSERT VALUE #(
        order_id = lv_key
        last_seq = lv_base_seq + 1
      ) INTO TABLE gt_order_seqs ASSIGNING <ls_seq>.
    ENDIF.

    DATA(lv_item_num) = <ls_seq>-last_seq * gc_step.
    format_item_id(
      EXPORTING iv_num     = lv_item_num
      IMPORTING ev_item_id = ev_item_id
    ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    TRY.
        " Bestellung 400001: startet bei 010, dann 020
        reset_for_order( '400001' ).
        get_next_item_number( EXPORTING iv_order_id = '400001'
                              IMPORTING ev_item_id  = DATA(lv_o1_p1) ).
        get_next_item_number( EXPORTING iv_order_id = '400001'
                              IMPORTING ev_item_id  = DATA(lv_o1_p2) ).

        " Neue Bestellung 400002: Reset -> startet wieder bei 010
        get_next_item_number( EXPORTING iv_order_id    = '400002'
                                        iv_reset_first = abap_true
                              IMPORTING ev_item_id     = DATA(lv_o2_p1) ).

        out->write( |400001 -> { lv_o1_p1 }, { lv_o1_p2 }| ).
        out->write( |400002 -> { lv_o2_p1 }| ).

      CATCH cx_number_ranges INTO DATA(lx_nr).
        out->write( |Fehler bei Positionsnummer: { lx_nr->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
