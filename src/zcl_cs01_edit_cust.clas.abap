CLASS zcl_cs01_edit_cust DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs01_edit_cust IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    CONSTANTS:
      c_old_customer TYPE zcustomeridt1 VALUE '000028',
      c_new_customer TYPE zcustomeridt1 VALUE '000007'.

    " 1. Prüfen, ob der Zielkunde 000007 existiert (wegen Fremdschlüssel auf zcs01_customers)
    SELECT SINGLE customerid
      FROM zcs01_customers
      WHERE customerid = @c_new_customer
      INTO @DATA(lv_target_exists).

    IF sy-subrc <> 0.
      out->write( |{ 'Zielkunde'(001) } { c_new_customer } { 'existiert nicht in'(002) } zcs01_customers!| ).
      RETURN.
    ENDIF.

    " 2. Alle Bestellungen von Kunde 000005 lesen
    SELECT *
      FROM zcs01_custorders
      WHERE customerid = @c_old_customer
      INTO TABLE @DATA(lt_old_orders).

    IF lt_old_orders IS INITIAL.
      out->write( |{ 'Keine Bestellungen für Kunde'(003) } { c_old_customer } { 'gefunden'(004) }.| ).
      RETURN.
    ENDIF.

    " 3. Neue Einträge mit Zielkundennummer 000007 aufbauen
    DATA lt_new_orders LIKE lt_old_orders.
    lt_new_orders = VALUE #(
      FOR ls_order IN lt_old_orders
      ( VALUE #( BASE ls_order customerid = c_new_customer ) )
    ).

    " 4. Neue Datensätze einfügen/aktualisieren und alte entfernen
    MODIFY zcs01_custorders FROM TABLE @lt_new_orders.
    DELETE zcs01_custorders FROM TABLE @lt_old_orders.

    out->write( |{ lines( lt_new_orders ) } { 'Bestellung(en) von'(005) } { c_old_customer } { 'auf'(006) } { c_new_customer } { 'umgehängt'(007) }.| ).
  ENDMETHOD.

ENDCLASS.
