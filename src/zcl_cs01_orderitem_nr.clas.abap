CLASS zcl_cs01_orderitem_nr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS get_next_item_nr
      IMPORTING
        iv_customerid  TYPE zcustomeridt1
        iv_orderid     TYPE zorderidt1
        it_used_items  TYPE STANDARD TABLE OPTIONAL
      RETURNING
        VALUE(rv_item) TYPE zorderitemt1.
ENDCLASS.

CLASS zcl_cs01_orderitem_nr IMPLEMENTATION.
  METHOD get_next_item_nr.
    DATA lv_max_num TYPE i VALUE 0.

    " 1. Bereits gespeicherte Positionen dieser Bestellung aus der DB lesen
    SELECT orderitem
      FROM zcs01_orderitems
      WHERE customerid = @iv_customerid
        AND orderid    = @iv_orderid
      INTO TABLE @DATA(lt_db_items).

    LOOP AT lt_db_items INTO DATA(lv_db_item).
      DATA(lv_curr_db) = CONV i( lv_db_item ).
      IF lv_curr_db > lv_max_num.
        lv_max_num = lv_curr_db.
      ENDIF.
    ENDLOOP.

    " 2. Bereits in diesem Lauf vergebene Nummern derselben Bestellung berücksichtigen
    LOOP AT it_used_items ASSIGNING FIELD-SYMBOL(<ls_used>).
      ASSIGN COMPONENT 'CUSTOMERID' OF STRUCTURE <ls_used> TO FIELD-SYMBOL(<lv_cust>).
      ASSIGN COMPONENT 'ORDERID'    OF STRUCTURE <ls_used> TO FIELD-SYMBOL(<lv_ord>).
      ASSIGN COMPONENT 'ORDERITEM'  OF STRUCTURE <ls_used> TO FIELD-SYMBOL(<lv_itm>).

      IF sy-subrc = 0
        AND <lv_cust> = iv_customerid
        AND <lv_ord>  = iv_orderid
        AND <lv_itm>  IS NOT INITIAL.
        DATA(lv_curr_used) = CONV i( <lv_itm> ).
        IF lv_curr_used > lv_max_num.
          lv_max_num = lv_curr_used.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " Nächste Nummer immer in 10er-Schritten bestimmen (010, 020, 030 ...)
    DATA(lv_next_num) = lv_max_num + 10.
    DATA lv_n3 TYPE n LENGTH 3.
    lv_n3 = lv_next_num.
    rv_item = CONV zorderitemt1( lv_n3 ).
  ENDMETHOD.
ENDCLASS.
