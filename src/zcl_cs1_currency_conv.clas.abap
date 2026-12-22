CLASS zcl_cs1_currency_conv DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS convert
      IMPORTING iv_amount TYPE zcs01_customers-sales_volume
                iv_source TYPE zcs01_exchrate-source_currency
                iv_target TYPE zcs01_exchrate-target_currency
                iv_date   TYPE d
      EXPORTING ev_amount TYPE zcs01_customers-sales_volume
                ev_ok     TYPE abap_bool.
ENDCLASS.


CLASS zcl_cs1_currency_conv IMPLEMENTATION.
  METHOD convert.

    ev_ok = abap_false.
    CLEAR ev_amount.

    " gleiche Währung: nichts zu tun
    IF iv_source = iv_target.
      ev_amount = iv_amount.
      ev_ok = abap_true.
      RETURN.
    ENDIF.

    " 1. direkter Kurs: neuester Eintrag mit valid_from <= Datum
    SELECT exchange_rate
      FROM zcs01_exchrate
      WHERE source_currency = @iv_source
        AND target_currency = @iv_target
        AND valid_from     <= @iv_date
      ORDER BY valid_from DESCENDING
      INTO TABLE @DATA(lt_rate)
      UP TO 1 ROWS.

    IF lt_rate IS NOT INITIAL AND lt_rate[ 1 ]-exchange_rate <> 0.
      ev_amount = iv_amount * lt_rate[ 1 ]-exchange_rate.
      ev_ok = abap_true.
      RETURN.
    ENDIF.

    " 2. umgekehrter Kurs (Ziel -> Quelle) und dividieren
    SELECT exchange_rate
      FROM zcs01_exchrate
      WHERE source_currency = @iv_target
        AND target_currency = @iv_source
        AND valid_from     <= @iv_date
      ORDER BY valid_from DESCENDING
      INTO TABLE @DATA(lt_inverse)
      UP TO 1 ROWS.

    IF lt_inverse IS NOT INITIAL AND lt_inverse[ 1 ]-exchange_rate <> 0.
      ev_amount = iv_amount / lt_inverse[ 1 ]-exchange_rate.
      ev_ok = abap_true.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
