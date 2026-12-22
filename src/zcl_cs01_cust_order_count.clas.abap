CLASS zcl_cs01_cust_order_count DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read .
ENDCLASS.

CLASS zcl_cs01_cust_order_count IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF line_exists( it_requested_calc_elements[ table_line = 'ORDERCOUNT' ] ).
      APPEND 'CUSTOMERID' TO et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_customer_calc,
             Customerid TYPE zc_cs01_customers-Customerid,
             OrderCount TYPE i,
           END OF ty_customer_calc.

    DATA lt_original_data TYPE STANDARD TABLE OF ty_customer_calc WITH DEFAULT KEY.
    lt_original_data = CORRESPONDING #( it_original_data ).
    lt_original_data = CORRESPONDING #( it_original_data ).

    IF lt_original_data IS INITIAL.
      RETURN.
    ENDIF.

    " 1. Kundennummern in Range-Tabelle sammeln
    DATA lt_cust_range TYPE RANGE OF zcs01_custorders-customerid.
    lt_cust_range = VALUE #( FOR ls_orig IN lt_original_data
                             WHERE ( Customerid IS NOT INITIAL )
                             ( sign = 'I' option = 'EQ' low = ls_orig-Customerid ) ).

    " 2. Bestellungen pro Kunde auf der DB zählen (ohne FOR ALL ENTRIES)
    IF lt_cust_range IS NOT INITIAL.
      SELECT customerid, COUNT( * ) AS order_count
        FROM zcs01_custorders
        WHERE customerid IN @lt_cust_range
        GROUP BY customerid
        INTO TABLE @DATA(lt_counts).
    ENDIF.

    " 3. Ergebnis sicher in das virtuelle Feld schreiben
    LOOP AT lt_original_data ASSIGNING FIELD-SYMBOL(<ls_customer>).
      READ TABLE lt_counts INTO DATA(ls_count)
        WITH KEY customerid = <ls_customer>-Customerid.
      IF sy-subrc = 0.
        <ls_customer>-OrderCount = ls_count-order_count.
      ELSE.
        <ls_customer>-OrderCount = 0.
      ENDIF.
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_original_data ).
  ENDMETHOD.

ENDCLASS.
