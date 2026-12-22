CLASS zcl_cs1_data_import4 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " Struktur für eine einzelne CSV-Zeile nach dem Splitten an ';'
    TYPES: BEGIN OF ty_split,
             firma   TYPE zcompanyt1,
             strasse TYPE zstreett1,
             plz     TYPE zpostcodet1,
             ort     TYPE zcityt1,
             medium  TYPE string,
             value1  TYPE string,
             value2  TYPE string,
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
           END OF ty_result.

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

    " Liest den tech. Name des Nummernkreisobjekts
    METHODS read_gv_nr_object
      RETURNING
        VALUE(ro_object) TYPE cl_numberrange_runtime=>nr_object
      RAISING
        cx_nr_object_not_found.

    " Liest den Regulären Ausdruck aus der Tabelle
    METHODS read_gv_email_regex
      RETURNING
        VALUE(rv_regex) TYPE string
      RAISING
        cx_nr_object_not_found.

    " Liest den techn. Namen der Quelltabelle
    METHODS read_datasource
      RETURNING
        VALUE(rv_datasource) TYPE string
      RAISING
        cx_nr_object_not_found.


    METHODS read_default_currency
      RETURNING
        VALUE(rv_currency) TYPE zcs01_customers-currency
      RAISING
        cx_nr_object_not_found.

    METHODS read_default_language
      RETURNING
        VALUE(rv_language) TYPE zcs01_customers-language
      RAISING
        cx_nr_object_not_found.

    METHODS read_default_country
      RETURNING
        VALUE(rv_country) TYPE zcs01_customers-country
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

    " Ermöglicht das Ausführen der Klasse als Konsolenprogramm in Eclipse ADT
    INTERFACES if_oo_adt_classrun.

    " Einplanung als Backgroundjob
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
  PROTECTED SECTION.
  PRIVATE SECTION.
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
ENDCLASS.



CLASS zcl_cs1_data_import4 IMPLEMENTATION.


  METHOD set_interval.

    " === TEST-RESET: Zum Zurücksetzen des Nummernkreises diesen Block einkommentieren ===
    " Schritt 1 -> ZCL_CS1_FILL_DELETE ausführen, Customer-DB leeren
    " Schritt 2 -> Delete-Block einkommentieren und Klasse ausführen
    " Schritt 3 -> Delete-Block auskommentieren und Klasse ausführen
*    TRY.
*        cl_numberrange_intervals=>delete(
*          EXPORTING
*            object   = gv_nr_object
*            interval = VALUE #( ( nrrangenr  = gc_nr_range
*                                  fromnumber = '000001'
*                                  tonumber   = '999999'
*                                  procind    = 'D' ) ) ).
*        COMMIT WORK AND WAIT.
*      CATCH cx_nr_object_not_found cx_number_ranges.
*    ENDTRY.
*    " ====================================================================================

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
    " Führende/folgende Leerzeichen entfernen und in String wandeln
    DATA(lv_mail) = condense( CONV string( iv_email ) ).

    " Leere E-Mail-Adresse ist in dieser Hilfsfunktion nicht gültig
    IF lv_mail IS INITIAL.
      rv_valid = abap_false.
      RETURN.
    ENDIF.

    IF gv_email_regex IS INITIAL.
      TRY.
          SELECT SINGLE FROM zcs01_key_value
            FIELDS value
            WHERE datakey = 'EMAIL_CHECK'
              AND active  = 'X'
            INTO @gv_email_regex.

        CATCH cx_sy_open_sql_db.
          rv_valid = abap_false.
          RETURN.
      ENDTRY.

      IF gv_email_regex IS INITIAL.
        rv_valid = abap_false.
        RETURN.
      ENDIF.
    ENDIF.

    " Abgleich der E-Mail-Adresse gegen das definierte Regex-Muster
    rv_valid = xsdbool( matches( val = lv_mail pcre = gv_email_regex ) ).
  ENDMETHOD.

  METHOD read_and_split.

    " Alle CSV-Zeilen aus dem Feld IMPORT der Quelltabelle lesen
