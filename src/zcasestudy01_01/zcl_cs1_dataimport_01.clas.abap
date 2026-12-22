CLASS zcl_cs1_dataimport_01 DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_result,
             new_count       TYPE i,
             updated_count   TYPE i,
             unchanged_count TYPE i,
             error_count     TYPE i,
             warning_count   TYPE i,
           END OF ty_result,
           tt_cust TYPE STANDARD TABLE OF zcs01_customers WITH EMPTY KEY,
           tt_log TYPE STANDARD TABLE OF zcs01_log_01 WITH EMPTY KEY,
           BEGIN OF ty_display,
             customerid TYPE zcustomeridt1,
             company    TYPE zcompanyt1,
             street     TYPE zstreett1,
             postcode   TYPE zpostcodet1,
             city       TYPE zcityt1,
             country    TYPE zcs01_customers-country,
             language   TYPE zcs01_customers-language,
             phone      TYPE zcs01_customers-phone,
             fax        TYPE zcs01_customers-fax,
             email      TYPE zcs01_customers-email,
             memo       TYPE zcs01_customers-memo,
           END OF ty_display,
           tt_display TYPE STANDARD TABLE OF ty_display WITH EMPTY KEY.
    DATA mt_preview TYPE tt_cust READ-ONLY.
    DATA mt_log TYPE tt_log READ-ONLY.
    CLASS-METHODS get_next_customer_id
      IMPORTING iv_count TYPE cl_numberrange_runtime=>nr_quantity DEFAULT 1
      RETURNING VALUE(rv_custid) TYPE zcustomeridt1
      RAISING cx_number_ranges.
    CLASS-METHODS set_nr_interval
      RETURNING VALUE(rv_subrc) TYPE i
      RAISING cx_nr_object_not_found cx_number_ranges.
    METHODS execute_import
      IMPORTING iv_test_mode TYPE abap_bool DEFAULT abap_true
      RETURNING VALUE(rs_result) TYPE ty_result
      RAISING cx_nr_object_not_found cx_number_ranges zcx_cs1_import_01
              cx_uuid_error cx_sy_open_sql_db
              cx_sy_invalid_regex cx_sy_regex_too_complex.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    TYPES tt_text TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    TYPES: BEGIN OF ty_split,
             row_no  TYPE i,
             firma   TYPE string,
             strasse TYPE string,
             plz     TYPE string,
             ort     TYPE string,
             medium  TYPE string,
             value1  TYPE string,
             value2  TYPE string,
           END OF ty_split,
           tt_split TYPE STANDARD TABLE OF ty_split WITH EMPTY KEY,
           BEGIN OF ty_group,
             company    TYPE zcompanyt1,
             street     TYPE zstreett1,
             postcode   TYPE zpostcodet1,
             city       TYPE zcityt1,
             first_name TYPE zcs01_customers-first_name,
             last_name  TYPE zcs01_customers-last_name,
             row_no     TYPE i,
             customer   TYPE zcs01_customers,
             phones     TYPE tt_text,
             emails     TYPE tt_text,
             faxes      TYPE tt_text,
             notes      TYPE tt_text,
           END OF ty_group,
           tt_group TYPE SORTED TABLE OF ty_group WITH UNIQUE KEY
             company street postcode city first_name last_name.
    CONSTANTS gc_nr_object TYPE cl_numberrange_runtime=>nr_object VALUE 'ZCS1_CUSNR'.
    CONSTANTS gc_nr_range TYPE c LENGTH 2 VALUE '01'.
    DATA mo_service TYPE REF TO zcl_cs1_service_01.
    DATA mv_run_id TYPE zcs01_log_01-run_id.
    METHODS read_and_split RETURNING VALUE(rt_split) TYPE tt_split
      RAISING cx_uuid_error.
    METHODS validate_row IMPORTING is_row TYPE ty_split RAISING zcx_cs1_import_01.
    METHODS build_customers
      IMPORTING it_split TYPE tt_split
      RETURNING VALUE(rt_group) TYPE tt_group
      RAISING cx_sy_invalid_regex cx_sy_regex_too_complex cx_uuid_error.
    METHODS add_unique IMPORTING iv_value TYPE string CHANGING ct_values TYPE tt_text.
    METHODS merge_memo
      IMPORTING it_notes TYPE tt_text iv_company TYPE string iv_row TYPE i
      CHANGING cs_customer TYPE zcs01_customers
      RAISING cx_uuid_error.
    METHODS add_log
      IMPORTING iv_severity TYPE zcs01_log_01-severity iv_field TYPE string iv_message TYPE string
                iv_row TYPE i DEFAULT 0 iv_company TYPE string OPTIONAL
                iv_customerid TYPE zcustomeridt1 OPTIONAL
                iv_value TYPE string OPTIONAL
      RAISING cx_uuid_error.
