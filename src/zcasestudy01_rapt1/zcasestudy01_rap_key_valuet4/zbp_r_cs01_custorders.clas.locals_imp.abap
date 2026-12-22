CLASS lhc_custorders DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR custorders RESULT result.

    METHODS setDefaultStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR custorders~setDefaultStatus.
    METHODS setDefaultCurrency FOR DETERMINE ON MODIFY
       keys FOR custorders~setDefaultCurrency.
    METHODS setDefaultOrderDate FOR DETERMINE ON MODIFY
       keys FOR custorders~setDefaultOrderDate.

    METHODS logStatusChange FOR DETERMINE ON SAVE
      IMPORTING keys FOR custorders~logStatusChange.

    METHODS updateCustomerSales FOR DETERMINE ON SAVE
      IMPORTING keys FOR custorders~updateCustomerSales.

ENDCLASS.

CLASS lhc_custorders IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD setDefaultStatus.
    READ ENTITIES OF zr_cs01_custorders IN LOCAL MODE
      ENTITY custorders
        FIELDS ( Status OrderDate Currency )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_orders).

    DATA lt_mod TYPE TABLE FOR UPDATE zr_cs01_custorders\\custorders.
    DATA ls_update TYPE STRUCTURE FOR UPDATE zr_cs01_custorders\\custorders.
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    LOOP AT lt_orders ASSIGNING FIELD-SYMBOL(<ls_order>).
      CLEAR ls_update.
      ls_update-%tky = <ls_order>-%tky.
      DATA(lv_changed) = abap_false.

      IF <ls_order>-Status IS INITIAL.
        ls_update-Status = 'BN'.
        lv_changed = abap_true.
      ENDIF.

      IF <ls_order>-OrderDate IS INITIAL.
        ls_update-OrderDate = lv_today.
        lv_changed = abap_true.
      ENDIF.

      IF <ls_order>-Currency IS INITIAL.
        ls_update-Currency = 'EUR'.
        lv_changed = abap_true.
      ENDIF.

      IF lv_changed = abap_true.
        APPEND ls_update TO lt_mod.
      ENDIF.
    ENDLOOP.

    IF lt_mod IS NOT INITIAL.
      MODIFY ENTITIES OF zr_cs01_custorders IN LOCAL MODE
        ENTITY custorders
          UPDATE FIELDS ( Status OrderDate Currency )
          WITH lt_mod.
    ENDIF.
  ENDMETHOD.

  METHOD setDefaultCurrency.
  ENDMETHOD.

  METHOD setDefaultOrderDate.
  ENDMETHOD.

  METHOD logStatusChange.
    READ ENTITIES OF zr_cs01_custorders IN LOCAL MODE
      ENTITY custorders
        FIELDS ( Customerid Orderid Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_current_orders).

    CHECK lt_current_orders IS NOT INITIAL.

    SELECT customerid, orderid, status
      FROM zcs01_custorders
      FOR ALL ENTRIES IN @lt_current_orders
      WHERE customerid = @lt_current_orders-Customerid
        AND orderid    = @lt_current_orders-Orderid
      INTO TABLE @DATA(lt_db_orders).

    SELECT status, statustext
  FROM zcs01_status
  WHERE language = @sy-langu
  INTO TABLE @DATA(lt_status_texts).

    DATA lt_create TYPE TABLE FOR CREATE zr_cs01_orderlog.

    LOOP AT lt_current_orders ASSIGNING FIELD-SYMBOL(<ls_cur>).
      CHECK <ls_cur>-Customerid IS NOT INITIAL AND <ls_cur>-Orderid IS NOT INITIAL.

      READ TABLE lt_db_orders ASSIGNING FIELD-SYMBOL(<ls_db>)
        WITH KEY customerid = <ls_cur>-Customerid
                 orderid    = <ls_cur>-Orderid.

      CHECK sy-subrc = 0 AND <ls_db>-status <> <ls_cur>-Status.

      READ TABLE lt_status_texts ASSIGNING FIELD-SYMBOL(<ls_txt>)
        WITH KEY status = <ls_cur>-Status.

      DATA(lv_reason) = COND zmessage_textt1(
        WHEN sy-subrc = 0 THEN CONV #( <ls_txt>-statustext )
        ELSE CONV #( <ls_cur>-Status ) ).

      APPEND VALUE #(
        %cid       = |LOG_{ sy-tabix }|
        Customerid = <ls_cur>-Customerid
        Orderid    = <ls_cur>-Orderid
        OldStatus  = <ls_db>-status
        NewStatus  = <ls_cur>-Status
        Reason     = lv_reason
        %control   = VALUE #(
          Customerid = if_abap_behv=>mk-on
          Orderid    = if_abap_behv=>mk-on
          OldStatus  = if_abap_behv=>mk-on
          NewStatus  = if_abap_behv=>mk-on
          Reason     = if_abap_behv=>mk-on
        )
      ) TO lt_create.
    ENDLOOP.

    IF lt_create IS NOT INITIAL.
      MODIFY ENTITIES OF zr_cs01_orderlog
        ENTITY orderlog
          CREATE FROM lt_create
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).
    ENDIF.
  ENDMETHOD.

  METHOD updateCustomerSales.

    DATA(lt_keys) = keys.

    " Nur aktive Bestellungen berücksichtigen
    DELETE lt_keys WHERE %is_draft = if_abap_behv=>mk-on.
    CHECK lt_keys IS NOT INITIAL.

    READ ENTITIES OF zr_cs01_custorders IN LOCAL MODE
      ENTITY custorders
        FIELDS ( Customerid Orderid OrderTotal )
        WITH CORRESPONDING #( lt_keys )
      RESULT DATA(lt_cur).

    DATA lt_customers TYPE SORTED TABLE OF zcustomeridt1
                      WITH UNIQUE KEY table_line.

    DATA lt_upd TYPE TABLE FOR UPDATE zr_cs01_customers.

    " Kunden aus den Schlüsseln ermitteln (auch bei Löschung)
    LOOP AT lt_keys INTO DATA(ls_key).
      IF ls_key-Customerid IS NOT INITIAL.
        INSERT ls_key-Customerid INTO TABLE lt_customers.
      ENDIF.
    ENDLOOP.

    " Kunden aus aktuellen Bestellungen ergänzen
    LOOP AT lt_cur INTO DATA(ls_order).
      IF ls_order-Customerid IS NOT INITIAL.
        INSERT ls_order-Customerid INTO TABLE lt_customers.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_customers INTO DATA(lv_cust).

      DATA lv_sum TYPE zcs01_customers-sales_volume.
      DATA lv_db  TYPE zcs01_customers-sales_volume.
      DATA lr_ids TYPE RANGE OF zorderidt1.

      CLEAR: lv_sum, lv_db, lr_ids.

      " Geänderte und gelöschte Bestellungen ausschließen
      LOOP AT lt_keys INTO ls_key
        WHERE Customerid = lv_cust.

        APPEND VALUE #(
          sign   = 'I'
          option = 'EQ'
          low    = ls_key-Orderid
        ) TO lr_ids.

      ENDLOOP.

      " Aktuelle Bestellungen aus dem RAP-Puffer
      LOOP AT lt_cur INTO ls_order
        WHERE Customerid = lv_cust.

        lv_sum += ls_order-OrderTotal.

        APPEND VALUE #(
          sign   = 'I'
          option = 'EQ'
          low    = ls_order-Orderid
        ) TO lr_ids.

      ENDLOOP.

      " Weitere Bestellungen aus der Datenbank
      IF lr_ids IS INITIAL.

        SELECT SUM( order_total )
          FROM zcs01_custorders
          WHERE customerid = @lv_cust
          INTO @lv_db.

      ELSE.

        SELECT SUM( order_total )
          FROM zcs01_custorders
          WHERE customerid = @lv_cust
            AND orderid NOT IN @lr_ids
          INTO @lv_db.

      ENDIF.

      lv_sum += lv_db.

      APPEND VALUE #(
        %is_draft   = if_abap_behv=>mk-off
        Customerid  = lv_cust
        SalesVolume = lv_sum
      ) TO lt_upd.

    ENDLOOP.

    IF lt_upd IS NOT INITIAL.

      MODIFY ENTITIES OF zr_cs01_customers
        ENTITY customer
          UPDATE FIELDS ( SalesVolume )
          WITH lt_upd.

    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_custorders DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_custorders IMPLEMENTATION.

  METHOD adjust_numbers.
    LOOP AT mapped-custorders ASSIGNING FIELD-SYMBOL(<ls_order>)
      WHERE %pid IS NOT INITIAL OR Orderid IS INITIAL.

      IF <ls_order>-Customerid IS INITIAL AND <ls_order>-%pid IS NOT INITIAL.
        READ ENTITIES OF zr_cs01_custorders IN LOCAL MODE
          ENTITY custorders
            FIELDS ( Customerid )
            WITH VALUE #( ( %pid = <ls_order>-%pid ) )
          RESULT DATA(lt_orders).

        READ TABLE lt_orders ASSIGNING FIELD-SYMBOL(<ls_read>) INDEX 1.
        IF sy-subrc = 0 AND <ls_read>-Customerid IS NOT INITIAL.
          <ls_order>-Customerid = <ls_read>-Customerid.
        ENDIF.
      ENDIF.

      IF <ls_order>-Customerid IS INITIAL AND <ls_order>-%pid IS NOT INITIAL.
        SELECT SINGLE customerid
          FROM zcs01_cstrders_d
          WHERE draftuuid = @<ls_order>-%pid
          INTO @DATA(lv_draft_customerid).

        IF sy-subrc = 0 AND lv_draft_customerid IS NOT INITIAL.
          <ls_order>-Customerid = lv_draft_customerid.
        ENDIF.
      ENDIF.

      TRY.
          zcl_cs01_order_nr=>get_number(
            EXPORTING
              iv_object      = 'ZCS1_ORDNR'
              iv_nr_range_nr = '01'
            IMPORTING
              ev_order_id    = DATA(lv_order_id)
          ).

          <ls_order>-Orderid = |{ lv_order_id ALPHA = IN WIDTH = 6 }|.

        CATCH cx_nr_object_not_found cx_number_ranges INTO DATA(lx_nr).
          APPEND VALUE #(
            %pid = <ls_order>-%pid
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text     = lx_nr->get_text( )
            )
          ) TO reported-custorders.
      ENDTRY.

    ENDLOOP.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
