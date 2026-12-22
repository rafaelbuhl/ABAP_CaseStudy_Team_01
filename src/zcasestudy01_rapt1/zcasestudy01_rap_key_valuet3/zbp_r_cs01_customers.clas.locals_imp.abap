CLASS lhc_zr_cs01_customers DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR customer
        RESULT result,

      setCity FOR DETERMINE ON MODIFY
        IMPORTING keys FOR customer~setCity,

      setDefaultCurrencyTarget FOR DETERMINE ON MODIFY
        IMPORTING
          keys FOR customer~setDefaultCurrencyTarget,

      setDefaultCurrency FOR DETERMINE ON MODIFY
        IMPORTING keys FOR customer~setDefaultCurrency,

      validateEmail FOR VALIDATE ON SAVE
       keys FOR customer~validateEmail,

      calculateTargetCurrency FOR DETERMINE ON MODIFY
       keys FOR customer~calculateTargetCurrency,

      validateCurrency FOR VALIDATE ON SAVE
       keys FOR customer~validateCurrency,

      validateDuplicate FOR VALIDATE ON SAVE
        IMPORTING keys FOR customer~validateDuplicate,
      showStatistic FOR MODIFY
       keys FOR ACTION customer~showStatistic,
      CancelOrders FOR MODIFY
       keys FOR ACTION customer~CancelOrders.

ENDCLASS.

CLASS lhc_zr_cs01_customers IMPLEMENTATION.
  METHOD get_global_authorizations.

    IF requested_authorizations-%action-showStatistic = if_abap_behv=>mk-on.