ENDCLASS.
**********************************************************************
CLASS zcl_cs1_dataimport_01 IMPLEMENTATION.
  METHOD set_nr_interval.
    " Intervall nur lesen, niemals im Import zurücksetzen
    cl_numberrange_intervals=>read(
      EXPORTING nr_range_nr1 = gc_nr_range object = gc_nr_object
      IMPORTING interval = DATA(lt_intervals) ).
    rv_subrc = COND #( WHEN lt_intervals IS NOT INITIAL THEN 0 ELSE 4 ).
  ENDMETHOD.
**********************************************************************
  METHOD get_next_customer_id.
    cl_numberrange_runtime=>number_get(
      EXPORTING nr_range_nr = gc_nr_range object = gc_nr_object
                quantity = CONV #( iv_count )
      IMPORTING number = DATA(lv_number) returncode = DATA(lv_rc)
                returned_quantity = DATA(lv_ret_qty) ).
    IF lv_rc IS NOT INITIAL OR lv_ret_qty <> iv_count.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.
    rv_custid = |{ lv_number ALPHA = IN }|.
  ENDMETHOD.
**********************************************************************
  METHOD add_log.
    APPEND VALUE #( client = sy-mandt
      log_id = cl_system_uuid=>create_uuid_x16_static( )
      run_id = mv_run_id row_number = iv_row
      customerid = iv_customerid company = iv_company
      severity = iv_severity field_name = iv_field
      field_value = iv_value message_text = iv_message
      created_by = cl_abap_context_info=>get_user_technical_name( )
      created_at = utclong_current( ) ) TO mt_log.
  ENDMETHOD.
