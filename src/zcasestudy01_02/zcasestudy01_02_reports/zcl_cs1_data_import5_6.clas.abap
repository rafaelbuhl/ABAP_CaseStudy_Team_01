CLASS zcl_cs1_data_import5_6 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " Struktur für eine einzelne CSV-Zeile nach dem Splitten an ';'
    TYPES: BEGIN OF ty_split,
             source_uuid TYPE sysuuid_x16,
             firma       TYPE string,
             strasse     TYPE string,
             plz         TYPE string,
             ort         TYPE string,
             medium      TYPE string,
             value1      TYPE string,
             value2      TYPE string,
           END OF ty_split,
           " Standardtabelle für alle gesplitteten CSV-Zeilen
           tt_split TYPE STANDARD TABLE OF ty_split WITH EMPTY KEY,
           " Tabelle für Kundenstammsätze aus der Zieltabelle ZCS01_CUSTOMERS
           tt_cust  TYPE STANDARD TABLE OF zcs01_customers WITH EMPTY KEY.

    " Zählerstruktur für die Auswertung eines Importlaufs
    TYPES: BEGIN OF ty_result,
             new_count     TYPE i,
             updated_count TYPE i,
             error_count   TYPE i,
             badi_message  TYPE string,
           END OF ty_result.


    TYPES: BEGIN OF ty_raw_wrong,
             row_number TYPE i,
             customerid TYPE zcustomeridt1,
             raw_import TYPE string,
             reason     TYPE string,
           END OF ty_raw_wrong,
           tt_raw_wrong TYPE STANDARD TABLE OF ty_raw_wrong WITH EMPTY KEY.

    " Zieht die nächste freie Kundennummer (standardmäßig 1 Stück) aus dem Nummernkreis
    CLASS-METHODS get_next_customer_id
      IMPORTING
        iv_count         TYPE cl_numberrange_runtime=>nr_quantity DEFAULT 1
      RETURNING
        VALUE(rv_custid) TYPE zcustomeridt1
      RAISING
        cx_number_ranges.

    " Prüft, ob das Nummernkreis-Intervall existiert, und legt es bei Bedarf an
    CLASS-METHODS set_interval
      RETURNING
        VALUE(rv_subrc) TYPE i
      RAISING
        cx_nr_object_not_found cx_number_ranges.

    " Prüft eine E-Mail-Adresse syntaktisch per regulärem Ausdruck
    CLASS-METHODS is_valid_email
      IMPORTING
        iv_email        TYPE csequence
      RETURNING
        VALUE(rv_valid) TYPE abap_bool.

    " Führt den gesamten Importablauf aus und liefert die Ergebnis-Zähler zurück
    METHODS execute_import
      RETURNING
        VALUE(rs_result) TYPE ty_result
      RAISING
        cx_number_ranges.

    " Liest den tech. Name des Nummernkreisobjekts aus der Key-Value Tabelle
    METHODS read_gv_nr_object
      RETURNING
        VALUE(ro_object) TYPE cl_numberrange_runtime=>nr_object
      RAISING
        cx_nr_object_not_found
        zcx_cs1_import.

    " Liest den Regulären Ausdruck aus der Key-Value Tabelle
    METHODS read_gv_email_regex
      RETURNING
        VALUE(rv_regex) TYPE string
      RAISING
        cx_nr_object_not_found.

    " Liest den Namen der Quelltabelle aus der Key-Value Tabelle
    METHODS read_datasource
      RETURNING
        VALUE(rv_datasource) TYPE string
      RAISING
        cx_nr_object_not_found
        zcx_cs1_import.

    " Liest die Währung aus der Key-Value Tabelle
    METHODS read_default_currency
      RETURNING
        VALUE(rv_currency) TYPE zcs01_customers-currency
      RAISING
        cx_nr_object_not_found.

    " Liest die Sprache aus der Key-Value Tabelle
    METHODS read_default_language
      RETURNING
        VALUE(rv_language) TYPE zcs01_customers-language
      RAISING
        cx_nr_object_not_found.

    " Liest das Land aus der Key-Value Tabelle
    METHODS read_default_country
      RETURNING
        VALUE(rv_country) TYPE zcs01_customers-country
      RAISING
        cx_nr_object_not_found.

    " Liest die Zielwährung aus der Key-Value Tabelle
    METHODS read_currency_target
      RETURNING
        VALUE(rv_currency) TYPE zcs01_customers-currency_target
      RAISING
        cx_nr_object_not_found.

    " Technischer Name des Nummernkreis-Objekts für Kundennummern
    CLASS-DATA gv_nr_object TYPE cl_numberrange_runtime=>nr_object.

    " Standardwerte aus der Key-Value-Tabelle ZCS01_KEY_VALUE
    CLASS-DATA gc_nr_range         TYPE c LENGTH 2 VALUE '01'.
    CLASS-DATA gv_email_regex      TYPE string.
    CLASS-DATA gv_datasource       TYPE string.
    CLASS-DATA gv_default_currency TYPE zcs01_customers-currency.
    CLASS-DATA gv_default_language TYPE zcs01_customers-language.
    CLASS-DATA gv_default_country  TYPE zcs01_customers-country.
    CLASS-DATA gv_currency_target  TYPE zcs01_customers-currency_target.

    " Ermöglicht das Ausführen der Klasse als Konsolenprogramm in Eclipse ADT
    INTERFACES if_oo_adt_classrun.

    " Einplanung als Backgroundjob
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
  PROTECTED SECTION.
    " abap_true = Nummernkreis zurücksetzen
    CONSTANTS gc_reset_number_range TYPE abap_bool VALUE abap_false.  "*** SCHALTER ****
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_raw_line,
             row_number TYPE i,
             raw_line   TYPE string,
           END OF ty_raw_line,
           tt_raw_line TYPE STANDARD TABLE OF ty_raw_line WITH EMPTY KEY.

    DATA mt_raw_lines TYPE tt_raw_line.

    " Liest die Rohdaten aus der Quelltabelle und zerlegt sie in Spalten
    METHODS read_and_split
      RETURNING
        VALUE(rt_split) TYPE tt_split.

    " Führt mehrere Zeilen desselben Kunden zusammen und weist Kommunikation zu
    METHODS build_customers
      IMPORTING
        it_split       TYPE tt_split
      RETURNING
        VALUE(rt_cust) TYPE tt_cust.

    " Service-Instanz für Konfiguration und Validierung
    CLASS-DATA go_service TYPE REF TO zcl_cs1_service.


    " Fehlerhafte Importdatensätze sammeln
    DATA mt_validation_errors TYPE STANDARD TABLE OF
      REF TO zcx_cs1_import WITH EMPTY KEY.

    " Prüfung der importierten Feldwerte
    METHODS validate_row
      IMPORTING
        is_row TYPE ty_split
      RAISING
        zcx_cs1_import.

    DATA mt_log TYPE STANDARD TABLE OF zcs01_log
  WITH EMPTY KEY.

    " Fehlerprotokoll in der Datenbank speichern
    METHODS save_log
      RAISING zcx_cs1_import.

    " Zusammenfassung des Importlaufs erstellen
    METHODS add_import_summary
      IMPORTING is_result TYPE ty_result
      RAISING   zcx_cs1_import.

