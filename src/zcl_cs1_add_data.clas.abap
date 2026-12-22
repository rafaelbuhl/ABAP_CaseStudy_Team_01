CLASS zcl_cs1_add_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
ENDCLASS.


CLASS zcl_cs1_add_data IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.


    DATA gs_cust TYPE zcs01_casestudy.

    TRY.
        gs_cust-uuid            = cl_system_uuid=>create_uuid_x16_static( ).
        gs_cust-import          = `"Muster3 GmbH";"Musterstrasse 3";"33333";"Fulda";"Telefax";"0661";"6548599"`.
*        gs_cust-import          = `"Muster2 GmbH";"Musterstrasse 2";"22222";"Fulda";"Email";"e.gradwald@gmail.com";""`.
        gs_cust-last_changed_at = cl_abap_tstmp=>utclong2tstmp( utclong_current( ) ).
        gs_cust-local_last_changed_by = sy-uname.

        INSERT zcs01_casestudy FROM @gs_cust.

        IF sy-subrc = 0.
          out->write( |{ 'Zeile wurde in'(001) } ZCS01_CASESTUDY { 'eingefügt.'(002) }| ).
        ENDIF.

      CATCH cx_uuid_error INTO DATA(lx_uuid).
        out->write( lx_uuid->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
