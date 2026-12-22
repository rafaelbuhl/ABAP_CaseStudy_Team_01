CLASS lhc_zr_cs01_orderitems DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    " Globale Berechtigungsprüfung (Create, Update, Delete)
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING
        REQUEST requested_authorizations FOR orderitems
      RESULT result.

    " Determination: Gesamtpreis (Menge * Preis) bei Änderungen berechnen
    METHODS calculatetotal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR orderitems~calculatetotal.

    " Determination: Standardwerte für Währung (EUR) und Einheit (ST) setzen
    METHODS setdefaultunits FOR DETERMINE ON MODIFY
      IMPORTING keys FOR orderitems~setdefaultunits.
ENDCLASS.

CLASS lhc_zr_cs01_orderitems IMPLEMENTATION.

  "-------------------------------------------------------------------
  " Globale Berechtigungen erteilen
  "-------------------------------------------------------------------
  METHOD get_global_authorizations.
    " Anlegen erlauben, falls angefragt
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      result-%create = if_abap_behv=>auth-allowed.
    ENDIF.

    " Bearbeiten erlauben, falls angefragt
    IF requested_authorizations-%update = if_abap_behv=>mk-on.
      result-%update = if_abap_behv=>auth-allowed.
    ENDIF.

    " Löschen erlauben, falls angefragt
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      result-%delete = if_abap_behv=>auth-allowed.
    ENDIF.
  ENDMETHOD.

  "-------------------------------------------------------------------
  " Berechnung des Gesamtpreises (ItemTotal = Quantity * Price)
  "-------------------------------------------------------------------
  METHOD calculateTotal.
    " 1. Aktuelle Menge und Preis der geänderten Positionen lesen (Draft/Active)
    READ ENTITIES OF zr_cs01_orderitems IN LOCAL MODE
      ENTITY orderitems
        FIELDS ( Quantity Price )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_items).

    " Interne Tabelle für die zu aktualisierenden Datensätze
    DATA lt_update TYPE TABLE FOR UPDATE zr_cs01_orderitems\\orderitems.

    " 2. Für jede Position den Gesamtpreis berechnen
    LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      APPEND VALUE #(
        %tky      = <ls_item>-%tky
        ItemTotal = <ls_item>-Quantity * <ls_item>-Price
        %control  = VALUE #(
          ItemTotal = if_abap_behv=>mk-on " Markiert ItemTotal als geändert
        )
      ) TO lt_update.
    ENDLOOP.

    " 3. Berechnete Gesamtpreise zurückschreiben
    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zr_cs01_orderitems IN LOCAL MODE
        ENTITY orderitems
          UPDATE FROM lt_update.
    ENDIF.
  ENDMETHOD.

  "-------------------------------------------------------------------
  " Standardwerte setzen (EUR für Währung, ST für Mengeneinheit)
  "-------------------------------------------------------------------
  METHOD setDefaultUnits.
    " 1. Aktuelle Währung und Mengeneinheit der neuen Positionen lesen
    READ ENTITIES OF zr_cs01_orderitems IN LOCAL MODE
      ENTITY orderitems
        FIELDS ( Currency Unit )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_items).

    DATA lt_update TYPE TABLE FOR UPDATE zr_cs01_orderitems\\orderitems.

    " 2. Prüfen, welche Felder noch leer sind und Default-Werte vorbelegen
    LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
      DATA ls_upd TYPE STRUCTURE FOR UPDATE zr_cs01_orderitems\\orderitems.
      CLEAR ls_upd.
      ls_upd-%tky = <ls_item>-%tky.
      DATA(lv_changed) = abap_false.

      " Standardwährung auf EUR setzen, falls leer
      IF <ls_item>-Currency IS INITIAL.
        ls_upd-Currency = 'EUR'.
        ls_upd-%control-Currency = if_abap_behv=>mk-on.
        lv_changed = abap_true.
      ENDIF.

      " Standard-Mengeneinheit auf ST (Stück) setzen, falls leer
      IF <ls_item>-Unit IS INITIAL.
        ls_upd-Unit = 'ST'.
        ls_upd-%control-Unit = if_abap_behv=>mk-on.
        lv_changed = abap_true.
      ENDIF.

      " Nur zur Update-Tabelle hinzufügen, wenn tatsächlich etwas geändert wurde
      IF lv_changed = abap_true.
        APPEND ls_upd TO lt_update.
      ENDIF.
    ENDLOOP.

    " 3. Gesetzte Standardwerte speichern
    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zr_cs01_orderitems IN LOCAL MODE
        ENTITY orderitems
          UPDATE FROM lt_update.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