ENDCLASS.



CLASS zcl_cs1_data_import5_6 IMPLEMENTATION.


  METHOD set_interval.

    " INTERVAL-RESET: gc_reset_number_range in der DEFINITION auf abap_true setzen
    IF gc_reset_number_range = abap_true.
      TRY.
          cl_numberrange_intervals=>delete(
            EXPORTING
              object   = gv_nr_object
              interval = VALUE #( ( nrrangenr  = gc_nr_range
                                    fromnumber = '000001'
                                    tonumber   = '399999'
                                    procind    = 'D' ) ) ).
          COMMIT WORK AND WAIT.
        CATCH cx_nr_object_not_found cx_number_ranges.
      ENDTRY.
    ENDIF.

    " ====================================================================================

    TRY.
        cl_numberrange_intervals=>read(
          EXPORTING
            nr_range_nr1 = gc_nr_range
            object       = gv_nr_object
          IMPORTING
            interval     = DATA(lt_intervals) ).

        IF lt_intervals IS NOT INITIAL.
          rv_subrc = 0.
          RETURN.
        ENDIF.

      CATCH cx_nr_object_not_found.
        rv_subrc = 8.
        RETURN.
      CATCH cx_number_ranges.
        " Kein Intervall gefunden -> weiter zum Anlegen
    ENDTRY.

    " Neues Intervall von '000001' bis '999999' für Intervall-Nr. '01' anlegen
    cl_numberrange_intervals=>create(
      EXPORTING
        interval  = VALUE #( ( nrrangenr  = gc_nr_range
                               fromnumber = '000001'
                               tonumber   = '999999'
                               procind    = 'I' ) )
        object    = gv_nr_object
      IMPORTING
        error     = DATA(lv_error)
        error_inf = DATA(ls_error_inf)
        error_iv  = DATA(lt_error_iv) ).

    IF lv_error IS INITIAL.
      COMMIT WORK AND WAIT.
      rv_subrc = 0.
    ELSE.
      rv_subrc = 4.
    ENDIF.
  ENDMETHOD.



  METHOD get_next_customer_id.

    " Nummern aus dem Laufzeit-Nummernkreis anfordern
    cl_numberrange_runtime=>number_get(
      EXPORTING
        nr_range_nr       = gc_nr_range
        object            = gv_nr_object
        quantity          = iv_count "CONV #( iv_count )
      IMPORTING
        number            = DATA(lv_number)
        returncode        = DATA(lv_rc)
        returned_quantity = DATA(lv_ret_qty) ).

    " Bei Fehler-Returncode oder zu wenig gelieferten Nummern Ausnahme auslösen
    IF lv_rc IS NOT INITIAL OR lv_ret_qty <> iv_count.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.

    " Nummer auf 6-stellige Kundennummer mit führenden Nullen formatieren
    rv_custid = |{ lv_number ALPHA = IN }|.
  ENDMETHOD.

  METHOD is_valid_email.

    " Service-Instanz bei Bedarf initialisieren
    IF go_service IS NOT BOUND.
      go_service = zcl_cs1_service=>factory( ).
    ENDIF.

    " E-Mail-Prüfung an die Service-Klasse delegieren
    TRY.
        rv_valid = go_service->check_email( iv_email ).

      CATCH cx_sy_invalid_regex
            cx_sy_regex_too_complex.
        rv_valid = abap_false.
    ENDTRY.

  ENDMETHOD.


  METHOD read_and_split.

    TYPES: BEGIN OF ty_source,
             uuid   TYPE sysuuid_x16,
             import TYPE zcs01_casestudy-import,
           END OF ty_source.

    DATA lt_import TYPE STANDARD TABLE OF ty_source
      WITH EMPTY KEY.

    CLEAR mt_raw_lines.

    TRY.
        " Quelldaten in stabiler Erstellungsreihenfolge einlesen
        SELECT uuid, import
          FROM (gv_datasource)
          ORDER BY local_created_at ASCENDING, uuid ASCENDING
          INTO TABLE @lt_import.

      CATCH cx_sy_dynamic_osql_semantics.
        RETURN.
    ENDTRY.

    " Originale Rohdaten für das BAdI speichern
    LOOP AT lt_import INTO DATA(ls_raw_import).

      APPEND VALUE #(
        row_number = sy-tabix
        raw_line   = ls_raw_import-import
      ) TO mt_raw_lines.

    ENDLOOP.

    LOOP AT lt_import INTO DATA(ls_import).

      " Zeile an jedem Semikolon in einzelne Spalten zerlegen
      SPLIT ls_import-import AT ';' INTO TABLE DATA(lt_parts).

      " Anführungszeichen entfernen und Leerzeichen straffen
      LOOP AT lt_parts ASSIGNING FIELD-SYMBOL(<part>).

        <part> = condense(
          replace(
            val = <part>
            sub = `"`
            with = ``
            occ = 0 ) ).

      ENDLOOP.

      " Aufbereitete Spalten inklusive UUID übernehmen
      APPEND VALUE ty_split(
        source_uuid = ls_import-uuid
        firma       = VALUE #( lt_parts[ 1 ] OPTIONAL )
        strasse     = VALUE #( lt_parts[ 2 ] OPTIONAL )
        plz         = VALUE #( lt_parts[ 3 ] OPTIONAL )
        ort         = VALUE #( lt_parts[ 4 ] OPTIONAL )
        medium      = VALUE #( lt_parts[ 5 ] OPTIONAL )
        value1      = VALUE #( lt_parts[ 6 ] OPTIONAL )
        value2      = VALUE #( lt_parts[ 7 ] OPTIONAL )
      ) TO rt_split.

    ENDLOOP.
  ENDMETHOD.

