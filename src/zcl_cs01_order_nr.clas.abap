CLASS zcl_cs01_order_nr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    " Ermöglicht das Starten der Klasse direkt über F9 in der ADT-Konsole
    INTERFACES if_oo_adt_classrun.

    " Standard-Nummernkreisobjekt für Bestellungen (an dein Objekt angepasst)
    CONSTANTS gc_default_object   TYPE cl_numberrange_runtime=>nr_object VALUE 'ZCS1_ORDNR'.
    " Standard-Intervallnummer ('01')
    CONSTANTS gc_default_interval TYPE string VALUE '01'.

    " Legt das Intervall '01' (400001 bis 699999) per Code an, falls noch nicht vorhanden
    CLASS-METHODS create_interval_01
      IMPORTING
        iv_object      TYPE cl_numberrange_runtime=>nr_object DEFAULT gc_default_object
        iv_nr_range_nr TYPE string DEFAULT gc_default_interval
        iv_from_number TYPE string DEFAULT '400001'
        iv_to_number   TYPE string DEFAULT '699999'
      RAISING
        cx_nr_object_not_found
        cx_number_ranges.

    " Setzt das aktive Intervall und prüft, ob es am Nummernkreisobjekt vorhanden ist
    CLASS-METHODS set_interval
      IMPORTING
        iv_object      TYPE cl_numberrange_runtime=>nr_object DEFAULT gc_default_object
        iv_nr_range_nr TYPE string DEFAULT gc_default_interval
        iv_from_number TYPE string OPTIONAL
        iv_to_number   TYPE string OPTIONAL
      RAISING
        cx_nr_object_not_found
        cx_number_ranges.

    " Zieht verbindlich die nächste Bestellnummer (für Late Numbering beim Speichern)
    CLASS-METHODS get_number
      IMPORTING
        iv_object      TYPE cl_numberrange_runtime=>nr_object DEFAULT gc_default_object
        iv_nr_range_nr TYPE string DEFAULT gc_default_interval
        iv_quantity    TYPE cl_numberrange_runtime=>nr_quantity DEFAULT 1
      EXPORTING
        ev_order_id    TYPE string
      RAISING
        cx_nr_object_not_found
        cx_number_ranges.

    " Liest nur den aktuellen Stand aus und berechnet die voraussichtlich nächste Nummer
    CLASS-METHODS preview_next_number
      IMPORTING
        iv_object        TYPE cl_numberrange_runtime=>nr_object DEFAULT gc_default_object
        iv_nr_range_nr   TYPE string DEFAULT gc_default_interval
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
    " Merkt sich das aktuell gesetzte Intervall (Standard '01')
    CLASS-DATA gv_active_interval TYPE string VALUE '01'.
ENDCLASS.

