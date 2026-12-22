CLASS zcl_cs01_clear_drafts DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs01_clear_drafts IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(lt_draft_tables) = VALUE string_table(
*      ( |ZCS01_CSTRDERS_D| )
*      ( |ZCS01_ORDRTEMS_D| )
      ( |ZCS01_CSTOMERS_D| )
*      ( |ZCS01_ORDERLOG_D| )
*      ( |ZCS01_EXCHRATE_D| )
*      ( |ZCS01_LOG_D| )
*      ( |ZCS01_KEY_VLUE_D| )
*      ( |ZCS01_PSTCODES_D| )
*      ( |ZCS01_SLTATION_D| )
*      ( |ZCS01_CSESTUDY_D| )
*      ( |ZCS01_STTST001_D| )
*      ( |ZCS01_CUST_D| )
*      ( |ZCS01_ARTICLET_D| )
*      ( |ZCS01_ARTICLE_D| )
*      ( |ZCS01_IMG_UPLD_D| )
*      ( |ZCS01_ITEMT300_D| )
*      ( |ZCS01_CUSTT300_D| )
*      ( |ZCS01_ORDT300_D| )
    ).

    DATA lv_deleted_total TYPE i.
    DATA lv_errors        TYPE i.

    LOOP AT lt_draft_tables INTO DATA(lv_table).
      TRY.
          DELETE FROM (lv_table).
          DATA(lv_count) = sy-dbcnt.
          lv_deleted_total = lv_deleted_total + lv_count.

          out->write( |{ lv_table }: { lv_count } { 'Draft-Einträge gelöscht'(001) }.| ).

        CATCH cx_sy_dynamic_osql_error INTO DATA(lx_sql).
          lv_errors = lv_errors + 1.
          out->write( |{ lv_table }: Fehler beim Löschen – { lx_sql->get_text( ) }| ).
      ENDTRY.
    ENDLOOP.

    out->write( |Fertig. Insgesamt gelöscht: { lv_deleted_total } ({ lv_errors } Fehler).| ).
  ENDMETHOD.

ENDCLASS.