**********************************************************************

  METHOD validate_row.

    " Firmenname auf Pflichtfeld prüfen (leere Firma bleibt ein echter Abbruchgrund)
    IF is_row-firma IS INITIAL.
      RAISE EXCEPTION NEW zcx_cs1_import( iv_field   = 'COMPANY'
                                          iv_value   = is_row-firma
                                          iv_message = CONV string(
                                                       'Firma fehlt oder ist länger als 60 Zeichen!'(001) ) ).
    ENDIF.
  ENDMETHOD.

**********************************************************************


  METHOD build_customers.
    CLEAR mt_validation_errors.
    CLEAR mt_log.

    LOOP AT it_split INTO DATA(ls_row).

      " Zeilennummer des Importdatensatzes merken
      DATA(lv_row_number) = sy-tabix.

      " Importdatensatz vor der Verarbeitung prüfen
      TRY.
          validate_row( ls_row ).

        CATCH zcx_cs1_import INTO DATA(lx_validation).
          APPEND lx_validation TO mt_validation_errors.

          " Eindeutige Protokoll-ID erzeugen
          DATA lv_log_id TYPE sysuuid_x16.
          CLEAR lv_log_id.

          TRY.
              lv_log_id =
                cl_system_uuid=>create_uuid_x16_static( ).
            CATCH cx_uuid_error.
              CLEAR lv_log_id.
          ENDTRY.

          " Benutzer und Zeitstempel ermitteln
          DATA lv_timestamp TYPE timestampl.
          GET TIME STAMP FIELD lv_timestamp.
          DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

          " Fehler für die Protokolltabelle aufbereiten
          APPEND VALUE #(
            client                = sy-mandt
            log_id                = lv_log_id
            company               = ls_row-firma
            row_number            = lv_row_number
            field_name            = lx_validation->mv_field
            field_value           = lx_validation->mv_value
            message_text          = lx_validation->mv_message
            created_by            = lv_user
            created_at            = lv_timestamp
            local_last_changed_by = lv_user
            local_last_changed_at = lv_timestamp
            last_changed_at       = lv_timestamp
          ) TO mt_log.

          CONTINUE.
      ENDTRY.

      " === NEU: Zu langen Firmennamen protokollieren, auf 60 Zeichen abschneiden und übernehmen ===
      IF strlen( ls_row-firma ) > 60.
        DATA lv_trunc_log_id TYPE sysuuid_x16.
        CLEAR lv_trunc_log_id.
        TRY.
            lv_trunc_log_id = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
            CLEAR lv_trunc_log_id.
        ENDTRY.

        DATA lv_trunc_ts TYPE timestampl.
        GET TIME STAMP FIELD lv_trunc_ts.
        DATA(lv_trunc_user) = cl_abap_context_info=>get_user_technical_name( ).

        " Originalwert vor dem Abschneiden in ZCS01_LOG sichern
        APPEND VALUE #(
          client                = sy-mandt
          log_id                = lv_trunc_log_id
          company               = ls_row-firma(60)
          row_number            = lv_row_number
          field_name            = 'COMPANY'
          field_value           = ls_row-firma
          message_text          = 'Firma fehlt oder ist länger als 60 Zeichen!'(001)
          created_by            = lv_trunc_user
          created_at            = lv_trunc_ts
          local_last_changed_by = lv_trunc_user
          local_last_changed_at = lv_trunc_ts
          last_changed_at       = lv_trunc_ts
        ) TO mt_log.

        " Firmenname für die Übernahme in ZCS01_CUSTOMERS auf 60 Zeichen kürzen
        ls_row-firma = ls_row-firma(60).
      ENDIF.

      " Prüfen, ob für diese Kombination aus Firma, Straße, PLZ und Ort schon ein Eintrag existiert
      ASSIGN rt_cust[
        company  = ls_row-firma
        street   = ls_row-strasse
        postcode = ls_row-plz
        city     = ls_row-ort
      ] TO FIELD-SYMBOL(<ls_cust>).

      " Falls noch kein Datensatz vorhanden ist, neuen Kunden anlegen und Feldsymbol binden
      IF sy-subrc <> 0.
        DATA ls_new TYPE zcs01_customers.
        ls_new-client          = sy-mandt.
        ls_new-company         = ls_row-firma.
        ls_new-street          = ls_row-strasse.
        ls_new-postcode        = ls_row-plz.
        ls_new-city            = ls_row-ort.
        ls_new-currency        = gv_default_currency.
        ls_new-currency_target = gv_currency_target.
        ls_new-language        = gv_default_language.
        ls_new-country         = gv_default_country.
        APPEND ls_new TO rt_cust ASSIGNING <ls_cust>.
      ENDIF.

      " Medium normalisieren (Großbuchstaben, getrimmt)
      DATA(lv_medium_u) = to_upper( condense( ls_row-medium ) ).
      " Value1 (Vorwahl) und Value2 (Rufnummer) mit '/' verbinden, falls beide gefüllt sind
      DATA(lv_comm_val) = COND string(
        WHEN ls_row-value1 IS NOT INITIAL AND ls_row-value2 IS NOT INITIAL
          THEN |{ ls_row-value1 }/{ ls_row-value2 }|
        ELSE |{ ls_row-value1 }{ ls_row-value2 }| ).

      " Je nach Medium die Daten ins Hauptfeld oder bei Mehrfacheinträgen ins Memo schreiben
      CASE lv_medium_u.
        WHEN 'EMAIL'.
          " E-Mail zuerst syntaktisch prüfen
          IF is_valid_email( ls_row-value1 ) = abap_true.
            " Erste gültige E-Mail ins Feld EMAIL, weitere (unterschiedliche) ins MEMO-Feld
            IF <ls_cust>-email IS INITIAL.
              <ls_cust>-email = ls_row-value1.
            ELSEIF to_lower( <ls_cust>-email ) <> to_lower( ls_row-value1 )
               AND NOT contains( val = to_lower( <ls_cust>-memo ) sub = to_lower( ls_row-value1 ) ).
              <ls_cust>-memo = COND string(
                WHEN <ls_cust>-memo IS INITIAL THEN |{ 'Weitere E-Mail'(002) }: { ls_row-value1 }|
                ELSE |{ <ls_cust>-memo }; { 'Weitere E-Mail'(002) }: { ls_row-value1 }| ).
            ENDIF.
          ELSEIF ls_row-value1 IS NOT INITIAL.


            " Ungültige E-Mail protokollieren
            DATA lv_email_log_id TYPE sysuuid_x16.
            DATA lv_email_timestamp TYPE timestampl.

            CLEAR lv_email_log_id.

            TRY.
                lv_email_log_id =
                  cl_system_uuid=>create_uuid_x16_static( ).
              CATCH cx_uuid_error.
                CLEAR lv_email_log_id.
            ENDTRY.

            GET TIME STAMP FIELD lv_email_timestamp.

            DATA(lv_email_user) =
              cl_abap_context_info=>get_user_technical_name( ).

            APPEND VALUE #(
              client                = sy-mandt
              log_id                = lv_email_log_id
              company               = ls_row-firma
              row_number            = lv_row_number
              field_name            = 'EMAIL'
              field_value           = ls_row-value1
              message_text          = 'Ungültige E-Mail'(003)
              created_by            = lv_email_user
              created_at            = lv_email_timestamp
              local_last_changed_by = lv_email_user
              local_last_changed_at = lv_email_timestamp
              last_changed_at       = lv_email_timestamp
            ) TO mt_log.


            " Ungültige E-Mail nicht in EMAIL übernehmen, sondern einmalig im MEMO protokollieren
            IF NOT contains( val = <ls_cust>-memo sub = ls_row-value1 ).
              <ls_cust>-memo = COND string(
                WHEN <ls_cust>-memo IS INITIAL
                THEN |{ 'Ungültige E-Mail'(003) }: { ls_row-value1 }|
                ELSE |{ <ls_cust>-memo }; { 'Ungültige E-Mail'(003) }: { ls_row-value1 }| ).
            ENDIF.
          ENDIF.

        WHEN 'TELEFAX'.
          " Erste Faxnummer ins Feld FAX, weitere (unterschiedliche) ins MEMO-Feld
          IF lv_comm_val IS NOT INITIAL.
            IF <ls_cust>-fax IS INITIAL.
              <ls_cust>-fax = lv_comm_val.
            ELSEIF <ls_cust>-fax <> lv_comm_val
               AND NOT contains( val = <ls_cust>-memo sub = lv_comm_val ).
              <ls_cust>-memo = COND string(
                WHEN <ls_cust>-memo IS INITIAL
                THEN |{ 'Weitere Fax'(004) }: { lv_comm_val }|
                ELSE |{ <ls_cust>-memo }; { 'Weitere Fax'(004) }: { lv_comm_val }| ).
            ENDIF.
          ENDIF.

        WHEN ''.  "Telefon
          " Leeres Medium steht für Telefonnummern: erste in PHONE, weitere (unterschiedliche) in MEMO
          IF lv_comm_val IS NOT INITIAL.
            IF <ls_cust>-phone IS INITIAL.
              <ls_cust>-phone = lv_comm_val.
            ELSEIF <ls_cust>-phone <> lv_comm_val
               AND NOT contains( val = <ls_cust>-memo sub = lv_comm_val ).
              <ls_cust>-memo = COND string(
                WHEN <ls_cust>-memo IS INITIAL
                THEN |{ 'Weitere Tel'(005) }: { lv_comm_val }|
                ELSE |{ <ls_cust>-memo }; { 'Weitere Tel'(005) }: { lv_comm_val }| ).
            ENDIF.
          ENDIF.
        WHEN OTHERS.
          " Unbekanntes Medium (z. B. D1Fu, Q) inklusive Wert im MEMO-Feld protokollieren
          DATA(lv_invalid_entry) = COND string(
          WHEN lv_comm_val IS NOT INITIAL
          THEN |{ 'Ungültiges Medium'(006) }: { condense( ls_row-medium ) } ({ lv_comm_val })|
          ELSE |{ 'Ungültiges Medium'(006) }: { condense( ls_row-medium ) }| ).

          IF NOT contains( val = <ls_cust>-memo sub = lv_invalid_entry ).
            <ls_cust>-memo = COND string(
              WHEN <ls_cust>-memo IS INITIAL THEN lv_invalid_entry
              ELSE |{ <ls_cust>-memo }; { lv_invalid_entry }| ).
          ENDIF.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD execute_import.

    " CSV-Rohdaten einlesen, splitten und zu konsolidierten Kunden verdichten
    DATA(lt_split)     = read_and_split( ).
    DATA(lt_import_cu) = build_customers( lt_split ).

    " Anzahl der fehlerhaften Importdatensätze übernehmen
    rs_result-error_count = lines( mt_log ).

    " Bereits vorhandene Kunden aus der Zieltabelle lesen
    SELECT * FROM zcs01_customers INTO TABLE @DATA(lt_existing).

    " Sammeltabellen für neue (INSERT) und geänderte (UPDATE) Datensätze
    DATA lt_insert TYPE STANDARD TABLE OF zcs01_customers WITH EMPTY KEY.
    DATA lt_update TYPE STANDARD TABLE OF zcs01_customers WITH EMPTY KEY.

    LOOP AT lt_import_cu INTO DATA(ls_imp_cust).
      " Minimale Pflichtfelder prüfen; bei Fehlen Fehlerzähler erhöhen und überspringen
      IF ls_imp_cust-company IS INITIAL OR ls_imp_cust-city IS INITIAL.
        rs_result-error_count += 1.
        CONTINUE.
      ENDIF.

      " Prüfen, ob der Kunde bereits in der Datenbanktabelle existiert
      ASSIGN lt_existing[
        company  = ls_imp_cust-company
        street   = ls_imp_cust-street
        postcode = ls_imp_cust-postcode
        city     = ls_imp_cust-city
      ] TO FIELD-SYMBOL(<ls_db_cust>).


      IF sy-subrc = 0.
        " Bestehende Kundennummer übernehmen
        ls_imp_cust-customerid = <ls_db_cust>-customerid.

        " Importierte Kommunikationsdaten neu aufbereiten
        DATA(lv_memo_text) = CONV string( ls_imp_cust-memo ).

        " Manuelle Notizen aus dem bestehenden Memo erhalten
        DATA(lv_old_memo) = CONV string( <ls_db_cust>-memo ).

        SPLIT lv_old_memo AT ';' INTO TABLE DATA(lt_memo_parts).

        LOOP AT lt_memo_parts INTO DATA(lv_part).

          lv_part = shift_left( val = lv_part ).

          IF lv_part IS INITIAL.
            CONTINUE.
          ENDIF.

          " Alte importierte Kommunikationseinträge
          " sprachunabhängig erkennen und entfernen
          IF lv_part CP 'Weitere E-Mail:*'
            OR lv_part CP 'Additional Email:*'
            OR lv_part CP 'Ungültige E-Mail:*'
            OR lv_part CP 'Invalid Email:*'
            OR lv_part CP 'Weitere Fax:*'
            OR lv_part CP 'Additional Fax:*'
            OR lv_part CP 'Weitere Tel:*'
            OR lv_part CP 'Additional Tel:*'
            OR lv_part CP 'Ungültiges Medium:*'
            OR lv_part CP 'Invalid Medium:*'.
            CONTINUE.
          ENDIF.

          " Manuelle Notizen übernehmen
          lv_memo_text = COND string(
            WHEN lv_memo_text IS INITIAL
            THEN lv_part
            ELSE |{ lv_memo_text }; { lv_part }| ).

        ENDLOOP.

        DATA lv_new_memo TYPE zcs01_customers-memo.
        lv_new_memo = lv_memo_text.

        " Änderungen der Kommunikationsdaten prüfen
        IF ( ls_imp_cust-phone IS NOT INITIAL
             AND <ls_db_cust>-phone <> ls_imp_cust-phone )
        OR ( ls_imp_cust-fax IS NOT INITIAL
             AND <ls_db_cust>-fax <> ls_imp_cust-fax )
        OR ( ls_imp_cust-email IS NOT INITIAL
             AND <ls_db_cust>-email <> ls_imp_cust-email )
        OR ( <ls_db_cust>-memo <> lv_new_memo ).

          " Aktuelle Kommunikationsdaten übernehmen
          IF ls_imp_cust-phone IS NOT INITIAL.
            <ls_db_cust>-phone = ls_imp_cust-phone.
          ENDIF.

          IF ls_imp_cust-fax IS NOT INITIAL.
            <ls_db_cust>-fax = ls_imp_cust-fax.
          ENDIF.

          IF ls_imp_cust-email IS NOT INITIAL.
            <ls_db_cust>-email = ls_imp_cust-email.
          ENDIF.

          " Memo durch den aktuellen Stand ersetzen
          <ls_db_cust>-memo = lv_new_memo.

          " Änderungsdatum aktualisieren
          <ls_db_cust>-last_date =
            cl_abap_context_info=>get_system_date( ).

          APPEND <ls_db_cust> TO lt_update.

          rs_result-updated_count += 1.

        ENDIF.

      ELSE.
        " Neuer Kunde: eindeutige Kundennummer ziehen, Änderungsdatum setzen und vormerken
        ls_imp_cust-customerid = get_next_customer_id( ).
        ls_imp_cust-last_date  = cl_abap_context_info=>get_system_date( ).
        APPEND ls_imp_cust TO lt_insert.
        rs_result-new_count += 1.
      ENDIF.

      " Kundennummer dem Fehlerprotokoll zuordnen (für neue und bestehende Kunden)
      LOOP AT mt_log ASSIGNING FIELD-SYMBOL(<ls_log>)
        WHERE ( field_name = 'EMAIL' OR field_name = 'COMPANY' )
          AND company    = ls_imp_cust-company.

        READ TABLE lt_split
          INDEX <ls_log>-row_number
          INTO DATA(ls_log_source).

        IF sy-subrc = 0
          AND ls_log_source-strasse = ls_imp_cust-street
          AND ls_log_source-plz     = ls_imp_cust-postcode
          AND ls_log_source-ort     = ls_imp_cust-city.

          <ls_log>-customerid = ls_imp_cust-customerid.
        ENDIF.
      ENDLOOP.

    ENDLOOP.

    " === Rohdaten-Tabelle für fehlerhafte Zeilen mit Zeile, Kundennummer und unformatiertem String aufbauen ===
    DATA lt_wrong_raw TYPE tt_raw_wrong.

    LOOP AT mt_log INTO DATA(ls_err) WHERE row_number > 0.
      READ TABLE mt_raw_lines INDEX ls_err-row_number INTO DATA(ls_raw).
      IF sy-subrc = 0.
        APPEND VALUE #(
          row_number = ls_err-row_number
          customerid = ls_err-customerid
          raw_import = ls_raw-raw_line
          reason     = ls_err-message_text
        ) TO lt_wrong_raw.
      ENDIF.
    ENDLOOP.

    " Neue Kunden gesammelt in die Datenbanktabelle einfügen
    IF lt_insert IS NOT INITIAL.
      INSERT zcs01_customers FROM TABLE @lt_insert.
    ENDIF.

    " Geänderte Kunden gesammelt in der Datenbanktabelle aktualisieren
    IF lt_update IS NOT INITIAL.
      UPDATE zcs01_customers FROM TABLE @lt_update.
    ENDIF.

    " === Tabellen für das BAdI aufbereiten (neue Adressen + ungeschnittene fehlerhafte Rohdaten) ===
    DATA lt_new_addresses   TYPE zif_cs1_import_badi=>tt_new_cust.
    DATA lt_wrong_addresses TYPE zif_cs1_import_badi=>tt_raw_wrong.

    " 1. Neue Kunden/Adressen aus lt_insert übernehmen
    lt_new_addresses = lt_insert.

    " 2. Fehlerhafte/gekürzte Datensätze mit ungeschnittenen Rohdaten aus lt_split holen
    LOOP AT mt_log INTO DATA(ls_log_err) WHERE row_number > 0.
      READ TABLE lt_split INDEX ls_log_err-row_number INTO DATA(ls_raw_row).
      IF sy-subrc = 0.
        APPEND VALUE #(
          row_number = ls_log_err-row_number
          company    = ls_raw_row-firma
          street     = ls_raw_row-strasse
          postcode   = ls_raw_row-plz
          city       = ls_raw_row-ort
          medium     = ls_raw_row-medium
          value1     = ls_raw_row-value1
          value2     = ls_raw_row-value2
          reason     = ls_log_err-message_text
        ) TO lt_wrong_addresses.
      ENDIF.
    ENDLOOP.

    " === BAdI nach dem Import aufrufen ===
    DATA lv_badi_msg TYPE string.

    TRY.
        DATA lo_badi TYPE REF TO zbadi_cs1_after_import.
        GET BADI lo_badi.

        CALL BADI lo_badi->import_finished
          EXPORTING
            iv_new             = rs_result-new_count
            iv_updated         = rs_result-updated_count
            iv_error           = rs_result-error_count
            it_log             = mt_log
            it_wrong_raw       = lt_wrong_raw " <-- genauen Parameternamen aus ZIF_CS1_IMPORT_BADI verwenden
          CHANGING
            ct_new_addresses   = lt_new_addresses
            ct_wrong_addresses = lt_wrong_addresses
            cv_message         = lv_badi_msg.

        rs_result-badi_message = lv_badi_msg.
      CATCH cx_badi_not_implemented.
        " Fallback-Klasse ZCL_CS1_IMPORT_BADI_STD greift automatisch
    ENDTRY.
  ENDMETHOD.

  METHOD read_gv_nr_object.
    CONSTANTS lc_datakey TYPE zcs01_key_value-datakey VALUE 'ID-RANGE'.

    TRY.
        SELECT SINGLE value
          FROM zcs01_key_value
          WHERE datakey = @lc_datakey
            AND active  = 'X'
          INTO @DATA(lv_object).

        IF sy-subrc <> 0 OR lv_object IS INITIAL.
          RAISE EXCEPTION NEW zcx_cs1_import( iv_field   = 'DATAKEY'
                                              iv_value   = CONV string( lc_datakey )
                                              iv_message = |Konfiguration "{ lc_datakey }" fehlt, ist leer oder nicht aktiv (ACTIVE <> 'X').| ).
        ENDIF.

        ro_object = lv_object.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        RAISE EXCEPTION NEW zcx_cs1_import( previous   = lx_sql
                                            iv_field   = 'DATAKEY'
                                            iv_value   = CONV string( lc_datakey )
                                            iv_message = |SQL-Fehler bei Konfiguration "{ lc_datakey }".| ).
    ENDTRY.
  ENDMETHOD.

