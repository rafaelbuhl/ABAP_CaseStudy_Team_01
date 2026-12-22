CLASS zcl_cs1_edit_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS update_segment_by_uuid
      IMPORTING
        iv_uuid           TYPE sysuuid_x16
        iv_segment_index  TYPE i
        iv_new_value      TYPE string
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    INTERFACES if_oo_adt_classrun .
ENDCLASS.


CLASS zcl_cs1_edit_data IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " 1. Ziel-UUID eintragen
    DATA(lv_uuid) = CONV sysuuid_x16( '221DC773190E1FD1BDA8D6A48DCCE44C' ). "221DC773190E1FD1BDA8AEA28C12244C

    " 2. Segmente 1-4 sind gesperrt.
    "    Bei Segment 5, 6, 7 einfach das " vorne entfernen (einkommentieren), was du ändern willst:

    " Segment 5: Kontakttyp (z. B. Email, Telefax)
    update_segment_by_uuid( iv_uuid = lv_uuid  iv_segment_index = 5  iv_new_value = `Email` ).

    " Segment 6: Vorwahl oder E-Mail-Adresse (aktuell aktiv!)
    update_segment_by_uuid( iv_uuid = lv_uuid  iv_segment_index = 6  iv_new_value = `egradwald@yahoo.com` ).

    " Segment 7: Telefonnummer
*    update_segment_by_uuid( iv_uuid = lv_uuid  iv_segment_index = 7  iv_new_value = `222222` ).

out->write( |{ 'Fertig ausgeführt für UUID'(001) } { lv_uuid }.| ).
  ENDMETHOD.


  METHOD update_segment_by_uuid.
    rv_success = abap_false.

    " Segmente 1 bis 4 unveränderbar
    IF iv_segment_index < 5 OR iv_segment_index > 7.
      RETURN.
    ENDIF.

    SELECT SINGLE *
      FROM zcs01_casestudy
      WHERE uuid = @iv_uuid
      INTO @DATA(ls_record).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    SPLIT ls_record-import AT ';' INTO TABLE DATA(lt_segments).

    IF lines( lt_segments ) <> 7.
      RETURN.
    ENDIF.

    DATA(lv_clean_val) = iv_new_value.
    REPLACE ALL OCCURRENCES OF '"' IN lv_clean_val WITH ''.
    lt_segments[ iv_segment_index ] = |"{ lv_clean_val }"|.

    CONCATENATE LINES OF lt_segments INTO ls_record-import SEPARATED BY ';'.

    GET TIME STAMP FIELD DATA(lv_ts).
    ls_record-local_last_changed_by = cl_abap_context_info=>get_user_technical_name( ).
    ls_record-local_last_changed_at = lv_ts.
    ls_record-last_changed_at       = lv_ts.

    MODIFY zcs01_casestudy FROM @ls_record.

    IF sy-subrc = 0.
      rv_success = abap_true.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