"=====================================================================
" Behavior Saver Klasse für Bestellpositionen (Late Numbering)
" Zuständig für die finale Nummernvergabe beim Speichern
"=====================================================================
CLASS lsc_zr_cs01_orderitems DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    " Vergibt endgültige Positionsnummern (010, 020, 030 ...) vor dem Commit
    METHODS adjust_numbers REDEFINITION.

    " Aufräumarbeiten am Ende der Transaktion (hier aktuell nicht benötigt)
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_zr_cs01_orderitems IMPLEMENTATION.

  "-------------------------------------------------------------------
  " Späte Nummernvergabe (Late Numbering) für Orderitem
  "-------------------------------------------------------------------
  METHOD adjust_numbers.
    " Merkt sich bereits vergebene Positionsnummern innerhalb derselben Transaktion
    DATA lt_assigned_items LIKE mapped-orderitems.

    " Alle neuen Positionen durchlaufen, die noch keine Positionsnummer haben
    LOOP AT mapped-orderitems ASSIGNING FIELD-SYMBOL(<ls_item>)
      WHERE Orderitem IS INITIAL.

      " 1. Customerid und Orderid aus der Draft-Tabelle nachlesen, falls noch leer
      IF ( <ls_item>-Customerid IS INITIAL OR <ls_item>-Orderid IS INITIAL )
        AND <ls_item>-%pid IS NOT INITIAL.

        SELECT SINGLE customerid, orderid
          FROM zcs01_ordrtems_d
          WHERE draftuuid = @<ls_item>-%pid
          INTO ( @<ls_item>-Customerid, @<ls_item>-Orderid ).

      ENDIF.

      " 2. Fallback: Wenn immer noch leer, über READ ENTITIES versuchen
      IF ( <ls_item>-Customerid IS INITIAL OR <ls_item>-Orderid IS INITIAL )
        AND <ls_item>-%pid IS NOT INITIAL.

        READ ENTITIES OF zr_cs01_orderitems IN LOCAL MODE
          ENTITY orderitems
            FIELDS ( Customerid Orderid )
            WITH VALUE #( ( %pid = <ls_item>-%pid ) )
          RESULT DATA(lt_read)
          FAILED DATA(ls_failed).

        IF ls_failed-orderitems IS INITIAL.
          READ TABLE lt_read ASSIGNING FIELD-SYMBOL(<ls_read>) INDEX 1.
          IF sy-subrc = 0.
            IF <ls_item>-Customerid IS INITIAL.
              <ls_item>-Customerid = <ls_read>-Customerid.
            ENDIF.
            IF <ls_item>-Orderid IS INITIAL.
              <ls_item>-Orderid = <ls_read>-Orderid.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

      " 3. Nächste Positionsnummer (010, 020, 030 ...) vergeben
      IF <ls_item>-Customerid IS NOT INITIAL AND <ls_item>-Orderid IS NOT INITIAL.
        <ls_item>-Orderitem = zcl_cs01_orderitem_nr=>get_next_item_nr(
          iv_customerid = <ls_item>-Customerid
          iv_orderid    = <ls_item>-Orderid
          it_used_items = lt_assigned_items
        ).

        " Vergebene Nummer merken, damit keine Duplikate entstehen
        APPEND <ls_item> TO lt_assigned_items.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  "-------------------------------------------------------------------
  " Finale Aufräummethode
  "-------------------------------------------------------------------
  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