*    SELECT import FROM zcs01_casestudy  INTO TABLE @DATA(lt_import). "ztl_00_casestudy (CSV)

    DATA lt_import TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    TRY.
        SELECT import FROM (gv_datasource) INTO TABLE @lt_import.
      CATCH cx_sy_dynamic_osql_semantics.
        RETURN.
    ENDTRY.

    LOOP AT lt_import INTO DATA(ls_import).
      " Zeile an jedem Semikolon in einzelne Spalten zerlegen
      SPLIT ls_import AT ';' INTO TABLE DATA(lt_parts).

      " In jeder Spalte doppelte Anführungszeichen entfernen und Leerzeichen straffen
      LOOP AT lt_parts ASSIGNING FIELD-SYMBOL(<part>).
        <part> = condense( replace( val = <part> sub = `"` with = `` occ = 0 ) ).
      ENDLOOP.

      " Aufbereitete Spalten in die Zielstruktur ty_split übernehmen und anhängen
      APPEND VALUE ty_split(
        firma   = VALUE #( lt_parts[ 1 ] OPTIONAL )
        strasse = VALUE #( lt_parts[ 2 ] OPTIONAL )
        plz     = VALUE #( lt_parts[ 3 ] OPTIONAL )
        ort     = VALUE #( lt_parts[ 4 ] OPTIONAL )
        medium  = VALUE #( lt_parts[ 5 ] OPTIONAL )
        value1  = VALUE #( lt_parts[ 6 ] OPTIONAL )
        value2  = VALUE #( lt_parts[ 7 ] OPTIONAL )
      ) TO rt_split.
    ENDLOOP.
  ENDMETHOD.

  METHOD build_customers.
    LOOP AT it_split INTO DATA(ls_row).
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
        ls_new-client   = sy-mandt.
        ls_new-company  = ls_row-firma.
        ls_new-street   = ls_row-strasse.
        ls_new-postcode = ls_row-plz.
        ls_new-city     = ls_row-ort.
        ls_new-currency = gv_default_currency.
        ls_new-language = gv_default_language.
        ls_new-country  = gv_default_country.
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
                WHEN <ls_cust>-memo IS INITIAL THEN |Weitere E-Mail: { ls_row-value1 }|
                ELSE |{ <ls_cust>-memo }; Weitere E-Mail: { ls_row-value1 }| ).
            ENDIF.
          ELSEIF ls_row-value1 IS NOT INITIAL.
            " Ungültige E-Mail nicht in EMAIL übernehmen, sondern einmalig im MEMO protokollieren
            IF NOT contains( val = <ls_cust>-memo sub = ls_row-value1 ).
              <ls_cust>-memo = COND string(
                WHEN <ls_cust>-memo IS INITIAL THEN |Ungültige E-Mail: { ls_row-value1 }|
                ELSE |{ <ls_cust>-memo }; Ungültige E-Mail: { ls_row-value1 }| ).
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
                WHEN <ls_cust>-memo IS INITIAL THEN |Weitere Fax: { lv_comm_val }|
                ELSE |{ <ls_cust>-memo }; Weitere Fax: { lv_comm_val }| ).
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
                WHEN <ls_cust>-memo IS INITIAL THEN |Weitere Tel: { lv_comm_val }|
                ELSE |{ <ls_cust>-memo }; Weitere Tel: { lv_comm_val }| ).
            ENDIF.
          ENDIF.
        WHEN OTHERS.
          " Unbekanntes Medium (z. B. D1Fu, Q) inklusive Wert im MEMO-Feld protokollieren
          DATA(lv_invalid_entry) = COND string(
            WHEN lv_comm_val IS NOT INITIAL
              THEN |Ungültiges Medium: { condense( ls_row-medium ) } ({ lv_comm_val })|
            ELSE |Ungültiges Medium: { condense( ls_row-medium ) }| ).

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
        " Kunde existiert bereits: prüfen, ob sich Kommunikationsdaten oder Memo geändert haben
        IF ( ls_imp_cust-phone IS NOT INITIAL AND <ls_db_cust>-phone <> ls_imp_cust-phone )
        OR ( ls_imp_cust-fax   IS NOT INITIAL AND <ls_db_cust>-fax   <> ls_imp_cust-fax )
        OR ( ls_imp_cust-email IS NOT INITIAL AND <ls_db_cust>-email <> ls_imp_cust-email )
        OR ( ls_imp_cust-memo  IS NOT INITIAL AND <ls_db_cust>-memo  <> ls_imp_cust-memo ).

          IF ls_imp_cust-phone IS NOT INITIAL.
            <ls_db_cust>-phone = ls_imp_cust-phone.
          ENDIF.
          IF ls_imp_cust-fax IS NOT INITIAL.
            <ls_db_cust>-fax = ls_imp_cust-fax.
          ENDIF.
          IF ls_imp_cust-email IS NOT INITIAL.
            <ls_db_cust>-email = ls_imp_cust-email.
          ENDIF.
          IF ls_imp_cust-memo IS NOT INITIAL.
            <ls_db_cust>-memo = ls_imp_cust-memo.
          ENDIF.

          <ls_db_cust>-last_date = cl_abap_context_info=>get_system_date( ).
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
    ENDLOOP.

    " Neue Kunden gesammelt in die Datenbanktabelle einfügen
    IF lt_insert IS NOT INITIAL.
      INSERT zcs01_customers FROM TABLE @lt_insert.
    ENDIF.

    " Geänderte Kunden gesammelt in der Datenbanktabelle aktualisieren
    IF lt_update IS NOT INITIAL.
      UPDATE zcs01_customers FROM TABLE @lt_update.
    ENDIF.
  ENDMETHOD.

  METHOD read_gv_nr_object.
    TRY.
        SELECT SINGLE
          FROM zcs01_key_value
          FIELDS value
          WHERE datakey = 'ID_RANGE'
            AND active  = 'X'
          INTO @DATA(lv_object).

        ro_object = lv_object.

        IF sy-subrc <> 0 OR ro_object IS INITIAL.
          RAISE EXCEPTION TYPE cx_nr_object_not_found.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        RAISE EXCEPTION TYPE cx_nr_object_not_found
          EXPORTING
            previous = lx_sql.
    ENDTRY.
  ENDMETHOD.

  METHOD read_gv_email_regex.
    TRY.
        SELECT SINGLE
              FROM zcs01_key_value
              FIELDS value
              WHERE datakey = 'EMAIL_CHECK'
                AND active  = 'X'
              INTO @rv_regex.

        " Falls kein aktiver Eintrag 'ID_RANGE' in der Tabelle existiert
        IF sy-subrc <> 0 OR rv_regex IS INITIAL.
          RAISE EXCEPTION TYPE cx_nr_object_not_found.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        " Technischer Datenbankfehler (z. B. Tabelle nicht aktiv / Zugriffsproblem)
        RAISE EXCEPTION TYPE cx_nr_object_not_found
          EXPORTING
            previous = lx_sql.
    ENDTRY.
  ENDMETHOD.

  METHOD read_datasource.
    TRY.
        SELECT SINGLE
               FROM zcs01_key_value
             FIELDS value
              WHERE datakey = 'DATASOURCE'
                AND active  = 'X'
               INTO @DATA(lv_datasource).

        rv_datasource = to_upper( condense( lv_datasource ) ).

        IF sy-subrc <> 0 OR rv_datasource IS INITIAL.
          RAISE EXCEPTION TYPE cx_nr_object_not_found.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        " Technischer Datenbankfehler (z. B. Tabelle nicht aktiv / Zugriffsproblem)
        RAISE EXCEPTION TYPE cx_nr_object_not_found
          EXPORTING
            previous = lx_sql.
    ENDTRY.
  ENDMETHOD.

  METHOD read_default_country.
    TRY.
        SELECT SINGLE
          FROM zcs01_key_value
          FIELDS value
          WHERE datakey = 'DEFAULT-COUNTRY'
            AND active  = 'X'
          INTO @DATA(lv_value).

        rv_country = to_upper( condense( lv_value ) ).

        IF sy-subrc <> 0 OR rv_country IS INITIAL.
          RAISE EXCEPTION TYPE cx_nr_object_not_found.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        RAISE EXCEPTION TYPE cx_nr_object_not_found
          EXPORTING
            previous = lx_sql.
    ENDTRY.
  ENDMETHOD.

  METHOD read_default_currency.
    TRY.
        SELECT SINGLE
          FROM zcs01_key_value
          FIELDS value
          WHERE datakey = 'DEFAULT-CURRENCY'
            AND active  = 'X'
          INTO @DATA(lv_value).

        rv_currency = to_upper( condense( lv_value ) ).

        IF sy-subrc <> 0 OR rv_currency IS INITIAL.
          RAISE EXCEPTION TYPE cx_nr_object_not_found.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        RAISE EXCEPTION TYPE cx_nr_object_not_found
          EXPORTING
            previous = lx_sql.
    ENDTRY.
  ENDMETHOD.

  METHOD read_default_language.
    TRY.
        SELECT SINGLE
          FROM zcs01_key_value
          FIELDS value
          WHERE datakey = 'DEFAULT-LANGUAGE'
            AND active  = 'X'
          INTO @DATA(lv_value).

        rv_language = to_upper( condense( lv_value ) ).

        IF sy-subrc <> 0 OR rv_language IS INITIAL.
          RAISE EXCEPTION TYPE cx_nr_object_not_found.
        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        RAISE EXCEPTION TYPE cx_nr_object_not_found
          EXPORTING
            previous = lx_sql.
    ENDTRY.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main. "************** MAIN ************** MAIN ************** MAIN **************

    TRY.
        " Technischer Name des Nummernkreis-Objekts für Kundennummern
        gv_nr_object   = read_gv_nr_object( ).
        " Regulärer Ausdruck (PCRE) zur Prüfung des E-Mail-Formats
        gv_email_regex = read_gv_email_regex( ).
        " Technischer Name der Quelldatenbank für Kundendaten
        gv_datasource  = read_datasource( ).
        gv_default_currency = read_default_currency( ).
        gv_default_language = read_default_language( ).
        gv_default_country  = read_default_country( ).
      CATCH cx_nr_object_not_found INTO DATA(lx_config).
        out->write( |Abbruch: Fehlende/inaktive Konfiguration in ZCS01_KEY_VALUE ({ lx_config->get_text( ) })| ).
        RETURN.
    ENDTRY.




    TRY.
        " 1. Nummernkreis-Intervall prüfen / anlegen
        DATA(lv_subrc_result) = set_interval( ).
        out->write( |Intervall-Status (subrc): { lv_subrc_result }| ).

        " 2. CSV-Rohdaten lesen und splitten
        DATA(lt_split) = read_and_split( ).
        out->write( lt_split ).

        " 3. Kunden zusammenführen und Kommunikationsdaten mappen
        DATA(lt_customers) = build_customers( lt_split ).
        out->write( lt_customers ).

        " 4. Optional: Kompletten Import inkl. DB-Abgleich und Zählern ausführen
        DATA(ls_result) = execute_import( ).
        out->write( ls_result ).

      CATCH cx_nr_object_not_found INTO DATA(lx_no_obj).
        out->write( lx_no_obj->get_text( ) ).
      CATCH cx_number_ranges INTO DATA(lx_nr).
        out->write( lx_nr->get_text( ) ).
    ENDTRY.

  ENDMETHOD. "************************************************************************************ENDE **********

  METHOD if_apj_dt_exec_object~get_parameters. "******** Backgroundjob ********
    et_parameter_def = VALUE #(
      ( selname        = 'P_INITNR'
        kind           = if_apj_dt_exec_object=>parameter
        datatype       = 'C'
        length         = 1
        param_text     = 'Nummernkreis-Intervall prüfen/anlegen'
        checkbox_ind   = abap_true
        changeable_ind = abap_true )
    ).

    et_parameter_val = VALUE #(
      ( selname = 'P_INITNR'
        kind    = if_apj_dt_exec_object=>parameter
        sign    = 'I'
        option  = 'EQ'
        low     = abap_true )
    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    DATA(lv_init_nr) = VALUE abap_bool(
      it_parameters[ selname = 'P_INITNR' ]-low DEFAULT abap_true
    ).

    TRY.
        gv_nr_object        = read_gv_nr_object( ).
        gv_email_regex      = read_gv_email_regex( ).
        gv_datasource       = read_datasource( ).
        gv_default_currency = read_default_currency( ).
        gv_default_language = read_default_language( ).
        gv_default_country  = read_default_country( ).

        IF lv_init_nr = abap_true.
          DATA(lv_subrc) = set_interval( ).
          IF lv_subrc <> 0.
            RAISE EXCEPTION TYPE cx_number_ranges.
          ENDIF.
        ENDIF.

        DATA(ls_result) = execute_import( ).

        " Begin: Jobbericht (Applikation Log) schreiben
        DATA(lo_log) = cl_bali_log=>create( ).

        lo_log->add_item(
          item = cl_bali_free_text_setter=>create(
            severity = COND #( WHEN ls_result-error_count > 0
                                 THEN if_bali_constants=>c_severity_warning
                               ELSE if_bali_constants=>c_severity_status )
            text     = |Import abgeschlossen: { ls_result-new_count } neu, { ls_result-updated_count } aktualisiert, { ls_result-error_count } Fehler.|
          )
        ).

        cl_bali_log_db=>get_instance( )->save_log(
          log                        = lo_log
          assign_to_current_appl_job = abap_true
        ).


      CATCH cx_nr_object_not_found cx_number_ranges INTO DATA(lx_error).
        RAISE EXCEPTION NEW cx_apj_rt_content( previous = lx_error ).
      CATCH cx_bali_runtime.
        "handle exception
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
