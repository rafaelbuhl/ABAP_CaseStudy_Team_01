CLASS zcl_cs01_fill_status DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs01_fill_status IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA lt_status TYPE STANDARD TABLE OF zcs01_status WITH EMPTY KEY.

    lt_status = VALUE #(
      " Deutsch (D)
      ( status = 'BN' language = 'D' statustext = 'Neue Bestellung' )
      ( status = 'BA' language = 'D' statustext = 'Bestellung ausgeliefert' )
      ( status = 'BB' language = 'D' statustext = 'Bestellung bezahlt' )
      ( status = 'BO' language = 'D' statustext = 'Bestellung nicht bezahlt' )
      ( status = 'ST' language = 'D' statustext = 'Bestellung storniert' )

      " Englisch (E)
      ( status = 'BN' language = 'E' statustext = 'New Order' )
      ( status = 'BA' language = 'E' statustext = 'Order Delivered' )
      ( status = 'BB' language = 'E' statustext = 'Order Paid' )
      ( status = 'BO' language = 'E' statustext = 'Order Unpaid' )
      ( status = 'ST' language = 'E' statustext = 'Order Cancelled' )
    ).

    " Alte Einträge (ohne korrekte Sprache) löschen und neu schreiben
    DELETE FROM zcs01_status.
    INSERT zcs01_status FROM TABLE @lt_status.

    IF sy-subrc = 0.
      out->write( |Erfolgreich befüllt: { lines( lt_status ) } Einträge in ZCS01_STATUS.| ).
    ELSE.
      out->write( 'Fehler beim Einfügen in ZCS01_STATUS.' ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