**********************************************************************

  METHOD save_log.

    IF mt_log IS INITIAL.
      RETURN.
    ENDIF.

    " Prüfen, ob alle Protokolleinträge eine UUID besitzen
    DATA lv_initial_id TYPE sysuuid_x16.

    IF line_exists( mt_log[ log_id = lv_initial_id ] ).

      RAISE EXCEPTION NEW zcx_cs1_import( iv_field   = 'LOG_ID'
                                          iv_value   = ''
                                          iv_message = CONV string( 'Protokoll-ID konnte nicht erzeugt werden'(007) )
                                          ).

    ENDIF.

    " Fehlerprotokoll in der Datenbank speichern
    TRY.

        INSERT zcs01_log FROM TABLE @mt_log.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).

        RAISE EXCEPTION NEW zcx_cs1_import( previous   = lx_sql
                                            iv_field   = 'ZCS01_LOG'
                                            iv_value   = ''
                                            iv_message = CONV string( 'Fehler beim Speichern des Protokolls'(008) )
                                            ).

    ENDTRY.

  ENDMETHOD.


**********************************************************************

  METHOD add_import_summary.

    DATA lv_log_id TYPE sysuuid_x16.
    DATA lv_timestamp TYPE timestampl.

    " Eindeutige Protokoll-ID erzeugen
    TRY.
        lv_log_id =
          cl_system_uuid=>create_uuid_x16_static( ).

      CATCH cx_uuid_error INTO DATA(lx_uuid).

        RAISE EXCEPTION NEW zcx_cs1_import( previous   = lx_uuid
                                            iv_field   = 'LOG_ID'
                                            iv_value   = ''
                                            iv_message = CONV string( 'Protokoll-ID konnte nicht erzeugt werden'(009) )
                                            ).

    ENDTRY.

    " Administrative Daten ermitteln
    GET TIME STAMP FIELD lv_timestamp.

    DATA(lv_user) =
      cl_abap_context_info=>get_user_technical_name( ).

    " Zusammenfassung des Importlaufs protokollieren
    APPEND VALUE #(
      client                = sy-mandt
      log_id                = lv_log_id
      field_name            = 'IMPORT_SUMMARY'
      message_text          = |{ 'Import abgeschlossen'(010) }: { is_result-new_count } { 'neu'(011) }, { is_result-updated_count } { 'aktualisiert'(012) }, { is_result-error_count } { 'Fehler'(013) }.|
      created_by            = lv_user
      created_at            = lv_timestamp
      local_last_changed_by = lv_user
      local_last_changed_at = lv_timestamp
      last_changed_at       = lv_timestamp
    ) TO mt_log.

  ENDMETHOD.