**********************************************************************
  METHOD read_and_split.
    " Schlüsselreihenfolge als reproduzierbare Importreihenfolge verwenden.
    " Prüfen, ob der Quellschlüssel tatsächlich die Dateireihenfolge abbildet.
    SELECT * FROM ztl_00_casestudy ORDER BY PRIMARY KEY INTO TABLE @DATA(lt_import).
    LOOP AT lt_import INTO DATA(ls_import).
      DATA(lv_row) = sy-tabix.
      DATA(lv_csv) = CONV string( ls_import-import ).
      SPLIT lv_csv AT ';' INTO TABLE DATA(lt_parts).
      IF lines( lt_parts ) <> 7.
        add_log( iv_severity = 'E' iv_field = 'CSV' iv_row = lv_row
                 iv_message = 'CSV-Zeile hat nicht genau sieben Spalten' ).
        CONTINUE.
      ENDIF.
      LOOP AT lt_parts ASSIGNING FIELD-SYMBOL(<part>).
        " Daten zunächst als String halten, damit keine Überlänge verloren geht.
        <part> = condense( replace( val = <part> sub = `"` with = `` occ = 0 ) ).
      ENDLOOP.
      DATA(ls_row) = VALUE ty_split( row_no = lv_row
        firma = lt_parts[ 1 ] strasse = lt_parts[ 2 ] plz = lt_parts[ 3 ]
        ort = lt_parts[ 4 ] medium = lt_parts[ 5 ]
        value1 = lt_parts[ 6 ] value2 = lt_parts[ 7 ] ).
      TRY.
          validate_row( ls_row ).
          APPEND ls_row TO rt_split.
        CATCH zcx_cs1_import_01 INTO DATA(lx_import).
          add_log( iv_severity = 'E' iv_field = lx_import->mv_field
                   iv_message = lx_import->mv_message iv_row = lv_row
                   iv_company = ls_row-firma iv_value = lx_import->mv_value ).
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.
**********************************************************************
  METHOD validate_row.
    " Die CSV enthält keine separaten Vor-/Nachnamen. Firma bleibt erforderlich.
    IF is_row-firma IS INITIAL OR strlen( is_row-firma ) > 60.
      RAISE EXCEPTION NEW zcx_cs1_import_01( iv_field = 'COMPANY'
        iv_value = is_row-firma
        iv_message = |Firma fehlt oder ist länger als 60 Zeichen: { is_row-firma }| ).
    ENDIF.
    IF strlen( is_row-strasse ) > 50.
      RAISE EXCEPTION NEW zcx_cs1_import_01( iv_field = 'STREET'
        iv_value = is_row-strasse
        iv_message = |Straße länger als 50 Zeichen: { is_row-strasse }| ).
    ENDIF.
    IF strlen( is_row-plz ) > 8.
      RAISE EXCEPTION NEW zcx_cs1_import_01( iv_field = 'POSTCODE'
        iv_value = is_row-plz
        iv_message = |PLZ länger als 8 Zeichen: { is_row-plz }| ).
    ENDIF.
    IF is_row-ort IS INITIAL OR strlen( is_row-ort ) > 30.
      RAISE EXCEPTION NEW zcx_cs1_import_01( iv_field = 'CITY'
        iv_value = is_row-ort
        iv_message = |Ort fehlt oder ist länger als 30 Zeichen: { is_row-ort }| ).
    ENDIF.
  ENDMETHOD.
**********************************************************************
  METHOD add_unique.
    IF iv_value IS NOT INITIAL AND NOT line_exists( ct_values[ table_line = iv_value ] ).
      APPEND iv_value TO ct_values.
    ENDIF.
  ENDMETHOD.
