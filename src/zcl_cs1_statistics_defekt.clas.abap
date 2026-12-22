CLASS zcl_cs1_statistics_defekt DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_statistics01.
ENDCLASS.

CLASS zcl_cs1_statistics_defekt IMPLEMENTATION.

  METHOD zif_statistics01~averagesales.
    " FEHLER A1: Falsches Geschäftsjahr (Vorjahr statt übergebenes Jahr)
    DATA(lv_year) = iv_fiscal_year - 1.
    DATA(lv_from) = CONV d( |{ lv_year }0101| ).
    DATA(lv_to)   = CONV d( |{ lv_year }1231| ).

    " FEHLER A2: Falscher Kunde (alle ANDEREN Kunden statt dieser Kunde)
    " FEHLER A3: Leere Bestellungen (0) werden mitgezählt
    SELECT SUM( order_total ) AS total,
           COUNT( * )         AS cnt
      FROM zcs01_custorders
      WHERE customerid <> @iv_customerid
        AND order_date BETWEEN @lv_from AND @lv_to
      INTO @DATA(ls_res).

    " FEHLER A4: Keine Bestellungen -> 1.000.000 statt 0
    IF ls_res-cnt = 0.
      rv_value = 1000000.
      RETURN.
    ENDIF.

    " FEHLER A5: Off-by-one im Nenner (Anzahl + 1)
    " FEHLER A6: Aufschlag von 1.000.000, Durchschnitt ist immer größer als das Maximum
    rv_value = ls_res-total / ( ls_res-cnt + 1 ) + 1000000.
  ENDMETHOD.

  METHOD zif_statistics01~maxsales.
    " FEHLER M1: MIN statt MAX
    " FEHLER M2: Leere Bestellungen (0) werden nicht ausgeschlossen,
    "            Minimum ist damit bei leeren Bestellungen immer 0
    " FEHLER M3: Falscher Kunde (alle anderen Kunden)
    SELECT MIN( order_total )
      FROM zcs01_custorders
      WHERE customerid <> @iv_customerid
      INTO @DATA(lv_min).

    " FEHLER M4: Vorzeichen vertauscht (negativer Wert)
    rv_value = - lv_min.
  ENDMETHOD.

  METHOD zif_statistics01~daysales.
    " FEHLER D1: Falscher Zeitraum (Vorjahr statt übergebenes Jahr)
    DATA(lv_year) = iv_fiscal_year - 1.
    DATA(lv_from) = CONV d( |{ lv_year }0101| ).
    DATA(lv_to)   = CONV d( |{ lv_year }1231| ).

    " FEHLER D2: Jahr in der Zukunft liefert 999 statt 0
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).
    IF iv_fiscal_year > lv_today(4).
      rv_value = 999.
      RETURN.
    ENDIF.

    " FEHLER D3: Leere Bestellungen werden mitgezählt (nur Summe, kein Filter nötig)
    SELECT SUM( order_total )
      FROM zcs01_custorders
      WHERE order_date BETWEEN @lv_from AND @lv_to
      INTO @DATA(lv_sum).

    " FEHLER D4: Feste 365 Tage (Schaltjahr falsch, laufendes Jahr nicht
    "            auf abgelaufene Tage begrenzt, kein +1 für den ersten Tag)
    " FEHLER D5: Faktor 2 zu viel
    rv_value = lv_sum / 365 * 2.
  ENDMETHOD.

ENDCLASS.
