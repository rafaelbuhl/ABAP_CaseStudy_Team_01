CLASS zcl_cs01_load_exchrates_ecb DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.

    CONSTANTS gc_url TYPE string
      VALUE `https://api.frankfurter.dev/v2/providers/ecb/rates.csv`.
    CONSTANTS gc_log_object    TYPE if_bali_header_setter=>ty_object    VALUE 'ZCS01_APP_LOG'.
    CONSTANTS gc_log_subobject TYPE if_bali_header_setter=>ty_subobject VALUE 'EXCHRATE'.

    METHODS import_rates
      IMPORTING iv_url             TYPE string DEFAULT gc_url
                io_out             TYPE REF TO if_oo_adt_classrun_out OPTIONAL
      RETURNING VALUE(rv_inserted) TYPE i
      RAISING   cx_root.

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES tt_rates TYPE STANDARD TABLE OF zcs01_exchrate WITH EMPTY KEY.

    METHODS parse_csv_to_rates
      IMPORTING iv_csv          TYPE string
                io_out          TYPE REF TO if_oo_adt_classrun_out OPTIONAL
      RETURNING VALUE(rt_rates) TYPE tt_rates.

    METHODS write_appl_job_log
      IMPORTING iv_text     TYPE string
                iv_severity TYPE if_bali_constants=>ty_severity DEFAULT if_bali_constants=>c_severity_status
      RAISING   cx_bali_runtime.
ENDCLASS.

CLASS zcl_cs01_load_exchrates_ecb IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    TRY.
        DATA(lv_count) = import_rates(
          iv_url = gc_url
          io_out = out ).
        COMMIT WORK.
        out->write( |{ 'Verarbeitete Kurse (Frankfurter/ECB) für'(001) } ZCS01_EXCHRATE: { lv_count }| ).
      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( |Fehler: { lx_error->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters. "******** Backgroundjob ********
    CLEAR et_parameter_def.
    CLEAR et_parameter_val.
  ENDMETHOD.

  METHOD if_apj_rt_exec_object~execute.
    TRY.
        DATA(lv_count) = import_rates( iv_url = gc_url ).

        DATA(lv_severity) = COND if_bali_constants=>ty_severity(
          WHEN lv_count > 0
          THEN if_bali_constants=>c_severity_status
          ELSE if_bali_constants=>c_severity_warning ).

        write_appl_job_log(
          iv_text     = |{ 'Kursimport (Frankfurter/ECB) abgeschlossen'(002) }: { lv_count } { 'Kurse verarbeitet'(003) }.|
          iv_severity = lv_severity ).

        COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(lx_log_err).
        ROLLBACK WORK.
        RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_log_err ).

      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        TRY.
            write_appl_job_log(
              iv_text     = |{ 'Kursimport (Frankfurter/ECB) fehlgeschlagen'(004) }: { lx_error->get_text( ) }|
              iv_severity = if_bali_constants=>c_severity_error ).
            COMMIT WORK.
          CATCH cx_bali_runtime.
        ENDTRY.
        RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_error ).
    ENDTRY.
  ENDMETHOD.

  METHOD write_appl_job_log.
    DATA(lo_log) = cl_bali_log=>create( ).
    lo_log->set_header(
      header = cl_bali_header_setter=>create(
        object      = gc_log_object
        subobject   = gc_log_subobject
        external_id = 'Kursimport_ECB'(005) ) ).

    lo_log->add_item(
      item = cl_bali_free_text_setter=>create(
        severity = iv_severity
        text     = CONV #( iv_text ) ) ).

    cl_bali_log_db=>get_instance( )->save_log(
      log                        = lo_log
      assign_to_current_appl_job = abap_true ).
  ENDMETHOD.

  METHOD import_rates.
    DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = iv_url ).
    DATA(lo_client)      = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
    DATA(lo_request)     = lo_client->get_http_request( ).

    lo_request->set_header_field(
      i_name  = 'Accept'
      i_value = 'text/csv' ).

    DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).
    DATA(lv_status)   = lo_response->get_status( ).
    DATA(lv_csv)      = lo_response->get_text( ).
    lo_client->close( ).

    IF lv_status-code <> 200.
      RAISE EXCEPTION TYPE cx_apj_rt_content.
    ENDIF.

    DATA(lt_rates) = parse_csv_to_rates(
      iv_csv = lv_csv
      io_out = io_out ).

    IF lt_rates IS NOT INITIAL.
      "DELETE FROM zcs01_exchrate.
      MODIFY zcs01_exchrate FROM TABLE @lt_rates.
      rv_inserted = lines( lt_rates ).
    ENDIF.
  ENDMETHOD.

  METHOD parse_csv_to_rates.
    SELECT currency
      FROM i_currency
      INTO TABLE @DATA(lt_valid_curr).
    SORT lt_valid_curr BY currency.

    DATA(lv_normalized) = iv_csv.
    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN lv_normalized WITH cl_abap_char_utilities=>newline.
    SPLIT lv_normalized AT cl_abap_char_utilities=>newline INTO TABLE DATA(lt_lines).

    IF lines( lt_lines ) < 2.
      RETURN.
    ENDIF.

    " Erste Zeile ist Header: date,base,quote,rate
    LOOP AT lt_lines INTO DATA(lv_line) FROM 2.
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.

      SPLIT lv_line AT ',' INTO DATA(lv_date_raw) DATA(lv_base_raw) DATA(lv_quote_raw) DATA(lv_rate_raw).
      CONDENSE: lv_date_raw NO-GAPS, lv_base_raw NO-GAPS, lv_quote_raw NO-GAPS, lv_rate_raw NO-GAPS.

      DATA(lv_src_curr) = CONV waers( to_upper( lv_base_raw ) ).
      DATA(lv_tgt_curr) = CONV waers( to_upper( lv_quote_raw ) ).

      IF lv_src_curr IS INITIAL.
        lv_src_curr = 'EUR'.
      ENDIF.

      IF lv_tgt_curr IS INITIAL OR lv_tgt_curr = lv_src_curr.
        CONTINUE.
      ENDIF.

      READ TABLE lt_valid_curr TRANSPORTING NO FIELDS WITH KEY currency = lv_tgt_curr BINARY SEARCH.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      REPLACE ALL OCCURRENCES OF '-' IN lv_date_raw WITH ''.
      IF strlen( lv_date_raw ) <> 8.
        CONTINUE.
      ENDIF.

      REPLACE ALL OCCURRENCES OF ',' IN lv_rate_raw WITH '.'.

      TRY.
          APPEND VALUE zcs01_exchrate(
            client          = sy-mandt
            source_currency = lv_src_curr
            target_currency = lv_tgt_curr
            valid_from      = CONV d( lv_date_raw )
            exchange_rate   = CONV zcs01_exchrate-exchange_rate( lv_rate_raw )
          ) TO rt_rates.
        CATCH cx_sy_conversion_no_number cx_sy_conversion_overflow cx_sy_conversion_data_loss.
          CONTINUE.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
