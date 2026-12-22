CLASS zcl_cs01_load_exchrates DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.

    CONSTANTS gc_base_url TYPE string
      VALUE `https://api.statistiken.bundesbank.de/rest/data/BBEX3/D..EUR.BB.AC.000?format=csv&`.
    CONSTANTS gc_log_object    TYPE if_bali_header_setter=>ty_object    VALUE 'ZCS01_APP_LOG'.
    CONSTANTS gc_log_subobject TYPE if_bali_header_setter=>ty_subobject VALUE 'EXCHRATE'.

    METHODS import_rates
      IMPORTING iv_query           TYPE string DEFAULT `lastNObservations=1`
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

CLASS zcl_cs01_load_exchrates IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    TRY.
        DATA(lv_count) = import_rates(
          iv_query = `lastNObservations=1`
          io_out   = out ).
        COMMIT WORK.
        out->write( |Verarbeitete Kurse für ZCS01_EXCHRATE: { lv_count }| ).
      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( |Fehler: { lx_error->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters. "******** Backgroundjob ********
    " Keine Job-Parameter erforderlich
    CLEAR et_parameter_def.
    CLEAR et_parameter_val.
  ENDMETHOD.

  METHOD if_apj_rt_exec_object~execute.
    TRY.
        DATA(lv_count) = import_rates( iv_query = `lastNObservations=1` ).

        DATA(lv_severity) = COND if_bali_constants=>ty_severity(
          WHEN lv_count > 0
          THEN if_bali_constants=>c_severity_status
          ELSE if_bali_constants=>c_severity_warning ).

        DATA(lv_summary) = |Kursimport abgeschlossen: { lv_count } Kurse für ZCS01_EXCHRATE verarbeitet.|.
        write_appl_job_log(
          iv_text     = lv_summary
          iv_severity = lv_severity ).

        COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(lx_log_err).
        ROLLBACK WORK.
        RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_log_err ).

      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        TRY.
            write_appl_job_log(
              iv_text     = |Kursimport fehlgeschlagen: { lx_error->get_text( ) }|
              iv_severity = if_bali_constants=>c_severity_error ).
            COMMIT WORK.
          CATCH cx_bali_runtime.
            " Log-Fehler im Fehlerfall ignorieren, ursprüngliche Ausnahme weiterreichen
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
        external_id = 'Kursimport' ) ).

    lo_log->add_item(
      item = cl_bali_free_text_setter=>create(
        severity = iv_severity
        text     = CONV #( iv_text ) ) ).

    cl_bali_log_db=>get_instance( )->save_log(
      log                        = lo_log
      assign_to_current_appl_job = abap_true ).
  ENDMETHOD.

  METHOD import_rates.
    DATA(lv_url) = gc_base_url && iv_query.

    DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = lv_url ).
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
      RAISE EXCEPTION TYPE cx_abap_random.
    ENDIF.

    DATA(lt_rates) = parse_csv_to_rates(
      iv_csv = lv_csv
      io_out = io_out ).

    IF lt_rates IS NOT INITIAL.
      MODIFY zcs01_exchrate FROM TABLE @lt_rates.
      rv_inserted = lines( lt_rates ).
    ENDIF.
  ENDMETHOD.

  METHOD parse_csv_to_rates.
    TYPES: BEGIN OF ty_col_curr,
             col_idx TYPE i,
             curr    TYPE waers,
           END OF ty_col_curr.
    DATA lt_cols_curr TYPE STANDARD TABLE OF ty_col_curr WITH EMPTY KEY.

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

    LOOP AT lt_lines INTO DATA(lv_meta_line).
      SPLIT lv_meta_line AT ';' INTO TABLE DATA(lt_meta_cols).
      IF lines( lt_meta_cols ) = 0.
        CONTINUE.
      ENDIF.

      DATA(lv_row_label) = lt_meta_cols[ 1 ].
      REPLACE ALL OCCURRENCES OF '"' IN lv_row_label WITH ''.
      CONDENSE lv_row_label.

      IF lv_row_label = 'Einheit' OR lv_row_label = 'Unit'.
        LOOP AT lt_meta_cols INTO DATA(lv_unit_raw) FROM 2.
          DATA(lv_col_i) = sy-tabix.
          DATA(lv_unit) = lv_unit_raw.
          REPLACE ALL OCCURRENCES OF '"' IN lv_unit WITH ''.
          CONDENSE lv_unit NO-GAPS.
          TRANSLATE lv_unit TO UPPER CASE.

          DATA(lv_waers) = CONV waers( lv_unit ).
          IF lv_waers IS NOT INITIAL AND lv_waers <> 'EUR'.
            READ TABLE lt_valid_curr TRANSPORTING NO FIELDS WITH KEY currency = lv_waers BINARY SEARCH.
            IF sy-subrc = 0.
              APPEND VALUE ty_col_curr(
                col_idx = lv_col_i
                curr    = lv_waers
              ) TO lt_cols_curr.
            ENDIF.
          ENDIF.
        ENDLOOP.
        EXIT.
      ENDIF.
    ENDLOOP.

    IF lt_cols_curr IS INITIAL.
      IF io_out IS BOUND.
        io_out->write( |Zeile 'Einheit' nicht gefunden. Erste Zeile: { lt_lines[ 1 ] }| ).
      ENDIF.
      RETURN.
    ENDIF.

    LOOP AT lt_lines INTO DATA(lv_line).
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.

      SPLIT lv_line AT ';' INTO TABLE DATA(lt_cells).
      IF lines( lt_cells ) < 2.
        CONTINUE.
      ENDIF.

      DATA(lv_first_cell) = lt_cells[ 1 ].
      REPLACE ALL OCCURRENCES OF '"' IN lv_first_cell WITH ''.
      CONDENSE lv_first_cell NO-GAPS.

      FIND PCRE `^(\d{4})-(\d{2})-(\d{2})$` IN lv_first_cell
        SUBMATCHES DATA(lv_y) DATA(lv_m) DATA(lv_d).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      DATA(lv_valid_from) = CONV d( |{ lv_y }{ lv_m }{ lv_d }| ).

      LOOP AT lt_cols_curr INTO DATA(ls_map).
        IF ls_map-col_idx > lines( lt_cells ).
          CONTINUE.
        ENDIF.

        DATA(lv_val_raw) = lt_cells[ ls_map-col_idx ].
        REPLACE ALL OCCURRENCES OF '"' IN lv_val_raw WITH ''.
        CONDENSE lv_val_raw NO-GAPS.

        IF lv_val_raw IS INITIAL OR lv_val_raw = '.' OR lv_val_raw = 'NaN'.
          CONTINUE.
        ENDIF.

        REPLACE ALL OCCURRENCES OF ',' IN lv_val_raw WITH '.'.

        TRY.
            DATA(lv_rate) = CONV zcs01_exchrate-exchange_rate( lv_val_raw ).

            APPEND VALUE zcs01_exchrate(
              client          = sy-mandt
              source_currency = 'EUR'
              target_currency = ls_map-curr
              valid_from      = lv_valid_from
              exchange_rate   = lv_rate
            ) TO rt_rates.
          CATCH cx_sy_conversion_no_number cx_sy_conversion_overflow cx_sy_conversion_data_loss.
            CONTINUE.
        ENDTRY.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