*      AUTHORITY-CHECK OBJECT 'ZCS1STAT2'
*         ID 'ACTVT' FIELD '03'.

      AUTHORITY-CHECK OBJECT 'ZCS1STAT'
         ID 'ACTVT' FIELD '16'.

      IF sy-subrc = 0.
        result-%action-showStatistic = if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-showStatistic = if_abap_behv=>auth-unauthorized.
      ENDIF.

    ENDIF.

  ENDMETHOD.

  METHOD setCity.

    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( Country Postcode City )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    DELETE lt_customers WHERE Postcode IS INITIAL.
    IF lt_customers IS INITIAL.
      RETURN.
    ENDIF.

    SELECT client, country, postcode, city
      FROM zcs01_postcodes
      FOR ALL ENTRIES IN @lt_customers
      WHERE postcode = @lt_customers-Postcode
      INTO TABLE @DATA(lt_postcodes).

    DATA lt_update TYPE TABLE FOR UPDATE zr_cs01_customers.
    DATA lt_messages LIKE reported-customer.

    LOOP AT lt_customers INTO DATA(ls_cust).
      READ TABLE lt_postcodes INTO DATA(ls_plz)
        WITH KEY country  = ls_cust-Country
                 postcode = ls_cust-Postcode.
      IF sy-subrc <> 0.
        READ TABLE lt_postcodes INTO ls_plz
          WITH KEY postcode = ls_cust-Postcode.
      ENDIF.

      IF sy-subrc = 0 AND ( ls_plz-city IS NOT INITIAL OR ls_plz-country IS NOT INITIAL ).
        DATA ls_upd TYPE STRUCTURE FOR UPDATE zr_cs01_customers.
        CLEAR ls_upd.
        ls_upd-%tky = ls_cust-%tky.
        DATA(lv_changed) = abap_false.

        IF ls_plz-city IS NOT INITIAL AND ls_cust-City <> ls_plz-city.
          ls_upd-City          = ls_plz-city.
          ls_upd-%control-City = if_abap_behv=>mk-on.
          lv_changed           = abap_true.
        ENDIF.

        " Land setzen, wenn noch leer (und in der PLZ-Tabelle vorhanden)
        IF ls_cust-Country IS INITIAL AND ls_plz-country IS NOT INITIAL.
          ls_upd-Country          = ls_plz-country.
          ls_upd-%control-Country = if_abap_behv=>mk-on.
          lv_changed              = abap_true.
        ENDIF.

        IF lv_changed = abap_true.
          APPEND ls_upd TO lt_update.

          APPEND VALUE #(
            %tky = ls_cust-%tky
            %msg = new_message(
                     id       = 'SY'
                     number   = '002'
                     severity = if_abap_behv_message=>severity-information
                     v1       = |{ 'Stadt'(001) } "{ ls_plz-city }" / { 'Land'(002) } "{ ls_plz-country }"|
                     v2       = | { 'zur PLZ'(003) } { ls_plz-postcode } { 'ermittelt.'(004) }|
                   )
          ) TO lt_messages.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zr_cs01_customers IN LOCAL MODE
        ENTITY customer
          UPDATE FROM lt_update.

      reported-customer = CORRESPONDING #( BASE ( reported-customer ) lt_messages ).
    ENDIF.

  ENDMETHOD.

  METHOD setDefaultCurrencyTarget.
    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( CurrencyTarget )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    DELETE lt_customers WHERE CurrencyTarget IS NOT INITIAL.
    IF lt_customers IS INITIAL.
      RETURN.
    ENDIF.

    SELECT SINGLE currency_target
      FROM zcs01_customers
      WHERE currency_target <> @space
      INTO @DATA(lv_default_curr).

    IF lv_default_curr IS INITIAL.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        UPDATE FIELDS ( CurrencyTarget )
        WITH VALUE #( FOR ls_cust IN lt_customers (
                        %tky           = ls_cust-%tky
                        CurrencyTarget = lv_default_curr
                      ) ).

  ENDMETHOD.

  METHOD setDefaultCurrency.

    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( Currency )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    " Nur setzen, wenn noch leer
    DELETE lt_customers WHERE Currency IS NOT INITIAL.
    IF lt_customers IS INITIAL.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        UPDATE FIELDS ( Currency )
        WITH VALUE #( FOR ls_cust IN lt_customers (
                        %tky     = ls_cust-%tky
                        Currency = 'EUR' ) ).

  ENDMETHOD.

  METHOD validateEmail.

    " Kundendaten aus dem RAP-Puffer lesen
    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( Email )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    " Vorhandene Service-Klasse verwenden
    DATA(lo_service) = zcl_cs1_service=>factory( ).

    DATA lv_error_text TYPE string.

    LOOP AT lt_customers INTO DATA(ls_customer).

      " Alte Validierungsmeldungen zurücksetzen
      APPEND VALUE #(
        %tky        = ls_customer-%tky
        %state_area = 'VALIDATE_EMAIL'
      ) TO reported-customer.

      CLEAR lv_error_text.

      " E-Mail-Adresse validieren
      TRY.
          IF lo_service->check_email(
               ls_customer-Email ) = abap_false.

            lv_error_text = 'Ungültige E-Mail-Adresse'(005).

          ENDIF.

        CATCH cx_sy_invalid_regex
              cx_sy_regex_too_complex.

          lv_error_text =
            'Fehler in der E-Mail-Konfiguration'(006).

      ENDTRY.

      IF lv_error_text IS NOT INITIAL.

        " Speichern verhindern
        APPEND VALUE #(
          %tky = ls_customer-%tky
        ) TO failed-customer.

        " Fehlermeldung in Fiori anzeigen
        APPEND VALUE #(
          %tky        = ls_customer-%tky
          %state_area = 'VALIDATE_EMAIL'
          %msg        = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_error_text )
          %element-Email = if_abap_behv=>mk-on
        ) TO reported-customer.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD calculateTargetCurrency.

    " Kundendaten aus dem RAP-Puffer lesen
    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( SalesVolume Currency CurrencyTarget
                 ChangeRateDate SalesVolumeTarget )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    DATA lv_amount TYPE zcs01_customers-sales_volume.
    DATA lv_ok TYPE abap_bool.

    LOOP AT lt_customers INTO DATA(ls_customer).

      CLEAR: lv_amount, lv_ok.

      " Umrechnungsdatum bestimmen
      DATA(lv_date) = ls_customer-ChangeRateDate.

      IF lv_date IS INITIAL.
        lv_date = cl_abap_context_info=>get_system_date( ).
      ENDIF.

      " Währungsumrechnung durchführen
      IF ls_customer-Currency IS NOT INITIAL
        AND ls_customer-CurrencyTarget IS NOT INITIAL.

        zcl_cs1_currency_conv=>convert(
          EXPORTING
            iv_amount = ls_customer-SalesVolume
            iv_source = ls_customer-Currency
            iv_target = ls_customer-CurrencyTarget
            iv_date   = lv_date
          IMPORTING
            ev_amount = lv_amount
            ev_ok     = lv_ok ).

      ENDIF.

      IF lv_ok = abap_true.

        " Berechneten Betrag übernehmen
        IF ls_customer-SalesVolumeTarget <> lv_amount
          OR ls_customer-ChangeRateDate <> lv_date.

          MODIFY ENTITIES OF zr_cs01_customers
            IN LOCAL MODE
            ENTITY customer
              UPDATE FIELDS ( SalesVolumeTarget
                              ChangeRateDate )
              WITH VALUE #(
                ( %tky              = ls_customer-%tky
                  SalesVolumeTarget = lv_amount
                  ChangeRateDate    = lv_date ) ).

        ENDIF.

      ELSE.

        " Veralteten Umrechnungsbetrag entfernen
        IF ls_customer-SalesVolumeTarget IS NOT INITIAL.

          MODIFY ENTITIES OF zr_cs01_customers
            IN LOCAL MODE
            ENTITY customer
              UPDATE FIELDS ( SalesVolumeTarget )
              WITH VALUE #(
                ( %tky              = ls_customer-%tky
                  SalesVolumeTarget = 0 ) ).

        ENDIF.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD validateCurrency.

    " Kundendaten aus dem RAP-Puffer lesen
    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( SalesVolume Currency CurrencyTarget
                 ChangeRateDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    LOOP AT lt_customers INTO DATA(ls_customer).

      " Alte Validierungsmeldungen zurücksetzen
      APPEND VALUE #(
        %tky        = ls_customer-%tky
        %state_area = 'VALIDATE_CURRENCY'
      ) TO reported-customer.

      " Keine Prüfung, wenn eine der beiden Währungen leer ist
      IF ls_customer-Currency IS INITIAL
        OR ls_customer-CurrencyTarget IS INITIAL.
        CONTINUE.
      ENDIF.

      DATA(lv_date) = ls_customer-ChangeRateDate.

      IF lv_date IS INITIAL.
        lv_date = cl_abap_context_info=>get_system_date( ).
      ENDIF.

      DATA lv_ok TYPE abap_bool.
      CLEAR lv_ok.

      " Wechselkurs prüfen
      IF ls_customer-Currency IS NOT INITIAL
        AND ls_customer-CurrencyTarget IS NOT INITIAL.

        zcl_cs1_currency_conv=>convert(
          EXPORTING
            iv_amount = ls_customer-SalesVolume
            iv_source = ls_customer-Currency
            iv_target = ls_customer-CurrencyTarget
            iv_date   = lv_date
          IMPORTING
            ev_ok     = lv_ok ).

      ENDIF.

      IF lv_ok = abap_false.

        " Speichern verhindern
        APPEND VALUE #(
          %tky = ls_customer-%tky
        ) TO failed-customer.

        " Fehlermeldung in Fiori anzeigen
        APPEND VALUE #(
          %tky        = ls_customer-%tky
          %state_area = 'VALIDATE_CURRENCY'
          %msg        = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Kein gültiger Wechselkurs vorhanden'(007) )
          %element-CurrencyTarget = if_abap_behv=>mk-on
        ) TO reported-customer.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD validateDuplicate.

    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
      ENTITY customer
        FIELDS ( Customerid Company Postcode Street )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    LOOP AT lt_customers INTO DATA(ls_customer).

      " Alte Meldung zurücksetzen
      APPEND VALUE #(
        %tky        = ls_customer-%tky
        %state_area = 'VALIDATE_DUPLICATE'
      ) TO reported-customer.

      " Ohne Firma oder ohne PLZ keine Prüfung
      IF ls_customer-Company IS INITIAL
        OR ls_customer-Postcode IS INITIAL.
        CONTINUE.
      ENDIF.

      DATA(lv_duplicate) = abap_false.

      " 1. Gibt es die Firma schon in der Datenbank?
      SELECT SINGLE customerid
        FROM zcs01_customers
        WHERE company     = @ls_customer-Company
          AND postcode    = @ls_customer-Postcode
          AND street      = @ls_customer-Street
          AND customerid <> @ls_customer-Customerid
        INTO @DATA(lv_existing_id).

      IF sy-subrc = 0.
        lv_duplicate = abap_true.
      ENDIF.

      " 2. Gibt es sie doppelt im selben Speichervorgang?
      IF lv_duplicate = abap_false.
        LOOP AT lt_customers INTO DATA(ls_other)
          WHERE Company  = ls_customer-Company
            AND Postcode = ls_customer-Postcode
            AND Street   = ls_customer-Street.
          IF ls_other-%tky <> ls_customer-%tky.
            lv_duplicate = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.

      IF lv_duplicate = abap_true.

        " Speichern verhindern
        APPEND VALUE #(
          %tky = ls_customer-%tky
        ) TO failed-customer.

        " Fehlermeldung in Fiori anzeigen
        APPEND VALUE #(
          %tky        = ls_customer-%tky
          %state_area = 'VALIDATE_DUPLICATE'
          %msg        = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = 'Diese Firma existiert bereits'(008) )
          %element-Company = if_abap_behv=>mk-on
        ) TO reported-customer.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD showStatistic.

    READ ENTITIES OF zr_cs01_customers IN LOCAL MODE
        ENTITY customer
          FIELDS ( Customerid )
          WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    " Klasse aus ZCS01_STATISTIC per RTTI prüfen und instanziieren
    zcl_cs1_statistics_factory=>get_instance_checked(
      IMPORTING eo_statistics = DATA(lo_stat)
                ev_reason     = DATA(lv_reason) ).
                    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
    DATA lv_year TYPE gjahr.
    lv_year = lv_date(4).

    LOOP AT lt_customers INTO DATA(ls_customer).

            IF lo_stat IS NOT BOUND.
        APPEND VALUE #( %tky = ls_customer-%tky ) TO failed-customer.
        APPEND VALUE #(
          %tky = ls_customer-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_reason )
        ) TO reported-customer.
        CONTINUE.
      ENDIF.

      DATA(lv_avg) = lo_stat->averagesales(
                       iv_customerid  = ls_customer-Customerid
                       iv_fiscal_year = lv_year ).
      DATA(lv_max) = lo_stat->maxsales( ls_customer-Customerid ).
      DATA(lv_day) = lo_stat->daysales( lv_year ).


      DATA(lt_texts) = VALUE string_table(
        ( |Kunde { ls_customer-Customerid }: Durchschnitt { lv_avg }€| )
        ( |Kunde { ls_customer-Customerid }: Maximum { lv_max }€| )
        ( |Kunde { ls_customer-Customerid }: Umsatz pro Tag: { lv_day }€| )
        ).

      LOOP AT lt_texts INTO DATA(lv_text).
        APPEND VALUE #(
          %tky = ls_customer-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-information
            text     = lv_text )
        ) TO reported-customer.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD CancelOrders.
    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_customer_id) = |{ ls_key-%param-Customerid ALPHA = IN }|.

      IF lv_customer_id IS INITIAL.
        APPEND VALUE #(
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Bitte eine Kundennummer angeben!' )
        ) TO reported-customer.
        CONTINUE.
      ENDIF.

      SELECT DISTINCT customerid, orderid, status
        FROM zcs01_custorders
        WHERE customerid = @lv_customer_id
        INTO TABLE @DATA(lt_orders).

      IF lt_orders IS INITIAL.
        APPEND VALUE #(
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-information
                   text     = |Keine Bestellungen für Kunde { lv_customer_id } gefunden.| )
        ) TO reported-customer.
        CONTINUE.
      ENDIF.

      DATA lt_update TYPE TABLE FOR UPDATE zr_cs01_custorders\\custorders. " ggf. Alias prüfen

      LOOP AT lt_orders INTO DATA(ls_order) WHERE status <> 'ST'.
        APPEND VALUE #(
          Customerid     = ls_order-customerid
          Orderid        = ls_order-orderid
          Status         = 'ST'
          %control-Status = if_abap_behv=>mk-on
        ) TO lt_update.
      ENDLOOP.

      IF lt_update IS INITIAL.
        APPEND VALUE #(
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-information
                   text     = |Alle Bestellungen für Kunde { lv_customer_id } sind bereits storniert.| )
        ) TO reported-customer.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zr_cs01_custorders
        ENTITY custorders
        UPDATE FROM lt_update
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).

      IF ls_failed IS INITIAL.
        APPEND VALUE #(
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-information
                   text     = |Bestellungen des Kunden { lv_customer_id } wurden storniert!| )
        ) TO reported-customer.
      ELSE.
        APPEND VALUE #(
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |Fehler beim Stornieren der Bestellungen für Kunde { lv_customer_id }.| )
        ) TO reported-customer.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_zr_cs01_customers DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS adjust_numbers REDEFINITION.
ENDCLASS.

CLASS lsc_zr_cs01_customers IMPLEMENTATION.

  METHOD adjust_numbers.
    DATA: lv_number TYPE cl_numberrange_runtime=>nr_number,
          lv_rcode  TYPE cl_numberrange_runtime=>nr_returncode,
          lv_custid TYPE zr_cs01_customers-Customerid.

    LOOP AT mapped-customer ASSIGNING FIELD-SYMBOL(<ls_customer>)
      WHERE Customerid IS INITIAL.

      TRY.
          cl_numberrange_runtime=>number_get(
            EXPORTING
              nr_range_nr = '01'
              object      = 'ZCS1_CUSNR'
            IMPORTING
              number      = lv_number
              returncode  = lv_rcode
          ).

          lv_custid = |{ lv_number ALPHA = IN }|.
          <ls_customer>-Customerid = lv_custid.

        CATCH cx_number_ranges INTO DATA(lx_nr).
          APPEND VALUE #(
            %pid = <ls_customer>-%pid
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = lx_nr->get_text( ) )
          ) TO reported-customer.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