CLASS zcl_cs01_order_nr IMPLEMENTATION.

  METHOD create_interval_01.
    " Tabelle und Zeile direkt aus dem Typ NR_INTERVAL der Klasse CL_NUMBERRANGE_INTERVALS ableiten
    DATA lt_interval TYPE cl_numberrange_intervals=>nr_interval.
    DATA ls_iv       LIKE LINE OF lt_interval.

    " Intervallnummer zweistellig und Von-/Bis-Nummer 6-stellig mit führenden Nullen füllen
    ls_iv-nrrangenr  = |{ iv_nr_range_nr ALPHA = IN WIDTH = 2 }|.
    ls_iv-fromnumber = |{ iv_from_number ALPHA = IN WIDTH = 6 }|.
    ls_iv-tonumber   = |{ iv_to_number ALPHA = IN WIDTH = 6 }|.
    APPEND ls_iv TO lt_interval.

    " Intervall im Nummernkreisobjekt anlegen
    cl_numberrange_intervals=>create(
      EXPORTING
        object   = iv_object
        interval = lt_interval
      IMPORTING
        error    = DATA(ls_error)
        error_iv = DATA(lt_error_iv)
    ).

    " Bei Fehlern (z. B. Intervall existiert schon oder Bereich ungültig) Ausnahme werfen
    IF ls_error IS NOT INITIAL OR lt_error_iv IS NOT INITIAL.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.
  ENDMETHOD.

  METHOD set_interval.
    " Intervallnummer zweistellig formatieren und als aktiv setzen
    gv_active_interval = |{ iv_nr_range_nr ALPHA = IN WIDTH = 2 }|.

    " Prüfen, ob das Intervall im Nummernkreisobjekt angelegt ist
    cl_numberrange_intervals=>read(
      EXPORTING
        nr_range_nr1 = CONV #( gv_active_interval )
        object       = iv_object
      IMPORTING
        interval     = DATA(lt_intervals)
    ).

    " Wenn kein Intervall vorhanden ist, Ausnahme werfen
    IF lt_intervals IS INITIAL.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.
  ENDMETHOD.

  METHOD get_number.
    " Ausgabefeld vorab leeren
    CLEAR ev_order_id.

    " Falls kein Intervall übergeben wurde, das über set_interval gesetzte nutzen
    DATA(lv_nr_to_use) = COND string(
      WHEN iv_nr_range_nr IS NOT INITIAL THEN iv_nr_range_nr
      ELSE gv_active_interval
    ).

    " Nächste Nummer aus dem Nummernkreis ziehen (erhöht den Zählerstand im System)
    cl_numberrange_runtime=>number_get(
      EXPORTING
        nr_range_nr = CONV #( lv_nr_to_use )
        object      = iv_object
        quantity    = iv_quantity
      IMPORTING
        number      = DATA(lv_number)
        returncode  = DATA(lv_rc)
    ).

    " Returncode prüfen: ' ' = alles ok, '1' = Warnung, alles andere = Fehler
    IF lv_rc <> ' ' AND lv_rc <> '1'.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.

    " Nummer auf 6 Stellen mit führenden Nullen formatieren (passend zu CHAR(6))
    ev_order_id = |{ lv_number ALPHA = IN WIDTH = 6 }|.
  ENDMETHOD.

  METHOD preview_next_number.
    " Alle Export-Felder vorab zurücksetzen
    CLEAR: ev_next_number, ev_current_level, ev_from_number, ev_to_number.

    " Intervalldaten aus dem System lesen (ohne den Zähler zu verändern)
    cl_numberrange_intervals=>read(
      EXPORTING
        nr_range_nr1 = CONV #( iv_nr_range_nr )
        object       = iv_object
      IMPORTING
        interval     = DATA(lt_intervals)
    ).

    " Wenn kein Intervall gefunden wurde, abbrechen
    IF lt_intervals IS INITIAL.
      RAISE EXCEPTION TYPE cx_number_ranges.
    ENDIF.

    " Ersten passenden Intervall-Eintrag lesen
    READ TABLE lt_intervals INDEX 1 INTO DATA(ls_iv).

    " Von-Nummer, Bis-Nummer und aktuellen Stand sauber 6-stellig formatieren
    ev_from_number   = |{ ls_iv-fromnumber ALPHA = IN WIDTH = 6 }|.
    ev_to_number     = |{ ls_iv-tonumber ALPHA = IN WIDTH = 6 }|.
    ev_current_level = |{ ls_iv-nrlevel ALPHA = IN WIDTH = 6 }|.

    " Numerisch in Integer umwandeln, um die nächste Nummer zu berechnen
    DATA(lv_level_num) = CONV i( ls_iv-nrlevel ).
    DATA(lv_from_num)  = CONV i( ls_iv-fromnumber ).

    " Wenn noch keine Nummer gezogen wurde (<= 0), startet es bei 'Von', sonst Stand + 1
    DATA(lv_next_num) = COND i(
      WHEN lv_level_num <= 0 THEN lv_from_num
      ELSE lv_level_num + 1
    ).

    " Ergebnis wieder als 6-stellige Zeichenkette mit führenden Nullen ausgeben
    DATA lv_next_c6 TYPE n LENGTH 6.
    lv_next_c6 = lv_next_num.
    ev_next_number = |{ lv_next_c6 }|.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    TRY.
        " Einmalig Intervall '01' (400001 - 699999) anlegen (nach dem ersten Erfolg auskommentieren)
        create_interval_01( ).

        " 1. Intervall '01' prüfen/setzen
        set_interval(
          iv_nr_range_nr = '01'
          iv_from_number = '400001'
          iv_to_number   = '699999'
        ).

        " 2. Vorschau vor dem Ziehen ermitteln
        preview_next_number(
          IMPORTING
            ev_next_number   = DATA(lv_preview)
            ev_current_level = DATA(lv_level)
            ev_from_number   = DATA(lv_from)
            ev_to_number     = DATA(lv_to)
        ).

        " 3. Echte Nummer ziehen
        get_number(
          IMPORTING
            ev_order_id = DATA(lv_drawn)
        ).

        " Ergebnisse in der ADT-Konsole ausgeben
        out->write( |{ 'Objekt'(001) }: { gc_default_object } ({ 'Intervall'(002) } { gv_active_interval })| ).
        out->write( |{ 'Bereich'(003) }: { lv_from } - { lv_to } ({ 'Stand'(004) }: { lv_level })| ).
        out->write( |{ 'Vorschau vor Ziehung'(005) }: { lv_preview }| ).
        out->write( |{ 'Gezogene Nummer'(006) }: { lv_drawn }| ).

      CATCH cx_nr_object_not_found INTO DATA(lx_obj).
        out->write( |{ 'Nummernkreisobjekt nicht gefunden'(007) }: { lx_obj->get_text( ) }| ).
      CATCH cx_number_ranges INTO DATA(lx_nr).
        out->write( |{ 'Nummernkreis-Fehler'(008) }: { lx_nr->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
