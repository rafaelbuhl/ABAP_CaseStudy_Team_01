CLASS zcl_cs1_fill_exchrate DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PRIVATE SECTION.
    METHODS delete_rates
      IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
    METHODS fill_rates
      IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
    METHODS test_direct
      IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
    METHODS test_reverse
      IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.


CLASS zcl_cs1_fill_exchrate IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    "delete_rates( out ).
    fill_rates( out ).
    test_direct( out ).
    test_reverse( out ).
  ENDMETHOD.


  METHOD delete_rates.
    DELETE FROM zcs01_exchrate.
    io_out->write( |1) { sy-dbcnt } { 'Kurse gelöscht'(001) }| ).
  ENDMETHOD.


  METHOD fill_rates.

    DATA lt_rates TYPE STANDARD TABLE OF zcs01_exchrate WITH EMPTY KEY.

    " 1 EUR = X Zielwährung, Stand 10.12.2026
    " EZB-Referenzkurse: AUD bis ZAR (29 Stück), Rest = Näherungswerte
    lt_rates = VALUE #(
      ( source_currency = 'EUR' target_currency = 'AUD' valid_from = '20261210' exchange_rate = '1.6486' )
      ( source_currency = 'EUR' target_currency = 'BRL' valid_from = '20261210' exchange_rate = '6.2003' )
      ( source_currency = 'EUR' target_currency = 'CAD' valid_from = '20261210' exchange_rate = '1.5530' )
      ( source_currency = 'EUR' target_currency = 'CHF' valid_from = '20261210' exchange_rate = '0.9324' )
      ( source_currency = 'EUR' target_currency = 'CNY' valid_from = '20261210' exchange_rate = '7.2427' )
      ( source_currency = 'EUR' target_currency = 'CZK' valid_from = '20261210' exchange_rate = '24.474' )
      ( source_currency = 'EUR' target_currency = 'DKK' valid_from = '20261210' exchange_rate = '7.4740' )
      ( source_currency = 'EUR' target_currency = 'GBP' valid_from = '20261210' exchange_rate = '0.83418' )
      ( source_currency = 'EUR' target_currency = 'HKD' valid_from = '20261210' exchange_rate = '8.5007' )
      ( source_currency = 'EUR' target_currency = 'HUF' valid_from = '20261210' exchange_rate = '367.63' )
      ( source_currency = 'EUR' target_currency = 'ILS' valid_from = '20261210' exchange_rate = '3.5635' )
      ( source_currency = 'EUR' target_currency = 'INR' valid_from = '20261210' exchange_rate = '100.7088' )
      ( source_currency = 'EUR' target_currency = 'ISK' valid_from = '20261210' exchange_rate = '136.80' )
      ( source_currency = 'EUR' target_currency = 'JPY' valid_from = '20261210' exchange_rate = '174.98' )
      ( source_currency = 'EUR' target_currency = 'KRW' valid_from = '20261210' exchange_rate = '1435.29' )
      ( source_currency = 'EUR' target_currency = 'MXN' valid_from = '20261210' exchange_rate = '21.5146' )
      ( source_currency = 'EUR' target_currency = 'MYR' valid_from = '20261210' exchange_rate = '4.5016' )
      ( source_currency = 'EUR' target_currency = 'NOK' valid_from = '20261210' exchange_rate = '10.6480' )
      ( source_currency = 'EUR' target_currency = 'NZD' valid_from = '20261210' exchange_rate = '2.0067' )
      ( source_currency = 'EUR' target_currency = 'PHP' valid_from = '20261210' exchange_rate = '69.532' )
      ( source_currency = 'EUR' target_currency = 'PLN' valid_from = '20261210' exchange_rate = '4.4595' )
      ( source_currency = 'EUR' target_currency = 'RON' valid_from = '20261210' exchange_rate = '5.3495' )
      ( source_currency = 'EUR' target_currency = 'SEK' valid_from = '20261210' exchange_rate = '11.2745' )
      ( source_currency = 'EUR' target_currency = 'SGD' valid_from = '20261210' exchange_rate = '1.4035' )
      ( source_currency = 'EUR' target_currency = 'THB' valid_from = '20261210' exchange_rate = '36.766' )
      ( source_currency = 'EUR' target_currency = 'TRY' valid_from = '20261210' exchange_rate = '55.4666' )
      ( source_currency = 'EUR' target_currency = 'USD' valid_from = '20261210' exchange_rate = '1.0855' )
      ( source_currency = 'EUR' target_currency = 'ZAR' valid_from = '20261210' exchange_rate = '18.9099' ) ).
    "( source_currency = 'EUR' target_currency = 'AED' valid_from = '20261210' exchange_rate = '3.9865' )
    "( source_currency = 'EUR' target_currency = 'ARS' valid_from = '20261210' exchange_rate = '1766.61868' )
    "( source_currency = 'EUR' target_currency = 'BDT' valid_from = '20261210' exchange_rate = '135.0362' )
    "( source_currency = 'EUR' target_currency = 'BHD' valid_from = '20261210' exchange_rate = '0.41244' )
    "( source_currency = 'EUR' target_currency = 'CLP' valid_from = '20261210' exchange_rate = '1128.63777' )
    "( source_currency = 'EUR' target_currency = 'COP' valid_from = '20261210' exchange_rate = '3848.0975' )
    "( source_currency = 'EUR' target_currency = 'EGP' valid_from = '20261210' exchange_rate = '58.87806' )
    "( source_currency = 'EUR' target_currency = 'GEL' valid_from = '20261210' exchange_rate = '2.8223' )
    "( source_currency = 'EUR' target_currency = 'GHS' valid_from = '20261210' exchange_rate = '13.04152' )
    "( source_currency = 'EUR' target_currency = 'JOD' valid_from = '20261210' exchange_rate = '0.76962' )
    "( source_currency = 'EUR' target_currency = 'KES' valid_from = '20261210' exchange_rate = '141.23441' )
    "( source_currency = 'EUR' target_currency = 'KWD' valid_from = '20261210' exchange_rate = '0.33607' )
    "( source_currency = 'EUR' target_currency = 'KZT' valid_from = '20261210' exchange_rate = '511.22708' )
    "( source_currency = 'EUR' target_currency = 'LKR' valid_from = '20261210' exchange_rate = '360.96131' )
    "( source_currency = 'EUR' target_currency = 'MAD' valid_from = '20261210' exchange_rate = '11.11161' )
    "( source_currency = 'EUR' target_currency = 'NGN' valid_from = '20261210' exchange_rate = '1483.8785' )
    "( source_currency = 'EUR' target_currency = 'OMR' valid_from = '20261210' exchange_rate = '0.41737' )
    "( source_currency = 'EUR' target_currency = 'PEN' valid_from = '20261210' exchange_rate = '3.78612' )
    "( source_currency = 'EUR' target_currency = 'PKR' valid_from = '20261210' exchange_rate = '302.35517' )
    "( source_currency = 'EUR' target_currency = 'QAR' valid_from = '20261210' exchange_rate = '3.99779' )
    "( source_currency = 'EUR' target_currency = 'RSD' valid_from = '20261210' exchange_rate = '118.28693' )
    "( source_currency = 'EUR' target_currency = 'RUB' valid_from = '20261210' exchange_rate = '89.52618' )
    "( source_currency = 'EUR' target_currency = 'SAR' valid_from = '20261210' exchange_rate = '4.07909' )
    "( source_currency = 'EUR' target_currency = 'TND' valid_from = '20261210' exchange_rate = '3.33878' )
    "( source_currency = 'EUR' target_currency = 'TWD' valid_from = '20261210' exchange_rate = '35.88978' )
    "( source_currency = 'EUR' target_currency = 'UAH' valid_from = '20261210' exchange_rate = '49.08001' )
    "( source_currency = 'EUR' target_currency = 'UYU' valid_from = '20261210' exchange_rate = '44.87131' ) ).

    INSERT zcs01_exchrate FROM TABLE @lt_rates.
    io_out->write( |2) { sy-dbcnt } { 'Kurse angelegt'(002) }| ).

  ENDMETHOD.


  METHOD test_direct.

    " Test 3: direkter Kurs (EUR -> USD), Erwartung: 108.55
    DATA lv_amount TYPE zcs01_customers-sales_volume   VALUE '100.00'.
    DATA lv_source TYPE zcs01_exchrate-source_currency VALUE 'EUR'.
    DATA lv_target TYPE zcs01_exchrate-target_currency VALUE 'USD'.
    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).

    zcl_cs1_currency_conv=>convert(
      EXPORTING iv_amount = lv_amount
                iv_source = lv_source
                iv_target = lv_target
                iv_date   = lv_date
      IMPORTING ev_amount = DATA(lv_result)
                ev_ok     = DATA(lv_ok) ).

    io_out->write( COND #( WHEN lv_ok = abap_true
      THEN |3) { 'Direkt:'(003) }   { lv_amount } { lv_source } = { lv_result } { lv_target } ({ 'Kursdatum'(004) } { lv_date })|
      ELSE |3) { 'Direkt:'(003) }   { 'KEIN KURS'(005) } { lv_source } -> { lv_target } { 'am'(006) } { lv_date }| ) ).

  ENDMETHOD.


  METHOD test_reverse.

    " Test 4: umgekehrt (USD -> EUR, Kehrwert), Erwartung: 100.00
    DATA lv_amount TYPE zcs01_customers-sales_volume   VALUE '108.55'.
    DATA lv_source TYPE zcs01_exchrate-source_currency VALUE 'USD'.
    DATA lv_target TYPE zcs01_exchrate-target_currency VALUE 'EUR'.
    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).

    zcl_cs1_currency_conv=>convert(
      EXPORTING iv_amount = lv_amount
                iv_source = lv_source
                iv_target = lv_target
                iv_date   = lv_date
      IMPORTING ev_amount = DATA(lv_result)
                ev_ok     = DATA(lv_ok) ).

    io_out->write( COND #( WHEN lv_ok = abap_true
      THEN |4) { 'Umgekehrt:'(007) } { lv_amount } { lv_source } = { lv_result } { lv_target } ({ 'Kursdatum'(004) } { lv_date })|
      ELSE |4) { 'Umgekehrt:'(007) } { 'KEIN KURS'(005) } { lv_source } -> { lv_target } { 'am'(006) } { lv_date }| ) ).

  ENDMETHOD.

ENDCLASS.
