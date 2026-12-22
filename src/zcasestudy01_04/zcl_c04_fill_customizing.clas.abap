CLASS zcl_c04_fill_customizing DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_c04_fill_customizing IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA lt_customizing TYPE STANDARD TABLE OF zcs04_custom_14 WITH DEFAULT KEY.

*    DELETE from zcs04_custom_14 .

    lt_customizing = VALUE #(
      ( datakey = 'DEFAULT_COUNTRY'  value = 'DE'  active = 'X' )
      ( datakey = 'DEFAULT_LANGUAGE' value = 'D'   active = 'X' )
      ( datakey = 'DEFAULT_currency' value = 'EUR'   active = 'X' )
      ( datakey = 'DEFAULT_webpw' value = 'Welcome1'   active = 'X' )
      ( datakey = 'DEFAULT_status_order' value = 'BN'   active = 'X' )
      ( datakey = 'EMAILCHECK'
            value   = '^[\w.%+\-]+@[\w.\-]+\.[A-Za-z]{2,}$'
            active  = 'X' )              "Der Klassiker: [A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}
    ).

    " Schlüssel automatisch in Großbuchstaben umwandeln
    LOOP AT lt_customizing ASSIGNING FIELD-SYMBOL(<ls_conv>).
      <ls_conv>-datakey = to_upper( <ls_conv>-datakey ).
    ENDLOOP.

    " Schreiben: vorhandene Schlüssel werden überschrieben, neue angelegt
    LOOP AT lt_customizing INTO DATA(ls_entry).

      SELECT SINGLE @abap_true
        FROM zcs04_custom_14
        WHERE datakey = @ls_entry-datakey
        INTO @DATA(lv_exists).

      MODIFY zcs04_custom_14 FROM @ls_entry.

      IF sy-subrc <> 0.
        out->write( |{ ls_entry-datakey }: Fehler beim Schreiben| ).
      ELSEIF lv_exists = abap_true.
        out->write( |{ ls_entry-datakey }: aktualisiert| ).
      ELSE.
        out->write( |{ ls_entry-datakey }: neu angelegt| ).
      ENDIF.

      CLEAR lv_exists.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
