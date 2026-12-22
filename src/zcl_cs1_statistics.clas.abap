CLASS zcl_cs1_statistics DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_statistics01.
ENDCLASS.

CLASS zcl_cs1_statistics IMPLEMENTATION.

  METHOD zif_statistics01~averagesales.
    DATA(lv_from) = CONV d( |{ iv_fiscal_year }0101| ).
    DATA(lv_to)   = CONV d( |{ iv_fiscal_year }1231| ).

    " Kunde + Geschäftsjahr, leere Bestellungen ignorieren
    SELECT AVG( order_total AS DEC( 15, 2 ) )
      FROM zcs01_custorders
      WHERE customerid = @iv_customerid
        AND order_date BETWEEN @lv_from AND @lv_to
        AND order_total > 0
      INTO @DATA(lv_avg).

    rv_value = lv_avg.
  ENDMETHOD.

  METHOD zif_statistics01~maxsales.
    " Kunde, über alle Jahre (im Bild: 15000 aus 2022)
    SELECT MAX( order_total )
      FROM zcs01_custorders
      WHERE customerid = @iv_customerid
        AND order_total > 0
      INTO @DATA(lv_max).

    rv_value = lv_max.
  ENDMETHOD.

  METHOD zif_statistics01~daysales.
    DATA(lv_from)  = CONV d( |{ iv_fiscal_year }0101| ).
    DATA(lv_to)    = CONV d( |{ iv_fiscal_year }1231| ).
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    " Laufendes Jahr: nur bis heute zählen
    IF lv_to > lv_today.
      lv_to = lv_today.
    ENDIF.

    " Jahr in der Zukunft -> nichts berechnen
    IF lv_to < lv_from.
      RETURN.
    ENDIF.

    " KEIN Kundenfilter, leere Bestellungen ignorieren
    SELECT SUM( order_total )
      FROM zcs01_custorders
      WHERE order_date BETWEEN @lv_from AND @lv_to
        AND order_total > 0
      INTO @DATA(lv_sum).

    " Abgelaufene Tage inkl. 01.01. (+1)
    DATA(lv_days) = lv_to - lv_from + 1.
    rv_value = lv_sum / lv_days.
  ENDMETHOD.

ENDCLASS.