**********************************************************************


  METHOD read_gv_email_regex.

    " Service-Klasse initialisieren
    go_service = zcl_cs1_service=>factory( ).

    " Regex aus der Konfiguration oder Default-Wert lesen
    rv_regex = go_service->get_value( 'EMAIL-CHECK' ).

  ENDMETHOD.

  METHOD read_datasource.
    CONSTANTS lc_datakey TYPE zcs01_key_value-datakey VALUE 'DATASOURCE'.

    TRY.
        SELECT SINGLE value
          FROM zcs01_key_value
          WHERE datakey = @lc_datakey
            AND active  = 'X'
          INTO @DATA(lv_datasource).

        rv_datasource = to_upper( condense( lv_datasource ) ).

        IF sy-subrc <> 0 OR rv_datasource IS INITIAL.
          RAISE EXCEPTION NEW zcx_cs1_import( iv_field   = 'DATAKEY'
                                              iv_value   = CONV string( lc_datakey )
                                              iv_message = |{ 'Konfiguration'(014) } "{ lc_datakey }" { 'fehlt, ist leer oder nicht aktiv'(015) } ({ 'ACTIVE'(016) } <> 'X').| ).
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        RAISE EXCEPTION NEW zcx_cs1_import( previous   = lx_sql
                                            iv_field   = 'DATAKEY'
                                            iv_value   = CONV string( lc_datakey )
                                            iv_message = |{ 'SQL-Fehler bei Konfiguration'(017) } "{ lc_datakey }".| ).
    ENDTRY.
  ENDMETHOD.

  METHOD read_default_country.

    " Service-Instanz bei Bedarf initialisieren
    IF go_service IS NOT BOUND.
      go_service = zcl_cs1_service=>factory( ).
    ENDIF.

    " Land aus Konfiguration oder Standardwert lesen
    rv_country = go_service->get_value( 'DEFAULT-COUNTRY' ).

  ENDMETHOD.

  METHOD read_default_currency.

    " Service-Instanz bei Bedarf initialisieren
    IF go_service IS NOT BOUND.
      go_service = zcl_cs1_service=>factory( ).
    ENDIF.

    " Währung aus Konfiguration oder Standardwert lesen
    rv_currency = go_service->get_value( 'DEFAULT-CURRENCY' ).

  ENDMETHOD.

  METHOD read_default_language.
    " Service-Instanz bei Bedarf initialisieren
    IF go_service IS NOT BOUND.
      go_service = zcl_cs1_service=>factory( ).
    ENDIF.

    " Sprache aus Konfiguration oder Standardwert lesen
    rv_language = go_service->get_value( 'DEFAULT-LANGUAGE' ).
  ENDMETHOD.

  METHOD read_currency_target.
    " Service-Instanz bei Bedarf initialisieren
    IF go_service IS NOT BOUND.
      go_service = zcl_cs1_service=>factory( ).
    ENDIF.

    " Zielwährung aus Konfiguration oder Standardwert lesen
    rv_currency = go_service->get_value( 'TARGET-CURRENCY' ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main. "************** MAIN ************** MAIN ************** MAIN **************

    TRY.
        " Lese Daten aus der Key-Value Tabelle
        gv_nr_object        = read_gv_nr_object( ).
        gv_email_regex      = read_gv_email_regex( ).
        gv_datasource       = read_datasource( ).
        gv_default_currency = read_default_currency( ).
        gv_currency_target  = read_currency_target( ).
        gv_default_language = read_default_language( ).
        gv_default_country  = read_default_country( ).
      CATCH zcx_cs1_import INTO DATA(lx_imp_cfg).
        DATA(lv_cfg_detail) = COND string(
          WHEN lx_imp_cfg->mv_message IS NOT INITIAL THEN lx_imp_cfg->mv_message
          WHEN lx_imp_cfg->mv_value   IS NOT INITIAL THEN |Key-Value "{ lx_imp_cfg->mv_value }" fehlt oder ist inaktiv.|
          ELSE lx_imp_cfg->get_text( ) ).
        out->write( |{ 'Abbruch: Fehlende/inaktive Konfiguration in'(018) } ZCS01_KEY_VALUE ({ lv_cfg_detail })| ).
        RETURN.

      CATCH cx_nr_object_not_found INTO DATA(lx_config).
        out->write( |{ 'Abbruch: Fehlende/inaktive Konfiguration in'(018) } ZCS01_KEY_VALUE ({ lx_config->get_text( ) })| ).
        RETURN.
    ENDTRY.

    " Produktiver Kundenimport
    TRY.

        DATA(lv_subrc) = set_interval( ).

        IF lv_subrc <> 0.
          RAISE EXCEPTION TYPE cx_number_ranges.
        ENDIF.

        " Kunden importieren
        DATA(ls_result) = execute_import( ).

        " Import-Zusammenfassung erstellen
        add_import_summary( ls_result ).

        " Fehlerprotokoll speichern
        save_log( ).

        COMMIT WORK AND WAIT.

        out->write( |{ 'Neu'(019) }: { ls_result-new_count }, { 'Aktualisiert'(020) }: { ls_result-updated_count }, { 'Fehler'(013) }: { ls_result-error_count }| ).
        out->write( ls_result-badi_message ).

      CATCH cx_nr_object_not_found
            cx_number_ranges
            zcx_cs1_import
            cx_sy_open_sql_db INTO DATA(lx_error).

        ROLLBACK WORK.
        out->write( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD. "************************************************************************************ENDE **********

  METHOD if_apj_dt_exec_object~get_parameters. "******** Backgroundjob ********
    " Keine Job-Parameter erforderlich
    CLEAR et_parameter_def.
    CLEAR et_parameter_val.
  ENDMETHOD.



  METHOD if_apj_rt_exec_object~execute.
    TRY.
        gv_nr_object        = read_gv_nr_object( ).
        gv_email_regex      = read_gv_email_regex( ).
        gv_datasource       = read_datasource( ).
        gv_default_currency = read_default_currency( ).
        gv_currency_target  = read_currency_target( ).
        gv_default_language = read_default_language( ).
        gv_default_country  = read_default_country( ).

      CATCH zcx_cs1_import
            cx_nr_object_not_found INTO DATA(lx_config).
        ROLLBACK WORK.
        RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_config ).
    ENDTRY.

    TRY.
        DATA lo_log TYPE REF TO if_bali_log.

        " Application Log für den aktuellen Backgroundjob initialisieren
        TRY.
            lo_log = cl_bali_log=>create( ).
            lo_log->set_header(
            header = cl_bali_header_setter=>create(
            object      = 'ZCS01_APP_LOG'
            subobject   = 'IMPORT'
            external_id = 'Kundenimport'
         )
        ).
          CATCH cx_bali_runtime INTO DATA(lx_log_init).
            ROLLBACK WORK.
            RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_log_init
                                                   ).
        ENDTRY.

        " Nummernkreis-Intervall immer prüfen/anlegen
        DATA(lv_subrc) = set_interval( ).
        IF lv_subrc <> 0.
          RAISE EXCEPTION TYPE cx_number_ranges.
        ENDIF.

        " Kundenimport ausführen
        DATA(ls_result) = execute_import( ).

        " Zusammenfassung des Importlaufs erstellen und in ZCS01_LOG speichern
        add_import_summary( ls_result ).
        save_log( ).

        IF lo_log IS BOUND.
          " Zusammenfassung in den Application Job Log schreiben
          DATA(lv_summary) = |{ 'Import abgeschlossen'(010) }: { ls_result-new_count } { 'neu'(011) }, { ls_result-updated_count } { 'aktualisiert'(012) }, { ls_result-error_count } { 'Fehler'(013) }.|.
          TRY.
              lo_log->add_item(
                item = cl_bali_free_text_setter=>create(
                  severity = COND #( WHEN ls_result-error_count > 0
                                   THEN if_bali_constants=>c_severity_warning
                                   ELSE if_bali_constants=>c_severity_status )
                  text     = CONV #( lv_summary ) ) ).
            CATCH cx_bali_runtime.
          ENDTRY.

          " Einzelne Fehlerzeilen aus mt_log ergänzen (falls vorhanden)
          LOOP AT mt_log INTO DATA(ls_log) WHERE field_name <> 'IMPORT_SUMMARY'.
            DATA(lv_err_txt) = |{ 'Zeile'(021) } { ls_log-row_number } [{ ls_log-customerid }]: { ls_log-message_text }|.
            TRY.
                lo_log->add_item(
                  item = cl_bali_free_text_setter=>create(
                    severity = if_bali_constants=>c_severity_error
                    text     = CONV #( lv_err_txt ) ) ).
              CATCH cx_bali_runtime.
            ENDTRY.
          ENDLOOP.

          " BAdI-Meldung zeilenweise ins Job-Protokoll übernehmen, falls gefüllt
          IF ls_result-badi_message IS NOT INITIAL.
            SPLIT ls_result-badi_message AT cl_abap_char_utilities=>newline INTO TABLE DATA(lt_badi_lines).
            LOOP AT lt_badi_lines INTO DATA(lv_badi_line) WHERE table_line IS NOT INITIAL.
              TRY.
                  lo_log->add_item(
                    item = cl_bali_free_text_setter=>create(
                      severity = if_bali_constants=>c_severity_status
                      text     = CONV #( lv_badi_line ) ) ).
                CATCH cx_bali_runtime.
              ENDTRY.
            ENDLOOP.
          ENDIF.

          " Log speichern und an den laufenden Application Job anhängen
          TRY.
              cl_bali_log_db=>get_instance( )->save_log(
                log                        = lo_log
                assign_to_current_appl_job = abap_true ).
            CATCH cx_bali_runtime INTO DATA(lx_log_save).
              ROLLBACK WORK.
              RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_log_save
                                                     ).
          ENDTRY.
        ENDIF.

        " Datenbankänderungen bestätigen
        COMMIT WORK.

      CATCH cx_nr_object_not_found
            cx_number_ranges
            zcx_cs1_import
            cx_sy_open_sql_db INTO DATA(lx_error).

        " Nicht bestätigte Änderungen zurücknehmen
        ROLLBACK WORK.
        RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_error ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
