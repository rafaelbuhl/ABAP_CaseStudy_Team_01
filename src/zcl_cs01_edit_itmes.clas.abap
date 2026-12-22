CLASS zcl_cs01_edit_itmes DEFINITION
  PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs01_edit_itmes IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    CONSTANTS:
      c_old_customer TYPE zcustomeridt1  VALUE '000005',
      c_old_orderid  TYPE zorderidt1     VALUE '400014',
      c_old_orderitem TYPE zorderitemt1  VALUE '',       " leer = alle Positionen, sonst z. B. '000010'
      c_new_customer TYPE zcustomeridt1  VALUE '000003',
      c_new_orderid  TYPE zorderidt1     VALUE '400014',
      c_new_orderitem TYPE zorderitemt1  VALUE ''.       " neue Positionsnummer (falls leer, bleibt orderitem erhalten)

    " 1. Prüfen, ob die Zielbestellung (Kunde + Order-ID) in zcs01_custorders existiert
    SELECT SINGLE orderid
      FROM zcs01_custorders
      WHERE customerid = @c_new_customer
        AND orderid    = @c_new_orderid
      INTO @DATA(lv_target_exists).

    IF sy-subrc <> 0.
      out->write( |{ 'Zielbestellung'(001) } ({ 'Kunde'(002) } { c_new_customer }, { 'Auftrag'(003) } { c_new_orderid }) { 'existiert nicht in zcs01_custorders'(004) }!| ).
      RETURN.
    ENDIF.

    " 2. Position(en) der alten Bestellung lesen (alle oder gezielt eine Order-Item)
    IF c_old_orderitem IS INITIAL.
      SELECT *
        FROM zcs01_orderitems
        WHERE customerid = @c_old_customer
          AND orderid    = @c_old_orderid
        INTO TABLE @DATA(lt_old_items).
    ELSE.
      SELECT *
        FROM zcs01_orderitems
        WHERE customerid = @c_old_customer
          AND orderid    = @c_old_orderid
          AND orderitem  = @c_old_orderitem
        INTO TABLE @lt_old_items.
    ENDIF.

    IF lt_old_items IS INITIAL.
      out->write( |{ 'Keine passenden Positionen für'(005) } ({ c_old_customer } / { c_old_orderid } / { c_old_orderitem }) { 'gefunden'(006) }.| ).
      RETURN.
    ENDIF.

    " 3. Neue Positionen mit neuem Kunden, neuer Order-ID und ggf. neuer Order-Item aufbauen
    DATA lt_new_items LIKE lt_old_items.
    lt_new_items = VALUE #(
      FOR ls_item IN lt_old_items
      LET lv_target_item = COND zorderitemt1(
        WHEN c_new_orderitem IS NOT INITIAL THEN c_new_orderitem
        ELSE ls_item-orderitem
      ) IN
      ( VALUE #( BASE ls_item
                 customerid = c_new_customer
                 orderid    = c_new_orderid
                 orderitem  = lv_target_item ) )
    ).

    " 4. Neue Datensätze schreiben und alte entfernen
    MODIFY zcs01_orderitems FROM TABLE @lt_new_items.
    DELETE zcs01_orderitems FROM TABLE @lt_old_items.

    out->write( |{ lines( lt_new_items ) } { 'Position(en) von'(007) } ({ c_old_customer } / { c_old_orderid } / { c_old_orderitem }) { 'auf'(008) } ({ c_new_customer } / { c_new_orderid } / { c_new_orderitem }) { 'umgehängt'(009) }.| ).
  ENDMETHOD.

ENDCLASS.