**********************************************************************
  METHOD build_customers.
    LOOP AT it_split INTO DATA(ls_row).
      " Namen bleiben leer, weil die CSV keine Namensspalten enthält.
      DATA(ls_customer) = VALUE zcs01_customers( client = sy-mandt
        company = ls_row-firma street = ls_row-strasse
        postcode = ls_row-plz city = ls_row-ort ).
      READ TABLE rt_group ASSIGNING FIELD-SYMBOL(<group>) WITH TABLE KEY
        company = ls_customer-company street = ls_customer-street
        postcode = ls_customer-postcode city = ls_customer-city
        first_name = ls_customer-first_name last_name = ls_customer-last_name.
      IF sy-subrc <> 0.
        INSERT VALUE #( company = ls_customer-company street = ls_customer-street
          postcode = ls_customer-postcode city = ls_customer-city
          first_name = ls_customer-first_name last_name = ls_customer-last_name
          row_no = ls_row-row_no customer = ls_customer ) INTO TABLE rt_group ASSIGNING <group>.
      ENDIF.
      DATA(lv_medium) = to_upper( ls_row-medium ).
      DATA(lv_comm) = COND string(
        WHEN ls_row-value1 IS NOT INITIAL AND ls_row-value2 IS NOT INITIAL
        THEN |{ ls_row-value1 }/{ ls_row-value2 }|
        ELSE |{ ls_row-value1 }{ ls_row-value2 }| ).
      CASE lv_medium.
        WHEN 'EMAIL'.
          IF ls_row-value1 IS INITIAL.
            CONTINUE.
          ELSEIF strlen( ls_row-value1 ) > 60 OR mo_service->check_email( ls_row-value1 ) = abap_false.
            add_unique( EXPORTING iv_value = |Ungültige/zu lange E-Mail: { ls_row-value1 }|
                        CHANGING ct_values = <group>-notes ).
            add_log( iv_severity = 'E' iv_field = 'EMAIL' iv_row = ls_row-row_no
                     iv_company = ls_row-firma iv_value = ls_row-value1 iv_message = |E-Mail nicht übernommen: { ls_row-value1 }| ).
          ELSE.
            add_unique( EXPORTING iv_value = ls_row-value1 CHANGING ct_values = <group>-emails ).
          ENDIF.
        WHEN 'TELEFAX' OR ``.
          IF lv_comm IS INITIAL.
            CONTINUE.
          ELSEIF strlen( lv_comm ) > 15.
            add_unique( EXPORTING iv_value = |Zu lange Nummer ({ lv_medium }): { lv_comm }|
                        CHANGING ct_values = <group>-notes ).
            add_log( iv_severity = 'E' iv_field = COND #( WHEN lv_medium = 'TELEFAX' THEN 'FAX' ELSE 'PHONE' )
                     iv_row = ls_row-row_no iv_company = ls_row-firma iv_value = lv_comm
                     iv_message = |Nummer länger als 15 Zeichen: { lv_comm }| ).
          ELSEIF lv_medium = 'TELEFAX'.
            add_unique( EXPORTING iv_value = lv_comm CHANGING ct_values = <group>-faxes ).
          ELSE.
            add_unique( EXPORTING iv_value = lv_comm CHANGING ct_values = <group>-phones ).
          ENDIF.
        WHEN OTHERS.
          " Unbekannte Medien wie Q oder D1Fu nicht als Telefon interpretieren.
          add_unique( EXPORTING iv_value = |Medium { lv_medium }: { lv_comm }|
                      CHANGING ct_values = <group>-notes ).
          add_log( iv_severity = 'W' iv_field = 'MEDIUM' iv_row = ls_row-row_no
                   iv_company = ls_row-firma iv_value = lv_comm iv_message = |Unbekanntes Medium: { lv_medium } { lv_comm }| ).
      ENDCASE.
    ENDLOOP.
    LOOP AT rt_group ASSIGNING <group>.
      " Trainerhinweis: zweite unterschiedliche gültige Nummer/E-Mail bevorzugen.
      DATA(lv_phone_index) = COND i( WHEN lines( <group>-phones ) >= 2 THEN 2 ELSE 1 ).
      DATA(lv_email_index) = COND i( WHEN lines( <group>-emails ) >= 2 THEN 2 ELSE 1 ).
      <group>-customer-phone = VALUE #( <group>-phones[ lv_phone_index ] OPTIONAL ).
      <group>-customer-email = VALUE #( <group>-emails[ lv_email_index ] OPTIONAL ).
      <group>-customer-fax = VALUE #( <group>-faxes[ 1 ] OPTIONAL ).
       " Hauptnummer nicht erneut im MEMO speichern

      LOOP AT <group>-phones INTO DATA(lv_value).

        IF lv_value <> <group>-customer-phone.

          add_unique(
            EXPORTING
              iv_value = |Weitere Tel: { lv_value }|
            CHANGING
              ct_values = <group>-notes ).

        ENDIF.

      ENDLOOP.
      " Haupt-E-Mail nicht erneut im MEMO speichern
      LOOP AT <group>-emails INTO lv_value.
        IF lv_value <> <group>-customer-email.
          add_unique(
            EXPORTING
              iv_value = |Weitere E-Mail: { lv_value }|
            CHANGING
              ct_values = <group>-notes ).
        ENDIF.
      ENDLOOP.
      " Hauptfaxnummer nicht erneut im MEMO speichern
      LOOP AT <group>-faxes INTO lv_value.
        IF lv_value <> <group>-customer-fax.
          add_unique(
            EXPORTING
              iv_value = |Weitere Fax: { lv_value }|
            CHANGING
              ct_values = <group>-notes ).
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
**********************************************************************
  METHOD merge_memo.

    " Bestehende Memo-Einträge übernehmen
    DATA(lv_old_memo) = CONV string( cs_customer-memo ).
    SPLIT lv_old_memo AT '; ' INTO TABLE DATA(lt_old_notes).
    DATA lt_clean_notes TYPE tt_text.
    DATA lv_memo TYPE string.

    " Alte und neue Memo-Einträge zusammenführen
    APPEND LINES OF it_notes TO lt_old_notes.
    LOOP AT lt_old_notes INTO DATA(lv_note).
      IF lv_note IS INITIAL.
        CONTINUE.
      ENDIF.

      " Hauptkontaktdaten aus dem MEMO ausschließen
      IF lv_note = |Weitere Tel: { cs_customer-phone }|
        OR lv_note = |Weitere E-Mail: { cs_customer-email }|
        OR lv_note = |Weitere Fax: { cs_customer-fax }|.
        CONTINUE.
      ENDIF.

      " Doppelte Memo-Einträge vermeiden
      IF line_exists(
        lt_clean_notes[ table_line = lv_note ] ).
        CONTINUE.
      ENDIF.
      DATA(lv_candidate) = COND string(
        WHEN lv_memo IS INITIAL
        THEN lv_note
        ELSE |{ lv_memo }; { lv_note }| ).

      " Maximale Feldlänge beachten
      IF strlen( lv_candidate ) > 255.
        add_log(
          iv_severity   = 'E'
          iv_field      = 'MEMO'
          iv_row        = iv_row
          iv_company    = iv_company
          iv_customerid = cs_customer-customerid
          iv_message    = |Memo voll: { lv_note }| ).
        CONTINUE.
      ENDIF.
      lv_memo = lv_candidate.
      APPEND lv_note TO lt_clean_notes.
    ENDLOOP.
    cs_customer-memo = lv_memo.
  ENDMETHOD.
**********************************************************************
  METHOD execute_import.
    " Sicherheitsgrenze: Dieses Testpaket erlaubt derzeit nur Vorschau.
    IF iv_test_mode <> abap_true.
      RAISE EXCEPTION NEW zcx_cs1_import_01(
        iv_field = 'TEST_MODE' iv_message = 'Nur Testmodus erlaubt' ).
    ENDIF.
    CLEAR: mt_preview, mt_log.
    mv_run_id = cl_system_uuid=>create_uuid_x16_static( ).
    mo_service = zcl_cs1_service_01=>factory( ).
    " Fehlerhafte Regex-Konfiguration vor jeder Datenänderung erkennen.
    TRY.
        DATA(lv_regex_test) = mo_service->check_email( 'test@example.de' ) ##NEEDED.
      CATCH cx_sy_invalid_regex cx_sy_regex_too_complex INTO DATA(lx_regex).
        add_log( iv_severity = 'E' iv_field = 'EMAIL_REGEX'
                 iv_message = lx_regex->get_text( ) ).
        rs_result-error_count = 1.
        RETURN.
    ENDTRY.
    DATA(lv_country_text) = mo_service->get_value( 'DEFAULT_COUNTRY' ).
    DATA(lv_language_text) = mo_service->get_value( 'DEFAULT_LANGUAGE' ).
    " Vor der Konvertierung prüfen, damit Konfiguration nicht abgeschnitten wird.
    IF strlen( lv_country_text ) > 3 OR strlen( lv_language_text ) <> 1
       OR lv_country_text IS INITIAL.
      add_log( iv_severity = 'E' iv_field = 'DEFAULT'
               iv_message = 'Standardland oder Standardsprache hat ungültige Länge' ).
      rs_result-error_count = 1.
      RETURN.
    ENDIF.
    DATA(lt_split) = read_and_split( ).
    DATA(lt_groups) = build_customers( lt_split ).
    SELECT * FROM zcs01_customers INTO TABLE @DATA(lt_existing).
    LOOP AT lt_groups INTO DATA(ls_group).
      DATA(ls_new) = ls_group-customer.
      DATA(lv_matches) = 0.
      CLEAR: ls_new-customerid.
      DATA ls_db TYPE zcs01_customers.
      CLEAR ls_db.
      LOOP AT lt_existing INTO DATA(ls_existing) WHERE
        company = ls_new-company AND street = ls_new-street
        AND postcode = ls_new-postcode AND city = ls_new-city
        AND first_name = ls_new-first_name AND last_name = ls_new-last_name.
        lv_matches += 1.
        ls_db = ls_existing.
        IF lv_matches > 1.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_matches > 1.
        add_log( iv_severity = 'E' iv_field = 'CUSTOMERID' iv_row = ls_group-row_no
                 iv_company = CONV #( ls_new-company ) iv_message = 'Mehrere Bestandskunden passen; keine Änderung' ).
        CONTINUE.
      ENDIF.
      IF lv_matches = 1.
        " Originaldatensatz als Grundlage: Aufträge, Umsatz und sonstige Felder bleiben erhalten.
        DATA(ls_result_customer) = ls_db.
        IF ls_new-phone IS NOT INITIAL.
          ls_result_customer-phone = ls_new-phone.
        ENDIF.
        IF ls_new-fax IS NOT INITIAL.
          ls_result_customer-fax = ls_new-fax.
        ENDIF.
        IF ls_new-email IS NOT INITIAL.
          ls_result_customer-email = ls_new-email.
        ENDIF.
        merge_memo( EXPORTING it_notes = ls_group-notes iv_company = CONV #( ls_new-company )
                              iv_row = ls_group-row_no CHANGING cs_customer = ls_result_customer ).
        IF ls_result_customer-phone <> ls_db-phone OR ls_result_customer-fax <> ls_db-fax
           OR ls_result_customer-email <> ls_db-email OR ls_result_customer-memo <> ls_db-memo.
          ls_result_customer-last_date = cl_abap_context_info=>get_system_date( ).
          rs_result-updated_count += 1.
        ELSE.
          rs_result-unchanged_count += 1.
        ENDIF.
        APPEND ls_result_customer TO mt_preview.
      ELSE.
        " Defaultwerte nur bei Neuanlage; Bestandswerte nicht überschreiben.
        ls_new-country = lv_country_text.
        ls_new-language = lv_language_text.
        ls_new-last_date = cl_abap_context_info=>get_system_date( ).
        " Im Testmodus bleibt die neue Kundennummer leer.
        merge_memo( EXPORTING it_notes = ls_group-notes iv_company = CONV #( ls_new-company )
                              iv_row = ls_group-row_no CHANGING cs_customer = ls_new ).
        rs_result-new_count += 1.
        APPEND ls_new TO mt_preview.
      ENDIF.
    ENDLOOP.
    LOOP AT mt_log INTO DATA(ls_log).
      CASE ls_log-severity.
        WHEN 'E'. rs_result-error_count += 1.
        WHEN 'W'. rs_result-warning_count += 1.
      ENDCASE.
    ENDLOOP.
    add_log( iv_severity = 'S' iv_field = 'IMPORT'
             iv_message = |Testmodus={ iv_test_mode }; Neu={ rs_result-new_count }; Geändert={ rs_result-updated_count }; Unverändert={ rs_result-unchanged_count }; Fehler={ rs_result-error_count }; Warnungen={ rs_result-warning_count }| ).
    " Keine Datenbankänderung im Testmodus, auch nicht im Protokoll.
    " Kein COMMIT hier: Transaktionssteuerung bleibt beim aufrufenden Programm.
  ENDMETHOD.
**********************************************************************
  METHOD if_oo_adt_classrun~main.
    out->write( 'ZCL_CS1_DATAIMPORT_01 - TESTMODUS, keine DB-Änderung' ).
    TRY.
        DATA(ls_result) = execute_import( iv_test_mode = abap_true ).
        out->write( ls_result ).
        " Nur benötigte Felder anzeigen (kein Webpasswort, keine sonstigen Stammdaten).
        DATA(lt_display) = CORRESPONDING tt_display( mt_preview ).
        out->write( lt_display ).
        out->write( mt_log ).
      CATCH zcx_cs1_import_01 INTO DATA(lx_import).
        out->write( lx_import->mv_message ).
      CATCH cx_root INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

